import pg from 'pg';
import { env, hasDirectPostgresConfig } from './env.js';

const { Pool } = pg;

let pool = null;

if (hasDirectPostgresConfig) {
  pool = new Pool({
    connectionString: env.databaseUrl,
    ssl: {
      rejectUnauthorized: false,
    },
    max: 10,
    idleTimeoutMillis: 30000,
    connectionTimeoutMillis: 8000,
  });

  pool.on('error', (err) => {
    console.warn('[PostgreSQL Pool Error]', err.message);
  });
}

export function getPgPool() {
  return pool;
}

export function isDirectPostgresEnabled() {
  return Boolean(pool);
}

export async function testPostgresConnection() {
  if (!pool) return { connected: false, reason: 'DATABASE_URL not configured' };
  try {
    await pool.query('SELECT 1');
    return { connected: true };
  } catch (err) {
    return { connected: false, reason: err.message };
  }
}
