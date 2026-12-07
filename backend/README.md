# CSE HUB Backend API (Node.js + Express + Supabase + Firebase Auth)

This backend powers **CSE HUB** with:
- **Node.js + Express** REST API
- **Supabase (PostgreSQL)** schema, triggers, unique anti-duplicate team indexes & Row-Level Security
- **Firebase Authentication** (`firebase-admin` ID Token verification)
- **4-Level Server-Side RBAC** (2 Protected Super Admins → 14 Club GS/AGS → Configurable Executives → Students)

---

## 1. Run Immediately on Your PC (Local Mode — Zero Setup Needed)

Even before creating Supabase or Firebase accounts, the server runs right away using a local persistent database (`backend/data/local_db.json`) and local JWT tokens:

```powershell
cd d:\project1\backend
npm install
npm start
```

Check health in your browser:
- `http://localhost:4000/api/health`
- From Android Studio Emulator: `http://10.0.2.2:4000/api/health`

Run all automated backend security & workflow tests:
```powershell
npm test
```

---

## 2. Connect Real Supabase (PostgreSQL) — 3 Easy Steps

1. Go to [supabase.com](https://supabase.com) and click **New Project** (free tier).
2. Open **SQL Editor → New Query**, paste the contents of `backend/supabase/schema.sql`, and click **Run**.
3. Open another **New Query**, paste `backend/supabase/seed.sql`, and click **Run** (this seeds all 7 CSE clubs, 2 Protected Super Admins, and 14 Club GS/AGS).
4. Copy `backend/.env.example` to `backend/.env` and paste your **Project URL** and **Service Role Key** from **Supabase → Project Settings → API**:
   ```env
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
   ```

---

## 3. Connect Real Firebase Authentication — 3 Easy Steps

1. Go to [console.firebase.google.com](https://console.firebase.google.com) → **Create Project** (`CSE HUB`).
2. Go to **Authentication → Sign-in method** → enable **Email/Password**.
3. Go to **Project Settings → Service Accounts → Generate new private key**, save the JSON file as `backend/serviceAccountKey.json`, and add to `backend/.env`:
   ```env
   AUTH_MODE=hybrid
   FIREBASE_SERVICE_ACCOUNT_PATH=./serviceAccountKey.json
   ```
   *(Switch `AUTH_MODE=firebase` when you want production strict Firebase-only tokens.)*

---

## 4. Connect the CSE HUB Android App
1. Start the backend (`npm start` inside `d:\project1\backend`).
2. Open **CSE HUB** in Android Studio Emulator.
3. Go to **Profile → Settings → Backend API Connection** (default URL `http://10.0.2.2:4000` for Android Emulator, or `http://<YOUR_PC_IP>:4000` for a real Android phone on the same Wi-Fi).
4. Tap **Test Live Backend Connection** to verify real-time connectivity with your Node.js + Express + Supabase + Firebase Auth server!

---

## Key API Endpoints

| Module | Endpoints |
| :--- | :--- |
| **Health** | `GET /api/health` |
| **Auth** | `GET /api/auth/roles`, `POST /api/auth/login`, `POST /api/auth/register`, `POST /api/auth/firebase-sync`, `GET /api/auth/me` |
| **Level 1 Super Admin** | `GET /api/admin/dashboard`, `POST /api/admin/announcements`, `GET/PATCH /api/admin/approvals/:id`, `POST /api/admin/clubs/:clubId/handover`, `PATCH /api/admin/clubs/:clubId/leader-status`, `GET /api/admin/audit-logs` |
| **Level 2/3 Club Admin** | `GET /api/clubs`, `POST /api/clubs/:clubId/apply`, `POST/DELETE /api/clubs/:clubId/notices`, `GET/POST /api/clubs/:clubId/members`, `PATCH .../status`, `PATCH .../executive`, `GET/POST /api/clubs/:clubId/classes`, `PATCH .../attendance`, `POST /api/clubs/:clubId/proposals` |
| **Events & Contests** | `GET/POST /api/events`, `POST/DELETE /api/events/:eventId/register` |
| **Dynamic Team Engine** | `GET/POST /api/teams/competitions`, `GET/POST /api/teams`, `POST /api/teams/:teamId/invite`, `POST /api/teams/:teamId/join-request`, `GET /api/teams/invitations`, `POST /api/teams/invitations/:id/respond`, `POST /api/teams/:teamId/submit`, `PATCH .../transfer-leader`, `DELETE .../members/:studentId`, `PATCH .../cancel`, `PATCH .../review` |
| **Community & Resources** | `GET/POST /api/community/posts`, `POST .../like`, `POST .../comments`, `GET /api/resources`, `GET /api/notifications`, `PATCH /api/notifications/read-all` |
