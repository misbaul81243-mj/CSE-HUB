-- ============================================================================
-- CSE HUB — Supabase PostgreSQL Schema
-- Architecture: Node.js + Express REST API + Supabase (PostgreSQL) + Firebase Auth
-- Run this entire file once inside: Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. USERS (Synced with Firebase Auth UID + 4-Level RBAC)
CREATE TABLE IF NOT EXISTS public.users (
  id TEXT PRIMARY KEY,
  firebase_uid TEXT UNIQUE,
  name TEXT NOT NULL,
  student_id TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE NOT NULL,
  department TEXT NOT NULL DEFAULT 'Computer Science & Engineering',
  batch TEXT NOT NULL DEFAULT 'Batch 22',
  session TEXT NOT NULL DEFAULT '2022-2023',
  semester TEXT NOT NULL DEFAULT '6th Semester',
  cgpa NUMERIC(3,2) DEFAULT 3.75,
  bio TEXT DEFAULT '',
  role TEXT NOT NULL DEFAULT 'student' CHECK (
    role IN (
      'superAdminCreator',
      'superAdminChairman',
      'clubGS',
      'clubAGS',
      'clubExecutive',
      'student'
    )
  ),
  managed_club_id TEXT,
  permissions TEXT[] NOT NULL DEFAULT '{}',
  interested_club_ids TEXT[] NOT NULL DEFAULT '{}',
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  is_protected BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Protect the 2 Super Admin accounts at the PostgreSQL database level
CREATE OR REPLACE FUNCTION public.guard_protected_super_admin()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'DELETE' AND OLD.is_protected = TRUE THEN
    RAISE EXCEPTION 'Protected Super Admin account (%) cannot be deleted.', OLD.id;
  END IF;
  IF TG_OP = 'UPDATE' AND OLD.is_protected = TRUE THEN
    IF NEW.is_active = FALSE OR NEW.role <> OLD.role OR NEW.is_protected = FALSE THEN
      RAISE EXCEPTION 'Protected Super Admin account (%) cannot be suspended or demoted.', OLD.id;
    END IF;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_guard_protected_super_admin ON public.users;
CREATE TRIGGER trg_guard_protected_super_admin
BEFORE UPDATE OR DELETE ON public.users
FOR EACH ROW EXECUTE FUNCTION public.guard_protected_super_admin();

-- 2. CLUBS (7 Independent CSE Clubs + GS/AGS Committee Tenure & Alumni)
CREATE TABLE IF NOT EXISTS public.clubs (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  short_name TEXT NOT NULL,
  tagline TEXT NOT NULL,
  description TEXT NOT NULL,
  meeting_schedule TEXT NOT NULL,
  room_location TEXT NOT NULL,
  faculty_advisor TEXT NOT NULL,
  member_count INTEGER NOT NULL DEFAULT 0,
  resource_category TEXT NOT NULL,
  tenure TEXT NOT NULL DEFAULT '2026-2027 Committee',
  gs_name TEXT NOT NULL,
  gs_student_id TEXT NOT NULL,
  gs_active BOOLEAN NOT NULL DEFAULT TRUE,
  ags_name TEXT NOT NULL,
  ags_student_id TEXT NOT NULL,
  ags_active BOOLEAN NOT NULL DEFAULT TRUE,
  former_leaders TEXT[] NOT NULL DEFAULT '{}',
  activities TEXT[] NOT NULL DEFAULT '{}',
  achievements TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. CLUB ANNOUNCEMENTS / NOTICES
CREATE TABLE IF NOT EXISTS public.club_announcements (
  id TEXT PRIMARY KEY,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  posted_by TEXT NOT NULL,
  is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. CLUB MEMBERSHIPS (Applications, Active Members & Configurable Executives)
CREATE TABLE IF NOT EXISTS public.club_memberships (
  id TEXT PRIMARY KEY,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  student_name TEXT NOT NULL,
  student_id TEXT NOT NULL,
  batch TEXT NOT NULL,
  role_title TEXT NOT NULL DEFAULT 'Applicant',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'approved', 'rejected', 'suspended')
  ),
  is_executive BOOLEAN NOT NULL DEFAULT FALSE,
  executive_permissions TEXT[] NOT NULL DEFAULT '{}',
  note TEXT NOT NULL DEFAULT '',
  joined_date TEXT NOT NULL DEFAULT 'Just now',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (club_id, student_id)
);

-- 5. CLUB CLASSES & WORKSHOPS WITH ATTENDANCE
CREATE TABLE IF NOT EXISTS public.club_classes (
  id TEXT PRIMARY KEY,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  instructor TEXT NOT NULL,
  schedule TEXT NOT NULL,
  venue TEXT NOT NULL,
  material_note TEXT NOT NULL DEFAULT '',
  registered_students TEXT[] NOT NULL DEFAULT '{}',
  attended_students TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. EVENTS & CONTESTS
CREATE TABLE IF NOT EXISTS public.events (
  id TEXT PRIMARY KEY,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  organized_by TEXT NOT NULL,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  description TEXT NOT NULL,
  event_date TEXT NOT NULL,
  event_time TEXT NOT NULL,
  venue TEXT NOT NULL,
  registration_deadline TEXT NOT NULL,
  participant_limit INTEGER NOT NULL DEFAULT 100,
  registered_count INTEGER NOT NULL DEFAULT 0,
  is_featured BOOLEAN NOT NULL DEFAULT FALSE,
  is_workshop BOOLEAN NOT NULL DEFAULT FALSE,
  is_past BOOLEAN NOT NULL DEFAULT FALSE,
  highlights TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. EVENT REGISTRATIONS (No Duplicate Registrations per Student)
CREATE TABLE IF NOT EXISTS public.event_registrations (
  id TEXT PRIMARY KEY,
  event_id TEXT NOT NULL REFERENCES public.events(id) ON DELETE CASCADE,
  student_id TEXT NOT NULL,
  student_name TEXT NOT NULL,
  team_or_note TEXT DEFAULT '',
  registered_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (event_id, student_id)
);

-- 8. UNIVERSAL DYNAMIC TEAM COMPETITIONS (Hackathons 4-5, ICPC 3, CTF 2-4, etc.)
CREATE TABLE IF NOT EXISTS public.team_competitions (
  id TEXT PRIMARY KEY,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  club_name TEXT NOT NULL,
  title TEXT NOT NULL,
  preset TEXT NOT NULL CHECK (
    preset IN (
      'hackathon',
      'icpcContest',
      'ctfSquad',
      'roboticsSquad',
      'sportsSquad',
      'studyCircle'
    )
  ),
  description TEXT NOT NULL,
  min_team_size INTEGER NOT NULL CHECK (min_team_size >= 1),
  max_team_size INTEGER NOT NULL CHECK (max_team_size >= min_team_size),
  team_formation_deadline TEXT NOT NULL,
  registration_deadline TEXT NOT NULL,
  eligibility TEXT NOT NULL,
  suggested_roles TEXT[] NOT NULL DEFAULT '{}',
  is_locked BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 9. DYNAMIC TEAMS
CREATE TABLE IF NOT EXISTS public.dynamic_teams (
  team_id TEXT PRIMARY KEY,
  competition_id TEXT NOT NULL REFERENCES public.team_competitions(id) ON DELETE CASCADE,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  team_name TEXT NOT NULL,
  leader_student_id TEXT NOT NULL,
  approval_status TEXT NOT NULL DEFAULT 'forming' CHECK (
    approval_status IN (
      'forming',
      'pendingApproval',
      'approved',
      'needsChanges',
      'rejected',
      'cancelled'
    )
  ),
  is_open_for_requests BOOLEAN NOT NULL DEFAULT TRUE,
  looking_for_roles TEXT[] NOT NULL DEFAULT '{}',
  is_locked BOOLEAN NOT NULL DEFAULT FALSE,
  admin_comment TEXT,
  cancel_reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 10. TEAM MEMBERS (DB-LEVEL ANTI-DUPLICATE LOCK PER COMPETITION!)
CREATE TABLE IF NOT EXISTS public.team_members (
  id TEXT PRIMARY KEY,
  team_id TEXT NOT NULL REFERENCES public.dynamic_teams(team_id) ON DELETE CASCADE,
  competition_id TEXT NOT NULL REFERENCES public.team_competitions(id) ON DELETE CASCADE,
  student_id TEXT NOT NULL,
  name TEXT NOT NULL,
  batch TEXT NOT NULL,
  role_tag TEXT NOT NULL DEFAULT 'Member',
  is_active_membership BOOLEAN NOT NULL DEFAULT TRUE,
  joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Guarantees a student can NEVER belong to 2 active teams in the same competition!
CREATE UNIQUE INDEX IF NOT EXISTS idx_unique_active_student_per_competition
ON public.team_members (competition_id, student_id)
WHERE is_active_membership = TRUE;

-- 11. TEAM INVITATIONS & OPEN TEAM JOIN REQUESTS
CREATE TABLE IF NOT EXISTS public.team_invitations (
  id TEXT PRIMARY KEY,
  competition_id TEXT NOT NULL REFERENCES public.team_competitions(id) ON DELETE CASCADE,
  team_id TEXT NOT NULL REFERENCES public.dynamic_teams(team_id) ON DELETE CASCADE,
  team_name TEXT NOT NULL,
  invited_student_id TEXT NOT NULL,
  invited_student_name TEXT NOT NULL,
  invited_by_name TEXT NOT NULL,
  role_tag TEXT NOT NULL DEFAULT 'Developer',
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'accepted', 'rejected')
  ),
  is_join_request BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 12. DEPARTMENT-WIDE ANNOUNCEMENTS (Published by Super Admins)
CREATE TABLE IF NOT EXISTS public.department_announcements (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  details TEXT NOT NULL,
  category TEXT NOT NULL,
  author TEXT NOT NULL,
  is_urgent BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 13. CENTRAL TWO-TIER APPROVAL REQUESTS
CREATE TABLE IF NOT EXISTS public.central_approvals (
  id TEXT PRIMARY KEY,
  club_id TEXT NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  club_name TEXT NOT NULL,
  category TEXT NOT NULL,
  title TEXT NOT NULL,
  summary TEXT NOT NULL,
  submitted_by TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (
    status IN ('pending', 'approved', 'rejected', 'needsRevision')
  ),
  reviewer_name TEXT,
  review_comment TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 14. COMMUNITY POSTS & COMMENTS
CREATE TABLE IF NOT EXISTS public.community_posts (
  id TEXT PRIMARY KEY,
  author_name TEXT NOT NULL,
  author_batch TEXT NOT NULL,
  author_role TEXT NOT NULL,
  post_type TEXT NOT NULL CHECK (post_type IN ('discussion', 'project', 'teamIdea')),
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  tags TEXT[] NOT NULL DEFAULT '{}',
  looking_for_roles TEXT[] NOT NULL DEFAULT '{}',
  likes INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.community_comments (
  id TEXT PRIMARY KEY,
  post_id TEXT NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  author_name TEXT NOT NULL,
  author_batch TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 15. LEARNING RESOURCES (6 CSE Tracks)
CREATE TABLE IF NOT EXISTS public.resources (
  id TEXT PRIMARY KEY,
  club_id TEXT REFERENCES public.clubs(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  category TEXT NOT NULL,
  format TEXT NOT NULL,
  level TEXT NOT NULL,
  description TEXT NOT NULL,
  author TEXT NOT NULL,
  duration TEXT NOT NULL,
  key_topics TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 16. NOTIFICATIONS & IMMUTABLE AUDIT LOGS
CREATE TABLE IF NOT EXISTS public.notifications (
  id TEXT PRIMARY KEY,
  target_student_id TEXT, -- NULL means department-wide broadcast
  club_id TEXT,
  title TEXT NOT NULL,
  body TEXT NOT NULL,
  kind TEXT NOT NULL DEFAULT 'announcement',
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  target_event_id TEXT,
  target_club_id TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.audit_logs (
  id TEXT PRIMARY KEY,
  actor_name TEXT NOT NULL,
  actor_role TEXT NOT NULL,
  action TEXT NOT NULL,
  club_id TEXT NOT NULL,
  club_name TEXT NOT NULL,
  previous_value TEXT,
  new_value TEXT,
  reason TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row Level Security (RLS) on all tables.
-- Express backend uses SUPABASE_SERVICE_ROLE_KEY (server-side RBAC + Firebase Auth),
-- while RLS blocks unauthorized direct anonymous client access from the public internet.
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clubs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.club_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.club_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.club_classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.event_registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_competitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dynamic_teams ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_invitations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.department_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.central_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.community_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.resources ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;
