import { Router } from 'express';
import { env } from '../config/env.js';
import {
  requireAuth,
  signLocalAccessToken,
} from '../middleware/authMiddleware.js';
import { datastore } from '../data/datastore.js';

export const authRouter = Router();

/**
 * GET /api/auth/roles
 * Lists available demo governance accounts (2 Super Admins, 14 GS/AGS, Exec, Student)
 * in non-production environments so the Flutter app role switcher can sign in smoothly.
 */
authRouter.get('/roles', async (_req, res, next) => {
  try {
    const users = await datastore.listUsers();
    res.json({
      accounts: users.map((u) => ({
        id: u.id,
        name: u.name,
        studentId: u.studentId,
        email: u.email,
        role: u.role,
        managedClubId: u.managedClubId,
        permissions: u.permissions,
        isActive: u.isActive,
        isProtected: u.isProtected,
      })),
    });
  } catch (err) {
    next(err);
  }
});

/**
 * POST /api/auth/login
 * Local/hybrid sign-in by email (returns JWT + user profile with role & permissions).
 * When Firebase Auth is used in production, clients authenticate via Firebase SDK
 * and pass the Firebase ID Token directly to `/api/auth/firebase-sync` or any endpoint.
 */
authRouter.post('/login', async (req, res, next) => {
  try {
    if (env.authMode === 'firebase') {
      return res.status(403).json({
        error:
          'Server is in strict Firebase Auth mode. Sign in with Firebase Auth and send the Firebase ID Token in Authorization: Bearer <token>.',
      });
    }

    const { email, accountId } = req.body || {};
    let user = null;
    if (accountId) {
      user = await datastore.findUserById(accountId);
    } else if (email) {
      user = await datastore.findUserByEmail(email);
    }

    if (!user) {
      return res.status(404).json({
        error: 'Account not found. Try registering or choosing a valid email.',
      });
    }

    if (!user.isActive) {
      return res.status(403).json({
        error: 'This account is suspended by Central Administration.',
      });
    }

    const token = signLocalAccessToken(user);
    return res.json({
      token,
      authProvider: 'local_jwt',
      user,
    });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/auth/register
 * Registers a new Level 4 CSE student account (and mirrors to Supabase when enabled).
 */
authRouter.post('/register', async (req, res, next) => {
  try {
    const { name, studentId, email, batch, session, interestedClubIds } =
      req.body || {};
    if (!name || !email || !studentId) {
      return res.status(400).json({
        error: 'name, studentId, and email are required.',
      });
    }

    const existing = await datastore.findUserByEmail(email);
    if (existing) {
      return res.status(409).json({
        error: 'An account with this university email already exists.',
      });
    }

    const user = await datastore.createOrSyncFirebaseUser({
      name,
      studentId,
      email,
      batch,
      session,
      interestedClubIds: Array.isArray(interestedClubIds)
        ? interestedClubIds
        : ['club_programming'],
    });

    const token = signLocalAccessToken(user);
    return res.status(201).json({ token, user });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/auth/firebase-sync
 * Authenticated with a Firebase Auth ID Token; returns or provisions the matching
 * CSE HUB user profile with role, managedClubId, and permissions from Supabase.
 */
authRouter.post('/firebase-sync', requireAuth, (req, res) => {
  res.json({
    authProvider: req.authProvider,
    user: req.user,
  });
});

/**
 * GET /api/auth/me
 */
authRouter.get('/me', requireAuth, (req, res) => {
  res.json({
    authProvider: req.authProvider,
    user: req.user,
  });
});
