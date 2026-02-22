# Architecture Overview

Casveo is a multi-tenant SaaS platform built for immigration law firms. It serves as a unified command center for attorneys, paralegals, and firm administrators.

## Primary Components

- **Web Application** -- Browser-based interface for all case management workflows. Mobile-responsive for attorneys working outside the office.
- **API Layer** -- Server-side API handling authentication, data access, and business logic. All requests are scoped to the authenticated user's firm.
- **Database** -- Relational database with row-level security enforcing strict multi-tenant data isolation. Each firm's data is logically separated at the query level.
- **File Storage** -- Secure document storage for case files, uploaded evidence, correspondence, and generated PDF forms. Files are organized by firm and matter.
- **PDF Generation Service** -- Dedicated service for filling USCIS immigration forms (I-130, I-485, I-765, I-131, I-589, G-28) with client data.
- **Email Delivery** -- Transactional email for daily attorney briefings, deadline reminders, and intake notifications.

## Hosting

- Cloud-hosted on US-based infrastructure
- Data residency: United States only
- No client data is stored or processed outside the US

## Security

- **Authentication:** MFA-capable (TOTP) with per-firm enforcement options
- **Authorization:** Role-based access control (admin, attorney, paralegal)
- **Encryption:** Data encrypted in transit (TLS 1.3) and at rest (AES-256)
- **Audit Logging:** All data access and authentication events are logged
- **Session Management:** Secure session handling with automatic expiry

For security-related architecture questions, contact security@casveo.com.
