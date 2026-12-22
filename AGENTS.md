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

## How to install

From any folder that is not inside this repo:

```
claude plugin marketplace add <path to this folder>/
claude plugin install azure-terraform@azure-plugins
```

## When you change the plugin

An install from this folder loads in place: start a new session or run `/reload-plugins`. Raise the version in `azure-terraform/.claude-plugin/plugin.json` before sharing with others: installs from a copy pick up a change only when the number goes up.