# Publish this project to GitHub

Suggested repository settings:

- Repository name: `temporary-company-platform`
- Suggested owner: `kumakuma15` (the currently connected GitHub account)
- Visibility: **Public**
- Description: `Open-source collaboration platform for forming temporary project teams.`
- Suggested topics: `open-source`, `collaboration`, `temporary-teams`, `supabase`, `ipfs`, `decentralized-storage`
- Initialize with an empty repository (do not add a README, license or `.gitignore`, because this package already contains them). The repository includes the GNU AGPL v3.0 only license in `LICENSE`; select **no license** in GitHub’s creation form to avoid adding a conflicting second license.

## Push this folder

```bash
git init -b main
git add .
git commit -m "Initial community project"
git remote add origin https://github.com/kumakuma15/temporary-company-platform.git
git push -u origin main
```

Then enable Issues and Discussions. Enable private vulnerability reporting and secret scanning / push protection where available. Add labels such as `good first issue`, `help wanted`, `bug`, `documentation`, `security` and `database`.

## First issues to create

1. Review and harden Supabase RLS policies; add integration tests for anonymous, applicant, owner and member roles.
2. Complete real email sign-up, confirmation, sign-in and password reset.
3. Implement persistent team creation and project discovery.
4. Implement application submission, withdrawal, approval and rejection.
5. Enforce team capacity and role-slot limits server-side.
6. Add tasks, announcements and project archive workflow.
7. Design and implement client-side encryption and multi-provider IPFS storage.
8. Add CI smoke tests and browser end-to-end tests.
