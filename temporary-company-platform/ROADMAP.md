# Roadmap / 开发路线图

This is a planning document, not a promise that every item will ship. Please open an Issue before starting major work.

## P0 — A working team-formation loop

- [ ] Supabase email sign-up, confirmation, sign-in, sign-out and password reset.
- [ ] CAPTCHA integration verified server-side and Auth rate limits configured.
- [ ] Profile editing (skills, bio, timezone and availability).
- [ ] Create/edit/archive a temporary team.
- [ ] Public discovery page, filters and team detail page backed by persistent data.
- [ ] Team roles and capacity limits.
- [ ] Apply, withdraw, accept and reject application flows.
- [ ] Server/database-enforced owner/member permissions and RLS integration tests.
- [ ] Basic moderation and report flow.

## P1 — Collaboration

- [ ] Task list with assignees, status and due dates.
- [ ] Team announcements and activity history.
- [ ] Comments or team chat (with retention and abuse controls).
- [ ] Member invitation, leave team and owner transfer rules.
- [ ] Project result page and archive workflow.
- [ ] Email notifications.

## P2 — Distributed file storage

- [ ] Threat model and end-to-end encryption/key-sharing design.
- [ ] Browser-side encryption before upload.
- [ ] IPFS upload using short-lived server-issued upload authorization.
- [ ] At least two independent pinning/storage providers for important files.
- [ ] CID health checks, retention monitoring and recovery procedure.
- [ ] Optional Filecoin archival integration after cost/retention evaluation.

## P3 — Reliability and trust

- [ ] Automated unit, integration and end-to-end tests.
- [ ] Backup/restore drills and data export.
- [ ] Audit logs, abuse reporting and moderation dashboard.
- [ ] Accessibility and Japanese/Chinese/English localization.
- [ ] Observability, rate limits, incident response and operational runbooks.

## Later / needs research

- [ ] Payment, escrow, revenue sharing, equity or contract tooling.
- [ ] Legal and tax review for each operating region before enabling regulated flows.
