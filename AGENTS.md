# azure-plugins

This repo holds Azure plugins. Today it holds one, `azure-terraform`. It writes Azure infrastructure in Terraform and stops at a plan. People apply.

## What is in this folder

| Path | What it is |
|---|---|
| `.claude-plugin/marketplace.json` | Lets Claude Code install the plugins in this folder |
| `azure-terraform/` | The plugin |
| `azure-terraform/.claude-plugin/plugin.json` | The plugin's name and version |

## How to install

From any folder that is not inside this repo:

```
claude plugin marketplace add <path to this folder>/
claude plugin install azure-terraform@azure-plugins
```

## When you change the plugin

Raise the version in `azure-terraform/.claude-plugin/plugin.json`. Claude Code keeps a copy of each version, and it only picks up a change when the number goes up.
