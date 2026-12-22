# azure-plugins

Plugins that help AI coding agents build Azure infrastructure with Terraform. The agent writes the code and stops at a plan. People apply.

## Plugins

| Plugin | What it does | Status |
|---|---|---|
| `azure-terraform` | Takes a project from an empty repo to a reviewed Terraform plan, one stage at a time | In progress |

## Stages

Each stage is a skill. They are built and tested one at a time.

| # | Stage | What it does | Status |
|---|---|---|---|
| 1 | setup-project | Adds the Makefile, example env file, infra folder, `docs/design.md` and agent settings to a repo | Done |
| 2 | read-existing-azure | Reads what already exists in Azure, read only, into `docs/existing-azure-environment.yaml` | Done |
| 3 | requirements | Asks what the project needs, in plain words, including environments and regions. Makes the `env.<env>.sh` files | Next |
| 4 | design | Chooses the Azure services and how they fit together | Planned |
| 5 | write-tests | Writes tests for the design before any code | Planned |
| 6 | build | Writes the Terraform until the tests pass | Planned |
| 7 | test | Lint, security scan and review | Planned |
| 8 | plan | Makes the Terraform plan and hands it to a person to apply | Planned |

## Needs

- Terraform and `make`.
- The Azure CLI (`az`), signed in with `az login`.
- For the habits part of read-existing-azure: `az extension add --name resource-graph`. Without it, that part is skipped.

## Install (Claude Code)

In Claude Code:

```
/plugin marketplace add <path to this repo>/
/plugin install azure-terraform@azure-plugins
```

Then, in the repo you want to set up, run `/azure-terraform:setup-project`.

To pick up a newer version: `/plugin`, then Marketplaces, azure-plugins, Update. Start a new conversation afterwards.

## Safety

- Agents never run apply or destroy. They stop at a plan. A hook blocks those commands.
- Subscription and tenant IDs live only in local `env.<env>.sh` files, which are never committed. Files the plugin writes show only the last 4 characters of an ID.

## Working on this repo

Raise the version in `azure-terraform/.claude-plugin/plugin.json` after every change. Claude Code only picks up a change when the number goes up.

## Tests

One-time setup: `make setup`

| Command | What it runs |
|---|---|
| `make test` | Unit tests. Also run by Claude after each change, and by GitHub on push |
| `make eval` | Skill evals in Claude Code and Copilot. Add `case=<folder>` for one |
| `make help` | Every command |

The tiers, scenarios and manual checks are in [azure-terraform/tests/README.md](azure-terraform/tests/README.md).

**To look at what that run built: **

1. Open `output.log` in the run's folder in `tests/evals/results/claude/`. Find the `kept temp:` line just above the failed scenario's result, and copy its path.
2. The project sits in `sealed/home/cwd` inside that path. The eval tool locks `sealed`, so unlock it with the command the tool prints:

   ```
   chmod 700 <path> <path>/sealed
   ```

3. Open the project: `code <path>/sealed/home/cwd`

`report.html` in the same folder shows which check failed and why. Don't run git inside the kept folder.