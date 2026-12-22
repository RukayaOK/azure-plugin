#!/bin/bash
# Builds the existing project before the run: its own AGENTS.md, .gitignore and terraform/ folder.
set -e
printf '# My app\n\nOur team rules: keep changes small.\n' > AGENTS.md
printf 'node_modules/\n' > .gitignore
mkdir -p terraform
printf 'terraform {}\n' > terraform/main.tf