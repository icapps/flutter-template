#!/usr/bin/env bash
# Validates a PR description Markdown file (from disk or stdin).
# POSIX bash + awk only (no perl or jq required — works on macOS and Alpine/Linux CI).
# Usage:
#   validate-pr-description.sh <path-to-markdown>
#   git show <sha>:<path> | validate-pr-description.sh - <display-name>

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <file-or-dash> [display-name]" >&2
  exit 2
fi

input="$1"
label="${2:-$input}"

if [ "$input" = "-" ]; then
  raw=$(cat)
else
  if [ ! -f "$input" ]; then
    echo "pr-description: file not found: $input" >&2
    exit 1
  fi
  raw=$(cat "$input")
fi

# Strip optional YAML frontmatter (only when line 1 is ---) and all HTML comments (single-line or multi-line).
body=$(printf '%s\n' "$raw" | awk '
BEGIN { in_fm = 0; in_comment = 0 }
NR == 1 && /^---[[:space:]]*$/ { in_fm = 1; next }
in_fm {
  if (/^---[[:space:]]*$/) { in_fm = 0 }
  next
}
{
  line = $0
  out = ""
  while (length(line) > 0) {
    if (in_comment) {
      idx = index(line, "-->")
      if (idx == 0) {
        line = ""
      } else {
        line = substr(line, idx + 3)
        in_comment = 0
      }
    } else {
      idx = index(line, "<!--")
      if (idx == 0) {
        out = out line
        line = ""
      } else {
        out = out substr(line, 1, idx - 1)
        line = substr(line, idx + 4)
        in_comment = 1
      }
    }
  }
  print out
}
')

problems=""
add_problem() {
  problems="${problems}  - $1\n"
}

# 1. Required headings and risk size
risk_line=$(printf '%s\n' "$body" | grep -E '^## 1\. Risk:[[:space:]]*(S|M|L)([^A-Za-z]|$)' | head -n 1 || true)
risk_size=""
if [ -z "$risk_line" ]; then
  add_problem 'section 1 has no valid risk size (expected "## 1. Risk: S", "M", or "L")'
else
  risk_size=$(printf '%s' "$risk_line" | sed -E 's/^## 1\. Risk:[[:space:]]*(S|M|L).*/\1/')
fi

printf '%s\n' "$body" | grep -Eq '^## 2\. What changed and why' ||
  add_problem 'section 2 "What changed and why" is missing'

printf '%s\n' "$body" | grep -Eq '^## 3\. Evidence' ||
  add_problem 'section 3 "Evidence" is missing'

# 2. Unfilled template TODO placeholders (avoids false positives on author prose like "removed TODO comments")
todo_hits=$(printf '%s\n' "$body" | awk '
  /^## 1\. Risk:[[:space:]]*TODO/ { print NR ": " $0; next }
  /^\*\*[^*]+\*\*[[:space:]]*TODO([[:space:]]|\(|$)/ { print NR ": " $0; next }
  /^[[:space:]]*TODO([[:space:]]*\(|[[:space:]]*$)/ { print NR ": " $0; next }
  /\|[[:space:]]*TODO[[:space:]]*(\||$)/ { print NR ": " $0; next }
  /^[[:space:]]*-[[:space:]]*\[[ xX]\][[:space:]]*TODO([[:space:]]|$)/ { print NR ": " $0; next }
')
if [ -n "$todo_hits" ]; then
  add_problem 'an unfilled TODO placeholder is still present'
fi

# 3. Evidence table filled
if printf '%s\n' "$body" | grep -Fq 'Yes / No / Partial'; then
  add_problem 'the evidence table in section 3 still contains "Yes / No / Partial"'
fi

evidence_rows=$(printf '%s\n' "$body" | awk '
  /^## 3\. Evidence/ { in_s3 = 1; next }
  /^## / && in_s3 { in_s3 = 0 }
  in_s3 && /^\|/ {
    if ($0 ~ /^\|[[:space:]]*Acceptance criterion/ || $0 ~ /^\|[-:[:space:]|]+\|$/) next
    count++
  }
  END { print count + 0 }
')
if [ "$evidence_rows" -lt 1 ]; then
  add_problem 'section 3 has no acceptance criterion row in the evidence table'
fi

# 4. Section 2 author summary must have at least one non-field prose line
s2_prose=$(printf '%s\n' "$body" | awk '
  /^## 2\. What changed and why/ { in_s2 = 1; next }
  /^## / && in_s2 { in_s2 = 0 }
  in_s2 {
    if (/^[[:space:]]*$/) next
    if (/^\*\*(Jira|Ticket|ADR)[^*]*\*\*/) next
    count++
  }
  END { print count + 0 }
')
if [ "$s2_prose" -lt 1 ]; then
  add_problem 'section 2 "What changed and why" is missing the author summary'
fi

# Helper: extract the value after a bold field label (same line or next non-empty line before next heading/field)
extract_field() {
  pattern="$1"
  printf '%s\n' "$body" | awk -v pat="$pattern" '
    $0 ~ pat && !found {
      found = 1
      line = $0
      sub(/^.*\*\*[[:space:]]*/, "", line)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
      if (length(line) > 0) {
        print line
        exit
      }
      next
    }
    found {
      if (/^## / || /^\*\*/) exit
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", $0)
      if (length($0) > 0) {
        print $0
        exit
      }
    }
  '
}

is_bare_na() {
  val=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  case "$val" in
    "" | "n/a" | "na" | "n.v.t." | "none" | "-" | "tbd") return 0 ;;
    *) return 1 ;;
  esac
}

# 5. Size-specific evidence minimums (M and L)
if [ "$risk_size" = "M" ] || [ "$risk_size" = "L" ]; then
  edge_val=$(extract_field '^\*\*Edge cases tested')
  if is_bare_na "$edge_val"; then
    add_problem "risk ${risk_size} requires \"Edge cases tested\" (or \"n/a — <reason>\")"
  fi

  tested_val=$(extract_field '^\*\*Tested on')
  if is_bare_na "$tested_val"; then
    add_problem "risk ${risk_size} requires \"Tested on\" (device/emulator + OS, or \"n/a — <reason>\")"
  fi
fi

# 6. Risk L ADR check (when the template includes an ADR line)
if [ "$risk_size" = "L" ]; then
  if printf '%s\n' "$body" | grep -Eq '^\*\*ADR'; then
    adr_val=$(extract_field '^\*\*ADR')
    if [ -z "$adr_val" ]; then
      add_problem 'risk L requires the ADR field ("None" or link to a decision artifact)'
    fi
  fi
fi

# 7. Basic secret-leak guard (prevents committing obvious tokens/keys inside PR descriptions)
if printf '%s\n' "$raw" | grep -Eq '(AKIA[0-9A-Z]{16}|-----BEGIN ([A-Z]+ )?PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9_]{20,}|glpat-[A-Za-z0-9_-]{20,}|xox[baprs]-[A-Za-z0-9-]{10,})'; then
  add_problem 'possible secret or private key detected — replace with <REDACTED>'
fi

if [ -n "$problems" ]; then
  echo "pr-description: ${label} is not finished yet:" >&2
  printf '%b' "$problems" >&2
  exit 1
fi

exit 0
