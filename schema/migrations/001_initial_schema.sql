-- ============================================================
-- Legal Case Management — Initial Schema (Sanitized)
-- Multi-tenant with Row Level Security
-- ============================================================

-- ========================
-- TABLES
-- ========================

CREATE TABLE firms (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text UNIQUE NOT NULL,
  plan text DEFAULT 'trial' CHECK (plan IN ('trial', 'starter', 'pro')),
  settings jsonb DEFAULT '{}',
  mfa_required boolean DEFAULT false,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE users (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  email text NOT NULL,
  full_name text,
  role text NOT NULL DEFAULT 'attorney' CHECK (role IN ('attorney', 'paralegal', 'admin')),
  avatar_url text,
  preferences jsonb DEFAULT '{}',
  billing_rate numeric(8,2) DEFAULT 0,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  first_name text NOT NULL,
  last_name text NOT NULL,
  email text,
  phone text,
  address jsonb,
  date_of_birth date,
  a_number text,                    -- USCIS A-Number (immigration)
  country_of_birth text,
  nationality text,
  notes text,
  metadata jsonb DEFAULT '{}',
  created_by uuid REFERENCES users(id),
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE matters (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  matter_number text,
  title text NOT NULL,
  practice_area text DEFAULT 'immigration',
  case_type text,                   -- I-130, asylum, DACA, etc.
  status text DEFAULT 'active' CHECK (status IN ('active', 'pending', 'closed', 'archived')),
  opened_date date DEFAULT CURRENT_DATE,
  closed_date date,
  assigned_to uuid REFERENCES users(id),
  opposing_party text,
  court text,
  judge text,
  notes text,
  metadata jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE deadlines (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  matter_id uuid REFERENCES matters(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  due_date date NOT NULL,
  due_time time,
  type text DEFAULT 'deadline' CHECK (type IN ('deadline', 'court_date', 'meeting', 'reminder')),
  priority text DEFAULT 'normal' CHECK (priority IN ('urgent', 'high', 'normal', 'low')),
  status text DEFAULT 'pending' CHECK (status IN ('pending', 'completed', 'dismissed')),
  assigned_to uuid REFERENCES users(id),
  reminder_sent_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  matter_id uuid REFERENCES matters(id) ON DELETE CASCADE,
  client_id uuid REFERENCES clients(id) ON DELETE CASCADE,
  name text NOT NULL,
  type text CHECK (type IN ('form', 'filing', 'correspondence', 'evidence')),
  storage_path text NOT NULL,
  file_size integer,
  mime_type text,
  form_type text,
  status text DEFAULT 'draft' CHECK (status IN ('draft', 'review', 'final', 'filed')),
  uploaded_by uuid REFERENCES users(id),
  metadata jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  matter_id uuid REFERENCES matters(id) ON DELETE CASCADE,
  title text NOT NULL,
  description text,
  status text DEFAULT 'todo' CHECK (status IN ('todo', 'in_progress', 'done')),
  priority text DEFAULT 'normal' CHECK (priority IN ('urgent', 'high', 'normal', 'low')),
  assigned_to uuid REFERENCES users(id),
  due_date date,
  completed_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE intake_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  form_template text NOT NULL,
  data jsonb NOT NULL,
  status text DEFAULT 'new' CHECK (status IN ('new', 'reviewed', 'converted', 'dismissed')),
  converted_to_client_id uuid REFERENCES clients(id),
  submitted_at timestamptz DEFAULT now(),
  reviewed_by uuid REFERENCES users(id),
  reviewed_at timestamptz
);

CREATE TABLE time_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  matter_id uuid NOT NULL REFERENCES matters(id) ON DELETE CASCADE,
  user_id uuid NOT NULL REFERENCES users(id),
  description text NOT NULL,
  hours numeric(5,2) NOT NULL,
  rate numeric(8,2),
  billed boolean DEFAULT false,
  date date DEFAULT CURRENT_DATE,
  invoice_id uuid REFERENCES invoices(id),
  billing_category text,
  duration_seconds integer,
  is_billable boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE invoices (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  matter_id uuid NOT NULL REFERENCES matters(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  invoice_number text NOT NULL,
  status text DEFAULT 'draft' CHECK (status IN ('draft', 'sent', 'paid', 'overdue', 'cancelled')),
  subtotal numeric(10,2) DEFAULT 0,
  tax_rate numeric(5,4) DEFAULT 0,
  total numeric(10,2) DEFAULT 0,
  due_date date,
  notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE audit_log (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  action text NOT NULL,
  resource text NOT NULL,
  resource_id uuid,
  ip_address text,
  user_agent text,
  metadata jsonb DEFAULT '{}',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE mfa_backup_codes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  code_hash text NOT NULL,
  used_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE firm_invites (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE,
  email text NOT NULL,
  role text NOT NULL DEFAULT 'attorney' CHECK (role IN ('attorney', 'paralegal', 'admin')),
  token text NOT NULL UNIQUE,
  invited_by uuid REFERENCES users(id),
  expires_at timestamptz NOT NULL DEFAULT (now() + interval '72 hours'),
  accepted_at timestamptz,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE rate_limits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  key text NOT NULL UNIQUE,
  attempts integer DEFAULT 1,
  window_start timestamptz DEFAULT now()
);

-- ========================
-- INDEXES (see 002_week2_tables.sql for additional)
-- ========================

-- Core table indexes
CREATE INDEX idx_users_firm_id ON users(firm_id);
CREATE INDEX idx_clients_firm_id ON clients(firm_id);
CREATE INDEX idx_clients_last_name ON clients(firm_id, last_name);
CREATE INDEX idx_clients_a_number ON clients(firm_id, a_number);
CREATE INDEX idx_matters_firm_id ON matters(firm_id);
CREATE INDEX idx_matters_client_id ON matters(client_id);
CREATE INDEX idx_matters_status ON matters(firm_id, status);
CREATE INDEX idx_deadlines_firm_id ON deadlines(firm_id);
CREATE INDEX idx_deadlines_due_date ON deadlines(firm_id, due_date);
CREATE INDEX idx_documents_firm_id ON documents(firm_id);
CREATE INDEX idx_documents_matter_id ON documents(matter_id);
CREATE INDEX idx_tasks_firm_id ON tasks(firm_id);
CREATE INDEX idx_tasks_matter_id ON tasks(matter_id);
CREATE INDEX idx_time_entries_firm_id ON time_entries(firm_id);
CREATE INDEX idx_time_entries_matter_id ON time_entries(matter_id);
CREATE INDEX idx_invoices_firm_id ON invoices(firm_id);
CREATE INDEX idx_invoices_status ON invoices(firm_id, status);
CREATE INDEX idx_audit_log_firm_id ON audit_log(firm_id);
CREATE INDEX idx_audit_log_created_at ON audit_log(firm_id, created_at DESC);
CREATE INDEX idx_firm_invites_firm_id ON firm_invites(firm_id);
CREATE INDEX idx_firm_invites_token ON firm_invites(token);

-- ========================
-- TRIGGERS
-- ========================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER clients_updated_at
  BEFORE UPDATE ON clients
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER matters_updated_at
  BEFORE UPDATE ON matters
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER invoices_updated_at
  BEFORE UPDATE ON invoices
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Auto-create users row on auth signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.users (id, firm_id, email, full_name, role)
  VALUES (
    NEW.id,
    (NEW.raw_user_meta_data->>'firm_id')::uuid,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
    COALESCE(NEW.raw_user_meta_data->>'role', 'attorney')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Public RPC: look up firm by slug (for intake forms)
CREATE OR REPLACE FUNCTION get_firm_by_slug(firm_slug text)
RETURNS TABLE(id uuid, name text, slug text, settings jsonb)
LANGUAGE sql SECURITY DEFINER STABLE
AS $$
  SELECT f.id, f.name, f.slug, f.settings
  FROM firms f
  WHERE f.slug = firm_slug
  LIMIT 1;
$$;
