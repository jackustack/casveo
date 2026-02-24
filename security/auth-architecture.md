# Authentication Architecture

## Overview

Authentication is handled by Supabase Auth with the following flows:

- **Email/password** — Primary login method
- **Magic link** — Passwordless email login
- **TOTP MFA** — Optional per-user, enforceable per-firm

## Auth Flow

```
Browser → Supabase Auth → JWT issued → stored in httpOnly cookie
                                     → refresh token rotated automatically
```

1. User submits credentials to Supabase Auth (client-side SDK)
2. Supabase issues a JWT containing `user.id` (maps to `auth.uid()` in RLS)
3. Next.js middleware validates the session on every request
4. Server components and API routes use the server-side Supabase client (cookie-based)
5. The browser Supabase client is used only for real-time subscriptions and direct user interactions

## Supabase Client Separation

| Client | Used In | Purpose |
|--------|---------|---------|
| Browser client | Client components | Real-time, user-initiated mutations |
| Server client | Server components, API routes | Data fetching with cookie-based auth |
| Service role client | API routes (admin ops only) | Bypasses RLS — audit logging, rate limits |

**Rule:** The service role key is **never** exposed to client-side code. It is only used server-side for operations that explicitly require bypassing RLS (e.g., writing audit logs, checking rate limits).

## MFA (Multi-Factor Authentication)

- **Method:** TOTP (Time-based One-Time Password) via authenticator app
- **Enrollment:** Users enroll via Settings page (QR code + manual key)
- **Backup codes:** 10 hashed recovery codes generated at enrollment
- **Firm enforcement:** Admins can toggle `firms.mfa_required` to force MFA for all firm users
- **Verification:** Checked on login; unenrolled users redirected to setup if firm requires MFA

## Middleware

Next.js middleware runs on every request to protected routes:

1. Reads Supabase session from cookies
2. Refreshes token if expired
3. Redirects unauthenticated users to `/login`
4. Auth pages (`/login`, `/signup`) redirect authenticated users to dashboard

## Signup Flow

1. User signs up with email, password, full name, and role
2. Supabase creates `auth.users` row
3. Database trigger (`handle_new_user`) auto-creates `public.users` row with `firm_id` from metadata
4. User is redirected to dashboard

## Role-Based Access

| Role | Capabilities |
|------|-------------|
| `admin` | Full access — manage users, firm settings, invite members, view audit logs |
| `attorney` | Case management, billing, document access, view audit logs |
| `paralegal` | Case management, document access (no billing admin, no user management) |

Role checks are enforced at the API route level. RLS policies provide the firm isolation layer.

## Session Security

- JWTs are short-lived with automatic refresh
- Cookies are `httpOnly`, `Secure`, `SameSite=Lax`
- Rate limiting on auth endpoints (configurable window + max attempts)
- Audit log captures all auth events (login, logout, MFA enroll/verify, failed attempts)
