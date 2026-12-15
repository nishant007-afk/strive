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

// Best-effort transactional email via Resend. Returns false (never throws)
// when mail is not configured or delivery fails, so callers can keep
// their public responses generic.
async function sendEmail(env, to, subject, text, html) {
  if (!env.EMAIL_API_KEY || !to) return false;
  try {
    const ac = new AbortController();
    const timer = setTimeout(() => ac.abort(), 10000);
    const resp = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${env.EMAIL_API_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: env.EMAIL_FROM || 'Strive <onboarding@resend.dev>',
        to: [to],
        subject,
        text,
        html,
      }),
      signal: ac.signal,
    });
    clearTimeout(timer);
    return resp.ok;
  } catch (_) {
    return false;
  }
}

// Short numeric codes (8 digits) for email verification and password
// reset: easy to read/type, stored only as SHA-256 hashes.
function generateCode() {
  return String(10000000 + (crypto.getRandomValues(new Uint32Array(1))[0] % 90000000));
}

async function issueVerificationCode(env, userId) {
  const code = generateCode();
  const codeHash = await sha256Hex(code);
  await env.DB.prepare('DELETE FROM verification_codes WHERE user_id = ?').bind(userId).run();
  await env.DB.prepare(
    'INSERT INTO verification_codes (user_id, code_hash, expires_at) VALUES (?, ?, ?)')
    .bind(userId, codeHash, Date.now() + 5 * 60 * 1000).run();
  return code;
}

async function sendVerificationEmail(env, email, code) {
  const displayToken = `${code.slice(0, 4)} ${code.slice(4)}`;
  return sendEmail(
    env,
    email,
    'Verify your Strive email',
    `Welcome to Strive

Enter this verification code in the Strive app to finish creating your account.

Your code is: ${displayToken}

This code expires in 5 minutes and can only be used once.

Didn't create a Strive account? You can safely ignore this email.

Strive · Automated security notification. Please do not reply to this email.`,
    `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#F8FAFC;font-family:'Poppins',-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">Your Strive verification code is ${displayToken}. Valid for 5 minutes.</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F8FAFC;padding:40px 16px;">
<tr><td align="center">
<table role="presentation" width="480" cellpadding="0" cellspacing="0" style="width:100%;max-width:480px;">
<tr><td style="padding:0 4px 16px 4px;">
<table role="presentation" cellpadding="0" cellspacing="0"><tr>
<td style="width:28px;height:28px;"><img src="https://nishant007-afk.github.io/strive/logo-128.png" width="28" height="28" alt="Strive" style="display:block;border-radius:8px;border:0;"></td>
<td style="padding-left:9px;color:#0F172A;font-size:13px;font-weight:700;letter-spacing:0.08em;">STRIVE</td>
</tr></table>
</td></tr>
<tr><td style="background:#FFFFFF;border:1px solid #E2E8F0;border-radius:16px;padding:36px 32px;">
<h1 style="margin:0;font-size:22px;font-weight:700;letter-spacing:-0.02em;color:#0F172A;">Verify your email</h1>
<p style="margin:14px 0 24px 0;font-size:15px;line-height:1.6;color:#475569;">Welcome to Strive. Enter this verification code in the app to finish creating your account.</p>
<div style="background:#F1F5F9;border:1px solid #CBD5E1;border-radius:12px;padding:20px 24px;text-align:center;">
<div style="font-family:'SFMono-Regular',Consolas,'Liberation Mono',Menlo,monospace;font-size:28px;font-weight:700;letter-spacing:0.18em;color:#0F172A;-webkit-user-select:all;user-select:all;">${displayToken}</div>
</div>
<p style="margin:16px 0 0 0;font-size:13px;line-height:1.55;color:#64748B;text-align:center;">This code expires in <strong style="color:#0F172A;">5 minutes</strong> and can only be used once.</p>
<div style="border-top:1px solid #F1F5F9;margin-top:24px;padding-top:18px;">
<p style="margin:0;font-size:13px;line-height:1.55;color:#64748B;">Didn't create a Strive account? You can safely ignore this email.</p>
</div>
</td></tr>
<tr><td style="padding:18px 8px 0 8px;text-align:center;">
<p style="margin:0;font-size:12px;line-height:1.6;color:#94A3B8;">Strive &middot; Automated security notification. Please do not reply to this email.</p>
</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`);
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
          await env.DB.prepare('INSERT INTO users (id, email, pw_hash, email_verified) VALUES (?, ?, ?, 0)')
            .bind(id, normEmail, `100000$${salt}$${hash}`).run();
        } catch (e) {
          if (/unique|duplicate/i.test(String(e.message))) return json({ error: 'exists' }, 409);
          throw e;
        }
        // No session until the email code is verified (see /auth/verify).
        const code = await issueVerificationCode(env, id);
        await sendVerificationEmail(env, normEmail, code);
        const payload = { verification_required: true, email: normEmail };
        if (env.RESET_DEV_ECHO === 'true') payload.dev_code = code;
        return json(payload);
      }

      if (request.method === 'POST' && url.pathname === '/auth/login') {
        const { email, password } = await request.json();
        const normEmail = String(email || '').trim().toLowerCase();
        const { results: rows } = await env.DB.prepare('SELECT id, pw_hash, email_verified FROM users WHERE email = ?')
          .bind(normEmail).all();
        if (!rows.length) return json({ error: 'invalid' }, 401);
        const [iters, salt, hash] = rows[0].pw_hash.split('$');
        const check = await pbkdf2(String(password || ''), salt);
        if (check !== hash) return json({ error: 'invalid' }, 401);
        if (rows[0].email_verified === 0) {
          return json({ error: 'unverified', verification_required: true, email: normEmail }, 403);
        }
        const token = await signJwt(
          { uid: rows[0].id, email: normEmail, exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
        return json({ token, uid: rows[0].id });
      }

      // Email verification: resend a fresh code for an unverified account.
      // Generic ok response so it cannot enumerate accounts.
      if (request.method === 'POST' && url.pathname === '/auth/verify/request') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const normEmail = String(body.email || '').trim().toLowerCase();
        const { results: rows } = normEmail
          ? await env.DB.prepare('SELECT id, email_verified FROM users WHERE email = ?').bind(normEmail).all()
          : { results: [] };
        if (rows.length && rows[0].email_verified === 0) {
          const code = await issueVerificationCode(env, rows[0].id);
          await sendVerificationEmail(env, normEmail, code);
          if (env.RESET_DEV_ECHO === 'true') return json({ ok: true, dev_code: code });
        }
        return json({ ok: true });
      }

      // Email verification: exchange the emailed code for a session.
      if (request.method === 'POST' && url.pathname === '/auth/verify') {
        let body = {};
        try { body = await request.json(); } catch (_) {}
        const normEmail = String(body.email || '').trim().toLowerCase();
        const code = String(body.code || '').replace(/[\s-]/g, '');
        if (!normEmail || !code) return json({ error: 'invalid_code' }, 401);
        const { results: rows } = await env.DB.prepare('SELECT id, email_verified FROM users WHERE email = ?')
          .bind(normEmail).all();
        if (!rows.length) return json({ error: 'invalid_code' }, 401);
        const userId = rows[0].id;
        if (rows[0].email_verified === 1) {
          const token = await signJwt(
            { uid: userId, email: normEmail, exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
          return json({ token, uid: userId });
        }
        const codeHash = await sha256Hex(code);
        const { results: codes } = await env.DB.prepare(
          'SELECT expires_at FROM verification_codes WHERE user_id = ? AND code_hash = ?')
          .bind(userId, codeHash).all();
        if (!codes.length || codes[0].expires_at < Date.now()) {
          return json({ error: 'invalid_code' }, 401);
        }
        await env.DB.prepare('UPDATE users SET email_verified = 1 WHERE id = ?').bind(userId).run();
        await env.DB.prepare('DELETE FROM verification_codes WHERE user_id = ?').bind(userId).run();
        const token = await signJwt(
          { uid: userId, email: normEmail, exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
        return json({ token, uid: userId });
      }

      // Password reset, step 1: issue a single-use token for an existing
      // account. Always responds { ok: true } so the endpoint cannot be
      // used to enumerate registered emails. Only the token hash is
      // stored (5 minute expiry). The plaintext token is echoed in the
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
          // Short numeric code (8 digits) instead of a long token: easy
          // to read/type from email, still stored only as a SHA-256 hash,
          // single-use, 5-minute expiry, behind the /auth/* IP limiter.
          const token = generateCode();
          const displayToken = `${token.slice(0, 4)} ${token.slice(4)}`;
          const tokenHash = await sha256Hex(token);
          const expiresAt = Date.now() + 5 * 60 * 1000;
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
                  text: `Reset your password

Enter this verification code in the Strive app under Forgot password to choose a new password.

Your code is: ${displayToken}

This code expires in 5 minutes and can only be used once.

Didn't request this? You can safely ignore this email—your password won't change.

Strive · Automated security notification. Please do not reply to this email.`,
                  html: `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#F8FAFC;font-family:'Poppins',-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">Your Strive password reset code is ${displayToken}. Valid for 5 minutes.</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F8FAFC;padding:40px 16px;">
<tr><td align="center">
<table role="presentation" width="480" cellpadding="0" cellspacing="0" style="width:100%;max-width:480px;">
<tr><td style="padding:0 4px 16px 4px;">
<table role="presentation" cellpadding="0" cellspacing="0"><tr>
<td style="width:28px;height:28px;"><img src="https://nishant007-afk.github.io/strive/logo-128.png" width="28" height="28" alt="Strive" style="display:block;border-radius:8px;border:0;"></td>
<td style="padding-left:9px;color:#0F172A;font-size:13px;font-weight:700;letter-spacing:0.08em;">STRIVE</td>
</tr></table>
</td></tr>
<tr><td style="background:#FFFFFF;border:1px solid #E2E8F0;border-radius:16px;padding:36px 32px;">
<h1 style="margin:0;font-size:22px;font-weight:700;letter-spacing:-0.02em;color:#0F172A;">Reset your password</h1>
<p style="margin:14px 0 24px 0;font-size:15px;line-height:1.6;color:#475569;">Enter this verification code in the Strive app under <strong style="color:#0F172A;">Forgot password</strong> to choose a new password.</p>
<div style="background:#F1F5F9;border:1px solid #CBD5E1;border-radius:12px;padding:20px 24px;text-align:center;">
<div style="font-family:'SFMono-Regular',Consolas,'Liberation Mono',Menlo,monospace;font-size:28px;font-weight:700;letter-spacing:0.18em;color:#0F172A;-webkit-user-select:all;user-select:all;">${displayToken}</div>
</div>
<p style="margin:16px 0 0 0;font-size:13px;line-height:1.55;color:#64748B;text-align:center;">This code expires in <strong style="color:#0F172A;">5 minutes</strong> and can only be used once.</p>
<div style="border-top:1px solid #F1F5F9;margin-top:24px;padding-top:18px;">
<p style="margin:0;font-size:13px;line-height:1.55;color:#64748B;">Didn't request this? You can safely ignore this email&mdash;your password won't change.</p>
</div>
</td></tr>
<tr><td style="padding:18px 8px 0 8px;text-align:center;">
<p style="margin:0;font-size:12px;line-height:1.6;color:#94A3B8;">Strive &middot; Automated security notification. Please do not reply to this email.</p>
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
        const token = String(body.token || '').replace(/[\s-]/g, '');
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
        // Password-changed confirmation (best effort, never blocks reset).
        const { results: userRows } = await env.DB.prepare('SELECT email FROM users WHERE id = ?')
          .bind(userId).all();
        if (userRows.length) {
          await sendEmail(
            env,
            userRows[0].email,
            'Your Strive password was changed',
            `Password changed

Your Strive password was changed successfully.

If you did this, no action is needed. If you didn't, reset your password immediately in the Strive app under Forgot password.

Strive · Automated security notification. Please do not reply to this email.`,
            `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#F8FAFC;font-family:'Poppins',-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">Your Strive password was changed successfully.</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F8FAFC;padding:40px 16px;">
<tr><td align="center">
<table role="presentation" width="480" cellpadding="0" cellspacing="0" style="width:100%;max-width:480px;">
<tr><td style="padding:0 4px 16px 4px;">
<table role="presentation" cellpadding="0" cellspacing="0"><tr>
<td style="width:28px;height:28px;"><img src="https://nishant007-afk.github.io/strive/logo-128.png" width="28" height="28" alt="Strive" style="display:block;border-radius:8px;border:0;"></td>
<td style="padding-left:9px;color:#0F172A;font-size:13px;font-weight:700;letter-spacing:0.08em;">STRIVE</td>
</tr></table>
</td></tr>
<tr><td style="background:#FFFFFF;border:1px solid #E2E8F0;border-radius:16px;padding:36px 32px;">
<h1 style="margin:0;font-size:22px;font-weight:700;letter-spacing:-0.02em;color:#0F172A;">Password changed</h1>
<p style="margin:14px 0 0 0;font-size:15px;line-height:1.6;color:#475569;">Your Strive password was changed successfully.</p>
<div style="border-top:1px solid #F1F5F9;margin-top:24px;padding-top:18px;">
<p style="margin:0;font-size:13px;line-height:1.55;color:#64748B;">If you didn't do this, reset your password immediately in the Strive app under <strong style="color:#0F172A;">Forgot password</strong>.</p>
</div>
</td></tr>
<tr><td style="padding:18px 8px 0 8px;text-align:center;">
<p style="margin:0;font-size:12px;line-height:1.6;color:#94A3B8;">Strive &middot; Automated security notification. Please do not reply to this email.</p>
</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`);
        }
        return json({ ok: true });
      }

      if (request.method === 'DELETE' && url.pathname === '/auth/account') {
        const user = await authUser(request, env);
        if (!user) return json({ error: 'unauthorized' }, 401);
        // Account-deleted confirmation (best effort, sent before the rows
        // go away; the JWT email claim identifies the recipient).
        const { results: emailRows } = await env.DB.prepare('SELECT email FROM users WHERE id = ?')
          .bind(user.uid).all();
        const accountEmail = emailRows.length ? emailRows[0].email : user.email;
        if (accountEmail) {
          await sendEmail(
            env,
            accountEmail,
            'Your Strive account was deleted',
            `Account deleted

Your Strive account and its synced data have been permanently deleted.

If you did this, no action is needed. If you didn't, the account cannot be restored, but you can create a new one in the Strive app with the same email.

Strive · Automated security notification. Please do not reply to this email.`,
            `<!doctype html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:#F8FAFC;font-family:'Poppins',-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;mso-hide:all;">Your Strive account and its synced data have been permanently deleted.</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F8FAFC;padding:40px 16px;">
<tr><td align="center">
<table role="presentation" width="480" cellpadding="0" cellspacing="0" style="width:100%;max-width:480px;">
<tr><td style="padding:0 4px 16px 4px;">
<table role="presentation" cellpadding="0" cellspacing="0"><tr>
<td style="width:28px;height:28px;"><img src="https://nishant007-afk.github.io/strive/logo-128.png" width="28" height="28" alt="Strive" style="display:block;border-radius:8px;border:0;"></td>
<td style="padding-left:9px;color:#0F172A;font-size:13px;font-weight:700;letter-spacing:0.08em;">STRIVE</td>
</tr></table>
</td></tr>
<tr><td style="background:#FFFFFF;border:1px solid #E2E8F0;border-radius:16px;padding:36px 32px;">
<h1 style="margin:0;font-size:22px;font-weight:700;letter-spacing:-0.02em;color:#0F172A;">Account deleted</h1>
<p style="margin:14px 0 0 0;font-size:15px;line-height:1.6;color:#475569;">Your Strive account and its synced data have been permanently deleted.</p>
<div style="border-top:1px solid #F1F5F9;margin-top:24px;padding-top:18px;">
<p style="margin:0;font-size:13px;line-height:1.55;color:#64748B;">If you didn't do this, the account cannot be restored, but you can create a new one in the Strive app with the same email.</p>
</div>
</td></tr>
<tr><td style="padding:18px 8px 0 8px;text-align:center;">
<p style="margin:0;font-size:12px;line-height:1.6;color:#94A3B8;">Strive &middot; Automated security notification. Please do not reply to this email.</p>
</td></tr>
</table>
</td></tr>
</table>
</body>
</html>`);
        }
        await env.DB.prepare('DELETE FROM snapshots WHERE user_id = ?').bind(user.uid).run();
        await env.DB.prepare('DELETE FROM reset_tokens WHERE user_id = ?').bind(user.uid).run();
        await env.DB.prepare('DELETE FROM verification_codes WHERE user_id = ?').bind(user.uid).run();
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


