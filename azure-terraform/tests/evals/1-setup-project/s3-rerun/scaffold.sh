#!/bin/bash
# Builds a project that setup-project has already set up: the skill's own assets, infra folder filled in.
set -e
assets="$(dirname "$0")/../../../../skills/1-setup-project/assets"
[ -d "$assets" ] || { echo "Can't find the skill's assets at $assets" >&2; exit 1; }
cp -R "$assets/." .
mkdir -p infra
perl -pi -e 's/<infra folder>/infra/g' AGENTS.md
