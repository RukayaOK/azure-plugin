#!/bin/bash
# Makes env.<env>.sh from env.example.sh, with the region and subscription filled in.
# The subscription ID goes only into the file. This script never prints it.
# Usage: write-env-file.sh <env> <region> "<subscription name>"
# Reads Azure only (az account list). Never overwrites an existing env file.
set -euo pipefail

env="${1:?Usage: write-env-file.sh <env> <region> \"<subscription name>\"}"
region="${2:?Give the region, e.g. uksouth}"
sub="${3:?Give the subscription name, as docs/existing-azure-environment.yaml shows it}"
file="env.$env.sh"

[ -f env.example.sh ] || { echo "Stopped: env.example.sh is missing. Run setup-project first."; exit 1; }
[ -e "$file" ] && { echo "Left as it is: $file already exists."; exit 0; }
case "$sub" in *"'"*) echo "Stopped: subscription names with ' aren't supported. Rename \"$sub\" in the Azure portal, then rerun."; exit 1 ;; esac

count=$(az account list --query "length([?name=='$sub'])" -o tsv)
[ "$count" -eq 0 ] && { echo "Stopped: no subscription named \"$sub\". Check the name, or run az login."; exit 1; }
[ "$count" -gt 1 ] && { echo "Stopped: $count subscriptions are named \"$sub\". Rename one in the Azure portal so each name is unique, then rerun."; exit 1; }
id=$(az account list --query "[?name=='$sub'].id | [0]" -o tsv)

# Fill a KEY=value line, with or without "export ", keeping the rest of the file as it is.
fill() { awk -v k="$1" -v v="$2" '
  { if (match($0, "^(export )?" k "=")) { print substr($0, 1, RLENGTH) v } else print }' "$file" > "$file.tmp" && mv "$file.tmp" "$file"; }

cp env.example.sh "$file"
fill LOCATION "$region"
fill ARM_SUBSCRIPTION_ID "$id"

for key in LOCATION ARM_SUBSCRIPTION_ID; do
  grep -Eq "^(export )?$key=" "$file" || echo "Note: env.example.sh has no $key line, so $file doesn't set it."
done
echo "Wrote $file for $env in $region, using subscription \"$sub\"."
