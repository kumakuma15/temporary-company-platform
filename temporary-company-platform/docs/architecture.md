# Architecture notes / 架构说明

## Guiding principle

Do not operate a personal server as a prerequisite for the first release. Use managed services for identity and structured application data, while making large file storage replaceable and multi-provider.

```mermaid
flowchart TD
  U[Web / mobile browser] --> AUTH[Managed email authentication]
  U --> API[Application data API]
  API --> DB[(Managed PostgreSQL + RLS)]
  U --> ENC[Client-side encryption]
  ENC --> IPFS[IPFS-compatible storage]
  IPFS --> PIN[Independent pinning providers]
  PIN --> FIL[Optional long-term Filecoin deals]
```

## Data placement

- Auth provider: email identity, password verification, sessions and recovery.
- PostgreSQL: team metadata, roles, applications, memberships and task indexes.
- IPFS: encrypted project files and deliverables only; store CID and minimum metadata in the database.
- Optional blockchain: only public proofs or hashes if a concrete product need is demonstrated.

## Security boundaries

- Browser keys must be publishable/client keys only. `service_role`, SMTP credentials, Turnstile secret and storage-provider tokens must stay server-side.
- RLS must enforce permissions. Hiding UI controls is not authorization.
- A user applying to a team must not become a member until the owner approves.
- Encrypt files before uploading to public content-addressed storage. Plan key sharing, rotation, revocation and recovery before calling the design end-to-end encrypted.
- A CID is an address, not an availability guarantee. Use multiple independent pins and monitor retrieval.
- Public-chain/IPFS content may be copied and difficult or impossible to erase. Never store account credentials, private messages or personal documents as plaintext there.

## Important implementation notes

The SQL under `supabase/schema.sql` is a starter example only. Review RPC permissions, RLS policies, capacity checks, role-slot enforcement, application state transitions, indexes and migration strategy before production. Add integration tests using separate owner, applicant, member and anonymous sessions.
