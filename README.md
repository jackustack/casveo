# Legal Case Management Platform — Public Audit

> Security architecture, data model, and API contracts for a multi-tenant legal case management SaaS built on Supabase + Next.js.

This repository is a **curated public mirror** of the platform's architecture and security model. It does not contain application source code.

---

## What's Here

| Directory | Contents |
|-----------|----------|
| `schema/` | Sanitized database migrations and extracted RLS policies |
| `security/` | Auth architecture, data handling practices, multi-tenancy model |
| `api/` | OpenAPI spec for the public API surface |
| `pdf-service/` | FastAPI contract for the PDF form-filling microservice |

---

## Stack Overview

- **Frontend:** Next.js 16 (App Router), TypeScript, Tailwind CSS v4
- **Database:** Supabase (PostgreSQL) with Row Level Security on every table
- **Auth:** Supabase Auth (email/password + TOTP MFA)
- **File Storage:** Supabase Storage with firm-scoped RLS
- **PDF Engine:** Python FastAPI microservice (USCIS form filling)
- **Email:** Resend (transactional + daily digest)
- **Deployment:** Vercel (Next.js) + Railway (PDF service)

---

## Multi-Tenancy Model

Every table includes a `firm_id` foreign key. Row Level Security policies enforce complete tenant isolation at the database level — no application-layer filtering required.

See [`security/multi-tenancy.md`](security/multi-tenancy.md) for the full isolation model.

---

## License

Architecture documentation is provided for audit and review purposes. The application source code is proprietary and not included in this repository.
