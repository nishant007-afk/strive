#!/usr/bin/env node
// Live integration test for the strive-db worker (auth + password reset).
//
// Usage:
//   node test.mjs [baseUrl]
//   STRIVE_DB_URL=https://strive-db.example.workers.dev node test.mjs
//
// The reset flow needs the plaintext token, so the worker must be
// deployed with the dev echo enabled for this run, e.g.:
//   npx wrangler deploy --var RESET_DEV_ECHO:true
// (Redeploy without the var afterwards; production default is off.)
// The test creates a throwaway account and deletes it at the end.

const base = (process.argv[2] || process.env.STRIVE_DB_URL ||
  'https://strive-db.nishantdahal18.workers.dev').replace(/\/$/, '');

let failures = 0;
function check(label, cond, extra = '') {
  if (cond) {
    console.log(`ok - ${label}`);
  } else {
    failures += 1;
    console.error(`FAIL - ${label} ${extra}`);
  }
}

async function req(method, path, body, token) {
  const res = await fetch(base + path, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  let data = null;
  try { data = await res.json(); } catch (_) {}
  return { status: res.status, data };
}

const email = `reset-test-${Date.now()}-${Math.random().toString(36).slice(2, 8)}@example.com`;
const pw1 = 'old-password-1';
const pw2 = 'new-password-2';
let token = null;

try {
  const signup = await req('POST', '/auth/signup', { email, password: pw1 });
  check('signup 200 verification_required, no token yet',
    signup.status === 200 && signup.data?.verification_required === true && !signup.data?.token,
    JSON.stringify(signup));
  const verifyCode = signup.data?.dev_code;
  check('signup echoes dev_code when RESET_DEV_ECHO=true',
    typeof verifyCode === 'string' && /^\d{8}$/.test(verifyCode),
    'deploy with: npx wrangler deploy --var RESET_DEV_ECHO:true');

  const earlyLogin = await req('POST', '/auth/login', { email, password: pw1 });
  check('login before verification 403 unverified',
    earlyLogin.status === 403 && earlyLogin.data?.error === 'unverified');

  const badVerify = await req('POST', '/auth/verify', { email, code: '00000000' });
  check('verify with wrong code 401 invalid_code',
    badVerify.status === 401 && badVerify.data?.error === 'invalid_code');

  const verify = await req('POST', '/auth/verify', { email, code: verifyCode });
  check('verify with correct code 200 with token',
    verify.status === 200 && !!verify.data?.token, JSON.stringify(verify));
  token = verify.data?.token || null;

  const badLogin = await req('POST', '/auth/login', { email, password: 'wrong-password' });
  check('login with wrong password 401', badLogin.status === 401);

  const goodLogin = await req('POST', '/auth/login', { email, password: pw1 });
  check('login with correct password 200', goodLogin.status === 200 && !!goodLogin.data?.token);

  const forgotUnknown = await req('POST', '/auth/forgot', { email: 'nobody-ever@example.com' });
  check('forgot unknown email still 200 ok (no enumeration)',
    forgotUnknown.status === 200 && forgotUnknown.data?.ok === true);
  check('forgot unknown email leaks no reset_token',
    !forgotUnknown.data?.reset_token);

  const forgot = await req('POST', '/auth/forgot', { email });
  check('forgot known email 200 ok', forgot.status === 200 && forgot.data?.ok === true);
  const resetToken = forgot.data?.reset_token;
  check('forgot echoes reset_token when RESET_DEV_ECHO=true',
    typeof resetToken === 'string' && /^\d{8}$/.test(resetToken),
    'deploy with: npx wrangler deploy --var RESET_DEV_ECHO:true');

  const badReset = await req('POST', '/auth/reset', { token: 'wrong-token-value', newPassword: pw2 });
  check('reset with wrong token 401 invalid_token',
    badReset.status === 401 && badReset.data?.error === 'invalid_token');

  const shortReset = await req('POST', '/auth/reset', { token: resetToken, newPassword: '123' });
  check('reset with short password 400', shortReset.status === 400);

  const reset = await req('POST', '/auth/reset', { token: resetToken, newPassword: pw2 });
  check('reset with valid token 200', reset.status === 200 && reset.data?.ok === true);

  const reuse = await req('POST', '/auth/reset', { token: resetToken, newPassword: 'another-password' });
  check('reset token is single-use', reuse.status === 401);

  const oldLogin = await req('POST', '/auth/login', { email, password: pw1 });
  check('old password rejected after reset', oldLogin.status === 401);

  const newLogin = await req('POST', '/auth/login', { email, password: pw2 });
  check('new password works after reset', newLogin.status === 200 && !!newLogin.data?.token);
  if (newLogin.data?.token) token = newLogin.data.token;
} finally {
  if (token) {
    const del = await req('DELETE', '/auth/account', undefined, token);
    check('cleanup: delete test account', del.status === 200, JSON.stringify(del));
    const goneLogin = await req('POST', '/auth/login', { email, password: pw2 });
    check('account gone after deletion (login 401)', goneLogin.status === 401);
  }
}

if (failures) {
  console.error(`\n${failures} check(s) failed`);
  process.exit(1);
}
console.log('\nAll checks passed');
