# Multi-Tenancy: firm_id Isolation Model

## Overview

The platform uses a **shared database, shared schema** multi-tenancy model. Every tenant (law firm) is identified by a `firm_id` UUID. Tenant isolation is enforced at the **database level** via PostgreSQL Row Level Security (RLS), not in application code.

## Architecture

```
┌──────────────────────────────────────────────────┐
│                  Supabase PostgreSQL              │
│                                                  │
│  ┌─────────┐  ┌─────────┐  ┌─────────┐         │
│  │ Firm A  │  │ Firm B  │  │ Firm C  │  ...     │
│  │ data    │  │ data    │  │ data    │         │
│  └────┬────┘  └────┬────┘  └────┬────┘         │
│       │            │            │               │
│       └────────────┴────────────┘               │
│                    │                             │
│            RLS Policy Layer                      │
│       firm_id = user's firm_id                   │
│                    │                             │
│            ┌───────┴───────┐                     │
│            │  auth.uid()   │                     │
│            │  → users.firm_id                    │
│            └───────────────┘                     │
└──────────────────────────────────────────────────┘
```

## The Pattern

Every data table has:

```sql
firm_id uuid NOT NULL REFERENCES firms(id) ON DELETE CASCADE
```

Every RLS policy follows this pattern:

```sql
CREATE POLICY "firm_isolation" ON <table>
  FOR ALL USING (
    firm_id = (SELECT firm_id FROM users WHERE id = auth.uid())
  );
```

This means:
1. The authenticated user's JWT contains their `auth.uid()`
2. PostgreSQL looks up the user's `firm_id` from the `users` table
3. The query only returns rows where the row's `firm_id` matches
4. This applies to SELECT, INSERT, UPDATE, and DELETE

## Tables with firm_id Isolation

| Table | firm_id Column | RLS Enabled |
|-------|---------------|-------------|
| `firms` | `id` (self) | Yes |
| `users` | `firm_id` | Yes |
| `clients` | `firm_id` | Yes |
| `matters` | `firm_id` | Yes |
| `deadlines` | `firm_id` | Yes |
| `documents` | `firm_id` | Yes |
| `tasks` | `firm_id` | Yes |
| `intake_submissions` | `firm_id` | Yes |
| `time_entries` | `firm_id` | Yes |
| `invoices` | `firm_id` | Yes |
| `audit_log` | `firm_id` | Yes |
| `firm_invites` | `firm_id` | Yes |

## Special Cases

### Tables Without firm_id

| Table | Isolation Method | Reason |
|-------|-----------------|--------|
| `mfa_backup_codes` | `user_id = auth.uid()` | User-scoped, not firm-scoped |
| `rate_limits` | No user RLS (service role only) | Infrastructure table |

### Anonymous Access

| Table | Policy | Purpose |
|-------|--------|---------|
| `intake_submissions` | `FOR INSERT WITH CHECK (true)` | Public client intake forms |
| `firm_invites` | `FOR SELECT USING (true)` | Accept invite by token lookup |
| `get_firm_by_slug()` | `SECURITY DEFINER` function | Intake form firm lookup |

### Role-Gated Access (within firm)

| Table | Restriction | Roles |
|-------|-------------|-------|
| `audit_log` (read) | Admin + attorney only | `admin`, `attorney` |
| `users` (update others) | Admin only | `admin` |
| `firms` (update) | Admin only | `admin` |

## Storage Isolation

Supabase Storage uses folder-based isolation:

```
documents/
  {firm_id_a}/
    {matter_id}/file.pdf
  {firm_id_b}/
    {matter_id}/file.pdf
```

Storage RLS policy:

```sql
(storage.foldername(name))[1] = (SELECT firm_id::text FROM users WHERE id = auth.uid())
```

## Why Database-Level Isolation?

- **Defense in depth:** Even if application code has a bug, RLS prevents cross-tenant data access
- **No application bypass:** RLS is enforced by PostgreSQL itself — the application cannot skip it
- **Service role exception:** Only the service role client bypasses RLS, and it is used exclusively for infrastructure operations (audit logging, rate limiting) on the server side
- **Auditability:** All policies are defined in SQL, version-controlled in migrations, and can be independently reviewed

## Onboarding a New Firm

1. Insert row into `firms` table (name, slug, plan)
2. First user signs up with `firm_id` in metadata
3. Auth trigger creates `users` row linked to the firm
4. All subsequent queries are automatically scoped to that firm via RLS
