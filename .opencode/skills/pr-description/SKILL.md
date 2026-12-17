---
name: pr-description
description: "PR description workflow: configures repo PR rules, drafts an evidence-backed PR description in `.ai/artifacts/`, and optionally opens or updates the PR via CLI. Use when setting up PR templates for a repo, preparing or refreshing a branch PR description, or publishing a finished description to Bitbucket, GitHub, or GitLab."
metadata:
  domain: "implementation"
---

# PR Description

Prepare a pull request description so the reviewer spends time on what matters. Fill only what repository evidence proves and leave what only the author owns as `TODO`.

Requires: the `ai-artifacts` skill | the `tracker` skill

Optional: the `architecture-decision-records` skill | the `e2e-test-generation` skill | the `visual-review` skill

## Branches

- **Configure**: `.ai/config/pr-description.json` is missing, or the user asks to set up or change PR rules, templates, or hooks for a repository. Read [pr-description-config.md](./references/pr-description-config.md) and [stack-presets.md](./references/stack-presets.md).
- **Draft**: a branch is ready for review, or new commits require refreshing the PR description.
- **Publish**: the user explicitly asks to open or update the remote pull request from a finished PR description. Read [pr-cli-setup.md](./references/pr-cli-setup.md).

## Configure

1. Detect repository defaults:
   - Remote host from `git remote -v` (`bitbucket`, `github`, or `gitlab`) and existing PR template path.
   - Stack from project manifests using [stack-presets.md](./references/stack-presets.md) (mobile presets: Flutter, iOS, Android; extensible to Web and Backend).
   - Existing git hook manager (`lefthook.yml`, `.lefthook.yml`, `.husky/`, `.pre-commit-config.yaml`, or configured `core.hooksPath`) and CI config (`bitbucket-pipelines.yml`, `.github/workflows/`, `.gitlab-ci.yml`).
2. Propose `.ai/config/pr-description.json` matching [pr-description-config.md](./references/pr-description-config.md), combining the kit's universal risk list with the detected stack preset's `riskTriggers.L` paths.
3. Propose scaffolding the host's PR template from [pull_request_template.md](./assets/pull_request_template.md) (when absent or when updating it) and wiring [validate-pr-description.sh](./scripts/validate-pr-description.sh) into the detected hook manager (or `tool/hooks/` when none is configured).
4. <gate>Show the config file and every file to create or modify, and wait for user confirmation before writing.</gate>
5. Write `.ai/config/pr-description.json` and the approved template or hook files. Report the resolved values and note whether an existing CI check needs its path updated to `.ai/artifacts/tickets/<TICKET>/pr-description.md`.

Done when `.ai/config/pr-description.json` exists with every required field for the chosen host and stack, every approved template or hook file is on disk, and the resolved values are reported.

## Draft

### 1. Resolve config, target, and output path

1. Read `.ai/config/pr-description.json`. When missing, run the **Configure** branch or apply the detected defaults for this run only without writing config silently.
2. Read the active PR template at `templatePath`. Treat that file as the single source of section structure on every run.
3. Resolve the branch with `git branch --show-current` and match `ticketPattern` (default `[A-Z][A-Z0-9]+-[0-9]+`, uppercase only).
   - Ticket matched: output path is `.ai/artifacts/tickets/<TICKET>/pr-description.md`.
   - No ticket matched and `requireTicket` is `true` (and branch is not in `exemptBranches`): stop and ask the author for the ticket key and to rename the branch.
   - No ticket matched and `requireTicket` is `false`: derive a kebab-case slug from the branch and write to `.ai/artifacts/runs/<slug>/pr-description.md`.

Done when the config (or single-run defaults), the template path, the ticket or slug, and the exact output path are resolved.

### 2. Gather evidence

Collect evidence from the repository and the `ai-artifacts` corpus before inspecting raw code:

1. **Run-folder artifacts**: check `.ai/artifacts/tickets/<TICKET>/` (or `runs/<slug>/`) and `.ai/artifacts/decisions/` through the find steps of the `ai-artifacts` skill for:
   - `STATE.md` (track `full`/`short`, fixed point SHA, acceptance criteria)
   - `02-build/build-log.md` (RED/GREEN commits, mutation proof, CI run results)
   - `03-review/code-review.md` and `05-e2e-review/final-review.md` (Spec pass AC-to-`file:line` mapping, Standards pass)
   - `03-review/security-report.md` (when risk-list code changed)
   - `reports/e2e-*.md` from the `e2e-test-generation` skill (Maestro, XCUITest, Compose UI, Playwright) and any `visual-review` packet
   - `decisions/NNNN-*.md` from the `architecture-decision-records` skill added or updated on this branch
2. **Diff**: base is `STATE.md`'s fixed point when present, otherwise `git merge-base HEAD origin/<default-branch>`; read the commit list and `git diff --stat`.
3. **Ticket**: read the description, URL, and acceptance criteria through `resolve(id)` of the `tracker` skill when configured; otherwise ask the author to paste the acceptance criteria.
4. **Tests in diff**: list test files added or changed in the diff using the stack preset's test patterns from [stack-presets.md](./references/stack-presets.md).

Done when each of the four sources is read, or explicitly marked unavailable with its reason.

### 3. Propose the risk size

Evaluate the diff against both the kit's universal risk list (auth/authorisation, personal data, API or event contract, database schema or migration, payment, shared infra or pipeline, added or upgraded dependency) and the project's `riskTriggers.L` globs:

- **L**: matches any universal risk item, any `riskTriggers.L` path, or a `full` track run in `STATE.md`. One **L** trigger sets the size to **L** regardless of line count.
- **M**: new behaviour, a new user flow within one feature, or platform-specific behaviour.
- **S**: copy, styling, internal refactor covered by existing tests, or a small bugfix with a regression test.

The author or reviewer may raise the size, never lower it below what a criterion demands.

Done when the proposed size (`S`, `M`, or `L`) and the exact deciding criterion or matched path are stated.

### 4. Write the PR description artifact

Fill only what the gathered evidence proves. Leave every author-owned field as `TODO`:

| Field | Rule |
|---|---|
| Risk size and "Why this size?" | Proposed size from step 3, naming the deciding criterion or matched path. |
| "Where should the reviewer look, and what am I unsure about?" | Keep `TODO`. Optionally add one `<!-- hint: ... -->` comment naming the largest or most unusual diff area. |
| Jira / Ticket | Ticket URL or key from the `tracker` skill. |
| ADR | Link any `decisions/NNNN-*.md` added or updated on this branch. Otherwise keep `TODO` on **L** (or when a new dependency or architectural choice is in the diff) and suggest the `architecture-decision-records` skill; write `None` on **S** and **M** when no architectural choice occurred. |
| What changed and why | Keep `TODO`. Must be written in the author's own words. |
| Acceptance criteria rows | Copy each criterion verbatim. Fill "Evidence" and mark **Yes** only when a test in the diff, a Spec pass row in `code-review.md` / `final-review.md`, an `e2e` report, or a `visual-review` packet proves it. Otherwise keep `TODO`. |
| Edge cases tested, "Tested on", manual recordings | Pre-fill only from a verified `e2e` report or `visual-review` packet that names the device/OS or viewport; otherwise keep `TODO`. |
| AI artifacts (optional links) | Link the run-folder review, security, E2E, or visual-review artifacts when present. |

If the output file already exists, preserve every line the author edited and update only evidence-derived fields; show the author what changed.

Write the file with `ai-artifacts` frontmatter (`type: pr-description`, `status: draft` while `TODO`s remain or `active` when complete, `source: pr-description`, `ticket: <TICKET>`) and run the secret redaction check from the `ai-artifacts` skill before finishing.

<forbidden>Fabricating test results, removing author-owned TODOs, or running Maestro/Playwright suites from inside this skill. Target: report missing E2E or visual evidence as gaps and route test execution to the `e2e-test-generation` or `visual-review` skill.</forbidden>

Done when the file exists at the output path with complete frontmatter, passes the `ai-artifacts` secret redaction check, and every remaining `TODO` is a field only the author can supply.

### 5. Validate and report gaps

Run [validate-pr-description.sh](./scripts/validate-pr-description.sh) against the drafted file to verify structure, then report in chat:

- acceptance criteria with no proving test, E2E report, or review evidence yet
- remaining `TODO` fields grouped by section
- size-specific evidence still required (for example: Maestro/Playwright flow or recording for **M**/**L**, both platforms for Flutter **L**, or an ADR for an **L** design decision)
- unusually large or mixed-concern diffs with a suggestion to split

<forbidden>Pushing the branch, opening a pull request, or editing the ticket during the Draft branch. Target: end with the gaps list and hand control back to the author.</forbidden>

Done when the validator output and all four gap categories are reported to the author.

## Publish (optional)

Run only when the user explicitly asks to open or update the pull request from the terminal.

1. Read [pr-cli-setup.md](./references/pr-cli-setup.md) and check whether the configured CLI (`bkt`, `gh`, or `glab`) is installed and authenticated. If not, print the exact setup steps from that reference and stop.
2. Run [validate-pr-description.sh](./scripts/validate-pr-description.sh) on the PR description artifact. Stop if validation fails; never publish an incomplete description.
3. Strip YAML frontmatter and show the user the exact PR title, source branch, target branch, and CLI command.
4. <gate>Wait for explicit user confirmation before pushing or running the PR create/edit command.</gate>
5. Run the confirmed command and return the PR URL.

Done when the validator passed, the user confirmed the exact command, and the created or updated PR URL is returned (or the missing CLI setup steps are shown).
