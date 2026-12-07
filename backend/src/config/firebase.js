import fs from 'node:fs';
import admin from 'firebase-admin';
import {
  env,
  hasFirebaseAdminConfig,
  hasFirebaseRestConfig,
} from './env.js';

let firebaseAdminReady = false;

export function initFirebaseAdmin() {
  if (firebaseAdminReady || !hasFirebaseAdminConfig) {
    return firebaseAdminReady;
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
    firebaseAdminReady = admin.apps.length > 0;
  } catch (err) {
    console.warn('[Firebase Admin] Initialization skipped:', err.message);
    firebaseAdminReady = false;
  }

  return firebaseAdminReady;
}

export function isFirebaseAuthEnabled() {
  return firebaseAdminReady || hasFirebaseRestConfig;
}

export function getFirebaseAuthStrategy() {
  if (firebaseAdminReady) return 'firebase_admin_sdk';
  if (hasFirebaseRestConfig) return 'firebase_identity_toolkit_rest';
  return 'disabled';
}

async function callIdentityToolkit(endpoint, payload) {
  if (!hasFirebaseRestConfig) {
    throw new Error(
      'Firebase API key not configured. Set FIREBASE_API_KEY in backend/.env.'
    );
  }
  const url = `${env.firebaseAuthBaseUrl}/${endpoint}?key=${encodeURIComponent(
    env.firebaseApiKey
  )}`;
  const res = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
  const data = await res.json();
  if (!res.ok) {
    const code = data?.error?.message || `FIREBASE_HTTP_${res.status}`;
    const err = new Error(mapFirebaseErrorCode(code));
    err.status = 401;
    err.firebaseCode = code;
    throw err;
  }
  return data;
}

export function mapFirebaseErrorCode(code) {
  const normalized = String(code || '').split(':')[0].trim();
  const map = {
    EMAIL_EXISTS: 'This email is already registered in Firebase Authentication.',
    EMAIL_NOT_FOUND: 'No Firebase account exists with this email address.',
    INVALID_PASSWORD: 'Incorrect password. Please try again.',
    INVALID_LOGIN_CREDENTIALS: 'Invalid email or password.',
    USER_DISABLED: 'This Firebase account has been disabled.',
    TOO_MANY_ATTEMPTS_TRY_LATER:
      'Too many failed attempts. Please wait a moment and try again.',
    WEAK_PASSWORD: 'Password must be at least 6 characters long.',
    INVALID_ID_TOKEN: 'Your Firebase session expired. Please sign in again.',
    OPERATION_NOT_ALLOWED:
      'Enable Email/Password sign-in in Firebase Console -> Authentication -> Sign-in method.',
  };
  return map[normalized] || `Firebase Auth error: ${code}`;
}

/**
 * Verifies a Firebase Auth ID Token:
 * 1. Uses Firebase Admin SDK if service account is configured.
 * 2. Otherwise verifies directly via Firebase Identity Toolkit `accounts:lookup`
 *    using FIREBASE_API_KEY extracted from google-services.json!
 */
export async function verifyFirebaseIdToken(idToken) {
  if (firebaseAdminReady) {
    return admin.auth().verifyIdToken(idToken);
  }
  if (hasFirebaseRestConfig) {
    const data = await callIdentityToolkit('accounts:lookup', { idToken });
    const account = data?.users?.[0];
    if (!account || !account.localId) {
      throw new Error('Firebase ID token verification returned no user.');
    }
    return {
      uid: account.localId,
      email: account.email,
      name: account.displayName || null,
      email_verified: Boolean(account.emailVerified),
    };
  }
  throw new Error('Firebase Authentication is not configured.');
}

/**
 * Registers a user in Firebase Authentication (Email/Password) via REST API.
 */
export async function firebaseSignUpWithEmail({ email, password, displayName }) {
  const data = await callIdentityToolkit('accounts:signUp', {
    email: email.trim(),
    password,
    returnSecureToken: true,
  });

  if (displayName && data.idToken) {
    try {
      await callIdentityToolkit('accounts:update', {
        idToken: data.idToken,
        displayName: displayName.trim(),
        returnSecureToken: false,
      });
    } catch {
      // Non-fatal profile name update
    }
  }

  return {
    firebaseUid: data.localId,
    idToken: data.idToken,
    refreshToken: data.refreshToken,
    expiresIn: data.expiresIn,
    email: data.email,
  };
}

/**
 * Signs in an existing user via Firebase Authentication (Email/Password) REST API.
 */
export async function firebaseSignInWithEmail({ email, password }) {
  const data = await callIdentityToolkit('accounts:signInWithPassword', {
    email: email.trim(),
    password,
    returnSecureToken: true,
  });
  return {
    firebaseUid: data.localId,
    idToken: data.idToken,
    refreshToken: data.refreshToken,
    expiresIn: data.expiresIn,
    email: data.email,
    displayName: data.displayName || null,
  };
}

/**
 * Sends a Firebase password reset email.
 */
export async function firebaseSendPasswordReset(email) {
  return callIdentityToolkit('accounts:sendOobCode', {
    requestType: 'PASSWORD_RESET',
    email: email.trim(),
  });
}
