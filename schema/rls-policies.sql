-- ============================================================
-- Row Level Security Policies — Complete Reference
-- Legal Case Management Platform
--
-- Every table has RLS enabled. The core pattern is firm_id
-- isolation: users can only access rows belonging to their firm.
-- ============================================================

-- ========================
-- RLS ENABLED ON ALL TABLES
-- ========================

ALTER TABLE firms ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE matters ENABLE ROW LEVEL SECURITY;
ALTER TABLE deadlines ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE tasks ENABLE ROW LEVEL SECURITY;
ALTER TABLE intake_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE time_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE mfa_backup_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE firm_invites ENABLE ROW LEVEL SECURITY;
ALTER TABLE rate_limits ENABLE ROW LEVEL SECURITY;

-- ========================
-- FIRMS
-- ========================

-- Users can read their own firm
CREATE POLICY "firms_select" ON firms
  FOR SELECT USING (
    id = (SELECT firm_id FROM users WHERE id = auth.uid())
  );

-- Admins can update their own firm (settings, name, etc.)
CREATE POLICY "firms_update_admin" ON firms
  FOR UPDATE USING (
    id = (SELECT firm_id FROM users WHERE id = auth.uid())
    AND (SELECT role FROM users WHERE id = auth.uid()) = 'admin'
  );

-- ========================
-- USERS
-- ========================

-- Users can read their own row
CREATE POLICY "users_select_own" ON users
  FOR SELECT USING (id = auth.uid());

-- Users can read all users in their firm (for user management)
CREATE POLICY "users_select_firm" ON users
  FOR SELECT USING (
    firm_id = (SELECT firm_id FROM users u WHERE u.id = auth.uid())
  );

-- Users can update their own row (profile)
CREATE POLICY "users_update_own" ON users
  FOR UPDATE USING (id = auth.uid());

-- Admins can update any user in their firm (role changes, deactivation)
CREATE POLICY "users_update_firm_admin" ON users
  FOR UPDATE USING (
    firm_id = (SELECT firm_id FROM users u WHERE u.id = auth.uid())
    AND (SELECT role FROM users u WHERE u.id = auth.uid()) = 'admin'
  );

-- Allow insert during signup (auth trigger handles this)
CREATE POLICY "users_insert_own" ON users
  FOR INSERT WITH CHECK (id = auth.uid());

-- ========================
-- FIRM ISOLATION PATTERN
-- Applied to: clients, matters, deadlines, documents, tasks,
--             intake_submissions, time_entries, invoices
-- ========================

-- Template (repeated per table):
--
-- CREATE POLICY "firm_isolation_select" ON <table>
--   FOR SELECT USING (
--     firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
--   );
--
-- CREATE POLICY "firm_isolation_insert" ON <table>
--   FOR INSERT WITH CHECK (
--     firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
--   );
--
-- CREATE POLICY "firm_isolation_update" ON <table>
--   FOR UPDATE USING (
--     firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
--   );
--
-- CREATE POLICY "firm_isolation_delete" ON <table>
--   FOR DELETE USING (
--     firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
--   );

-- ========================
-- SPECIAL POLICIES
-- ========================

-- Intake: allow anonymous public submissions (for client intake forms)
CREATE POLICY "intake_public_insert" ON intake_submissions
  FOR INSERT WITH CHECK (true);

-- Audit log: only admins/attorneys can read (append-only for all)
CREATE POLICY "audit_log_select" ON audit_log
  FOR SELECT USING (
    firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
    AND (SELECT role FROM users WHERE id = auth.uid()) IN ('admin', 'attorney')
  );

CREATE POLICY "audit_log_insert" ON audit_log
  FOR INSERT WITH CHECK (
    firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
  );

-- MFA backup codes: users can only access their own
CREATE POLICY "mfa_backup_own_select" ON mfa_backup_codes
  FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "mfa_backup_own_insert" ON mfa_backup_codes
  FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY "mfa_backup_own_update" ON mfa_backup_codes
  FOR UPDATE USING (user_id = auth.uid());

CREATE POLICY "mfa_backup_own_delete" ON mfa_backup_codes
  FOR DELETE USING (user_id = auth.uid());

-- Firm invites: firm members can manage, public can read by token
CREATE POLICY "firm_invites_select" ON firm_invites
  FOR SELECT USING (firm_id = (SELECT firm_id FROM users WHERE id = auth.uid()));

CREATE POLICY "firm_invites_insert" ON firm_invites
  FOR INSERT WITH CHECK (firm_id = (SELECT firm_id FROM users WHERE id = auth.uid()));

CREATE POLICY "firm_invites_delete" ON firm_invites
  FOR DELETE USING (firm_id = (SELECT firm_id FROM users WHERE id = auth.uid()));

CREATE POLICY "firm_invites_public_select_by_token" ON firm_invites
  FOR SELECT USING (true);

-- Rate limits: no user-facing RLS — accessed only via service role client

-- ========================
-- STORAGE POLICIES (Supabase Storage)
-- ========================

-- Documents bucket: firm-scoped via folder name = firm_id
CREATE POLICY "firm_documents_select" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'documents' AND
    (storage.foldername(name))[1] = (SELECT firm_id::text FROM users WHERE id = auth.uid())
  );

CREATE POLICY "firm_documents_insert" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'documents' AND
    (storage.foldername(name))[1] = (SELECT firm_id::text FROM users WHERE id = auth.uid())
  );

CREATE POLICY "firm_documents_update" ON storage.objects
  FOR UPDATE USING (
    bucket_id = 'documents' AND
    (storage.foldername(name))[1] = (SELECT firm_id::text FROM users WHERE id = auth.uid())
  );

CREATE POLICY "firm_documents_delete" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'documents' AND
    (storage.foldername(name))[1] = (SELECT firm_id::text FROM users WHERE id = auth.uid())
  );
