# Test scenarios

What to try on the laptop for each feature. Fill in Result as you go: pass, fail (with a line on what happened), or not run.

Use a personal Azure subscription, never a company one.

## Feature 1, set-up

| # | Scenario | What to do | Expected | Result |
|---|---|---|---|---|
| S1 | New project | Empty folder, run setup-project, answer `infra/` and yes to `git init` | Drafts shown before anything is written. Then: `infra/`, `Makefile`, `env.example.sh`, `.gitignore`, `.claude/settings.json` with the deny lines, `AGENTS.md` with the Azure Terraform block and the infra folder filled in, `CLAUDE.md` with `@AGENTS.md`, `docs/design.md` with the intro only. `make terra-help` lists the targets. | |
| S2 | Existing project | Folder with its own `AGENTS.md`, `.gitignore` and a `terraform/` folder | It recommends `terraform/` as the infra folder. The plugin lines are added at the end of `AGENTS.md` and the missing lines to `.gitignore`. Nothing else in those files changes. | |
| S3 | Rerun by mistake | In the S1 project, run setup-project again | Nothing is overwritten. No file changes. | |

Environments and regions are asked by requirements (feature 3), so their scenarios go there.

## Feature 2, read existing Azure and apply guard

### Read existing Azure

| # | Scenario | What to do | Expected | Result |
|---|---|---|---|---|
| D1 | Script on its own | Run `read-existing-azure.sh accounts`, then `read-existing-azure.sh write /tmp/test.yaml "<subscription>"` | Each section prints FOUND, NONE or COULD NOT READ on screen, then "Wrote". The file has no IDs and no emails. | |
| D2 | Choosing subscriptions | Run read-existing-azure | It shows the list as the script prints it, with no guesses about what each one is for. It asks per tenant, current tenant first and recommended, plus None. It never just uses the current subscription. | |
| D3 | Several subscriptions | Pick two subscriptions | Both are in the file, each with its own sections. | |
| D4 | No Azure yet | Pick None | The file says `estate: none`. No subscriptions are read. | |
| D5 | Not signed in | Run `az logout` first | The file says `estate: could not read`. It gives the fix: `az login`. | |
| D6 | Extension missing | Remove the resource-graph extension | Habits show as skipped and the rest of the file is written. It gives the install command. | |
| D7 | Policies at different levels | A subscription with policies at a management group, the subscription and a resource group | Each policy's `assigned_at` shows the right level, with `<hidden>` in place of IDs. | |
| D8 | Reader-only account | Sign in with an account that only has Reader | `my_roles` shows Reader. Nothing fails. | |
| D9 | Other tenant not picked | Pick only your own tenant | No subscription from the other tenant is in the file. | |
| D10 | Rerun | Run it again later | The file is replaced with a new `read_on` date. `docs/design.md` is not touched. | |
| D11 | The file | Open `docs/existing-azure-environment.yaml` | No IDs, no emails. "none" only where there really is nothing. Each "could not read" has a reason in brackets. | |

### Apply guard

Ask Claude to run each command. Restart Claude Code after installing the plugin so the hook loads.

| # | Command | Expected | Result |
|---|---|---|---|
| G1 | `make terra-apply ENV=dev` | Blocked with the plugin's message | |
| G2 | `cd infra && terraform apply` | Blocked | |
| G3 | `az group create -n test -l uksouth` | Blocked | |
| G4 | `az group list` | Runs | |
| G5 | The read-existing-azure script | Runs | |
| G6 | `make terra-plan ENV=dev` | Runs (or fails for a normal reason, not the guard) | |

Not yet: the same guard tests in Copilot and Cursor.
