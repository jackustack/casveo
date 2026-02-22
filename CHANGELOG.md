# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### In Progress

- PDF form filling for USCIS forms (I-130, I-485, I-765, I-131, I-589, G-28)
- Client intake public form with multi-step wizard
- Billing and time tracking with invoice management
- Calendar view with month/week toggle and iCal export
- Statute of limitations calculator
- MFA enforcement (TOTP setup, verify, backup codes)
- Audit logging with admin dashboard
- Rate limiting on authentication endpoints
- Firm settings and white-label configuration
- User management with invite system (72-hour token expiry)

## [0.1.0] - 2026-02-21

### Added

- Multi-tenant case management platform for immigration law firms
- Client management with immigration-specific fields (A-number, country of birth, nationality, visa status)
- Matter management with case type tracking and assignment
- Deadline tracking with priority levels surfaced on the dashboard
- Document upload and storage organized by matter
- Daily email digest for attorneys (upcoming deadlines, pending tasks)
- Role-based access control (admin, attorney, paralegal)
- Authentication with session management
- Dashboard with daily briefing (6 widgets: agenda, deadlines, tasks, intakes, activity, week view)
- Row-level security on all tables for multi-tenant data isolation
