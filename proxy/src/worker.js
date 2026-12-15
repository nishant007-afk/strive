// Strive AI gateway. Authenticates callers with the per-user JWT issued
// by the strive-db worker (HS256, shared JWT_SECRET), then proxies chat
// completions to OpenRouter with the server-held OPENROUTER_KEY.
//
// Rollout: until JWT_SECRET is configured on this worker, requests fall
// back to the legacy shared x-app-token check. Once JWT_SECRET is set, a
// valid user Bearer token is required and the app token alone is rejected.

const enc = new TextEncoder();

function bytesToHex(bytes) {
  return [...bytes].map((b) => b.toString(16).padStart(2, '0')).join('');
}

function hexToBytes(hex) {
  const out = new Uint8Array(hex.length / 2);
  for (let i = 0; i < out.length; i++) out[i] = parseInt(hex.substr(i * 2, 2), 16);
  return out;
}

// Mirrors verifyJwt in proxy-db/src/index.js (same signing format:
// standard base64url-ish header/payload segments, hex signature).
async function verifyJwt(token, secret) {
  try {
    const parts = String(token || '').split('.');
    if (parts.length !== 3) return null;
    const [h, p, s] = parts;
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

async function authorized(request, env) {
  const header = request.headers.get('Authorization') || '';
  const bearer = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
  if (env.JWT_SECRET) {
    return bearer ? await verifyJwt(bearer, env.JWT_SECRET) : null;
  }
  // Transitional fallback only while JWT_SECRET is unset on this worker.
  const token = request.headers.get('x-app-token') || '';
  return token && token === env.APP_TOKEN ? { legacy: true } : null;
}

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: cors() });
    }
    if (request.method !== 'POST') {
      return json({ error: 'Method not allowed' }, 405);
    }
    if (!(await authorized(request, env))) {
      return json({ error: 'Unauthorized' }, 401);
    }
    let body;
    try {
      body = await request.json();
    } catch {
      return json({ error: 'Invalid JSON' }, 400);
    }
    const payload = {
      model: env.AI_MODEL || body.model,
      messages: body.messages,
      max_tokens: Math.min(body.max_tokens || 500, 800),
    };
    try {
      const r = await fetch('https://openrouter.ai/api/v1/chat/completions', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${env.OPENROUTER_KEY}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify(payload),
      });
      const text = await r.text();
      return new Response(text, { status: r.status, headers: cors({ 'Content-Type': 'application/json' }) });
    } catch (e) {
      return json({ error: 'Upstream failed' }, 502);
    }
  },
};

function cors(extra = {}) {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, x-app-token, Authorization',
    ...extra,
  };
}

function json(obj, status) {
  return new Response(JSON.stringify(obj), { status, headers: cors({ 'Content-Type': 'application/json' }) });
}
