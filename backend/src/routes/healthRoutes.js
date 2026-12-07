import { Router } from 'express';
import { env } from '../config/env.js';
import { isFirebaseAuthEnabled } from '../config/firebase.js';
import { datastore } from '../data/datastore.js';

export const healthRouter = Router();

healthRouter.get('/', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'CSE HUB Backend API',
    version: '1.0.0',
    databaseMode: datastore.getDatabaseMode(),
    firebaseAuthEnabled: isFirebaseAuthEnabled(),
    authMode: env.authMode,
    clubsCount: datastore.state.clubs.length,
    timestamp: new Date().toISOString(),
  });
});
