# PR Description Config

`.ai/config/pr-description.json` stores a repository's PR description settings. Commit it with the repository so every developer, agent, git hook, and CI check follows the same rules. A flag passed for a single run overrides the file for that run only.

```json
{
  "host": "bitbucket",
  "templatePath": ".bitbucket/pull_request_template.md",
  "stack": "flutter",
  "artifactPath": ".ai/artifacts/tickets/<TICKET>/pr-description.md",
  "legacyPaths": [
    ".ai/pr-descriptions/<TICKET>.md"
  ],
  "ticketPattern": "[A-Z][A-Z0-9]+-[0-9]+",
  "requireTicket": true,
  "exemptBranches": [
    "main",
    "master",
    "develop",
    "release/*"
  ],
  "riskTriggers": {
    "L": [
      "lib/database/**",
      "lib/navigator/**",
      "pubspec.yaml",
      "ios/**/Info.plist",
      "android/**/AndroidManifest.xml",
      "lib/styles/**",
      "lib/widget/**",
      "lib/di/**",
      "lib/webservice/**",
      "fastlane/**"
    ]
  },
  "evidence": {
    "S": ["test-or-screenshot"],
    "M": ["S", "recording-or-e2e", "edge-cases"],
    "L": ["M", "both-platforms-ios-android", "adr-when-design-choice"]
  },
  "enforcement": {
    "ci": "bitbucket-pipelines",
    "hookManager": "auto"
  },
  "cli": {
    "tool": "bkt",
    "enabled": false
  }
}
```

| Field | Type | Required | Meaning |
|---|---|---|---|
| `host` | `"bitbucket" \| "github" \| "gitlab"` | yes | Git hosting platform, detected from `git remote -v`. |
| `templatePath` | string | yes | Repo-relative path to the PR template used as the single source of section headings. |
| `stack` | `"flutter" \| "ios" \| "android" \| "web" \| "backend" \| "custom"` | yes | Stack preset from [stack-presets.md](./stack-presets.md). |
| `artifactPath` | string | no | Output path template for ticket branches. Defaults to `.ai/artifacts/tickets/<TICKET>/pr-description.md`. |
| `legacyPaths` | string[] | no | Earlier path templates accepted with a migration warning by the validator while open branches transition. |
| `ticketPattern` | string (ERE) | no | Uppercase regex matching the ticket key in branch names. Defaults to `[A-Z][A-Z0-9]+-[0-9]+`. |
| `requireTicket` | boolean | no | When `true` (default), non-exempt branches must contain a ticket key. When `false`, no-ticket branches resolve to `.ai/artifacts/runs/<slug>/pr-description.md`. |
| `exemptBranches` | string[] | no | Branch globs skipped by the pre-push hook. Defaults to `["main", "master", "develop", "release/*"]`. |
| `riskTriggers.L` | string[] | no | Repo-specific file globs that force risk size **L** in addition to the kit's universal risk list (auth, personal data, API/event contracts, DB schema/migrations, payments, shared infra/CI, dependencies). |
| `evidence` | object (`S`, `M`, `L` → string[]) | no | Minimum evidence expectations per risk size, derived from the stack preset and overridable per repo. |
| `enforcement.ci` | `"bitbucket-pipelines" \| "github-actions" \| "gitlab-ci" \| "none"` | no | Notes which CI pipeline enforces the check so setup reports when a CI path needs updating. |
| `enforcement.hookManager` | `"auto" \| "lefthook" \| "husky" \| "pre-commit" \| "core.hooksPath" \| "none"` | no | Preferred local hook mechanism. `"auto"` respects any already-configured hook manager before falling back to `core.hooksPath`. |
| `cli.tool` | `"bkt" \| "gh" \| "glab" \| "none"` | no | Optional CLI for the Publish branch. Defaults to the host's CLI (`bkt` for Bitbucket, `gh` for GitHub, `glab` for GitLab). |
| `cli.enabled` | boolean | no | Opt-in flag indicating developers in this repo use the CLI Publish branch. Defaults to `false`. |

## Defaults by host

| `host` | Default `templatePath` | Default `cli.tool` |
|---|---|---|
| `bitbucket` | `.bitbucket/pull_request_template.md` | `bkt` |
| `github` | `.github/pull_request_template.md` | `gh` |
| `gitlab` | `.gitlab/merge_request_templates/Default.md` | `glab` |
