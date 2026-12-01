# Contributing / 参与开发

感谢你愿意帮助完善「临时公司」。欢迎新手贡献，也欢迎提出不同技术方案。

## License and contributions

The project is licensed under GNU AGPL v3.0 only (`AGPL-3.0-only`); read the root `LICENSE` file before contributing. By submitting a Pull Request, you agree that your contribution is offered for inclusion under that same license. You retain copyright in your contribution; you do not assign ownership to the project maintainer. Only submit work that you created or are authorized to contribute, and disclose employer or third-party rights before submitting. Third-party dependencies and assets remain subject to their own licenses.

## Before you start

- Read the project status and roadmap in `README.md` and `ROADMAP.md`.
- Search existing Issues and Pull Requests to avoid duplicate work.
- For a new feature or a significant refactor, open an Issue first and describe the user problem, proposed behavior and scope.
- Do not add credentials, private user data, production dumps or copyrighted assets without permission.

## Suggested contribution areas

- Front-end accessibility, responsive layout and multilingual UI.
- Supabase Auth email verification, CAPTCHA and secure session handling.
- Database/RLS policy review and integration tests.
- Team creation, role recruitment, join applications and owner review.
- Tasks, notifications and project archive flow.
- Client-side file encryption, IPFS upload and multi-provider pinning.
- Documentation, test automation and threat modeling.

## Development workflow

1. Fork the repository.
2. Create a focused branch: `feat/<short-name>`, `fix/<short-name>` or `docs/<short-name>`.
3. Keep changes small and explain why they are needed.
4. Test locally and include exact test steps in the Pull Request.
5. For UI changes, include desktop and mobile screenshots.
6. Submit a Pull Request against `main`; respond to review feedback.

## Local prototype

```bash
python3 -m http.server 8000 --directory web
```

Then visit `http://localhost:8000`.

At this stage there is no complete package manager or production build. Please do not add a large framework migration without first opening an Issue and discussing the trade-offs.

## Pull Request checklist

- [ ] The change solves or advances a specific Issue or documented roadmap item.
- [ ] No credentials, secrets or personal data are included.
- [ ] I tested the changed behavior and listed the steps.
- [ ] Database changes include appropriate RLS and permission considerations.
- [ ] UI changes work on narrow mobile and desktop layouts.
- [ ] Documentation is updated where needed.

## Communication

Be respectful, explain technical trade-offs, and assume good intent. Discussions may be in Chinese or English.
