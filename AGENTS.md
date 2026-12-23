# ShipYard development

Follow [CONTRIBUTING.md](CONTRIBUTING.md). GitHub Issues is the record of active work.

- Before starting a change, find the matching issue in `Janglinator/tlc-shipyard` and check its blockers, milestone, type, area and priority. Use the SY identifier to find the plan. Avoid duplicate issues.
- Mark the issue **In progress** when work starts. Record blockers promptly. Move it to **In review** with a pull request or research findings and test evidence.
- Include the actual GitHub issue number (`#N`) in every commit message, including merge and squash messages. Use `Refs #N` for partial work. Use `Closes #N` only when the change on `main` fulfills the acceptance checks.
- Verify the result before marking **Done** and closing as completed. Review dependent issues and move those ready to start from **Backlog** to **Todo**. Report any tracker updates you could not make.
- Run `node planning/issues.mjs` after changing the plan. Record applicable [playtests](planning/playtests.md), including skipped checks. Keep saves, game assets, credentials, personal paths and raw logs out of Git and public issues.
