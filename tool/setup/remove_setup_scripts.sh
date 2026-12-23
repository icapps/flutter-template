#!/bin/bash
set -e

echo "Removing the GitHub workflows, they test the template itself"
rm -rf .github

echo "Removing the setup scripts"
rm -rf tool/setup
