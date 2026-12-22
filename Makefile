# Commands for working on the plugin. Run them from the repo root.
# Evals run every case, or one with CASE=<folder name>, e.g. make eval CASE=s1-new-project

# bash with pipefail, so a failing eval still fails when its output is also saved to a log.
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

PLUGIN := azure-terraform
EVALS  := $(PLUGIN)/tests/evals
CASE   ?= $(case)
# Results folder name: date-time, then the case run, or all.
RUN    := $(shell date +%Y-%m-%dT%H-%M-%S)-$(if $(CASE),$(CASE),all)

# Copilot reads one eval.yaml per -e. Cases sit in a folder per skill: tests/evals/<skill>/<case>/.
# No CASE means every case.
COPILOT_EVALS := $(wildcard $(EVALS)/*/$(if $(CASE),$(CASE),*)/eval.yaml)

help: ## List the commands
	@grep -E "^[a-z-]+:.*## " Makefile | sed -E "s/:.*## /\t/"

setup: ## One-time install: bats for unit tests, GitHub CLI for Copilot sign-in
	brew install bats-core gh
	gh auth login

test: ## Unit tests (bats)
	bats $(PLUGIN)/tests/unit/

eval-claude: ## Skill evals in Claude Code
	mkdir -p $(EVALS)/results/claude/$(RUN)
	cd $(PLUGIN) && claude plugin eval . $(if $(CASE),--case $(CASE)) --runs 1 --scaffold \
		--allow-tools Write Edit "Bash(git init*)" "Bash(make *)" --verbose \
		--output-dir tests/evals/results/claude/$(RUN) --keep-temp \
		2>&1 | tee tests/evals/results/claude/$(RUN)/output.log

eval-copilot: ## Skill evals in GitHub Copilot (signs in with your GitHub CLI login)
	GH_TOKEN=$$(gh auth token) npx -y @microsoft/vally-cli eval $(addprefix -e ,$(COPILOT_EVALS)) --runs 1 \
		--output-dir $(EVALS)/results/copilot --verbose \
		--workspace $(EVALS)/results/copilot/$(RUN)-projects

eval: eval-claude eval-copilot ## Skill evals in both

.PHONY: help setup test eval eval-claude eval-copilot
