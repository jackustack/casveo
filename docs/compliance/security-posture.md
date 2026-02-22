# Security Posture

## Encryption

All data is encrypted at rest using AES-256 and in transit using TLS 1.3. Database connections, API traffic, and file storage access are all encrypted.

## Access Control

Role-based permissions control what each user can see and do. Three roles are supported: admin, attorney, and paralegal. Admins can manage users, firm settings, and access audit logs. Attorneys and paralegals access case data scoped to their firm.

MFA (TOTP-based) is supported for all users and can be enforced firm-wide by administrators.

## Multi-Tenancy

Firm data is logically isolated at the database level. Every table includes a firm identifier, and row-level security policies ensure queries only return data belonging to the authenticated user's firm. There is no shared data between firms.

## Audit Logging

All data access, authentication events, and administrative actions are logged to an append-only audit log. Logs include the user, action, resource, timestamp, IP address, and user agent. Admins can view and filter audit logs from the dashboard.

## Vulnerability Management

- Critical vulnerabilities: patched within 72 hours of confirmation
- High-severity vulnerabilities: patched within 7 days
- All patches are deployed to production with zero-downtime updates

## Penetration Testing

<!-- TODO: Add pen test date, firm name, and scope summary after first engagement -->

Third-party penetration testing has not yet been conducted. This section will be updated after the first engagement.

## SOC 2

<!-- TODO: Update when observation period begins and when report is issued -->

SOC 2 Type II preparation is underway. See [SOC 2 Status](./soc2-status.md) for current progress.

## Incident Response

A documented incident response plan is in place. In the event of a confirmed data breach:

- Relevant authorities will be notified within **72 hours**
- Affected customers will be notified within **30 days**
- A post-incident report will be published internally

## Reporting a Vulnerability

See [SECURITY.md](../../SECURITY.md) for our responsible disclosure process.
