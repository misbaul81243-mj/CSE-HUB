import { Router } from 'express';
import { requireAuth } from '../middleware/authMiddleware.js';
import {
  hasClubPermission,
  requireClubPermission,
} from '../middleware/rbacMiddleware.js';
import { datastore } from '../data/datastore.js';

export const teamRouter = Router();

function isStudentInCompetitionTeam(competitionId, studentId) {
  return datastore.state.dynamicTeams.some(
    (t) =>
      t.competitionId === competitionId &&
      t.approvalStatus !== 'cancelled' &&
      t.members.some((m) => m.studentId === studentId)
  );
}

/**
 * GET /api/teams/competitions
 */
teamRouter.get('/competitions', (req, res) => {
  const { clubId } = req.query;
  const comps = clubId
    ? datastore.state.teamCompetitions.filter((c) => c.clubId === clubId)
    : datastore.state.teamCompetitions;
  res.json({ competitions: comps });
});

/**
 * POST /api/teams/competitions
 * GS / AGS / Executive (with teamManagement) creates a configurable team activity.
 */
teamRouter.post(
  '/competitions',
  requireAuth,
  requireClubPermission('teamManagement'),
  async (req, res, next) => {
    try {
      const {
        clubId,
        title,
        preset = 'hackathon',
        description,
        minTeamSize = 4,
        maxTeamSize = 5,
        teamFormationDeadline = 'Dec 26, 2026',
        registrationDeadline = 'Dec 28, 2026',
        eligibility = 'All active CSE students',
        suggestedRoles = ['Developer', 'Designer', 'AI / Data'],
      } = req.body || {};

      if (!title || !description) {
        return res
          .status(400)
          .json({ error: 'title and description are required.' });
      }
      if (Number(minTeamSize) < 1 || Number(maxTeamSize) < Number(minTeamSize)) {
        return res.status(400).json({ error: 'Invalid min/max team size.' });
      }

      const club = datastore.state.clubs.find((c) => c.id === clubId);
      if (!club) return res.status(404).json({ error: 'Club not found.' });

      const competition = {
        id: `comp_${Date.now()}`,
        clubId: club.id,
        clubName: club.name,
        title: title.trim(),
        preset,
        description: description.trim(),
        minTeamSize: Number(minTeamSize),
        maxTeamSize: Number(maxTeamSize),
        teamFormationDeadline,
        registrationDeadline,
        eligibility,
        suggestedRoles: Array.isArray(suggestedRoles) ? suggestedRoles : [],
        isLocked: false,
      };
      datastore.state.teamCompetitions.unshift(competition);
      datastore.persist();

      await datastore.recordAudit({
        actor: req.user,
        action: 'Created Dynamic Team Competition',
        clubId: club.id,
        clubName: club.name,
        newValue: `${competition.title} (${competition.minTeamSize}-${competition.maxTeamSize})`,
      });

      return res.status(201).json({ competition });
    } catch (err) {
      return next(err);
    }
  }
);

/**
 * GET /api/teams
 */
teamRouter.get('/', (req, res) => {
  const { competitionId, clubId } = req.query;
  let teams = [...datastore.state.dynamicTeams];
  if (competitionId) {
    teams = teams.filter((t) => t.competitionId === competitionId);
  }
  if (clubId) {
    teams = teams.filter((t) => t.clubId === clubId);
  }
  res.json({ teams });
});

/**
 * POST /api/teams
 * Student creates a team & becomes Team Leader. Enforces Anti-Duplicate Rule (409).
 */
teamRouter.post('/', requireAuth, (req, res) => {
  const {
    competitionId,
    teamName,
    leaderRoleTag = 'Team Leader',
    isOpenForRequests = true,
    lookingForRoles = [],
  } = req.body || {};

  if (!competitionId || !teamName) {
    return res
      .status(400)
      .json({ error: 'competitionId and teamName are required.' });
  }

  const comp = datastore.state.teamCompetitions.find(
    (c) => c.id === competitionId
  );
  if (!comp) return res.status(404).json({ error: 'Competition not found.' });
  if (comp.isLocked) {
    return res
      .status(409)
      .json({ error: 'Team formation is locked for this competition.' });
  }
  if (isStudentInCompetitionTeam(comp.id, req.user.studentId)) {
    return res.status(409).json({
      error:
        'Anti-Duplicate Rule: You are already part of a team in this competition.',
    });
  }

  const prefixMap = {
    hackathon: 'HACK',
    icpcContest: 'ICPC',
    ctfSquad: 'CTF',
    roboticsSquad: 'ROBO',
    sportsSquad: 'SPRT',
    studyCircle: 'STDY',
  };
  const prefix = prefixMap[comp.preset] || 'TEAM';
  const teamId = `TM-${prefix}-${100 + datastore.state.dynamicTeams.length + 1}`;

  const team = {
    teamId,
    competitionId: comp.id,
    clubId: comp.clubId,
    teamName: teamName.trim(),
    leaderStudentId: req.user.studentId,
    approvalStatus: 'forming',
    isOpenForRequests: Boolean(isOpenForRequests),
    lookingForRoles: Array.isArray(lookingForRoles) ? lookingForRoles : [],
    isLocked: false,
    adminComment: null,
    cancelReason: null,
    createdAt: new Date().toISOString(),
    members: [
      {
        studentId: req.user.studentId,
        name: req.user.name,
        batch: req.user.batch,
        roleTag: leaderRoleTag.trim(),
      },
    ],
  };

  datastore.state.dynamicTeams.unshift(team);
  datastore.persist();

  return res.status(201).json({ team });
});

/**
 * POST /api/teams/:teamId/invite
 */
teamRouter.post('/:teamId/invite', requireAuth, (req, res) => {
  const { invitedStudentId, invitedStudentName, roleTag = 'Developer' } =
    req.body || {};
  if (!invitedStudentId || !invitedStudentName) {
    return res
      .status(400)
      .json({ error: 'invitedStudentId and invitedStudentName are required.' });
  }

  const team = datastore.state.dynamicTeams.find(
    (t) => t.teamId === req.params.teamId
  );
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  const comp = datastore.state.teamCompetitions.find(
    (c) => c.id === team.competitionId
  );
  if (!comp) return res.status(404).json({ error: 'Competition not found.' });
  if (team.isLocked || comp.isLocked) {
    return res.status(409).json({ error: 'Team is locked.' });
  }
  if (
    team.leaderStudentId !== req.user.studentId &&
    !hasClubPermission(req.user, team.clubId, 'teamManagement')
  ) {
    return res.status(403).json({
      error: 'Only the Team Leader or authorized Club Admin can invite members.',
    });
  }
  if (team.members.length >= comp.maxTeamSize) {
    return res
      .status(409)
      .json({ error: `Team already at max size (${comp.maxTeamSize}).` });
  }
  if (isStudentInCompetitionTeam(team.competitionId, invitedStudentId)) {
    return res.status(409).json({
      error: 'Student is already on another team in this competition.',
    });
  }

  const invitation = {
    id: `inv_${Date.now()}`,
    competitionId: team.competitionId,
    teamId: team.teamId,
    teamName: team.teamName,
    invitedStudentId: invitedStudentId.trim().toUpperCase(),
    invitedStudentName: invitedStudentName.trim(),
    invitedByName: req.user.name,
    roleTag: roleTag.trim(),
    status: 'pending',
    isJoinRequest: false,
  };
  datastore.state.teamInvitations.unshift(invitation);
  datastore.persist();

  return res.status(201).json({ invitation });
});

/**
 * POST /api/teams/:teamId/join-request
 */
teamRouter.post('/:teamId/join-request', requireAuth, (req, res) => {
  const team = datastore.state.dynamicTeams.find(
    (t) => t.teamId === req.params.teamId
  );
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  const comp = datastore.state.teamCompetitions.find(
    (c) => c.id === team.competitionId
  );
  if (!comp) return res.status(404).json({ error: 'Competition not found.' });
  if (team.isLocked || !team.isOpenForRequests) {
    return res.status(409).json({ error: 'Team is not accepting join requests.' });
  }
  if (isStudentInCompetitionTeam(team.competitionId, req.user.studentId)) {
    return res.status(409).json({
      error: 'You are already part of a team in this competition.',
    });
  }

  const request = {
    id: `req_${Date.now()}`,
    competitionId: team.competitionId,
    teamId: team.teamId,
    teamName: team.teamName,
    invitedStudentId: req.user.studentId,
    invitedStudentName: req.user.name,
    invitedByName: req.user.name,
    roleTag: (req.body?.roleTag || 'Developer').trim(),
    status: 'pending',
    isJoinRequest: true,
  };
  datastore.state.teamInvitations.unshift(request);
  datastore.persist();

  return res.status(201).json({ invitation: request });
});

/**
 * GET /api/teams/invitations
 */
teamRouter.get('/invitations', requireAuth, (req, res) => {
  const invites = datastore.state.teamInvitations.filter(
    (i) => i.invitedStudentId === req.user.studentId
  );
  res.json({ invitations: invites });
});

/**
 * POST /api/teams/invitations/:id/respond
 */
teamRouter.post('/invitations/:id/respond', requireAuth, (req, res) => {
  const { accept } = req.body || {};
  const inv = datastore.state.teamInvitations.find(
    (i) => i.id === req.params.id
  );
  if (!inv) return res.status(404).json({ error: 'Invitation not found.' });
  const team = datastore.state.dynamicTeams.find((t) => t.teamId === inv.teamId);
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  const comp = datastore.state.teamCompetitions.find(
    (c) => c.id === team.competitionId
  );
  if (!comp) return res.status(404).json({ error: 'Competition not found.' });

  if (!accept) {
    inv.status = 'rejected';
    datastore.persist();
    return res.json({ invitation: inv, team });
  }

  if (team.isLocked || comp.isLocked) {
    return res.status(409).json({ error: 'Team is locked.' });
  }
  if (team.members.length >= comp.maxTeamSize) {
    return res
      .status(409)
      .json({ error: `Team is already full (${comp.maxTeamSize}).` });
  }
  if (isStudentInCompetitionTeam(inv.competitionId, inv.invitedStudentId)) {
    return res.status(409).json({
      error: 'Student is already on another team in this competition.',
    });
  }

  team.members.push({
    studentId: inv.invitedStudentId,
    name: inv.invitedStudentName,
    batch: req.user.batch,
    roleTag: inv.roleTag,
  });
  inv.status = 'accepted';
  datastore.persist();

  return res.json({ invitation: inv, team });
});

/**
 * POST /api/teams/:teamId/submit
 */
teamRouter.post('/:teamId/submit', requireAuth, (req, res) => {
  const team = datastore.state.dynamicTeams.find(
    (t) => t.teamId === req.params.teamId
  );
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  const comp = datastore.state.teamCompetitions.find(
    (c) => c.id === team.competitionId
  );
  if (!comp) return res.status(404).json({ error: 'Competition not found.' });
  if (
    team.leaderStudentId !== req.user.studentId &&
    !hasClubPermission(req.user, team.clubId, 'teamManagement')
  ) {
    return res
      .status(403)
      .json({ error: 'Only the Team Leader can submit for approval.' });
  }
  if (team.members.length < comp.minTeamSize) {
    return res.status(400).json({
      error: `Minimum ${comp.minTeamSize} members required (currently ${team.members.length}).`,
    });
  }

  team.approvalStatus = 'pendingApproval';
  datastore.persist();
  return res.json({ team });
});

/**
 * PATCH /api/teams/:teamId/transfer-leader
 */
teamRouter.patch('/:teamId/transfer-leader', requireAuth, (req, res) => {
  const { newLeaderStudentId } = req.body || {};
  const team = datastore.state.dynamicTeams.find(
    (t) => t.teamId === req.params.teamId
  );
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  if (team.isLocked) return res.status(409).json({ error: 'Team is locked.' });
  if (
    team.leaderStudentId !== req.user.studentId &&
    !hasClubPermission(req.user, team.clubId, 'teamManagement')
  ) {
    return res.status(403).json({ error: 'Unauthorized leadership transfer.' });
  }
  if (!team.members.some((m) => m.studentId === newLeaderStudentId)) {
    return res
      .status(400)
      .json({ error: 'Selected student is not a member of this team.' });
  }

  team.leaderStudentId = newLeaderStudentId;
  datastore.persist();
  return res.json({ team });
});

/**
 * DELETE /api/teams/:teamId/members/:studentId
 */
teamRouter.delete('/:teamId/members/:studentId', requireAuth, (req, res) => {
  const team = datastore.state.dynamicTeams.find(
    (t) => t.teamId === req.params.teamId
  );
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  if (team.isLocked) return res.status(409).json({ error: 'Team is locked.' });
  if (req.params.studentId === team.leaderStudentId) {
    return res
      .status(400)
      .json({ error: 'Transfer leadership before removing the Team Leader.' });
  }
  if (
    team.leaderStudentId !== req.user.studentId &&
    !hasClubPermission(req.user, team.clubId, 'teamManagement')
  ) {
    return res.status(403).json({ error: 'Unauthorized member removal.' });
  }

  team.members = team.members.filter(
    (m) => m.studentId !== req.params.studentId
  );
  datastore.persist();
  return res.json({ team });
});

/**
 * PATCH /api/teams/:teamId/cancel
 */
teamRouter.patch('/:teamId/cancel', requireAuth, (req, res) => {
  const { reason = '' } = req.body || {};
  if (reason.trim().length < 5) {
    return res
      .status(400)
      .json({ error: 'A clear cancellation reason is required.' });
  }
  const team = datastore.state.dynamicTeams.find(
    (t) => t.teamId === req.params.teamId
  );
  if (!team) return res.status(404).json({ error: 'Team not found.' });
  if (
    team.leaderStudentId !== req.user.studentId &&
    !hasClubPermission(req.user, team.clubId, 'teamManagement')
  ) {
    return res.status(403).json({ error: 'Unauthorized cancellation.' });
  }

  team.approvalStatus = 'cancelled';
  team.isLocked = true;
  team.cancelReason = reason.trim();
  datastore.persist();
  return res.json({ team });
});

/**
 * PATCH /api/teams/:teamId/review
 * Club GS/AGS/Executive (teamManagement) or Super Admin approves, requests changes, or rejects.
 */
teamRouter.patch('/:teamId/review', requireAuth, async (req, res, next) => {
  try {
    const { decision, lockTeam = true, comment = '' } = req.body || {};
    const valid = new Set(['approved', 'needsChanges', 'rejected']);
    if (!valid.has(decision)) {
      return res.status(400).json({
        error: 'decision must be one of: approved, needsChanges, rejected.',
      });
    }

    const team = datastore.state.dynamicTeams.find(
      (t) => t.teamId === req.params.teamId
    );
    if (!team) return res.status(404).json({ error: 'Team not found.' });
    if (!hasClubPermission(req.user, team.clubId, 'teamManagement')) {
      return res.status(403).json({
        error: 'Club Isolation Guard: Missing teamManagement permission.',
      });
    }

    const prev = team.approvalStatus;
    team.approvalStatus = decision;
    team.isLocked = Boolean(lockTeam) || decision === 'approved';
    team.adminComment = comment.trim() || null;
    datastore.persist();

    const club = datastore.state.clubs.find((c) => c.id === team.clubId);
    await datastore.recordAudit({
      actor: req.user,
      action: `Reviewed Team ${team.teamName} (${team.teamId})`,
      clubId: team.clubId,
      clubName: club?.name || team.clubId,
      previousValue: prev,
      newValue: decision,
      reason: comment.trim() || null,
    });

    return res.json({ team });
  } catch (err) {
    return next(err);
  }
});
