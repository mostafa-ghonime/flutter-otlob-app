// Writes the bundled menu to Firestore, once.
//
//   npm i firebase-admin
//   GOOGLE_APPLICATION_CREDENTIALS=service-account.json node tool/seed_catalog.mjs catalog.json
//
// The rules let nobody write the catalog from the app, so the menu is seeded
// by an administrator and then read-only for everyone, which is what a menu
// should be. Run this once per project; re-running overwrites the documents.
import { readFileSync } from 'node:fs';
import { initializeApp, applicationDefault } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';

const [, , file = 'catalog.json'] = process.argv;
const catalog = JSON.parse(readFileSync(file, 'utf8'));

initializeApp({ credential: applicationDefault() });
const db = getFirestore();

const groups = ['products', 'categories', 'brands', 'restaurants'];
for (const group of groups) {
  const items = catalog[group] || [];
  const batch = db.batch();
  for (const item of items) {
    const id = item.id || item.name.toLowerCase().replace(/[^a-z0-9]+/g, '-');
    batch.set(db.collection('catalog').doc(`${group}-${id}`), { ...item, group }, { merge: true });
  }
  await batch.commit();
  console.log(`${group}: ${items.length} documents`);
}
console.log('catalog seeded');
