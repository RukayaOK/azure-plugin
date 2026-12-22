#!/usr/bin/env bash
# Read-only Azure checks for the read-existing-azure skill. Writes the facts file itself.
# Usage:
#   read-existing-azure.sh accounts
#       List the subscriptions this terminal can see.
#   read-existing-azure.sh write <file> "<subscription>" ["<subscription>" ...]
#       Read each subscription and write the facts to <file>. With no subscriptions, records that there is no Azure yet.
# Every check is one read-only az command that outputs YAML. Each prints FOUND, NONE or COULD NOT READ.
# The habits checks need the resource-graph extension (az extension add --name resource-graph).

set -u
mode="${1:-}"

if [ "$mode" = "accounts" ]; then
  az account list --query "[].{subscription: name, tenant: tenantDisplayName, current: isDefault}" -o table
  exit $?
fi
if [ "$mode" != "write" ] || [ $# -lt 2 ]; then
  sed -n '3,7p' "$0"
  exit 1
fi
file="$2"
shift 2

# Where each read's error message goes, so the file can say why a read failed.
errors=$(mktemp)
trap 'rm -f "$errors"' EXIT

# reason: the short reason from the last error, e.g. MissingSubscriptionRegistration.
# Azure puts a code in brackets on the first line; without one, use the first line itself.
reason() {
  local why
  why=$(grep -m1 -oE '\([A-Za-z]+\)' "$errors" | tr -d '()')
  [ -z "$why" ] && why=$(head -1 "$errors" | sed 's/^ERROR: //' | cut -c1-80 | tr -d '"')
  echo "${why:-no error message}"
}

# section <name> <indent> <command...>
# Runs one read and writes its YAML under <name>: the result if it found something,
# "none" if the read worked and found nothing, "could not read (<reason>)" if the read failed.
section() {
  local name="$1" indent="$2" out status
  shift 2
  if ! out=$("$@" 2>"$errors"); then
    echo "$indent$name: \"could not read ($(reason))\""; status="COULD NOT READ"
  elif [ -z "$out" ] || [ "$out" = "[]" ] || [ "$out" = "null" ]; then
    echo "$indent$name: none"; status=NONE
  else
    echo "$indent$name:"; printf '%s\n' "$out" | sed "s/^/$indent  /"; status=FOUND
  fi
  printf '   %-15s %s\n' "$status" "$name" >&2
}

# hide_ids: replaces every ID (a GUID) with <hidden-XXXX>, keeping only its last 4 characters.
# That is enough to tell two IDs apart and match them with `az account list`, without showing the ID.
hide_ids() {
  sed -E 's/[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{8}([0-9a-fA-F]{4})/<hidden-\1>/g'
}

# Reads that need more than one az call.
roles() {
  local me
  me=$(az ad signed-in-user show --query id -o tsv) || return 1
  az role assignment list --assignee "$me" --all --include-groups --include-inherited \
    --query "[].{role: roleDefinitionName, scope: scope}" -o yaml
}
graph() {
  local id
  id=$(az account show --subscription "$sub" --query id -o tsv) || return 1
  az graph query --subscriptions "$id" --first 1000 -q "$1" --query "data" -o yaml
}

# can_read <subscription>: the sign-in check. Fails if not signed in, the name is wrong, or there's no Reader role.
can_read() { az account show --subscription "$1" >/dev/null 2>&1; }

# Stop if a picked name belongs to more than one subscription: az could read the wrong one.
for sub in "$@"; do
  count=$(az account list --query "length([?name=='$sub'])" -o tsv 2>/dev/null)
  if [ "${count:-0}" -gt 1 ]; then
    echo "Stopped: $count subscriptions are named \"$sub\". Rename one in the Azure portal so each name is unique, then rerun." >&2
    exit 1
  fi
done

# The estate: none (no subscriptions given), existing (at least one can be read) or could not read.
estate=none
[ $# -gt 0 ] && estate="could not read"
for sub in "$@"; do can_read "$sub" && estate=existing; done

# Every subscription failed: keep the last good file, if there is one. On a first run, write it so the file records the failure.
if [ "$estate" = "could not read" ] && [ -e "$file" ]; then
  echo "Stopped: could not read any subscription (not signed in, wrong name, or no Reader role). Kept the last $file as it was." >&2
  echo "Fix: run az login, then rerun." >&2
  exit 1
fi

has_graph=yes
az extension show --name resource-graph >/dev/null 2>&1 || has_graph=no

{
  echo "# What the read-existing-azure skill found in Azure. Written by read-existing-azure.sh: rerun it to refresh."
  echo "# \"none\" means the read worked and there are none. \"could not read\" means the read failed, with the reason in brackets. IDs show only their last 4 characters, as <hidden-XXXX>."
  echo "read_on: $(date +%Y-%m-%d)"
  echo "estate: $estate"
  [ $# -gt 0 ] && echo "subscriptions:"

  for sub in "$@"; do
    echo "== $sub" >&2
    echo "  - name: \"$sub\""
    if ! can_read "$sub"; then
      echo "    sign_in: \"could not read (not signed in, wrong name, or no Reader role)\""
      echo "   COULD NOT READ  sign-in (not signed in, wrong name, or no Reader role)" >&2
      continue
    fi

    echo "    id: \"$(az account show --subscription "$sub" --query id -o tsv)\""
    section tenant "    " az account show --subscription "$sub" --query tenantDisplayName -o tsv
    section management_groups "    " az account management-group entities list \
      --query "[?type=='/subscriptions' && displayName=='$sub'].parentDisplayNameChain | [0]" -o yaml
    section policies "    " az policy assignment list --subscription "$sub" --disable-scope-strict-match \
      --query "[].{name: displayName, assigned_at: scope, enforcement: enforcementMode, settings: parameters}" -o yaml
    section vnets "    " az network vnet list --subscription "$sub" \
      --query "[].{name: name, resource_group: resourceGroup}" -o yaml
    section private_dns_zones "    " az network private-dns zone list --subscription "$sub" \
      --query "[?starts_with(name, 'privatelink.')].{name: name, resource_group: resourceGroup}" -o yaml
    section log_analytics_workspaces "    " az monitor log-analytics workspace list --subscription "$sub" \
      --query "[].{name: name, resource_group: resourceGroup}" -o yaml

    if [ "$has_graph" = no ]; then
      echo "    habits: skipped, needs the resource-graph extension"
      echo "   SKIPPED         habits (needs the resource-graph extension)" >&2
      continue
    fi
    echo "    habits:"
    section resource_types "      " graph "Resources | summarize resources=count(), example=take_any(name) by type | order by resources desc | take 20"
    section regions "      " graph "Resources | summarize resources=count() by location | order by resources desc"
    section tags "      " graph "Resources | where isnotempty(tags) | mv-expand tags | extend tag=tostring(bag_keys(tags)[0]) | summarize resources=count() by tag | order by resources desc"
    section public_network_access "      " graph "Resources | where isnotempty(properties.publicNetworkAccess) | summarize resources=count() by setting=tostring(properties.publicNetworkAccess)"
    section minimum_tls "      " graph "Resources | where isnotempty(properties.minimumTlsVersion) | summarize resources=count() by version=tostring(properties.minimumTlsVersion)"
  done

  if [ "$estate" = existing ]; then
    echo "== your access" >&2
    section my_roles "" roles
  fi
} | hide_ids > "$file"

echo "== Wrote $file (estate: $estate)"
