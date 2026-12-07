export const SUPER_ADMIN_ROLES = new Set([
  'superAdminCreator',
  'superAdminChairman',
]);

export const CLUB_ADMIN_ROLES = new Set(['clubGS', 'clubAGS']);

export function isSuperAdminUser(user) {
  return Boolean(user && user.isActive && SUPER_ADMIN_ROLES.has(user.role));
}

export function canManageClub(user, clubId) {
  if (!user || !user.isActive) return false;
  if (isSuperAdminUser(user)) return true;
  if (
    (CLUB_ADMIN_ROLES.has(user.role) || user.role === 'clubExecutive') &&
    user.managedClubId === clubId
  ) {
    return true;
  }
  return false;
}

export function hasClubPermission(user, clubId, permission) {
  if (!user || !user.isActive) return false;
  if (isSuperAdminUser(user)) return true;
  if (user.managedClubId !== clubId) return false;
  if (user.role === 'clubGS') return true;
  if (user.role === 'clubAGS') {
    const perms = user.permissions || [];
    return perms.length === 0 || perms.includes(permission);
  }
  if (user.role === 'clubExecutive') {
    return (user.permissions || []).includes(permission);
  }
  return false;
}

/**
 * Middleware: Allows ONLY the 2 Protected Central Super Admins
 * (App Creator & Department Chairman).
 */
export function requireSuperAdmin(req, res, next) {
  if (!isSuperAdminUser(req.user)) {
    return res.status(403).json({
      error:
        'Forbidden: Only Level 1 Central Super Admins (App Creator or Dept. Chairman) can perform this action.',
    });
  }
  return next();
}

/**
 * Middleware factory: Enforces strict club isolation AND optional granular permission.
 * Club A's GS/AGS can NEVER mutate Club B's data!
 */
export function requireClubPermission(permission = null, clubIdExtractor = null) {
  return (req, res, next) => {
    const clubId = clubIdExtractor
      ? clubIdExtractor(req)
      : req.params.clubId || req.body?.clubId;

    if (!clubId) {
      return res.status(400).json({ error: 'clubId is required.' });
    }

    const allowed = permission
      ? hasClubPermission(req.user, clubId, permission)
      : canManageClub(req.user, clubId);

    if (!allowed) {
      return res.status(403).json({
        error: `Club Isolation Guard: Your role (${req.user.role}) does not have ${
          permission || 'management'
        } permission for club "${clubId}".`,
      });
    }

    return next();
  };
}

/**
 * Middleware: Allows ONLY Super Admin OR Club GS/AGS of the target club
 * (used for appointing/revoking Executive Member permissions).
 */
export function requireClubLeaderOrSuperAdmin(req, res, next) {
  const clubId = req.params.clubId || req.body?.clubId;
  if (!clubId) {
    return res.status(400).json({ error: 'clubId is required.' });
  }
  const allowed =
    isSuperAdminUser(req.user) ||
    (CLUB_ADMIN_ROLES.has(req.user.role) && req.user.managedClubId === clubId);

  if (!allowed) {
    return res.status(403).json({
      error:
        'Forbidden: Only Club GS, AGS, or Central Super Admins can assign Executive roles.',
    });
  }
  return next();
}
