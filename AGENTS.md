# azure-plugins

This repo holds Azure plugins. Today it holds one, `azure-terraform`. It writes Azure infrastructure in Terraform and stops at a plan. People apply.

## What is in this folder

| Path | What it is |
|---|---|
| `.claude-plugin/marketplace.json` | Lets Claude Code install the plugins in this folder |
| `.agents/skills/`, `.claude/skills/` | Skills for working on this repo (writing-for-agents). Not part of the plugin |
| `azure-terraform/` | The plugin |
| `azure-terraform/.claude-plugin/plugin.json` | The plugin's name and version |
| `azure-terraform/skills/` | One folder per stage, numbered in order. Each holds its SKILL.md and the assets it copies |
| `azure-terraform/tests/` | The plugin's tests: `unit/` (bats), `evals/` (one folder per scenario), and `README.md` (how to run them, and the scenarios) |
| `Makefile` | Commands for working on the plugin. `make help` lists them |
| `.claude/hooks/run-tests.sh` | Runs `make test` when Claude finishes a reply and the plugin has changed |

## How to install

From any folder that is not inside this repo:

```
claude plugin marketplace add <path to this folder>/
claude plugin install azure-terraform@azure-plugins
```

## When you change the plugin

An installed plugin is a cached copy, so edits here don't reach it on their own. Raise the version in `azure-terraform/.claude-plugin/plugin.json`, then `/plugin` > Marketplaces > Update, then start a new conversation.

After changing anything in `azure-terraform/`, run `make test` and fix any failure before you finish. After changing a skill, also run `make eval`.
