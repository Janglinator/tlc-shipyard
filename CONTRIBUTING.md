# Contributing to ShipYard

ShipYard is in design and feasibility testing. [SY-001](planning/00-feasibility.md#sy-001) establishes the build and installation procedure. Until that work is verified, useful contributions include reviewing a requirement, checking a recipe on a specific game build and documenting how to reproduce an edge case.

## Pick up an issue

Read the [roadmap](ROADMAP.md) and search [GitHub Issues](https://github.com/Janglinator/tlc-shipyard/issues?q=is%3Aissue) for the SY identifier, including closed work. Check dependencies before starting. If there is no issue for the change, open one first. If you cannot edit issue metadata, leave a progress comment for a maintainer.

| When | GitHub status | What to record |
| --- | --- | --- |
| Work is planned but waiting | Backlog | Link prerequisites with **Blocked by** and describe what must be resolved. |
| Work can start | Todo | Check that the outcome and acceptance checks are clear. |
| Work starts | In progress | Assign the person doing the work and record the approach. If blocked, link the blocker and explain how to resume. |
| Changes or findings are ready | In review | Link the pull request or research results. Note any untested cases. |
| All checks are satisfied and changes have landed | Done | Close as completed, link evidence, and move newly unblocked work to Todo. |

Use **Not planned** or **Duplicate** with a reason when appropriate. Reopen a regression or premature closure with its reproduction steps and restore the correct status. A research issue can finish with an unsupported result. Document the limitation and check that dependent work has an agreed path forward before marking it ready.

## Link every commit

Include the relevant GitHub issue number in **every commit message**, including merge and squash messages. Keep the number in the subject when practical. For example, `Document the clean launch check (#42)` references issue 42. The SY identifier links to the plan and cannot replace the GitHub number.

Use `Refs #42` for partial progress. Reserve `Closes #42` for the pull request or final commit that satisfies the acceptance checks on `main`. Confirm closure and status after merging. Record research evidence on the issue even when there is no code to merge.

The optional [commit message hook](.githooks/commit-msg) checks for a number offline. Review the issue link for relevance. To enable it in a fresh clone with no custom hooks, run `git config --local core.hooksPath .githooks`. If you already use Git hooks, integrate the check into your existing setup.

## Prepare work for a milestone

The draft viewer is optional and uses Node.js with no packages or network access. Run it from the repository root.

```sh
node planning/issues.mjs
node planning/issues.mjs SY-005
node planning/issues.mjs --json M0
```

The first command validates and lists work in dependency order. The second previews one issue. The third writes a milestone's drafts to standard output as JSON. The preview links to documents on `main`. These commands make no changes on GitHub.

1. Select the matching [milestone](https://github.com/Janglinator/tlc-shipyard/milestones). Set **Type** to **Task** for research, decisions, tests and maintenance, **Feature** for new functionality or **Bug** for defects. Use a label such as `research` to distinguish kinds of tasks.
2. Keep the SY identifier in the title. Include the goal, dependency links, requirement, playtests and checklist. Set one area label such as `area:storage` and one priority label. Use `priority:P0` for the first playable loop and data integrity, or `priority:P1` for the remaining planned work. Link blockers by GitHub number.
3. For research, record the game build, method, observations, remaining uncertainty and recommended decision. If the preferred approach fails, identify which dependent issues need changes.
4. When promoting a later milestone, refresh the corresponding drafts with what earlier tests taught us. Keep deferred ideas in the [backlog](backlog.md) until they have a concrete outcome.

## Testing and review

- Work on a focused branch. Reference the issue and identify the player-visible change. State which assumptions remain unverified.
- Reproduce the relevant [playtests](planning/playtests.md) on disposable copies. Include build numbers, steps, expected and observed results. Mark skipped or unavailable tests explicitly.
- For changes to storage or payment, show before and after values, reconnect behavior and a reload. Exercise failure paths as well as successful installation.
- For placement or UI changes, include a crowded boat or controller check where relevant. Verify that normal ship functions are still available.
- Update the requirement and associated test when behavior changes. A finished issue has evidence for each acceptance check or a documented change to its scope.

## What belongs in the repository

Contribute original source, assets you have permission to share and reproducible instructions. Include attribution and license information for third-party contributions. Keep game files, extracted game content, local installations, generated mod packages, personal save files, credentials and raw logs out of commits and public issues. Remove local usernames, account identifiers and private paths from evidence.

Original ShipYard work uses the [MIT license](LICENSE).
