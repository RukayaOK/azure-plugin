---
name: read-existing-azure
description: Read what already exists in Azure, read only, and record the facts for the later stages. Use when starting Azure work on a project, or when asked what exists in Azure.
---

# Read existing Azure

## What it does
Reads what already exists in the subscriptions the user picks, and writes the facts to `docs/existing-azure-environment.yaml`. It decides nothing. [scripts/read-existing-azure.sh](scripts/read-existing-azure.sh) does every read and writes the file, and every read only reads.

## Needs
`docs/` exists (setup-project creates it).

## Steps

Use names on screen, never IDs. Say "the signed-in user" instead of the account's email.

1. **Ask which subscriptions to read.** Run `scripts/read-existing-azure.sh accounts` and show the list as it prints, without guessing what each subscription is for. Then ask with a multi-select question: one option per tenant, "All in <tenant>", with the current tenant first and recommended, plus "None (no Azure yet)". The user can type names instead, separated by commas.
   Done when the user has picked tenants, None, or named subscriptions.
2. **Read them and write the file.** Run `scripts/read-existing-azure.sh write docs/existing-azure-environment.yaml "<subscription>" ...` with each subscription as its own quoted argument. "All in <tenant>" means every name in that tenant from the `accounts` list. None means no subscriptions.
   If it stops because two subscriptions share a name, tell the user which name, and stop.
   If it stops because it could not read any subscription, the last file is kept: give the fix it prints, and stop.
   Done when the script prints "Wrote".
3. **Report.** Tell the user where the file is. For a sign-in COULD NOT READ, give the fix: `az login`, or the Reader role on that subscription. For any other COULD NOT READ, give the reason the file shows in brackets, and don't guess a fix. For habits SKIPPED, give `az extension add --name resource-graph`. After a fix, rerun step 2.
   Done when the user has the file path, and the fix or reason for each COULD NOT READ or SKIPPED item.
