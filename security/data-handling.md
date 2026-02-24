# Data Handling

## Data Classification

| Category | Examples | Storage | Access |
|----------|----------|---------|--------|
| **PII** | Client names, DOB, A-Numbers, addresses | Supabase PostgreSQL (encrypted at rest) | Firm-scoped RLS |
| **Legal documents** | Court filings, evidence, forms | Supabase Storage (private bucket) | Firm-scoped storage RLS |
| **Credentials** | Passwords, MFA secrets, backup codes | Supabase Auth (bcrypt/TOTP) | Never exposed via API |
| **Audit trail** | User actions, IP addresses, timestamps | `audit_log` table | Admin/attorney read-only |
| **Financial** | Billing rates, invoices, time entries | Supabase PostgreSQL | Firm-scoped RLS |

## Encryption

- **At rest:** Supabase encrypts all data at rest (AES-256)
- **In transit:** All connections use TLS 1.2+
- **Passwords:** Handled by Supabase Auth (bcrypt)
- **MFA backup codes:** Stored as hashes (never plaintext)
- **Service role key:** Server-side only, never sent to browser

## Data Isolation

Every row in every table includes `firm_id`. Row Level Security policies enforce that:

- Users can only SELECT/INSERT/UPDATE/DELETE rows where `firm_id` matches their own
- The `firm_id` is resolved via: `(SELECT firm_id FROM users WHERE id = auth.uid())`
- No application-layer filtering is relied upon — isolation is enforced at the database level

See [`multi-tenancy.md`](multi-tenancy.md) for the complete isolation model.

## File Storage

- Documents are stored in a private Supabase Storage bucket (`documents`)
- Storage RLS uses folder-based isolation: `/{firm_id}/{matter_id}/{filename}`
- The first folder segment must match the user's `firm_id`
- Signed URLs are generated server-side for temporary download access

## Audit Logging

All mutations are logged to the `audit_log` table:

```
{
  firm_id, user_id, action, resource, resource_id,
  ip_address, user_agent, metadata, created_at
}
```

- **Append-only:** No UPDATE or DELETE policies on `audit_log`
- **Read access:** Admin and attorney roles only
- **Actions tracked:** Create, update, delete, login, logout, MFA events, invite actions, settings changes

## Data Retention

- Audit logs: Retained indefinitely (no auto-purge)
- Firm invites: 72-hour token expiry
- Rate limit windows: Auto-reset after window expires
- Client data: Retained until firm deletes or account is closed

## Environment Variables

Sensitive values are stored in environment variables, never in source code:

| Variable | Exposure |
|----------|----------|
| `SUPABASE_SERVICE_ROLE_KEY` | Server-side only |
| `RESEND_API_KEY` | Server-side only |
| `PDF_SERVICE_SECRET` | Server-side only |
| `CRON_SECRET` | Server-side only |
| `NEXT_PUBLIC_SUPABASE_URL` | Client-side (safe — project URL) |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Client-side (safe — limited by RLS) |
