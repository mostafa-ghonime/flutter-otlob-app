# Order push, from a Cloudflare Worker

Firebase Cloud Messaging is free, and sending a message is not something the
phone can do for itself: it needs a trusted sender holding the project's
service account. Cloud Functions need the Blaze plan, so this Worker does the
same job on the free plan.

**This folder is ready to deploy. It is not deployed, and nothing here is
connected to an account.**

## What it does

`POST /` with a JSON body `{ "token": "<fcm device token>", "title": "...",
"body": "...", "orderNumber": "#10247" }` and an `x-shared-secret` header. The
Worker signs a JWT with the service account, trades it for an OAuth token, and
calls FCM HTTP v1 for the project.

## Deploying it (when push is wanted)

```bash
npm i -g wrangler
cd workers/fcm-sender
wrangler login
wrangler secret put FIREBASE_SERVICE_ACCOUNT   # the JSON, one line
wrangler secret put WORKER_SHARED_SECRET       # any long random string
wrangler deploy
```

The service account comes from Firebase console → Project settings → Service
accounts → Generate new private key. It is a secret: it goes into the Worker
secret store, never into this repo.

## How an order update reaches it

1. The app places an order: `users/{uid}/orders/{id}` is written (rules allow
   only the owner to create it).
2. Something trusted decides the status changed (an admin screen, a script, a
   webhook) and writes the notification document and calls this Worker with the
   device token stored under `users/{uid}/devices/{deviceId}`.
3. The app shows the update in its in-app list immediately (Firestore listener)
   and, when the push path is live, as a system notification too.

Until the Worker is deployed the first and third steps already work, which is
why the app ships with in-app notifications rather than a mock.
