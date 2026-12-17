#!/usr/bin/env bash
# Activates the pre-push PR description check while respecting existing hook managers.
# Usage:
#   tool/hooks/install.sh           # auto-detect existing hook manager or configure core.hooksPath
#   tool/hooks/install.sh --force   # force git config core.hooksPath tool/hooks

set -euo pipefail

FORCE=0
[ "${1:-}" = "--force" ] && FORCE=1

REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"

chmod +x tool/hooks/pre-push tool/hooks/validate-pr-description.sh

if [ "$FORCE" -eq 1 ]; then
  git config core.hooksPath tool/hooks
  echo "Git hooks active (forced): core.hooksPath=tool/hooks"
  exit 0
fi

# 1. Respect an already-configured local core.hooksPath
existing_hooks_path=$(git config --local --get core.hooksPath || true)
if [ -n "$existing_hooks_path" ] && [ "$existing_hooks_path" != "tool/hooks" ]; then
  echo "Detected existing core.hooksPath: '${existing_hooks_path}' (not overwritten)."
  echo "Add the following line to '${existing_hooks_path}/pre-push':"
  echo ""
  echo "  \"$(git rev-parse --show-toplevel)/tool/hooks/pre-push\" \"\$@\""
  echo ""
  echo "Or re-run with --force to switch core.hooksPath to tool/hooks."
  exit 0
fi

# 2. Respect Lefthook when configured
if [ -f "lefthook.yml" ] || [ -f ".lefthook.yml" ]; then
  cfg=$([ -f "lefthook.yml" ] && echo "lefthook.yml" || echo ".lefthook.yml")
  echo "Detected Lefthook (${cfg}). Keeping Lefthook as the hook manager."
  echo "Add this entry under pre-push in ${cfg}:"
  echo ""
  echo "pre-push:"
  echo "  commands:"
  echo "    pr-description:"
  echo "      run: tool/hooks/pre-push"
  exit 0
fi

# 3. Respect Husky when configured
if [ -d ".husky" ]; then
  echo "Detected Husky (.husky/). Keeping Husky as the hook manager."
  if [ -f ".husky/pre-push" ] && grep -Fq "tool/hooks/pre-push" ".husky/pre-push"; then
    echo "Husky already invokes tool/hooks/pre-push."
  else
    echo "Add this line to .husky/pre-push (create the file if needed and chmod +x):"
    echo ""
    echo "  tool/hooks/pre-push \"\$@\""
  fi
  exit 0
fi

# 4. Respect pre-commit framework when configured
if [ -f ".pre-commit-config.yaml" ]; then
  echo "Detected pre-commit (.pre-commit-config.yaml). Keeping pre-commit as the hook manager."
  echo "Add this local hook entry with stages: [pre-push]:"
  echo ""
  echo "  - repo: local"
  echo "    hooks:"
  echo "      - id: pr-description"
  echo "        name: Check PR description artifact"
  echo "        entry: tool/hooks/pre-push"
  echo "        language: script"
  echo "        stages: [pre-push]"
  echo "        pass_filenames: false"
  exit 0
fi

# 5. No existing hook manager detected: activate tool/hooks directly
git config core.hooksPath tool/hooks
echo "Git hooks active: core.hooksPath=tool/hooks (pre-push checks the PR description artifact)"
