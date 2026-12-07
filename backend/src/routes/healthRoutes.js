import { Router } from 'express';
import { env } from '../config/env.js';
import {
  getFirebaseAuthStrategy,
  isFirebaseAuthEnabled,
} from '../config/firebase.js';
import {
  isDirectPostgresEnabled,
  testPostgresConnection,
} from '../config/postgres.js';
import { datastore } from '../data/datastore.js';

export const healthRouter = Router();

healthRouter.get('/', async (_req, res) => {
  const pgCheck = isDirectPostgresEnabled()
    ? await testPostgresConnection()
    : null;

  res.json({
    status: 'ok',
    service: 'CSE HUB Backend API',
    version: '1.0.0',
    databaseMode: datastore.getDatabaseMode(),
    postgresConnected: pgCheck ? pgCheck.connected : null,
    postgresError: pgCheck && !pgCheck.connected ? pgCheck.reason : null,
    firebaseAuthEnabled: isFirebaseAuthEnabled(),
    firebaseProjectId: env.firebaseProjectId || null,
    firebaseStrategy: getFirebaseAuthStrategy(),
    authMode: env.authMode,
    clubsCount: datastore.state.clubs.length,
    timestamp: new Date().toISOString(),
  });
});
