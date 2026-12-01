# 临时公司 / Temporary Company

**让人们围绕一个目标，快速组成临时团队，协作完成项目。**

Temporary Company is an early-stage, open collaboration project for building a platform where people can form short-lived teams, recruit collaborators, work together, and archive or dissolve the team when the project ends.

> **Project status: prototype / not production-ready.** The current website is a front-end prototype. Email authentication is a Supabase integration template; it does not send email or create real accounts until external services are configured. The database schema is a starting point and must be reviewed and tested before production use.

中文文档为主，欢迎中英文 Issue 和 Pull Request。

## What are we building?

A temporary company is a project team with:

- a clear goal and expected deliverable;
- a defined time period and team-size limit;
- roles that need to be recruited;
- applications and approval by the team owner;
- a workspace for tasks, discussion and files;
- an end state: complete, archive, dissolve, or continue as a new project.

“Temporary company” is a product concept. Creating a team on this platform does **not** automatically establish a legal company, employment relationship, equity arrangement, or partnership.

## Current prototype

- Responsive landing page and project cards.
- Project category filters.
- Email sign-up / sign-in form UI with password confirmation and minimum-length checks.
- Optional Supabase Auth + Cloudflare Turnstile integration points.
- Initial Supabase schema example with Row Level Security policies.
- Architecture proposal for encrypted files on IPFS and long-term storage options such as Filecoin.

### Screenshots

| Desktop | Mobile |
|---|---|
| ![Desktop prototype](docs/screenshots/desktop-prototype.png) | ![Mobile prototype](docs/screenshots/mobile-prototype.png) |

## Run the prototype locally

The current prototype is a static HTML page. Python 3 is enough:

```bash
python3 -m http.server 8000 --directory web
```

Open <http://localhost:8000>.

The authentication form stays in demo mode until you configure a Supabase project and a Cloudflare Turnstile widget. Do not place any server secret in browser code.

## Proposed architecture

| Concern | Initial proposal | Why |
|---|---|---|
| Account identity | Supabase Auth (email confirmation) | Managed authentication; no self-hosted server required |
| Application data | Supabase Postgres + RLS | Searchable and frequently updated data with access policies |
| Abuse protection | Turnstile + Auth rate limits + Cloudflare rules | Reduce automated sign-ups, brute force and request floods |
| Team files | Client-side encryption + IPFS | Content-addressed files without operating your own storage server |
| Important archives | Multiple pinning providers and/or Filecoin storage deals | Improve availability; storage is not automatically permanent or free |

This is intentionally a **hybrid architecture**, not “everything on a blockchain”. Email addresses, passwords, private messages and personal information must not be placed on public chains or public IPFS. IPFS content must be pinned and monitored; a CID alone is not a backup guarantee.

See [deployment and security notes](docs/deployment-security.zh-CN.md) and [database schema](supabase/schema.sql).

## Roadmap

1. **P0 — Team formation loop:** real email verification, profiles, create team, discover teams, role listings, applications, owner review, memberships and persistent data.
2. **P1 — Collaboration:** tasks, comments, announcements, file metadata, notifications and project archive.
3. **P2 — Distributed files:** client-side encryption, key sharing/recovery design, IPFS upload, multiple pinning providers and availability checks.
4. **P3 — Trust and operations:** moderation, reporting, audit logs, backup/restore drills, accessibility, localization and abuse monitoring.
5. **Later:** payment, revenue sharing, contracts or equity only after legal, tax and operational requirements are researched.

See [ROADMAP.md](ROADMAP.md) for candidate work items.

## How to contribute

We welcome product feedback, UI work, database review, security review, documentation, testing and implementation contributions.

1. Read [CONTRIBUTING.md](CONTRIBUTING.md).
2. Check existing Issues before starting a large change.
3. For substantial changes, open an Issue first to agree on scope.
4. Send a Pull Request with a clear summary, test steps and screenshots for UI changes.

Good first tasks are marked with `good first issue` when the repository is set up.

## Security

Please do not report vulnerabilities by posting secrets, tokens or exploit details in a public Issue. Follow [SECURITY.md](SECURITY.md). Never commit `.env`, service-role keys, SMTP credentials, Turnstile secret keys, wallet seed phrases or private encryption keys.

## License

Unless a file or third-party component states otherwise, this project is licensed under the **GNU Affero General Public License v3.0 only (AGPL-3.0-only)**. See the complete text in [LICENSE](LICENSE).

We chose AGPL-3.0-only because this is intended to be a networked collaboration platform: if someone modifies the covered program and lets people use that modified version over a network, Section 13 requires the operator to offer those users the corresponding source code at no charge. This is a strong-copyleft choice, not a restriction to non-commercial use; commercial use and paid hosting are not categorically prohibited, provided the license conditions are followed.

Contributions remain copyrighted by their respective authors and are submitted for inclusion under this project's AGPL-3.0-only license. Please only contribute code you have the right to license this way. Third-party libraries, assets and services keep their own licenses and terms; review their notices separately. The project name and logos are not automatically licensed as trademarks for other products.

This is a project licensing choice, not legal advice. If you plan to create a separate commercial licensing model, accept employer-owned contributions, or later change the project license, obtain legal advice and establish a suitable contributor agreement before accepting those contributions.

---

## English quick summary

Temporary Company is an early-stage project to help people form temporary, goal-oriented teams. The repository currently contains a static UI prototype, a Supabase schema draft, and architecture/security notes. It is not production-ready. Contributions are welcome; start with an Issue and follow the contribution guide.
