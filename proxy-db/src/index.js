import { createConnection } from 'mysql2/promise';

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

async function openDb(env) {
  return createConnection({
    host: env.HYPERDRIVE.host,
    user: env.HYPERDRIVE.user,
    password: env.HYPERDRIVE.password,
    database: env.HYPERDRIVE.database,
    port: env.HYPERDRIVE.port,
    disableEval: true,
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

let crashesTableReady = false;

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

  let content = '';
  try {
    const ac = new AbortController();
    const timer = setTimeout(() => ac.abort(), 60000);
    const resp = await fetch('https://openrouter.ai/api/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${env.OPENROUTER_KEY}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: env.AI_MODEL || 'nvidia/nemotron-nano-12b-v2-vl:free',
        max_tokens: 2000,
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

  content = content.replace(/```(?:json)?/gi, '');
  const s = content.indexOf('{');
  const e = content.lastIndexOf('}');
  let parsed = null;
  if (s !== -1 && e > s) {
    try { parsed = JSON.parse(content.slice(s, e + 1)); } catch (_) {}
  }
  if (!parsed || !Array.isArray(parsed.programs)) return json({ error: 'upstream' }, 502);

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
    let db;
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
        db = await openDb(env);
        if (!crashesTableReady) {
          try {
            await db.query(
              `CREATE TABLE IF NOT EXISTS crashes (
                 id BIGINT AUTO_INCREMENT PRIMARY KEY,
                 payload TEXT,
                 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
               )`);
            crashesTableReady = true;
          } catch (_) {}
        }
        await db.query('INSERT INTO crashes (payload, created_at) VALUES (?, NOW())', [text]);
        return json({ ok: true });
      }
      if (request.method === 'POST' && url.pathname === '/auth/signup') {
        const { email, password } = await request.json();
        const normEmail = String(email || '').trim().toLowerCase();
        if (!normEmail || !password || password.length < 6) return json({ error: 'Invalid input' }, 400);
        db = await openDb(env);
        const salt = bytesToHex(crypto.getRandomValues(new Uint8Array(16)));
        const hash = await pbkdf2(String(password), salt);
        const id = crypto.randomUUID();
        try {
          await db.query('INSERT INTO users (id, email, pw_hash) VALUES (?, ?, ?)',
            [id, normEmail, `100000$${salt}$${hash}`]);
        } catch (e) {
          if (String(e.message).includes('Duplicate')) return json({ error: 'exists' }, 409);
          throw e;
        }
        const token = await signJwt(
          { uid: id, email: normEmail, exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
        return json({ token, uid: id });
      }

      if (request.method === 'POST' && url.pathname === '/auth/login') {
        const { email, password } = await request.json();
        db = await openDb(env);
        const [rows] = await db.query('SELECT id, pw_hash FROM users WHERE email = ?',
          [String(email || '').trim().toLowerCase()]);
        if (!rows.length) return json({ error: 'invalid' }, 401);
        const [iters, salt, hash] = rows[0].pw_hash.split('$');
        const check = await pbkdf2(String(password || ''), salt);
        if (check !== hash) return json({ error: 'invalid' }, 401);
        const token = await signJwt(
          { uid: rows[0].id, email: String(email).trim().toLowerCase(), exp: Math.floor(Date.now() / 1000) + 2592000 }, env.JWT_SECRET);
        return json({ token, uid: rows[0].id });
      }

      if (request.method === 'DELETE' && url.pathname === '/auth/account') {
        const user = await authUser(request, env);
        if (!user) return json({ error: 'unauthorized' }, 401);
        db = await openDb(env);
        await db.query('DELETE FROM snapshots WHERE user_id = ?', [user.uid]);
        await db.query('DELETE FROM users WHERE id = ?', [user.uid]);
        return json({ ok: true });
      }

      if (request.method === 'GET' && url.pathname === '/state') {
        const user = await authUser(request, env);
        if (!user) return json({ error: 'unauthorized' }, 401);
        db = await openDb(env);
        const [rows] = await db.query('SELECT data, rev FROM snapshots WHERE user_id = ?', [user.uid]);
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
        db = await openDb(env);
        await db.query(
          `INSERT INTO snapshots (user_id, data, rev) VALUES (?, ?, ?)
           ON DUPLICATE KEY UPDATE data = IF(VALUES(rev) > rev, VALUES(data), data),
           rev = IF(VALUES(rev) > rev, VALUES(rev), rev)`,
          [user.uid, data, Number(rev) || 1]);
        const [rows] = await db.query('SELECT rev FROM snapshots WHERE user_id = ?', [user.uid]);
        return json({ rev: rows.length ? rows[0].rev : Number(rev) || 1 });
      }

      if (request.method === 'POST' && url.pathname === '/ai/programs') {
        return generatePrograms(request, env);
      }

      return json({ error: 'Not found' }, 404);
    } catch (e) {
      return json({ error: "Server error" }, 500);
    } finally {
      if (db && ctx?.waitUntil) ctx.waitUntil(db.end().catch(() => {}));
      else if (db) db.end().catch(() => {});
    }
  },
};


