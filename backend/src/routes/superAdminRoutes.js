import { Router } from 'express';
import { requireAuth } from '../middleware/authMiddleware.js';
import { requireSuperAdmin } from '../middleware/rbacMiddleware.js';
import { datastore } from '../data/datastore.js';

export const superAdminRouter = Router();

// Every route here requires Level 1 Central Super Admin (App Creator OR Dept. Chairman)
superAdminRouter.use(requireAuth, requireSuperAdmin);

/**
 * GET /api/admin/dashboard
 * Full department-wide KPIs, 7 clubs, protected Super Admin list & recent audit logs.
 */
superAdminRouter.get('/dashboard', (_req, res) => {
  const { users, clubs, events, centralApprovals, dynamicTeams, memberships, auditLogs } =
    datastore.state;

  const superAdmins = users.filter((u) => u.isProtected);
  const executivesCount = memberships.filter(
    (m) => m.isExecutive && m.status === 'approved'
  ).length;

  res.json({
    kpis: {
      totalUsers: users.length,
      activeClubs: clubs.length,
      clubAdmins: 14,
      executiveMembers: executivesCount,
      upcomingEvents: events.filter((e) => !e.isPast).length,
      pendingApprovals: centralApprovals.filter((a) => a.status === 'pending')
        .length,
      activeTeams: dynamicTeams.filter((t) => t.approvalStatus !== 'cancelled')
        .length,
      auditEntries: auditLogs.length,
    },
    protectedSuperAdmins: superAdmins,
    clubs,
    recentAuditLogs: auditLogs.slice(0, 15),
  });
});

/**
 * POST /api/admin/announcements
 * Publish department-wide announcement to all CSE students.
 */
superAdminRouter.post('/announcements', async (req, res, next) => {
  try {
    const { title, summary, details, category = 'Academic', isUrgent = false } =
      req.body || {};
    if (!title || !summary) {
      return res.status(400).json({ error: 'title and summary are required.' });
    }

    const announcement = {
      id: `ann_${Date.now()}`,
      title: title.trim(),
      summary: summary.trim(),
      details: (details || summary).trim(),
      category,
      author: `${req.user.name} (${req.user.role})`,
      isUrgent: Boolean(isUrgent),
      createdAt: new Date().toISOString(),
    };

    datastore.state.departmentAnnouncements.unshift(announcement);
    datastore.persist();
    await datastore._mirrorToSupabase('department_announcements', {
      id: announcement.id,
      title: announcement.title,
      summary: announcement.summary,
      details: announcement.details,
      category: announcement.category,
      author: announcement.author,
      is_urgent: announcement.isUrgent,
    });
    await datastore.addNotification({
      title: isUrgent ? `URGENT: ${announcement.title}` : announcement.title,
      body: announcement.summary,
      kind: 'announcement',
    });
    await datastore.recordAudit({
      actor: req.user,
      action: 'Published Department-Wide Announcement',
      clubId: 'department',
      clubName: 'Dept. of CSE',
      newValue: announcement.title,
    });

    return res.status(201).json({ announcement });
  } catch (err) {
    return next(err);
  }
});

/**
 * GET /api/admin/approvals
 */
superAdminRouter.get('/approvals', (_req, res) => {
  res.json({ approvals: datastore.state.centralApprovals });
});

/**
 * PATCH /api/admin/approvals/:id
 * Approve, reject, or request revision on a club GS/AGS proposal.
 */
superAdminRouter.patch('/approvals/:id', async (req, res, next) => {
  try {
    const { decision, comment = '' } = req.body || {};
    const validDecisions = new Set(['approved', 'rejected', 'needsRevision']);
    if (!validDecisions.has(decision)) {
      return res.status(400).json({
        error: 'decision must be one of: approved, rejected, needsRevision.',
      });
    }

    const approval = datastore.state.centralApprovals.find(
      (a) => a.id === req.params.id
    );
    if (!approval) {
      return res.status(404).json({ error: 'Approval request not found.' });
    }

    const prevStatus = approval.status;
    approval.status = decision;
    approval.reviewerName = `${req.user.name} (${req.user.role})`;
    approval.reviewComment = comment.trim();
    datastore.persist();

    await datastore.addNotification({
      title: `Proposal ${decision}: ${approval.title}`,
      body: comment.trim() || `Reviewed by ${req.user.name}.`,
      kind: 'club',
      targetClubId: approval.clubId,
    });
    await datastore.recordAudit({
      actor: req.user,
      action: `Central Approval: ${approval.title}`,
      clubId: approval.clubId,
      clubName: approval.clubName,
      previousValue: prevStatus,
      newValue: decision,
      reason: comment.trim() || null,
    });

    return res.json({ approval });
  } catch (err) {
    return next(err);
  }
});

/**
 * POST /api/admin/clubs/:clubId/handover
 * Appoint new GS or AGS and archive outgoing leader into Alumni history.
 */
superAdminRouter.post('/clubs/:clubId/handover', async (req, res, next) => {
  try {
    const { roleType, newLeaderName, newLeaderStudentId, tenure, reason = '' } =
      req.body || {};
    if (!['GS', 'AGS'].includes(roleType) || !newLeaderName || !newLeaderStudentId) {
      return res.status(400).json({
        error: 'roleType ("GS" or "AGS"), newLeaderName, and newLeaderStudentId are required.',
      });
    }

    const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
    if (!club) {
      return res.status(404).json({ error: 'Club not found.' });
    }

    const isGS = roleType === 'GS';
    const previousLeader = isGS ? club.gsName : club.agsName;
    club.formerLeaders.unshift(`${previousLeader} (${roleType} · ${club.tenure})`);
    if (tenure) club.tenure = tenure.trim();

    if (isGS) {
      club.gsName = newLeaderName.trim();
      club.gsStudentId = newLeaderStudentId.trim().toUpperCase();
      club.gsActive = true;
    } else {
      club.agsName = newLeaderName.trim();
      club.agsStudentId = newLeaderStudentId.trim().toUpperCase();
      club.agsActive = true;
    }

    // Sync governance account name
    const accRole = isGS ? 'clubGS' : 'clubAGS';
    const acc = datastore.state.users.find(
      (u) => u.managedClubId === club.id && u.role === accRole
    );
    if (acc) {
      acc.name = newLeaderName.trim();
      acc.studentId = newLeaderStudentId.trim().toUpperCase();
      acc.isActive = true;
    }

    datastore.persist();
    await datastore.recordAudit({
      actor: req.user,
      action: `${roleType} Committee Handover`,
      clubId: club.id,
      clubName: club.name,
      previousValue: previousLeader,
      newValue: `${newLeaderName.trim()} (${newLeaderStudentId.trim().toUpperCase()})`,
      reason: reason.trim() || 'Annual committee handover',
    });

    return res.json({ club });
  } catch (err) {
    return next(err);
  }
});

/**
 * PATCH /api/admin/clubs/:clubId/leader-status
 * Suspend or reactivate a club GS or AGS (Protected Super Admins cannot be touched).
 */
superAdminRouter.patch('/clubs/:clubId/leader-status', async (req, res, next) => {
  try {
    const { roleType, isActive } = req.body || {};
    if (!['GS', 'AGS'].includes(roleType) || typeof isActive !== 'boolean') {
      return res.status(400).json({
        error: 'roleType ("GS" or "AGS") and boolean isActive are required.',
      });
    }

    const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
    if (!club) {
      return res.status(404).json({ error: 'Club not found.' });
    }

    const isGS = roleType === 'GS';
    const prev = isGS ? club.gsActive : club.agsActive;
    if (isGS) club.gsActive = isActive;
    else club.agsActive = isActive;

    const accRole = isGS ? 'clubGS' : 'clubAGS';
    const acc = datastore.state.users.find(
      (u) => u.managedClubId === club.id && u.role === accRole
    );
    if (acc && !acc.isProtected) {
      acc.isActive = isActive;
    }

    datastore.persist();
    await datastore.recordAudit({
      actor: req.user,
      action: `${isActive ? 'Reactivated' : 'Suspended'} Club ${roleType}`,
      clubId: club.id,
      clubName: club.name,
      previousValue: prev ? 'Active' : 'Suspended',
      newValue: isActive ? 'Active' : 'Suspended',
    });

    return res.json({ club });
  } catch (err) {
    return next(err);
  }
});

/**
 * GET /api/admin/audit-logs
 */
superAdminRouter.get('/audit-logs', (req, res) => {
  const { clubId } = req.query;
  const logs = clubId
    ? datastore.state.auditLogs.filter((l) => l.clubId === clubId)
    : datastore.state.auditLogs;
  res.json({ auditLogs: logs });
});
