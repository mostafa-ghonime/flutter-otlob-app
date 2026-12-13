/**
 * Order status push, sent from a Cloudflare Worker.
 *
 * Firebase Cloud Messaging is free, but sending a push needs a trusted sender
 * holding the project's service account, and Cloud Functions need the paid
 * plan. A Worker on the free tier does the same job: it trades the service
 * account for an OAuth token and calls FCM HTTP v1.
 *
 * Deploy only when you want real device push. Until then the app shows order
 * updates in-app from Firestore, which needs no server at all.
 *
 * Secrets (wrangler secret put ...):
 *   FIREBASE_SERVICE_ACCOUNT  the service account JSON, one line
 *   WORKER_SHARED_SECRET      a random string; callers must send it
 */

const TOKEN_URL = 'https://oauth2.googleapis.com/token';
const SCOPE = 'https://www.googleapis.com/auth/firebase.messaging';

let cached = { token: null, expiresAt: 0 };

function base64url(bytes) {
  let binary = '';
  for (const byte of new Uint8Array(bytes)) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function pemToPkcs8(pem) {
  const body = pem.replace(/-----[^-]+-----/g, '').replace(/\s+/g, '');
  const raw = atob(body);
  const bytes = new Uint8Array(raw.length);
  for (let i = 0; i < raw.length; i += 1) bytes[i] = raw.charCodeAt(i);
  return bytes.buffer;
}

async function accessToken(serviceAccount) {
  const now = Math.floor(Date.now() / 1000);
  if (cached.token && cached.expiresAt > now + 60) return cached.token;

  const header = base64url(new TextEncoder().encode(JSON.stringify({ alg: 'RS256', typ: 'JWT' })));
  const claims = base64url(
    new TextEncoder().encode(
      JSON.stringify({
        iss: serviceAccount.client_email,
        scope: SCOPE,
        aud: TOKEN_URL,
        iat: now,
        exp: now + 3600,
      }),
    ),
  );
  const signingInput = `${header}.${claims}`;
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToPkcs8(serviceAccount.private_key),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign('RSASSA-PKCS1-v1_5', key, new TextEncoder().encode(signingInput));
  const assertion = `${signingInput}.${base64url(signature)}`;

  const response = await fetch(TOKEN_URL, {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion }),
  });
  if (!response.ok) throw new Error(`token exchange failed: ${response.status}`);
  const payload = await response.json();
  cached = { token: payload.access_token, expiresAt: now + (payload.expires_in || 3600) };
  return cached.token;
}

export default {
  async fetch(request, env) {
    if (request.method !== 'POST') {
      return new Response('POST only', { status: 405 });
    }
    if (!env.WORKER_SHARED_SECRET || request.headers.get('x-shared-secret') !== env.WORKER_SHARED_SECRET) {
      return new Response('forbidden', { status: 403 });
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return new Response('bad json', { status: 400 });
    }
    const { token, title, body: message, orderNumber } = body || {};
    if (!token || !title) {
      return new Response('token and title are required', { status: 400 });
    }

    const serviceAccount = JSON.parse(env.FIREBASE_SERVICE_ACCOUNT);
    const bearer = await accessToken(serviceAccount);

    const response = await fetch(
      `https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`,
      {
        method: 'POST',
        headers: { authorization: `Bearer ${bearer}`, 'content-type': 'application/json' },
        body: JSON.stringify({
          message: {
            token,
            notification: { title, body: message || '' },
            data: orderNumber ? { orderNumber: String(orderNumber) } : {},
            webpush: { fcm_options: { link: 'https://otlob-app-eg.web.app/' } },
          },
        }),
      },
    );

    return new Response(await response.text(), { status: response.status });
  },
};
