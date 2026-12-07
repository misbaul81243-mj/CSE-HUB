import fs from 'node:fs';
import admin from 'firebase-admin';
import { env, hasFirebaseConfig } from './env.js';

let firebaseReady = false;

export function initFirebaseAdmin() {
  if (firebaseReady || !hasFirebaseConfig) {
    return firebaseReady;
  }

  try {
    if (!admin.apps.length) {
      if (
        env.firebaseServiceAccountPath &&
        fs.existsSync(env.firebaseServiceAccountPath)
      ) {
        const serviceAccount = JSON.parse(
          fs.readFileSync(env.firebaseServiceAccountPath, 'utf8')
        );
        admin.initializeApp({
          credential: admin.credential.cert(serviceAccount),
        });
      } else if (
        env.firebaseProjectId &&
        env.firebaseClientEmail &&
        env.firebasePrivateKey
      ) {
        admin.initializeApp({
          credential: admin.credential.cert({
            projectId: env.firebaseProjectId,
            clientEmail: env.firebaseClientEmail,
            privateKey: env.firebasePrivateKey,
          }),
        });
      }
    }
    firebaseReady = admin.apps.length > 0;
  } catch (err) {
    console.warn('[Firebase Admin] Initialization skipped:', err.message);
    firebaseReady = false;
  }

  return firebaseReady;
}

export function isFirebaseAuthEnabled() {
  return firebaseReady;
}

export async function verifyFirebaseIdToken(idToken) {
  if (!firebaseReady) {
    throw new Error('Firebase Admin SDK is not configured.');
  }
  return admin.auth().verifyIdToken(idToken);
}
