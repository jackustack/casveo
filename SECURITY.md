# Security Policy

We take security seriously. Casveo handles sensitive client data including immigration PII, A-numbers, legal matter details, and attorney-client communications. Protecting this data is our highest priority.

## Supported Versions

| Version | Supported |
| ------- | --------- |
| Current production release | Yes |
| All prior versions | No |

We only patch the current production version. If you are running an older version, please upgrade before reporting.

## Reporting a Vulnerability

**Email:** security@casveo.com

**Do NOT open a public GitHub issue for security vulnerabilities.**

Please include in your report:

- Description of the vulnerability
- Steps to reproduce
- Potential impact
- Any suggested fixes (optional)

**Our commitments:**

- Acknowledge your report within **48 hours**
- Provide an initial assessment within **7 days**
- Patch critical vulnerabilities within **72 hours** of confirmation
- Keep you informed of progress throughout
- Credit you in our release notes (if you want it)

You can also report vulnerabilities privately via [GitHub Security Advisories](https://github.com/jackustack/casveo/security/advisories/new).

## Safe Harbor

We will not take legal action against security researchers who:

- Report through our responsible disclosure process
- Do not access, modify, or delete user data
- Do not degrade service availability
- Do not use findings for personal gain

## Scope

**In scope:**

- Web application
- REST API endpoints
- Android and iOS mobile apps
- Authentication and session management
- Multi-tenant data isolation

**Out of scope:**

- Social engineering of staff
- Physical security attacks
- Third-party infrastructure (Supabase, Vercel, Railway) -- report those directly to the respective vendor

## Bug Bounty

We do not currently offer a paid bug bounty program. We offer public acknowledgment for valid reports.

## Preferred Language

English.

## PGP Key

PGP key available on request via security@casveo.com.
