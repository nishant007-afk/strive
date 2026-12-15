// Data layer: Cloudflare D1 (SQLite) via the env.DB binding (see wrangler.toml).

function json(obj, status = 200) {
  return new Response(JSON.stringify(obj), {
    status,
    headers: { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*', 'X-Content-Type-Options': 'nosniff', 'Referrer-Policy': 'no-referrer' },
  });
}

function preflight() {
  return new Response(null, {
    status: 204,
    headers: {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'POST, GET, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization',
    },
  });
}

const enc = new TextEncoder();

function bytesToHex(bytes) {
  return [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');
}

function hexToBytes(hex) {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(hex.substr(i * 2, 2), 16);
  return out;
}

async function pbkdf2(password, salt) {
  const key = await crypto.subtle.importKey(
    'raw', enc.encode(password), 'PBKDF2', false, ['deriveBits']);
  const bits = await crypto.subtle.deriveBits(
    { name: 'PBKDF2', salt: hexToBytes(salt), iterations: 100000, hash: 'SHA-256' },
    key, 256);
  return bytesToHex(new Uint8Array(bits));
}

// SHA-256 hex digest; used to store password-reset tokens at rest so a
// database leak does not reveal usable tokens.
async function sha256Hex(text) {
  const digest = await crypto.subtle.digest('SHA-256', enc.encode(text));
  return bytesToHex(new Uint8Array(digest));
}

async function signJwt(payload, secret) {
  const h = btoa(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).replace(/=+$/, '');
  const p = btoa(JSON.stringify(payload)).replace(/=+$/, '');
  const data = `${h}.${p}`;
  const key = await crypto.subtle.importKey(
    'raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, enc.encode(data));
  return `${data}.${bytesToHex(new Uint8Array(sig))}`;
}

async function verifyJwt(token, secret) {
  try {
    const [h, p, s] = token.split('.');
    const key = await crypto.subtle.importKey(
      'raw', enc.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['verify']);
    const ok = await crypto.subtle.verify('HMAC', key, hexToBytes(s), enc.encode(`${h}.${p}`));
    if (!ok) return null;
    const payload = JSON.parse(atob(p));
    if (!payload.exp || payload.exp < Date.now() / 1000) return null;
    return payload;
  } catch {
    return null;
  }
}

async function authUser(request, env) {
  const header = request.headers.get('Authorization') || '';
  return verifyJwt(header.replace('Bearer ', ''), env.JWT_SECRET);
}

// Best-effort in-memory rate limit: per-isolate only, resets on deploy/eviction.
const ipRateLimit = new Map();

function allowRequest(ip) {
  const now = Date.now();
  const entry = ipRateLimit.get(ip);
  if (!entry || entry.reset <= now) {
    if (ipRateLimit.size > 10000) ipRateLimit.clear();
    ipRateLimit.set(ip, { count: 1, reset: now + 60000 });
    return true;
  }
  if (entry.count >= 30) return false;
  entry.count += 1;
  return true;
}

const MAX_STATE_BYTES = 200 * 1024;

const PROGRAM_ATTRS = [
  'academics', 'discipline', 'digital', 'fitness', 'sleep', 'confidence',
  'social', 'style', 'grooming', 'skincare', 'money', 'knowledge',
  'productivity', 'growth',
];

function attrFromArea(area) {
  const a = String(area || '').toLowerCase();
  const rules = [
    ['study', 'academics'], ['exam', 'academics'],
    ['phone', 'digital'], ['screen', 'digital'],
    ['sleep', 'sleep'],
    ['gym', 'fitness'], ['fitness', 'fitness'],
    ['confidence', 'confidence'], ['speak', 'confidence'],
    ['social', 'social'], ['friend', 'social'],
    ['style', 'style'], ['outfit', 'style'],
    ['groom', 'grooming'],
    ['skin', 'skincare'],
    ['money', 'money'], ['save', 'money'],
    ['read', 'knowledge'], ['learn', 'knowledge'],
    ['procrastin', 'productivity'], ['productiv', 'productivity'],
    ['discipline', 'discipline'], ['routine', 'discipline'],
  ];
  for (const [kw, attr] of rules) if (a.includes(kw)) return attr;
  return 'growth';
}

function clampInt(v, min, max, dflt) {
  const n = Math.round(Number(v));
  if (!Number.isFinite(n)) return dflt;
  return Math.min(max, Math.max(min, n));
}

function safeDiff(v) {
  return v === 'Easy' || v === 'Medium' || v === 'Hard' ? v : 'Medium';
}

function strSlice(v, n) {
  return String(v == null ? '' : v).trim().slice(0, n);
}

const AI_PROGRAMS_SYSTEM = 'You design personal development programs for students. SAFETY: refuse any request involving illegal activity (weapons, drugs, exploitation, hacking, fraud, self-harm instructions, sexual content). For refused items set rejected entries. Output ONLY strict minified JSON: {"programs":[{"title":str<=60,"area":str,"attr":"one of academics|discipline|digital|fitness|sleep|confidence|social|style|grooming|skincare|money|knowledge|productivity|growth","days":int 7..56,"difficulty":"Easy|Medium|Hard","why":str<=90,"missions":[{"title":str<=70,"xp":int 10..50,"difficulty":"Easy|Medium|Hard"}] exactly 8, ordered as a progressive roadmap}],"rejected":[{"index":int,"reason":str<=60}]}';

async function generatePrograms(request, env) {
  const user = await authUser(request, env);
  if (!user) return json({ error: 'unauthorized' }, 401);

  let body = {};
  try { body = await request.json(); } catch (_) {}
  if (!Array.isArray(body.requests)) return json({ error: 'Invalid input' }, 400);
  const requests = body.requests.slice(0, 8)
    .map((r) => ({ title: strSlice(r && r.title, 80), area: strSlice(r && r.area, 80) }))
    .filter((r) => r.title);
  if (!requests.length) return json({ error: 'Invalid input' }, 400);
  const p = body.profile && typeof body.profile === 'object' ? body.profile : {};
  const arrOfStr = (v) => (Array.isArray(v) ? v.map((s) => strSlice(s, 200)).filter(Boolean) : []);
  const profile = {
    goals: arrOfStr(p.goals),
    struggles: arrOfStr(p.struggles),
    baselines: p.baselines && typeof p.baselines === 'object' ? p.baselines : {},
  };

  // The default free model is a reasoning model: it can spend several
  // thousand tokens thinking before writing the JSON, so the budget must
  // be comfortably above the visible output size. Retry once when the
  // returned text is empty or malformed, which varies by attempt.
  let parsed = null;
  for (let attempt = 0; attempt < 2 && !parsed; attempt++) {
    let content = '';
    try {
      const ac = new AbortController();
      const timer = setTimeout(() => ac.abort(), 90000);
      const resp = await fetch('https://openrouter.ai/api/v1/chat/completions', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${env.OPENROUTER_KEY}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          model: env.AI_MODEL || 'nvidia/nemotron-3-nano-omni-30b-a3b-reasoning:free',
          max_tokens: 16000,
          messages: [
            { role: 'system', content: AI_PROGRAMS_SYSTEM },
            { role: 'user', content: JSON.stringify({ requests, profile }) },
          ],
        }),
        signal: ac.signal,
      });
      clearTimeout(timer);
      if (!resp.ok) return json({ error: 'upstream' }, 502);
      const data = await resp.json();
      content = String(data.choices?.[0]?.message?.content || '');
    } catch (_) {
      return json({ error: 'upstream' }, 502);
    }
    const cleaned = content.replace(/```(?:json)?/gi, '');
    const s = cleaned.indexOf('{');
    const e = cleaned.lastIndexOf('}');
    if (s !== -1 && e > s) {
      try {
        const candidate = JSON.parse(cleaned.slice(s, e + 1));
        if (candidate && Array.isArray(candidate.programs)) parsed = candidate;
      } catch (_) {}
    }
  }
  if (!parsed) return json({ error: 'upstream' }, 502);

  const rejected = [];
  for (const r of (Array.isArray(parsed.rejected) ? parsed.rejected : []).slice(0, 16)) {
    const idx = Number(r && r.index);
    rejected.push({
      index: Number.isFinite(idx) ? idx : -1,
      reason: strSlice(r && r.reason, 60) || 'refused',
    });
  }

  const programs = [];
  (Array.isArray(parsed.programs) ? parsed.programs : []).forEach((pr, i) => {
    if (!pr || typeof pr !== 'object') {
      rejected.push({ index: i, reason: 'generation_failed' });
      return;
    }
    const missions = (Array.isArray(pr.missions) ? pr.missions : [])
      .map((m) => ({
        title: strSlice(m && m.title, 70),
        xp: clampInt(m && m.xp, 10, 50, 25),
        difficulty: safeDiff(m && m.difficulty),
      }))
      .filter((m) => m.title);
    if (missions.length < 5) {
      rejected.push({ index: i, reason: 'generation_failed' });
      return;
    }
    programs.push({
      title: strSlice(pr.title, 60) || `Program ${i + 1}`,
      area: strSlice(pr.area, 60),
      attr: PROGRAM_ATTRS.includes(pr.attr) ? pr.attr : attrFromArea(pr.area),
      days: clampInt(pr.days, 7, 56, 30),
      difficulty: safeDiff(pr.difficulty),
      why: strSlice(pr.why, 90),
      missions,
    });
  });

  return json({ programs, rejected });
}

export default {
  async fetch(request, env, ctx) {
    if (request.method === 'OPTIONS') return preflight();
    const url = new URL(request.url);
    if (url.pathname.startsWith('/auth/')) {
      const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
      if (!allowRequest(ip)) return json({ error: 'slow_down' }, 429);
    }
    try {
      if (request.method === 'POST' && url.pathname === '/crash') {
        const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
        if (!allowRequest(ip)) return json({ error: 'slow_down' }, 429);
        if (request.headers.get('x-app-token') !== env.APP_TOKEN) {
          return json({ error: 'unauthorized' }, 401);
        }
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const text = String(body.text || '').slice(0, 8000);
        await env.DB.prepare(
          `CREATE TABLE IF NOT EXISTS crashes (
             id INTEGER PRIMARY KEY AUTOINCREMENT,
             payload TEXT,
             created_at TEXT DEFAULT CURRENT_TIMESTAMP
           )`).run();
        await env.DB.prepare('INSERT INTO crashes (payload, created_at) VALUES (?, CURRENT_TIMESTAMP)').bind(text).run();
        return json({ ok: true });
      }
      if (request.method === 'POST' && url.pathname === '/auth/signup') {
        const { email, password } = await request.json();
        const normEmail = String(email || '').trim().toLowerCase();
        if (!normEmail || !password || password.length < 6) return json({ error: 'Invalid input' }, 400);
        const salt = bytesToHex(crypto.getRandomValues(new Uint8Array(16)));
        const hash = await pbkdf2(String(password), salt);
        const id = crypto.randomUUID();
        try {
          await env.DB.prepare('INSERT INTO users (id, email, pw_hash) VALUES (?, ?, ?)')
            .bind(id, normEmail, `100000$${salt}$${hash}`).run();
        } catch (e) {
          if (/unique|duplicate/i.test(String(e.message))) return json({ error: 'exists' }, 409);
          throw e;
        }
        const token = await signJwt(
          { uid: id, email: normEmail, exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
        return json({ token, uid: id });
      }

      if (request.method === 'POST' && url.pathname === '/auth/login') {
        const { email, password } = await request.json();
        const { results: rows } = await env.DB.prepare('SELECT id, pw_hash FROM users WHERE email = ?')
          .bind(String(email || '').trim().toLowerCase()).all();
        if (!rows.length) return json({ error: 'invalid' }, 401);
        const [iters, salt, hash] = rows[0].pw_hash.split('$');
        const check = await pbkdf2(String(password || ''), salt);
        if (check !== hash) return json({ error: 'invalid' }, 401);
        const token = await signJwt(
          { uid: rows[0].id, email: String(email).trim().toLowerCase(), exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
        return json({ token, uid: rows[0].id });
      }

      // Password reset, step 1: issue a single-use token for an existing
      // account. Always responds { ok: true } so the endpoint cannot be
      // used to enumerate registered emails. Only the token hash is
      // stored (30 minute expiry). The plaintext token is echoed in the
      // response ONLY when RESET_DEV_ECHO=true (local/dev affordance for
      // tests while email delivery is wired up); never enable in prod.
      if (request.method === 'POST' && url.pathname === '/auth/forgot') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const normEmail = String(body.email || '').trim().toLowerCase();
        const { results: rows } = normEmail
          ? await env.DB.prepare('SELECT id FROM users WHERE email = ?').bind(normEmail).all()
          : { results: [] };
        if (rows.length) {
          const userId = rows[0].id;
          const token = bytesToHex(crypto.getRandomValues(new Uint8Array(32)));
          const tokenHash = await sha256Hex(token);
          const expiresAt = Date.now() + 30 * 60 * 1000;
          await env.DB.prepare('DELETE FROM reset_tokens WHERE user_id = ?').bind(userId).run();
          await env.DB.prepare(
            'INSERT INTO reset_tokens (user_id, token_hash, expires_at) VALUES (?, ?, ?)')
            .bind(userId, tokenHash, expiresAt).run();
          // Deliver the plaintext token by email (Resend). Best effort:
          // failures are swallowed so the generic ok response never
          // leaks whether the account exists or mail succeeded.
          if (env.EMAIL_API_KEY) {
            try {
              const ac = new AbortController();
              const timer = setTimeout(() => ac.abort(), 10000);
              await fetch('https://api.resend.com/emails', {
                method: 'POST',
                headers: {
                  'Authorization': `Bearer ${env.EMAIL_API_KEY}`,
                  'Content-Type': 'application/json',
                },
                body: JSON.stringify({
                  from: env.EMAIL_FROM || 'Strive <onboarding@resend.dev>',
                  to: [normEmail],
                  subject: 'Your Strive password reset code',
                  text: `Strive password reset\n\nYour one-time reset code is:\n\n${token}\n\nIt expires in 30 minutes and can be used once. Enter it in the Strive app under Forgot password.\n\nIf you did not request this, ignore this email. Your password will not change.`,
                  html: `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#f2f2f7;font-family:Arial,Helvetica,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">Your one-time Strive password reset code. It expires in 30 minutes.</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f2f2f7;padding:36px 16px;">
<tr><td align="center">
<table role="presentation" width="560" cellpadding="0" cellspacing="0" style="width:100%;max-width:560px;background:#ffffff;border:1px solid #e4e4ef;border-radius:18px;overflow:hidden;">
<tr><td style="background:#5B5CFF;padding:30px 36px;">
<div style="color:#ffffff;font-size:13px;font-weight:700;letter-spacing:4px;">STRIVE</div>
<div style="color:#cdcfff;font-size:13px;margin-top:6px;">Level up your life</div>
</td></tr>
<tr><td style="padding:36px 36px 8px 36px;">
<h1 style="margin:0 0 14px 0;font-size:24px;line-height:1.25;color:#17171F;font-weight:700;">Reset your password</h1>
<p style="margin:0 0 24px 0;font-size:15px;line-height:1.65;color:#4c4c61;">Use this one-time code to set a new password for your Strive account. Enter it in the app under <strong style="color:#17171F;">Forgot password</strong>.</p>
<div style="background:#f4f4fb;border:1px dashed #5B5CFF;border-radius:14px;padding:22px 18px;text-align:center;">
<div style="font-size:11px;font-weight:700;letter-spacing:2.5px;color:#76768c;margin-bottom:10px;">RESET CODE</div>
<div style="font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;font-size:22px;font-weight:700;color:#17171F;word-break:break-all;line-height:1.45;">${token}</div>
</div>
<p style="margin:22px 0 0 0;font-size:14px;line-height:1.65;color:#4c4c61;">This code expires in <strong style="color:#17171F;">30 minutes</strong> and can be used once.</p>
<p style="margin:14px 0 28px 0;font-size:14px;line-height:1.65;color:#4c4c61;">If you did not request this, you can safely ignore this email. Your password will not change.</p>
</td></tr>
<tr><td style="background:#17171F;padding:22px 36px;">
<div style="color:#ffffff;font-size:13px;font-weight:700;letter-spacing:2px;">STRIVE</div>
<div style="color:#9a9ab0;font-size:12px;line-height:1.6;margin-top:6px;">You received this because a password reset was requested for this email address.<br>Strive will never ask for your password by email.</div>
</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`,
                }),
                signal: ac.signal,
              });
              clearTimeout(timer);
            } catch (_) {}
          }
          if (env.RESET_DEV_ECHO === 'true') return json({ ok: true, reset_token: token });
        }
        return json({ ok: true });
      }

      // Password reset, step 2: exchange a valid unused token for a new
      // password. Existing sessions/JWTs are left untouched; they expire
      // on their own schedule.
      if (request.method === 'POST' && url.pathname === '/auth/reset') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const token = String(body.token || '');
        const newPassword = String(body.newPassword || body.password || '');
        if (!token || newPassword.length < 6) return json({ error: 'invalid' }, 400);
        const tokenHash = await sha256Hex(token);
        const { results: rows } = await env.DB.prepare(
          'SELECT user_id, expires_at, used_at FROM reset_tokens WHERE token_hash = ?')
          .bind(tokenHash).all();
        if (!rows.length || rows[0].used_at != null || rows[0].expires_at < Date.now()) {
          return json({ error: 'invalid_token' }, 401);
        }
        const userId = rows[0].user_id;
        const salt = bytesToHex(crypto.getRandomValues(new Uint8Array(16)));
        const hash = await pbkdf2(newPassword, salt);
        await env.DB.prepare('UPDATE users SET pw_hash = ? WHERE id = ?')
          .bind(`100000$${salt}$${hash}`, userId).run();
        await env.DB.prepare('UPDATE reset_tokens SET used_at = ? WHERE token_hash = ?')
          .bind(Date.now(), tokenHash).run();
        await env.DB.prepare('DELETE FROM reset_tokens WHERE user_id = ? AND token_hash != ?')
          .bind(userId, tokenHash).run();
        return json({ ok: true });
      }

      if (request.method === 'DELETE' && url.pathname === '/auth/account') {
        const user = await authUser(request, env);
        if (!user) return json({ error: 'unauthorized' }, 401);
        await env.DB.prepare('DELETE FROM snapshots WHERE user_id = ?').bind(user.uid).run();
        await env.DB.prepare('DELETE FROM reset_tokens WHERE user_id = ?').bind(user.uid).run();
        await env.DB.prepare('DELETE FROM users WHERE id = ?').bind(user.uid).run();
        return json({ ok: true });
      }

      if (request.method === 'GET' && url.pathname === '/state') {
        const user = await authUser(request, env);
        if (!user) return json({ error: 'unauthorized' }, 401);
        const { results: rows } = await env.DB.prepare('SELECT data, rev FROM snapshots WHERE user_id = ?').bind(user.uid).all();
        if (!rows.length) return json({ empty: true });
        return json({ rev: rows[0].rev, data: JSON.parse(rows[0].data) });
      }

      if (request.method === 'PUT' && url.pathname === '/state') {
        const user = await authUser(request, env);
        if (!user) return json({ error: 'unauthorized' }, 401);
        const rawBody = await request.text();
        if (enc.encode(rawBody).length > MAX_STATE_BYTES) {
          return json({ error: 'payload_too_large' }, 413);
        }
        let parsed;
        try {
          parsed = JSON.parse(rawBody);
        } catch (_) {
          return json({ error: 'data must be string' }, 400);
        }
        const { data, rev } = parsed;
        if (typeof data !== 'string') return json({ error: 'data must be string' }, 400);
        await env.DB.prepare(
          `INSERT INTO snapshots (user_id, data, rev) VALUES (?, ?, ?)
           ON CONFLICT(user_id) DO UPDATE SET
             data = CASE WHEN excluded.rev > snapshots.rev THEN excluded.data ELSE snapshots.data END,
             rev = CASE WHEN excluded.rev > snapshots.rev THEN excluded.rev ELSE snapshots.rev END,
             updated_at = CURRENT_TIMESTAMP`)
          .bind(user.uid, data, Number(rev) || 1).run();
        const { results: rows } = await env.DB.prepare('SELECT rev FROM snapshots WHERE user_id = ?').bind(user.uid).all();
        return json({ rev: rows.length ? rows[0].rev : Number(rev) || 1 });
      }

      if (request.method === 'POST' && url.pathname === '/ai/programs') {
        return generatePrograms(request, env);
      }

      return json({ error: 'Not found' }, 404);
    } catch (e) {
      console.error('proxy-db error:', e && e.message ? e.message : String(e));
      return json({ error: "Server error" }, 500);
    }
  },
};


