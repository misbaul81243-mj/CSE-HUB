import { Router } from 'express';
import { env } from '../config/env.js';
import {
  firebaseSendPasswordReset,
  firebaseSignInWithEmail,
  firebaseSignUpWithEmail,
  getFirebaseAuthStrategy,
  isFirebaseAuthEnabled,
} from '../config/firebase.js';
import {
  requireAuth,
  signLocalAccessToken,
} from '../middleware/authMiddleware.js';
import { datastore } from '../data/datastore.js';

export const authRouter = Router();

/**
 * GET /api/auth/config
 * Returns safe public Firebase project info for frontend verification.
 */
authRouter.get('/config', (_req, res) => {
  res.json({
    firebaseAuthEnabled: isFirebaseAuthEnabled(),
    firebaseProjectId: env.firebaseProjectId || null,
    firebaseStrategy: getFirebaseAuthStrategy(),
    authMode: env.authMode,
  });
});

/**
 * GET /api/auth/roles
 * Lists demo governance accounts for role switching during development.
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
 * POST /api/auth/firebase-register
 * Creates a real user in Firebase Auth (`cse-hub-4509e`) and syncs their CSE HUB profile.
 */
authRouter.post('/firebase-register', async (req, res, next) => {
  try {
    const {
      name,
      studentId,
      email,
      password,
      batch = 'Batch 23',
      session = '2023-2024',
      interestedClubIds = ['club_programming'],
    } = req.body || {};

    if (!name || !studentId || !email || !password) {
      return res.status(400).json({
        error: 'name, studentId, email, and password are required.',
      });
    }
    if (String(password).length < 6) {
      return res
        .status(400)
        .json({ error: 'Password must be at least 6 characters.' });
    }

    const fb = await firebaseSignUpWithEmail({
      email,
      password,
      displayName: name,
    });

    const user = await datastore.createOrSyncFirebaseUser({
      firebaseUid: fb.firebaseUid,
      name,
      studentId,
      email,
      batch,
      session,
      interestedClubIds: Array.isArray(interestedClubIds)
        ? interestedClubIds
        : ['club_programming'],
    });

    return res.status(201).json({
      authProvider: 'firebase_auth',
      token: fb.idToken,
      refreshToken: fb.refreshToken,
      expiresIn: fb.expiresIn,
      user,
    });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/auth/firebase-login
 * Authenticates email/password directly with Firebase Auth (`cse-hub-4509e`),
 * then returns the real Firebase ID Token + CSE HUB role profile.
 */
authRouter.post('/firebase-login', async (req, res, next) => {
  try {
    const { email, password } = req.body || {};
    if (!email || !password) {
      return res
        .status(400)
        .json({ error: 'email and password are required.' });
    }

    const fb = await firebaseSignInWithEmail({ email, password });
    let user = await datastore.findUserByFirebaseOrEmail(
      fb.firebaseUid,
      fb.email
    );
    if (!user) {
      user = await datastore.createOrSyncFirebaseUser({
        firebaseUid: fb.firebaseUid,
        email: fb.email,
        name: fb.displayName || fb.email.split('@')[0],
      });
    }

    if (!user.isActive) {
      return res.status(403).json({
        error: 'This account is suspended by Central Administration.',
      });
    }

    return res.json({
      authProvider: 'firebase_auth',
      token: fb.idToken,
      refreshToken: fb.refreshToken,
      expiresIn: fb.expiresIn,
      user,
    });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/auth/firebase-reset-password
 * Triggers a real Firebase Authentication password reset email.
 */
authRouter.post('/firebase-reset-password', async (req, res, next) => {
  try {
    const { email } = req.body || {};
    if (!email) {
      return res.status(400).json({ error: 'email is required.' });
    }
    await firebaseSendPasswordReset(email);
    return res.json({
      sent: true,
      message: `Firebase password reset email sent to ${email.trim()}.`,
    });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/auth/login
 * Local/hybrid dev login by email or accountId (for instant 4-role testing).
 */
authRouter.post('/login', async (req, res, next) => {
  try {
    if (env.authMode === 'firebase') {
      return res.status(403).json({
        error:
          'Server is in strict Firebase Auth mode. Use POST /api/auth/firebase-login or send a Firebase ID Token.',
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
 * Local/hybrid student registration.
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
 * Verifies a Firebase Auth ID Token and returns the matching CSE HUB profile.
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
