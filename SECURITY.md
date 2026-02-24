# Security Policy

## Reporting a Vulnerability

If you discover a security vulnerability in our architecture or implementation, please report it responsibly:

1. **Do NOT** open a public issue
2. Email security concerns to the repository owner
3. Include a description of the vulnerability and steps to reproduce
4. Allow 72 hours for an initial response

## Scope

This repository contains architecture documentation and sanitized schema only. Vulnerabilities in the following are in scope:

- RLS policy logic (tenant isolation bypasses)
- Auth flow design flaws
- Data exposure in the API contract
- Missing security controls in the documented architecture

## Security Architecture

For details on how the platform handles security, see:

- [`security/auth-architecture.md`](security/auth-architecture.md) — Authentication and authorization model
- [`security/data-handling.md`](security/data-handling.md) — Data protection and handling practices
- [`security/multi-tenancy.md`](security/multi-tenancy.md) — Tenant isolation via RLS
