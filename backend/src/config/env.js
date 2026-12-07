import path from 'node:path';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
dotenv.config({ path: path.resolve(__dirname, '../../.env') });

export const env = {
  port: Number(process.env.PORT || 4000),
  nodeEnv: process.env.NODE_ENV || 'development',
  authMode: (process.env.AUTH_MODE || 'hybrid').toLowerCase(),
  jwtSecret:
    process.env.JWT_SECRET || 'cse_hub_dev_jwt_secret_change_in_prod_2026',

  databaseUrl: (process.env.DATABASE_URL || '').trim(),
  supabaseUrl: (process.env.SUPABASE_URL || '').trim(),
  supabaseServiceRoleKey: (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim(),

  // Firebase Client Config (from google-services.json)
  firebaseProjectId: (process.env.FIREBASE_PROJECT_ID || '').trim(),
  firebaseProjectNumber: (process.env.FIREBASE_PROJECT_NUMBER || '').trim(),
  firebaseStorageBucket: (process.env.FIREBASE_STORAGE_BUCKET || '').trim(),
  firebaseApiKey: (process.env.FIREBASE_API_KEY || '').trim(),
  firebaseAppId: (process.env.FIREBASE_APP_ID || '').trim(),
  firebaseAndroidPackage: (process.env.FIREBASE_ANDROID_PACKAGE || '').trim(),
  firebaseAuthBaseUrl: (
    process.env.FIREBASE_AUTH_BASE_URL ||
    'https://identitytoolkit.googleapis.com/v1'
  )
    .trim()
    .replace(/\/+$/, ''),

  // Optional Firebase Admin Service Account (for offline RSA signature verification)
  firebaseServiceAccountPath: (
    process.env.FIREBASE_SERVICE_ACCOUNT_PATH || ''
  ).trim(),
  firebaseClientEmail: (process.env.FIREBASE_CLIENT_EMAIL || '').trim(),
  firebasePrivateKey: (process.env.FIREBASE_PRIVATE_KEY || '')
    .replace(/\\n/g, '\n')
    .trim(),
};

export const hasDirectPostgresConfig = Boolean(env.databaseUrl);

export const hasSupabaseConfig = Boolean(
  env.supabaseUrl && env.supabaseServiceRoleKey
);

export const hasFirebaseAdminConfig = Boolean(
  env.firebaseServiceAccountPath ||
    (env.firebaseProjectId &&
      env.firebaseClientEmail &&
      env.firebasePrivateKey)
);

export const hasFirebaseRestConfig = Boolean(
  env.firebaseProjectId && env.firebaseApiKey
);

export const hasFirebaseConfig =
  hasFirebaseAdminConfig || hasFirebaseRestConfig;
