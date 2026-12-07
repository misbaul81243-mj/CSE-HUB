import { Router } from 'express';
import { requireAuth } from '../middleware/authMiddleware.js';
import {
  requireClubLeaderOrSuperAdmin,
  requireClubPermission,
} from '../middleware/rbacMiddleware.js';
import { datastore } from '../data/datastore.js';

export const clubRouter = Router();

/**
 * GET /api/clubs
 * Lists all 7 CSE clubs with live leadership (GS & AGS) and notice counts.
 */
clubRouter.get('/', (_req, res) => {
  const clubs = datastore.state.clubs.map((club) => ({
    ...club,
    announcements: datastore.state.clubAnnouncements.filter(
      (a) => a.clubId === club.id
    ),
    upcomingEventsCount: datastore.state.events.filter(
      (e) => e.clubId === club.id && !e.isPast
    ).length,
  }));
  res.json({ clubs });
});

/**
 * GET /api/clubs/:clubId
 * Detailed club hub including notices, classes, events, and team competitions.
 */
clubRouter.get('/:clubId', (req, res) => {
  const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
  if (!club) {
    return res.status(404).json({ error: 'Club not found.' });
  }
  return res.json({
    club,
    announcements: datastore.state.clubAnnouncements.filter(
      (a) => a.clubId === club.id
    ),
    classes: datastore.state.clubClasses.filter((c) => c.clubId === club.id),
    events: datastore.state.events.filter((e) => e.clubId === club.id),
    competitions: datastore.state.teamCompetitions.filter(
      (c) => c.clubId === club.id
    ),
  });
});

/**
 * POST /api/clubs/:clubId/apply
 * Student applies for club membership (queued for that club's GS/AGS approval).
 */
clubRouter.post('/:clubId/apply', requireAuth, async (req, res, next) => {
  try {
    const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
    if (!club) return res.status(404).json({ error: 'Club not found.' });

    const existing = datastore.state.memberships.find(
      (m) => m.clubId === club.id && m.studentId === req.user.studentId
    );
    if (existing) {
      return res.status(409).json({
        error: `You already have a membership record (${existing.status}) for ${club.name}.`,
      });
    }

    const record = {
      id: `mem_${Date.now()}`,
      clubId: club.id,
      studentName: req.user.name,
      studentId: req.user.studentId,
      batch: req.user.batch,
      roleTitle: 'Applicant',
      status: 'pending',
      isExecutive: false,
      executivePermissions: [],
      note: (req.body?.note || 'Applied via CSE HUB').trim(),
      joinedDate: 'Just now',
    };
    datastore.state.memberships.unshift(record);
    datastore.persist();

    return res.status(201).json({ membership: record });
  } catch (err) {
    return next(err);
  }
});

// ============================================================================
// CLUB-ISOLATED GS / AGS / EXECUTIVE MANAGEMENT ENDPOINTS
// ============================================================================

/**
 * POST /api/clubs/:clubId/notices
 */
clubRouter.post(
  '/:clubId/notices',
  requireAuth,
  requireClubPermission('noticeManagement'),
  async (req, res, next) => {
    try {
      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      if (!club) return res.status(404).json({ error: 'Club not found.' });

      const { title, message, isPinned = false } = req.body || {};
      if (!title || !message) {
        return res.status(400).json({ error: 'title and message are required.' });
      }

      const notice = {
        id: `ca_${Date.now()}`,
        clubId: club.id,
        title: title.trim(),
        message: message.trim(),
        postedBy: `${req.user.name} · ${req.user.role}`,
        isPinned: Boolean(isPinned),
        createdAt: new Date().toISOString(),
      };
      datastore.state.clubAnnouncements.unshift(notice);
      datastore.persist();

      await datastore.addNotification({
        title: `${club.shortName}: ${notice.title}`,
        body: notice.message,
        kind: 'club',
        targetClubId: club.id,
      });
      await datastore.recordAudit({
        actor: req.user,
        action: isPinned ? 'Published Pinned Club Notice' : 'Published Club Notice',
        clubId: club.id,
        clubName: club.name,
        newValue: notice.title,
      });

      return res.status(201).json({ notice });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * DELETE /api/clubs/:clubId/notices/:noticeId
 */
clubRouter.delete(
  '/:clubId/notices/:noticeId',
  requireAuth,
  requireClubPermission('noticeManagement'),
  async (req, res, next) => {
    try {
      const idx = datastore.state.clubAnnouncements.findIndex(
        (n) => n.id === req.params.noticeId && n.clubId === req.params.clubId
      );
      if (idx === -1) return res.status(404).json({ error: 'Notice not found.' });

      const [removed] = datastore.state.clubAnnouncements.splice(idx, 1);
      datastore.persist();

      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      await datastore.recordAudit({
        actor: req.user,
        action: 'Deleted Club Notice',
        clubId: req.params.clubId,
        clubName: club?.name || req.params.clubId,
        previousValue: removed.title,
      });

      return res.json({ deleted: true, id: removed.id });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * GET /api/clubs/:clubId/members
 */
clubRouter.get(
  '/:clubId/members',
  requireAuth,
  requireClubPermission(),
  (req, res) => {
    const members = datastore.state.memberships.filter(
      (m) => m.clubId === req.params.clubId
    );
    res.json({ members });
  }
);

/**
 * POST /api/clubs/:clubId/members
 * Directly include a student in the club.
 */
clubRouter.post(
  '/:clubId/members',
  requireAuth,
  requireClubPermission('memberCoordination'),
  async (req, res, next) => {
    try {
      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      if (!club) return res.status(404).json({ error: 'Club not found.' });

      const {
        studentName,
        studentId,
        batch = 'Batch 23',
        roleTitle = 'Active Member',
      } = req.body || {};
      if (!studentName || !studentId) {
        return res
          .status(400)
          .json({ error: 'studentName and studentId are required.' });
      }

      const record = {
        id: `mem_${Date.now()}`,
        clubId: club.id,
        studentName: studentName.trim(),
        studentId: studentId.trim().toUpperCase(),
        batch: batch.trim(),
        roleTitle: roleTitle.trim(),
        status: 'approved',
        isExecutive: false,
        executivePermissions: [],
        note: '',
        joinedDate: 'Just now',
      };
      datastore.state.memberships.unshift(record);
      club.memberCount += 1;
      datastore.persist();

      await datastore.recordAudit({
        actor: req.user,
        action: 'Included Student Directly in Club',
        clubId: club.id,
        clubName: club.name,
        newValue: `${record.studentName} (${record.studentId})`,
      });

      return res.status(201).json({ member: record });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * PATCH /api/clubs/:clubId/members/:recordId/status
 */
clubRouter.patch(
  '/:clubId/members/:recordId/status',
  requireAuth,
  requireClubPermission('memberCoordination'),
  async (req, res, next) => {
    try {
      const { status } = req.body || {};
      if (!['approved', 'rejected', 'suspended'].includes(status)) {
        return res.status(400).json({
          error: 'status must be one of: approved, rejected, suspended.',
        });
      }

      const member = datastore.state.memberships.find(
        (m) => m.id === req.params.recordId && m.clubId === req.params.clubId
      );
      if (!member) return res.status(404).json({ error: 'Member not found.' });

      const prev = member.status;
      member.status = status;
      if (status === 'approved' && member.roleTitle === 'Applicant') {
        member.roleTitle = 'Active Member';
      }
      datastore.persist();

      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      await datastore.recordAudit({
        actor: req.user,
        action: `Updated Member Status (${member.studentName})`,
        clubId: req.params.clubId,
        clubName: club?.name || req.params.clubId,
        previousValue: prev,
        newValue: status,
      });

      return res.json({ member });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * PATCH /api/clubs/:clubId/members/:recordId/executive
 * Assign or update Executive permissions (GS, AGS, or Super Admin ONLY).
 */
clubRouter.patch(
  '/:clubId/members/:recordId/executive',
  requireAuth,
  requireClubLeaderOrSuperAdmin,
  async (req, res, next) => {
    try {
      const { isExecutive, permissions = [] } = req.body || {};
      const member = datastore.state.memberships.find(
        (m) => m.id === req.params.recordId && m.clubId === req.params.clubId
      );
      if (!member) return res.status(404).json({ error: 'Member not found.' });

      member.isExecutive = Boolean(isExecutive);
      member.roleTitle = member.isExecutive ? 'Executive Member' : 'Active Member';
      member.executivePermissions = member.isExecutive ? permissions : [];
      datastore.persist();

      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      await datastore.recordAudit({
        actor: req.user,
        action: member.isExecutive
          ? `Assigned Executive Permissions (${member.studentName})`
          : `Revoked Executive Role (${member.studentName})`,
        clubId: req.params.clubId,
        clubName: club?.name || req.params.clubId,
        newValue: member.isExecutive ? permissions.join(', ') : 'Active Member',
      });

      return res.json({ member });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * GET & POST /api/clubs/:clubId/classes
 */
clubRouter.get('/:clubId/classes', (req, res) => {
  const classes = datastore.state.clubClasses.filter(
    (c) => c.clubId === req.params.clubId
  );
  res.json({ classes });
});

clubRouter.post(
  '/:clubId/classes',
  requireAuth,
  requireClubPermission('classWorkshopManagement'),
  async (req, res, next) => {
    try {
      const { title, instructor, schedule, venue, materialNote = '' } =
        req.body || {};
      if (!title || !schedule || !venue) {
        return res
          .status(400)
          .json({ error: 'title, schedule, and venue are required.' });
      }
      const session = {
        id: `cls_${Date.now()}`,
        clubId: req.params.clubId,
        title: title.trim(),
        instructor: (instructor || req.user.name).trim(),
        schedule: schedule.trim(),
        venue: venue.trim(),
        materialNote: materialNote.trim(),
        registeredStudents: ['Arafat Rahman', 'Farhan Kabir', 'Shreya Das'],
        attendedStudents: [],
      };
      datastore.state.clubClasses.unshift(session);
      datastore.persist();

      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      await datastore.recordAudit({
        actor: req.user,
        action: 'Scheduled Club Class / Workshop',
        clubId: req.params.clubId,
        clubName: club?.name || req.params.clubId,
        newValue: session.title,
      });

      return res.status(201).json({ classSession: session });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * PATCH /api/clubs/:clubId/classes/:classId/attendance
 */
clubRouter.patch(
  '/:clubId/classes/:classId/attendance',
  requireAuth,
  requireClubPermission('classWorkshopManagement'),
  (req, res) => {
    const { studentName, present = true } = req.body || {};
    if (!studentName) {
      return res.status(400).json({ error: 'studentName is required.' });
    }
    const cls = datastore.state.clubClasses.find(
      (c) => c.id === req.params.classId && c.clubId === req.params.clubId
    );
    if (!cls) return res.status(404).json({ error: 'Class session not found.' });

    const set = new Set(cls.attendedStudents);
    if (present) set.add(studentName);
    else set.delete(studentName);
    cls.attendedStudents = Array.from(set);
    datastore.persist();

    return res.json({ classSession: cls });
  }
);

/**
 * POST /api/clubs/:clubId/proposals
 * Submit a central approval request to the 2 Super Admins.
 */
clubRouter.post(
  '/:clubId/proposals',
  requireAuth,
  requireClubPermission(),
  async (req, res, next) => {
    try {
      const club = datastore.state.clubs.find((c) => c.id === req.params.clubId);
      if (!club) return res.status(404).json({ error: 'Club not found.' });

      const { category = 'Major Event', title, summary } = req.body || {};
      if (!title || !summary) {
        return res.status(400).json({ error: 'title and summary are required.' });
      }

      const proposal = {
        id: `apr_${Date.now()}`,
        clubId: club.id,
        clubName: club.name,
        category,
        title: title.trim(),
        summary: summary.trim(),
        submittedBy: `${req.user.name} (${req.user.role})`,
        submittedAt: 'Just now',
        status: 'pending',
        reviewerName: null,
        reviewComment: null,
      };
      datastore.state.centralApprovals.unshift(proposal);
      datastore.persist();

      await datastore.recordAudit({
        actor: req.user,
        action: 'Submitted Central Approval Request',
        clubId: club.id,
        clubName: club.name,
        newValue: `${proposal.category}: ${proposal.title}`,
      });

      return res.status(201).json({ proposal });
    } catch (err) {
      return next(err);
    }
  }
);
