export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      return new Response(null, { headers: cors() });
    }
    if (request.method !== 'POST') {
      return json({ error: 'Method not allowed' }, 405);
    }
    const token = request.headers.get('x-app-token') || '';
    if (token !== env.APP_TOKEN) {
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
    'Access-Control-Allow-Headers': 'Content-Type, x-app-token',
    ...extra,
  };
}

function json(obj, status) {
  return new Response(JSON.stringify(obj), { status, headers: cors({ 'Content-Type': 'application/json' }) });
}
