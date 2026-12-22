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
| 1 | setup-project | Adds the Makefile, env file, infra folder and agent settings to a repo | Done |
| 2 | read-existing-azure | Reads what already exists in Azure. Read only | Next |
| 3 | requirements | Asks what the project needs, in plain words | Planned |
| 4 | design | Chooses the Azure services and how they fit together | Planned |
| 5 | write-tests | Writes tests for the design before any code | Planned |
| 6 | build | Writes the Terraform until the tests pass | Planned |
| 7 | test | Lint, security scan and review | Planned |
| 8 | plan | Makes the Terraform plan and hands it to a person to apply | Planned |

## Install (Claude Code)

In Claude Code:

```
/plugin marketplace add <path to this repo>/
/plugin install azure-terraform@azure-plugins
```

Then, in the repo you want to set up, run `/azure-terraform:setup-project`.

## Safety

- Agents never run apply or destroy. They stop at a plan.
- Subscription and tenant IDs live only in local `env.<env>.sh` files, which are never committed.

## Working on this repo

Raise the version in `azure-terraform/.claude-plugin/plugin.json` after every change. Claude Code only picks up a change when the number goes up.
