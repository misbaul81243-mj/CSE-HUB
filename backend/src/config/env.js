import dotenv from 'dotenv';

dotenv.config();

export const env = {
  port: Number(process.env.PORT || 4000),
  nodeEnv: process.env.NODE_ENV || 'development',
  authMode: (process.env.AUTH_MODE || 'hybrid').toLowerCase(),
  jwtSecret:
    process.env.JWT_SECRET || 'cse_hub_dev_jwt_secret_change_in_prod_2026',

  supabaseUrl: (process.env.SUPABASE_URL || '').trim(),
  supabaseServiceRoleKey: (process.env.SUPABASE_SERVICE_ROLE_KEY || '').trim(),

  firebaseServiceAccountPath: (
    process.env.FIREBASE_SERVICE_ACCOUNT_PATH || ''
  ).trim(),
  firebaseProjectId: (process.env.FIREBASE_PROJECT_ID || '').trim(),
  firebaseClientEmail: (process.env.FIREBASE_CLIENT_EMAIL || '').trim(),
  firebasePrivateKey: (process.env.FIREBASE_PRIVATE_KEY || '')
    .replace(/\\n/g, '\n')
    .trim(),
};

export const hasSupabaseConfig = Boolean(
  env.supabaseUrl && env.supabaseServiceRoleKey
);

export const hasFirebaseConfig = Boolean(
  env.firebaseServiceAccountPath ||
    (env.firebaseProjectId &&
      env.firebaseClientEmail &&
      env.firebasePrivateKey)
);
