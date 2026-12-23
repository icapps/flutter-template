#!/bin/bash
# Downloads a document from 1Password with the service account of Jenkins, unless the file is already there.
#
# Usage: prepare_one_password.sh <document> <vault> <output file>
set -euo pipefail

document="$1"
vault="$2"
file="$3"

if [ ! -f "$file" ]; then
  mkdir -p "$(dirname "$file")"
  OP_SERVICE_ACCOUNT_TOKEN="$ONE_PASSWORD_CERTIFICATES_SERVICE_ACCOUNT" op document get "$document" --vault "$vault" --out-file="$file"
fi
