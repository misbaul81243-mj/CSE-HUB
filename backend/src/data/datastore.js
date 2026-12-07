import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { getPgPool, isDirectPostgresEnabled } from '../config/postgres.js';
import { getSupabaseClient, isSupabaseEnabled } from '../config/supabase.js';
import { createDefaultSeedData } from './defaultSeedData.js';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const LOCAL_DB_PATH = path.resolve(__dirname, '../../data/local_db.json');

/**
 * Unified Data Store for CSE HUB Backend.
 *
 * - When SUPABASE_URL & SUPABASE_SERVICE_ROLE_KEY are provided in `.env`,
 *   core entities sync directly with Supabase PostgreSQL (`@supabase/supabase-js`).
 * - When running locally without Supabase keys yet, persists cleanly to
 *   `backend/data/local_db.json` (or in-memory during automated tests).
 */
class CseHubDataStore {
  constructor() {
    this.memoryOnly = process.env.NODE_ENV === 'test';
    this.state = this._loadLocalState();
  }

  _loadLocalState() {
    if (this.memoryOnly) {
      return createDefaultSeedData();
    }
    try {
      if (fs.existsSync(LOCAL_DB_PATH)) {
        return JSON.parse(fs.readFileSync(LOCAL_DB_PATH, 'utf8'));
      }
    } catch (err) {
      console.warn('[DataStore] Rebuilding local_db.json:', err.message);
    }
    const seed = createDefaultSeedData();
    this._saveLocalState(seed);
    return seed;
  }

  _saveLocalState(data = this.state) {
    if (this.memoryOnly) return;
    const dir = path.dirname(LOCAL_DB_PATH);
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
    }
    fs.writeFileSync(LOCAL_DB_PATH, JSON.stringify(data, null, 2), 'utf8');
  }

  resetForTests() {
    this.memoryOnly = true;
    this.state = createDefaultSeedData();
  }

  getDatabaseMode() {
    if (isDirectPostgresEnabled()) return 'supabase_postgres_direct';
    if (isSupabaseEnabled()) return 'supabase_rest_api';
    return 'local_json_store';
  }

  // Optional async mirror helper to Supabase (Direct PostgreSQL OR Supabase SDK)
  async _mirrorToSupabase(table, row) {
    if (isDirectPostgresEnabled()) {
      try {
        const pool = getPgPool();
        const cols = Object.keys(row);
        const vals = Object.values(row);
        const placeholders = cols.map((_, idx) => `$${idx + 1}`).join(', ');
        const updates = cols
          .filter((c) => c !== 'id')
          .map((c) => `"${c}" = EXCLUDED."${c}"`)
          .join(', ');
        const sql = `INSERT INTO public."${table}" (${cols
          .map((c) => `"${c}"`)
          .join(', ')}) VALUES (${placeholders}) ON CONFLICT ("id") DO UPDATE SET ${updates}`;
        await pool.query(sql, vals);
        return;
      } catch (err) {
        console.warn(`[PostgreSQL Mirror] ${table}:`, err.message);
      }
    }
    if (!isSupabaseEnabled()) return;
    try {
      const sb = getSupabaseClient();
      await sb.from(table).upsert(row);
    } catch (err) {
      console.warn(`[Supabase Mirror] ${table}:`, err.message);
    }
  }

  // ---------------------------------------------------------------------------
  // USERS & AUTH
  // ---------------------------------------------------------------------------
  async listUsers() {
    if (isSupabaseEnabled()) {
      const sb = getSupabaseClient();
      const { data, error } = await sb.from('users').select('*');
      if (!error && Array.isArray(data) && data.length > 0) {
        return data.map(this._mapSupabaseUser);
      }
    }
    return this.state.users;
  }

  _mapSupabaseUser(row) {
    return {
      id: row.id,
      firebaseUid: row.firebase_uid,
      name: row.name,
      studentId: row.student_id,
      email: row.email,
      department: row.department,
      batch: row.batch,
      session: row.session,
      role: row.role,
      managedClubId: row.managed_club_id,
      permissions: row.permissions || [],
      joinedClubIds: row.interested_club_ids || [],
      interestedClubIds: row.interested_club_ids || [],
      registeredEventIds: [],
      isActive: row.is_active,
      isProtected: row.is_protected,
    };
  }

  async findUserById(id) {
    const users = await this.listUsers();
    return users.find((u) => u.id === id) || null;
  }

  async findUserByEmail(email) {
    const lower = (email || '').trim().toLowerCase();
    const users = await this.listUsers();
    return users.find((u) => u.email.toLowerCase() === lower) || null;
  }

  async findUserByStudentId(studentId) {
    const upper = (studentId || '').trim().toUpperCase();
    const users = await this.listUsers();
    return users.find((u) => u.studentId.toUpperCase() === upper) || null;
  }

  async findUserByFirebaseOrEmail(firebaseUid, email) {
    const users = await this.listUsers();
    return (
      users.find(
        (u) =>
          (firebaseUid && u.firebaseUid === firebaseUid) ||
          (email && u.email.toLowerCase() === email.toLowerCase())
      ) || null
    );
  }

  async createOrSyncFirebaseUser({
    firebaseUid = null,
    name,
    email,
    studentId,
    batch = 'Batch 23',
    session = '2023-2024',
    interestedClubIds = ['club_programming'],
  }) {
    const existing = await this.findUserByFirebaseOrEmail(firebaseUid, email);
    if (existing) {
      if (firebaseUid && !existing.firebaseUid) {
        existing.firebaseUid = firebaseUid;
        this._saveLocalState();
      }
      return existing;
    }

    const generatedId =
      studentId || `CSE-${Math.floor(2304000 + Math.random() * 900)}`;
    const newUser = {
      id: `acc_stu_${Date.now()}`,
      firebaseUid,
      name: (name || 'CSE Student').trim(),
      studentId: generatedId.trim().toUpperCase(),
      email: email.trim().toLowerCase(),
      department: 'Computer Science & Engineering',
      batch,
      session,
      role: 'student',
      managedClubId: null,
      permissions: [],
      joinedClubIds: interestedClubIds.slice(0, 2),
      interestedClubIds,
      registeredEventIds: [],
      isActive: true,
      isProtected: false,
    };

    this.state.users.push(newUser);
    this._saveLocalState();
    await this._mirrorToSupabase('users', {
      id: newUser.id,
      firebase_uid: newUser.firebaseUid,
      name: newUser.name,
      student_id: newUser.studentId,
      email: newUser.email,
      batch: newUser.batch,
      session: newUser.session,
      role: newUser.role,
      managed_club_id: null,
      permissions: [],
      interested_club_ids: newUser.interestedClubIds,
      is_active: true,
      is_protected: false,
    });
    return newUser;
  }

  // ---------------------------------------------------------------------------
  // AUDIT LOGS & NOTIFICATIONS
  // ---------------------------------------------------------------------------
  async recordAudit({
    actor,
    action,
    clubId,
    clubName,
    previousValue = null,
    newValue = null,
    reason = null,
  }) {
    const entry = {
      id: `log_${Date.now()}_${Math.floor(Math.random() * 1000)}`,
      actorName: actor.name,
      actorRole: actor.role,
      action,
      clubId,
      clubName,
      previousValue,
      newValue,
      reason,
      timestamp: new Date().toISOString(),
    };
    this.state.auditLogs.unshift(entry);
    this._saveLocalState();
    await this._mirrorToSupabase('audit_logs', {
      id: entry.id,
      actor_name: entry.actorName,
      actor_role: entry.actorRole,
      action: entry.action,
      club_id: entry.clubId,
      club_name: entry.clubName,
      previous_value: entry.previousValue,
      new_value: entry.newValue,
      reason: entry.reason,
    });
    return entry;
  }

  async addNotification({
    targetStudentId = null,
    title,
    body,
    kind = 'announcement',
    targetEventId = null,
    targetClubId = null,
  }) {
    const notif = {
      id: `notif_${Date.now()}_${Math.floor(Math.random() * 1000)}`,
      targetStudentId,
      title,
      body,
      kind,
      isRead: false,
      targetEventId,
      targetClubId,
      createdAt: new Date().toISOString(),
    };
    this.state.notifications.unshift(notif);
    this._saveLocalState();
    await this._mirrorToSupabase('notifications', {
      id: notif.id,
      target_student_id: notif.targetStudentId,
      title: notif.title,
      body: notif.body,
      kind: notif.kind,
      is_read: false,
      target_event_id: notif.targetEventId,
      target_club_id: notif.targetClubId,
    });
    return notif;
  }

  // Helper to persist any direct mutation made by route handlers
  persist() {
    this._saveLocalState();
  }
}

export const datastore = new CseHubDataStore();
