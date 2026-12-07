import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import {
  isFirebaseAuthEnabled,
  verifyFirebaseIdToken,
} from '../config/firebase.js';
import { datastore } from '../data/datastore.js';

export function signLocalAccessToken(user) {
  return jwt.sign(
    {
      sub: user.id,
      email: user.email,
      role: user.role,
      studentId: user.studentId,
    },
    env.jwtSecret,
    { expiresIn: '7d' }
  );
}

/**
 * Verifies Authorization: Bearer <token>.
 * - When Firebase Admin is configured, tries Firebase Auth ID Token first.
 * - In "hybrid" or "local" AUTH_MODE, falls back to verifying signed local JWT
 *   so developers can test all 4 governance roles immediately before Firebase setup.
 */
export async function requireAuth(req, res, next) {
  try {
    const header = req.headers.authorization || '';
    if (!header.startsWith('Bearer ')) {
      return res.status(401).json({
        error: 'Authentication required. Provide Authorization: Bearer <token>.',
      });
    }

    const token = header.slice('Bearer '.length).trim();
    if (!token) {
      return res.status(401).json({ error: 'Empty bearer token.' });
    }

    let user = null;
    let authProvider = 'local_jwt';

    // 1. Try Firebase Auth ID Token verification first when enabled
    if (isFirebaseAuthEnabled() && env.authMode !== 'local') {
      try {
        const decoded = await verifyFirebaseIdToken(token);
        authProvider = 'firebase_auth';
        user = await datastore.findUserByFirebaseOrEmail(
          decoded.uid,
          decoded.email
        );

        // Auto-provision new Firebase student if not yet in users table
        if (!user && decoded.email) {
          user = await datastore.createOrSyncFirebaseUser({
            firebaseUid: decoded.uid,
            email: decoded.email,
            name: decoded.name || decoded.email.split('@')[0],
          });
        }
      } catch (firebaseErr) {
        if (env.authMode === 'firebase') {
          return res.status(401).json({
            error: 'Invalid or expired Firebase Auth ID token.',
            details: firebaseErr.message,
          });
        }
      }
    }

    // 2. Local JWT fallback for "hybrid" or "local" mode
    if (!user && env.authMode !== 'firebase') {
      try {
        const payload = jwt.verify(token, env.jwtSecret);
        user = await datastore.findUserById(payload.sub);
      } catch {
        return res.status(401).json({
          error: 'Invalid or expired access token.',
        });
      }
    }

    if (!user) {
      return res.status(401).json({ error: 'User account not found.' });
    }

    if (!user.isActive) {
      return res.status(403).json({
        error: 'This account is currently suspended by Central Administration.',
      });
    }

    req.user = user;
    req.authProvider = authProvider;
    return next();
  } catch (err) {
    return next(err);
  }
}
