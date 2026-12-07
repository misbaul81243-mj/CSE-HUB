import assert from 'node:assert/strict';
import test from 'node:test';

process.env.NODE_ENV = 'test';
process.env.AUTH_MODE = 'hybrid';

const { createApp } = await import('../src/app.js');
const { datastore } = await import('../src/data/datastore.js');

let server;
let baseUrl;

async function api(path, { method = 'GET', token, body } = {}) {
  const headers = { 'Content-Type': 'application/json' };
  if (token) headers.Authorization = `Bearer ${token}`;

  const res = await fetch(`${baseUrl}${path}`, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await res.json();
  return { status: res.status, data };
}

async function loginAs(accountId) {
  const { status, data } = await api('/api/auth/login', {
    method: 'POST',
    body: { accountId },
  });
  assert.equal(status, 200);
  return data.token;
}

test.before(async () => {
  datastore.resetForTests();
  const app = createApp();
  server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  const { port } = server.address();
  baseUrl = `http://127.0.0.1:${port}`;
});

test.after(async () => {
  await new Promise((resolve) => server.close(resolve));
});

test('1. Health endpoint reports service status and 7 CSE clubs', async () => {
  const { status, data } = await api('/api/health');
  assert.equal(status, 200);
  assert.equal(data.status, 'ok');
  assert.equal(data.clubsCount, 7);
});

test('2. Strict Club Isolation: Programming GS manages own club, blocked on AI Club', async () => {
  const progGsToken = await loginAs('acc_gs_programming');

  // Blocked from posting notice to AI Club (403)
  const crossClub = await api('/api/clubs/club_ai/notices', {
    method: 'POST',
    token: progGsToken,
    body: { title: 'Intrusion Test', message: 'Should be blocked!' },
  });
  assert.equal(crossClub.status, 403);

  // Allowed on Programming Club (201)
  const ownClub = await api('/api/clubs/club_programming/notices', {
    method: 'POST',
    token: progGsToken,
    body: {
      title: 'ICPC Mock Warmup',
      message: 'Lab 302 opens at 9 AM.',
      isPinned: true,
    },
  });
  assert.equal(ownClub.status, 201);
  assert.equal(ownClub.data.notice.clubId, 'club_programming');
});

test('3. Executive Granular Permissions enforced server-side', async () => {
  const aiExecToken = await loginAs('acc_exec_ai');

  // AI Executive HAS classWorkshopManagement -> Allowed (201)
  const createClass = await api('/api/clubs/club_ai/classes', {
    method: 'POST',
    token: aiExecToken,
    body: {
      title: 'PyTorch Fine-Tuning Lab',
      schedule: 'Sunday · 4:00 PM',
      venue: 'AI Lab 501',
    },
  });
  assert.equal(createClass.status, 201);

  // AI Executive lacks memberCoordination -> Blocked (403)
  const addMember = await api('/api/clubs/club_ai/members', {
    method: 'POST',
    token: aiExecToken,
    body: { studentName: 'New Student', studentId: 'CSE-2404099' },
  });
  assert.equal(addMember.status, 403);
});

test('4. Dual Protected Super Admins: Approvals, GS Handover & Audit Logs', async () => {
  const chairmanToken = await loginAs('acc_super_chairman');
  const creatorToken = await loginAs('acc_super_creator');
  const studentToken = await loginAs('acc_student_arafat');

  // Student cannot access Super Admin dashboard (403)
  const studentDenied = await api('/api/admin/dashboard', {
    token: studentToken,
  });
  assert.equal(studentDenied.status, 403);

  // Dept. Chairman approves central hackathon proposal
  const approved = await api('/api/admin/approvals/apr_1', {
    method: 'PATCH',
    token: chairmanToken,
    body: { decision: 'approved', comment: 'Approved by Chairman.' },
  });
  assert.equal(approved.status, 200);
  assert.equal(approved.data.approval.status, 'approved');

  // App Creator performs Web Dev Club GS handover (archives outgoing GS to Alumni)
  const handover = await api('/api/admin/clubs/club_web/handover', {
    method: 'POST',
    token: creatorToken,
    body: {
      roleType: 'GS',
      newLeaderName: 'Rafiqul Islam',
      newLeaderStudentId: 'CSE-2104055',
      tenure: '2026-2027 Committee',
      reason: 'Annual Committee Handover',
    },
  });
  assert.equal(handover.status, 200);
  assert.equal(handover.data.club.gsName, 'Rafiqul Islam');
  assert.ok(handover.data.club.formerLeaders.some((l) => l.includes('Mehedi Hasan')));

  // Audit logs capture both actions
  const logs = await api('/api/admin/audit-logs', { token: creatorToken });
  assert.equal(logs.status, 200);
  assert.ok(logs.data.auditLogs.length >= 3);
});

test('5. Universal Dynamic Team Formation enforces Anti-Duplicate rule (409)', async () => {
  const studentToken = await loginAs('acc_student_arafat');
  const progGsToken = await loginAs('acc_gs_programming');

  // Arafat is already in TM-HACK-101 for comp_hackathon_2026 -> 409 Conflict!
  const dup = await api('/api/teams', {
    method: 'POST',
    token: studentToken,
    body: {
      competitionId: 'comp_hackathon_2026',
      teamName: 'Illegal Second Squad',
    },
  });
  assert.equal(dup.status, 409);

  // Arafat CAN create a new ICPC team (3-member squad)
  const created = await api('/api/teams', {
    method: 'POST',
    token: studentToken,
    body: {
      competitionId: 'comp_icpc_2026',
      teamName: 'CSE_Graph_Masters',
      leaderRoleTag: 'Graph & DP Lead',
    },
  });
  assert.equal(created.status, 201);
  const teamId = created.data.team.teamId;

  // Programming GS reviews & locks the new team
  const reviewed = await api(`/api/teams/${teamId}/review`, {
    method: 'PATCH',
    token: progGsToken,
    body: { decision: 'approved', lockTeam: true, comment: 'Verified roster.' },
  });
  assert.equal(reviewed.status, 200);
  assert.equal(reviewed.data.team.isLocked, true);
});
