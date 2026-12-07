import cors from 'cors';
import express from 'express';
import helmet from 'helmet';
import { initFirebaseAdmin } from './config/firebase.js';
import { authRouter } from './routes/authRoutes.js';
import { clubRouter } from './routes/clubRoutes.js';
import { communityRouter } from './routes/communityRoutes.js';
import { eventRouter } from './routes/eventRoutes.js';
import { healthRouter } from './routes/healthRoutes.js';
import { resourceRouter } from './routes/resourceRoutes.js';
import { superAdminRouter } from './routes/superAdminRoutes.js';
import { teamRouter } from './routes/teamRoutes.js';

export function createApp() {
  initFirebaseAdmin();

  const app = express();
  app.use(helmet());
  app.use(cors());
  app.use(express.json({ limit: '2mb' }));

  app.use('/api/health', healthRouter);
  app.use('/api/auth', authRouter);
  app.use('/api/admin', superAdminRouter);
  app.use('/api/clubs', clubRouter);
  app.use('/api/events', eventRouter);
  app.use('/api/teams', teamRouter);
  app.use('/api/community', communityRouter);
  app.use('/api', resourceRouter);

  app.use((_req, res) => {
    res.status(404).json({ error: 'API endpoint not found.' });
  });

  app.use((err, _req, res, _next) => {
    console.error('[CSE HUB API Error]', err);
    res.status(err.status || 500).json({
      error: err.message || 'Internal server error.',
    });
  });

  return app;
}
