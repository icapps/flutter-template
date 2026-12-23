#!/bin/bash
# Installs fvm, the Flutter version of .fvmrc, and the packages.
set -e
cd "$(dirname "$0")/.."

if command -v fvm > /dev/null; then
  echo "fvm is already installed"
elif command -v flutter > /dev/null; then
  flutter pub global activate fvm
else
  dart pub global activate fvm
fi

fvm --version
fvm install --skip-pub-get
fvm use --skip-pub-get --force
fvm flutter pub get
