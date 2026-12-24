# Optional PR CLI Setup Guide

Using a CLI to open or update a pull request from `.ai/artifacts/tickets/<TICKET>/pr-description.md` is **opt-in**. Developers who prefer creating PRs in the browser can copy the body from the validated file as before.

When enabled, strip the YAML frontmatter before passing the file as the PR body:

```bash
PR_FILE=".ai/artifacts/tickets/<TICKET>/pr-description.md"
BODY=$(awk 'NR==1 && /^---[[:space:]]*$/ { fm=1; next } fm && /^---[[:space:]]*$/ { fm=0; next } !fm { print }' "$PR_FILE")
```

## Bitbucket Cloud (`bkt`)

`bkt` (`avivsinai/bitbucket-cli`) provides `gh`-style commands for Bitbucket Cloud and Data Center.

### 1. Install (once per machine)

```bash
# macOS / Linux (Homebrew)
brew install bitbucket-cli
```

Verify installation:

```bash
bkt --version
```

### 2. Authenticate and set workspace context (once per machine)

**Recommended: Browser OAuth (Bitbucket Cloud)**

```bash
bkt auth login https://bitbucket.org --kind cloud --web
bkt context create cloud --host api.bitbucket.org --workspace <your-workspace> --set-active
bkt auth status
```

Tokens are stored in the OS keychain (macOS Keychain / Linux Secret Service / Windows Credential Manager) and refresh automatically.

**Alternative: Scoped Bitbucket API token**

Create a scoped API token under Atlassian account → Security → API tokens with **Bitbucket** selected and scopes `Account: Read`, `Repositories: Read/Write`, `Pull requests: Read/Write`, then run:

```bash
bkt auth login https://bitbucket.org --kind cloud --web-token
```

Inside a cloned Bitbucket repository, `bkt` infers the workspace and repo slug from the git remote when it matches the active context.

### 3. Create or update a PR from `pr-description.md`

```bash
# Create a new pull request (defaults: source = current branch, target = default branch)
bkt pr create \
  --title "feat(OSS-381): short summary" \
  --body "$BODY" \
  --with-default-reviewers

# Or create as a draft
bkt pr create \
  --title "feat(OSS-381): short summary" \
  --body "$BODY" \
  --draft

# Update an existing pull request's description after refreshing pr-description.md
bkt pr edit <PR_ID> --body "$BODY"
```

### 4. Tip: Upload screenshots or recordings for PR evidence (Bitbucket Cloud)

```bash
bkt repo downloads upload before.png after.png flow.mp4
```

Paste the resulting URLs into the Evidence table in `pr-description.md`.

### 5. Enable for the repository (optional)

Set `"cli": { "tool": "bkt", "enabled": true }` in `.ai/config/pr-description.json`.

---

## GitHub (`gh`)

```bash
# Install & authenticate once
brew install gh
gh auth login

# Create PR from pr-description.md (frontmatter stripped)
printf '%s\n' "$BODY" | gh pr create --title "feat(PROJ-123): short summary" --body-file -

# Update existing PR
printf '%s\n' "$BODY" | gh pr edit --body-file -
```

## GitLab (`glab`)

```bash
# Install & authenticate once
brew install glab
glab auth login

# Create MR from pr-description.md (frontmatter stripped)
glab mr create --title "feat(PROJ-123): short summary" --description "$BODY"

# Update existing MR
glab mr update --description "$BODY"
```
