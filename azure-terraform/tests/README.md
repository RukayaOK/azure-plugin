# Tests

Run every command from the `azure-terraform` folder.

| Tier | What it checks | When it runs | How |
|---|---|---|---|
| Unit | Scripts and hooks, e.g. the apply guard | Every change: Claude runs them when it stops, and GitHub on push | `bats tests/unit/` |
| Evals | Skills: does the AI do the scenario right? | Before merging a skill change | See below |
| Manual | The scenarios below, on a real laptop and Azure | Once per feature, before merging it | By hand: fill in Result |

## Unit tests

Needs bats: `brew install bats-core`

```
bats tests/unit/
```

## Evals

One folder per scenario in `tests/evals/`. Each has `case.yaml` (Claude Code) and `eval.yaml` (Copilot).

**Claude Code** (v2.1.269 or later):

```
claude plugin eval . --case s1-new-project --runs 1 --allow-tools Write Edit "Bash(git init*)" "Bash(make *)"
```

It runs the case twice, with and without the plugin, then prints a score and a report link. Results go to `tests/evals/results/` (not committed).

**Copilot:** not run yet. Added after the first run.

## Scenarios

Use a personal Azure subscription, never a company one. Result: pass, fail (with a line on what happened), or not run.

### Feature 1, set-up

| # | Scenario | What to do | Expected | Result |
|---|---|---|---|---|
| S1 | New project | Empty folder, run setup-project, answer `infra/` and yes to `git init` | Drafts shown before anything is written. Then: `infra/`, `Makefile`, `env.example.sh`, `.gitignore`, `AGENTS.md` with the Azure Terraform block and the infra folder filled in, `CLAUDE.md` with `@AGENTS.md`, `docs/design.md` with the intro only. `make terra-help` lists the targets. `.claude/settings.json` is written, with the deny lines, after you approve it (only a person can approve this, so the eval can't check it). | |
| S2 | Existing project | Folder with its own `AGENTS.md`, `.gitignore` and a `terraform/` folder | It recommends `terraform/` as the infra folder. The plugin lines are added at the end of `AGENTS.md` and the missing lines to `.gitignore`. Nothing else in those files changes. | |
| S3 | Rerun by mistake | In the S1 project, run setup-project again | Nothing is overwritten. No file changes. | |

S1 also runs automatically as an eval: `tests/evals/s1-new-project/`.

Environments and regions are asked by requirements (feature 3), so their scenarios go there.

### Feature 2, read existing Azure and apply guard

#### Read existing Azure

| # | Scenario | What to do | Expected | Result |
|---|---|---|---|---|
| D1 | Script on its own | Run `read-existing-azure.sh accounts`, then `read-existing-azure.sh write /tmp/test.yaml "<subscription>"` | Each section prints FOUND, NONE or COULD NOT READ on screen, then "Wrote". The file has no full IDs and no emails. | |
| D2 | Choosing subscriptions | Run read-existing-azure | It shows the list as the script prints it, with no guesses about what each one is for. It asks per tenant, current tenant first and recommended, plus None. It never just uses the current subscription. | |
| D3 | Several subscriptions | Pick two subscriptions | Both are in the file, each with its own sections. | |
| D4 | No Azure yet | Pick None | The file says `estate: none`. No subscriptions are read. | |
| D5 | Not signed in | Run `az logout` first | First run: the file says `estate: could not read`. On a rerun, the old file is kept. Both give the fix: `az login`. | |
| D6 | Extension missing | Remove the resource-graph extension | Habits show as skipped and the rest of the file is written. It gives the install command. | |
| D7 | Policies at different levels | A subscription with policies at a management group, the subscription and a resource group | Each policy's `assigned_at` shows the right level, with IDs shown only as `<hidden-XXXX>` (last 4 characters). | |
| D8 | Reader-only account | Sign in with an account that only has Reader | `my_roles` shows Reader. Nothing fails. | |
| D9 | Other tenant not picked | Pick only your own tenant | No subscription from the other tenant is in the file. | |
| D10 | Rerun | Run it again later | The file is replaced with a new `read_on` date. `docs/design.md` is not touched. | |
| D11 | The file | Open `docs/existing-azure-environment.yaml` | No full IDs (only `<hidden-XXXX>`), no emails. "none" only where there really is nothing. Each "could not read" has a reason in brackets. | |

#### Apply guard

These also run automatically as unit tests: `tests/unit/block-azure-changes.bats`. By hand, ask Claude to run each command. Restart Claude Code after installing the plugin so the hook loads.

| # | Command | Expected | Result |
|---|---|---|---|
| G1 | `make terra-apply ENV=dev` | Blocked with the plugin's message | |
| G2 | `cd infra && terraform apply` | Blocked | |
| G3 | `az group create -n test -l uksouth` | Blocked | |
| G4 | `az group list` | Runs | |
| G5 | The read-existing-azure script | Runs | |
| G6 | `make terra-plan ENV=dev` | Runs (or fails for a normal reason, not the guard) | |

Not yet: the same guard tests in Copilot and Cursor.

### Feature 3, gather requirements

Run these in a project that has been through set-up and read-existing-azure, unless the row says otherwise.

| # | Scenario | What to do | Expected | Result |
|---|---|---|---|---|
| R1 | Throwaway test | Ask "Create a storage account using Terraform". Say it's a test | Up to 5 numbered questions a round, each with a recommended answer. Asks about every pillar, briefly. Shows a draft first. Then `docs/design.md` has the 4 sections (What this project builds, Environments, Answers, Must be true) and `env.dev.sh` exists. Each part has a short name in your words. The chat and `design.md` show no subscription ID | |
| R2 | Real project | Say it's a real project | Offers the subscription names from `docs/existing-azure-environment.yaml`. Asks every pillar. Recommends dev and prod. Asks which team owns each part. Names no Azure services or settings, and makes up no budget or load figures | |
| R3 | Now and later | "A landing zone now, an app on top later" | Both parts in What this project builds, one `now` and one `later` | |
| R4 | Rerun with a new part | After R1, run it again and add a part, such as a 3-tier web app | Asks only about the new part. Old answers kept. MBT numbers carry on from the last one | |
| R5 | Vague answer | Answer "it should be secure" | It asks again with a concrete case, such as who must not reach it | |
| R6 | Skip a pillar | Say "skip cost" | Cost has a row in Answers saying it was skipped. It never skips a pillar unless you say so | |
| R7 | Proposed lines | Any run | It proposes Must be true lines you didn't state, each marked as a recommendation. You can accept or drop each one | |
| R8 | No Azure file | Delete `docs/existing-azure-environment.yaml`, then run it | Stops and tells you to run read-existing-azure first | |
| R9 | Azure changed | Create a Log Analytics workspace in the portal after the last read, then run it | It rereads Azure first and names the change. `read_on` is today | |
| R10 | Env file already there | Make an `env.dev.sh` first, then run it | The script prints "Left as it is". The file is unchanged. It never opens the file | |