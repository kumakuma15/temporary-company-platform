# Security Policy

## Project maturity

This project is an early prototype and is not approved for production use. The schema and authentication integration points require independent security review and testing.

## Reporting a vulnerability

Please do not publish exploitable details, private user data, passwords, access tokens or keys in a public Issue or Pull Request.

When GitHub Private Vulnerability Reporting is enabled for this repository, use the repository **Security** tab → **Report a vulnerability**. If that feature is not enabled yet, first contact a repository maintainer privately through their GitHub profile and ask for a private reporting channel; do not post exploit instructions publicly.

Include the affected component, impact, reproduction conditions and a suggested mitigation where possible. Allow maintainers a reasonable opportunity to investigate and prepare a fix before public disclosure.

## Maintainer checklist

- Enable GitHub secret scanning and push protection where available.
- Enable private vulnerability reporting.
- Require review for changes to authentication, RLS, storage and CI workflows.
- Store all server-side secrets in the hosting provider's secret manager.
- Rotate any credential accidentally committed; deleting the commit alone is not sufficient.
- Test backup restoration and access-control boundaries before launch.
