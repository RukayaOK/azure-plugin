---
name: set-up
description: Set up the azure-terraform starter files in a repo. Use for a new project, or when starter files are missing.
---

# Set up an Azure project

Idempotent: a rerun adds only what is missing.

## Starter files
The [assets/](assets/) folder mirrors the project. Each file goes to the same path at the repo root, except `infra/`, which becomes the **infra folder** chosen in step 2: the one folder that holds Terraform. The **plugin lines** are the contents of `assets/AGENTS.md`.

| Starter file | If it already exists in the project |
|---|---|
| `infra/` | Leave it |
| `Makefile` | Add the missing `terra-` targets and the `TERRAFORM_PATH` line |
| `env.example.sh` | Leave it |
| `.gitignore` | Add the missing lines |
| `.claude/settings.json` | Add the missing allow and deny lines |
| `AGENTS.md` | Add the plugin lines at the end if they are missing |
| `CLAUDE.md` | Add the line `@AGENTS.md` if it is missing |

## Steps

1. **See what the project has.** Check each table row, any existing Terraform folder, Git status, the infra folder in `AGENTS.md`, and any `env.<env>.sh` files.
   Done when every row is marked create, merge or leave, and the Git status, infra folder and existing environments are known.
2. **Ask in one question** for whatever the project lacks:
   - infra folder: recommend an existing Terraform folder, else `infra/`
   - environments: recommend `dev`
   - `git init`, if not a Git repository

   Done when each bullet has an answer, from the project or the user.
3. **Show what you will write**: new files, and the lines added to existing ones. If the user declines, stop.
   Done when the user approves.
4. **Create or merge each file** per the table. Run `git init` if agreed. Set `TERRAFORM_PATH` to the infra folder, and write it into `AGENTS.md`: later skills read it there. Writing `.claude/settings.json` triggers an approval prompt; that is expected.
   Done when every row is created, merged or left as marked in step 1, existing files changed only by the agreed lines, and the `<infra folder>` placeholder in `AGENTS.md` filled in.
5. **Make the env files.** Copy `env.example.sh` to `env.<env>.sh` at the root for each environment without one. Leave the values; later stages fill them.
   Done when each environment has its file.
6. **Run `make terra-help`.**
   Done when it lists the targets.
