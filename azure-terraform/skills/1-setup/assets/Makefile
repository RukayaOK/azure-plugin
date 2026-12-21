# Templates revision, from the azure-terraform plugin. A higher number in the plugin means these copies are behind.
TEMPLATE_REV := 9

# Runs from the repo root. Terraform lives in TERRAFORM_PATH, set at set-up to the infra folder.
# Every target starts with terra- so this file merges into an app's Makefile.
TERRAFORM_PATH ?= infra

# Values come from one file per environment: env.<env>.sh (copy env.example.sh).
# Pick the environment with ENV, e.g. make terra-plan ENV=dev. With only one env file, it's picked for you.
ENV_FILES := $(filter-out env.example.sh,$(wildcard env.*.sh))
ifeq ($(origin ENV),undefined)
  ifeq ($(words $(ENV_FILES)),1)
    ENV := $(patsubst env.%.sh,%,$(ENV_FILES))
  endif
endif
ENV_FILE = env.$(ENV).sh
ifneq ($(ENV),)
  -include $(ENV_FILE)
endif
# The environment name comes from the file name, so the two can't disagree.
ENVIRONMENT := $(ENV)
# The stack is picked per run: make terra-plan STACK=01-storage. With only one stack folder, it's picked for you.
STACK_DIRS := $(patsubst $(TERRAFORM_PATH)/stacks/%/,%,$(wildcard $(TERRAFORM_PATH)/stacks/*/))
ifeq ($(strip $(STACK)),)
  ifeq ($(words $(STACK_DIRS)),1)
    STACK := $(STACK_DIRS)
  endif
endif
export

STACK_DIR   = $(TERRAFORM_PATH)/stacks/$(STACK)
VAR_FILES   = -var-file=vars/globals.tfvars -var-file=vars/$(LOCATION)/$(ENVIRONMENT).tfvars
PLAN_FILE   = plans/$(LOCATION)-$(ENVIRONMENT).tfplan
# A readable copy of the saved plan, written next to it by make plan.
PLAN_TEXT   = plans/$(LOCATION)-$(ENVIRONMENT).txt
STATE_KEY   = $(BACKEND_KEY_PREFIX)$(STACK)/$(LOCATION)/$(ENVIRONMENT).tfstate
SCAN_DIRS   = $(wildcard $(TERRAFORM_PATH)/stacks $(TERRAFORM_PATH)/modules)
# Platforms recorded in the stack's .terraform.lock.hcl: Apple Silicon Mac, Intel Mac, Linux pipelines.
LOCK_PLATFORMS ?= darwin_arm64 darwin_amd64 linux_amd64

# Lists every delete and replace in the saved plan, so they're never buried in the output.
define PLAN_RISKS
terraform -chdir=$(STACK_DIR) show -json $(PLAN_FILE) | jq -r '[.resource_changes[]? | select(.change.actions | index("delete"))] as $$d | if ($$d | length) == 0 then "Deletes or replaces: none" else "Deletes or replaces: \($$d | length). Check each one.", ($$d[] | "  \(if (.change.actions | index("create")) then "REPLACE" else "DELETE " end)  \(.address)") end'
endef

# Platform look-ups use aliased providers (provider alias column in the plugin's knowledge/azure/patterns/platform/README.md). Their subscriptions come from the env file.
export TF_VAR_connectivity_subscription_id = $(ARM_CONNECTIVITY_SUBSCRIPTION_ID)
export TF_VAR_management_subscription_id   = $(ARM_MANAGEMENT_SUBSCRIPTION_ID)

.PHONY: terra-help terra-check terra-check-drafts terra-check-plan-policy terra-init terra-fmt terra-validate terra-validate-modules terra-test terra-prove-tests terra-lint terra-scan terra-quick-check terra-lock terra-plan terra-show terra-apply terra-destroy

terra-help: ## List targets
	@grep -hE '^terra-[a-z-]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  %-18s %s\n", $$1, $$2}'

terra-check: ## Print what a run will touch; stop on a subscription mismatch
	@test -n "$(ENV)" || { echo "Pick an environment: make terra-<target> ENV=<env>. Env files here: $(or $(ENV_FILES),none)"; exit 1; }
	@test -f $(ENV_FILE) || { echo "$(ENV_FILE) missing: cp env.example.sh $(ENV_FILE) and fill it in"; exit 1; }
	@test -n "$(STACK_DIRS)" || { echo "No stack yet. The build step makes the first one in $(TERRAFORM_PATH)/stacks/."; exit 1; }
	@test -n "$(STACK)" || { echo "Pick a stack: make terra-<target> STACK=<stack>. Stacks here: $(STACK_DIRS)"; exit 1; }
	@test -d "$(STACK_DIR)" || { echo "No stack folder $(STACK_DIR). Stacks here: $(STACK_DIRS)"; exit 1; }
	@echo "Templates:    rev $(TEMPLATE_REV)"
	@echo "Stack:        $(STACK)"
	@echo "Environment:  $(ENVIRONMENT) ($(ENV_FILE))"
	@echo "Region:       $(LOCATION)"
	@echo "Subscription: $$(az account show --query name -o tsv)"
	@if [ "$(LOCAL)" = "true" ]; then echo "State:        local (throwaway)"; \
	 else echo "State:        $(BACKEND_STORAGE_ACCOUNT)/$(BACKEND_CONTAINER)/$(STATE_KEY)"; fi
	@current=$$(az account show --query id -o tsv); \
	 if [ "$$current" != "$(ARM_SUBSCRIPTION_ID)" ]; then \
	   echo "az is on that subscription, but ARM_SUBSCRIPTION_ID in $(ENV_FILE) is a different one. Run: az account set --subscription <the name or ID in $(ENV_FILE)>"; exit 1; fi

terra-check-drafts: ## Fail while any '# check this' is left in the stack's vars
	@if grep -rn "# check this" $(STACK_DIR)/vars; then \
	   echo "Values above are still proposals. Check each one and remove its '# check this' marker."; exit 1; fi

terra-init: terra-check ## terraform init (remote state with Entra auth, or local if LOCAL=true)
ifeq ($(LOCAL),true)
	@printf 'terraform {\n  backend "local" {}\n}\n' > $(STACK_DIR)/_backend_override.tf
	terraform -chdir=$(STACK_DIR) init -reconfigure
else
	@rm -f $(STACK_DIR)/_backend_override.tf
	terraform -chdir=$(STACK_DIR) init -reconfigure \
		-backend-config="subscription_id=$(ARM_BACKEND_SUBSCRIPTION_ID)" \
		-backend-config="resource_group_name=$(BACKEND_RESOURCE_GROUP)" \
		-backend-config="storage_account_name=$(BACKEND_STORAGE_ACCOUNT)" \
		-backend-config="container_name=$(BACKEND_CONTAINER)" \
		-backend-config="key=$(STATE_KEY)" \
		-backend-config="use_azuread_auth=true"
endif

terra-fmt: ## Format all Terraform
	terraform fmt -recursive

terra-validate: ## Validate the stack (no backend; needs only STACK)
	terraform -chdir=$(STACK_DIR) init -backend=false -input=false >/dev/null
	terraform -chdir=$(STACK_DIR) validate

terra-validate-modules: ## Validate every module and every example
	@set -e; for d in $$(find $(TERRAFORM_PATH)/modules -name '*.tf' -not -path '*/.terraform/*' -exec dirname {} \; 2>/dev/null | sort -u); do \
	   echo "== $$d"; terraform -chdir=$$d init -backend=false -input=false >/dev/null; terraform -chdir=$$d validate; done

terra-test: ## terraform test (mock providers, no Azure) in every module and stack with a tests/ folder
	@found=$$(find $(TERRAFORM_PATH)/modules $(TERRAFORM_PATH)/stacks -path '*/tests/*.tftest.hcl' -not -path '*/.terraform/*' 2>/dev/null | sed 's|/tests/[^/]*$$||' | sort -u); \
	 if [ -z "$$found" ]; then echo "No tests found (<infra>/modules/<name>/tests/*.tftest.hcl or <infra>/stacks/<stack>/tests/*.tftest.hcl)"; exit 0; fi; \
	 set -e; for d in $$found; do echo "== $$d"; terraform -chdir=$$d init -backend=false -input=false >/dev/null; terraform -chdir=$$d test; done

terra-prove-tests: ## Prove the design tests bite: break each guarded setting in a throwaway copy and expect the test and its contract to fail
	@test -f $(TERRAFORM_PATH)/sensors/prove-tests-bite.sh || { echo "$(TERRAFORM_PATH)/sensors/prove-tests-bite.sh is missing. Run /azure-terraform:set-up to update the project's files."; exit 1; }
	@bash $(TERRAFORM_PATH)/sensors/prove-tests-bite.sh

terra-lint: ## TFLint (terraform recommended preset + azurerm ruleset)
	tflint --chdir=$(TERRAFORM_PATH) --init --config $(CURDIR)/$(TERRAFORM_PATH)/sensors/tflint.hcl
	tflint --chdir=$(TERRAFORM_PATH) --recursive --config $(CURDIR)/$(TERRAFORM_PATH)/sensors/tflint.hcl

terra-scan: ## Policy-as-code: Trivy and Checkov on stacks and modules
	trivy config --severity MEDIUM,HIGH,CRITICAL --exit-code 1 --skip-dirs '**/.terraform' $(TERRAFORM_PATH)
	checkov --config-file $(TERRAFORM_PATH)/sensors/checkov.yaml $(foreach d,$(SCAN_DIRS),-d $(d))

terra-quick-check: ## What the Claude Code hook runs: validate modules, the stack if one is set, and lint
	@$(MAKE) --no-print-directory terra-validate-modules
	@if [ -n "$(STACK)" ] && [ -d "$(STACK_DIR)" ]; then $(MAKE) --no-print-directory terra-validate; fi
	@$(MAKE) --no-print-directory terra-lint

terra-lock: ## Record provider hashes for Mac and Linux in the stack's lock file (run after changing providers)
	terraform -chdir=$(STACK_DIR) init -backend=false -input=false >/dev/null
	terraform -chdir=$(STACK_DIR) providers lock $(foreach p,$(LOCK_PLATFORMS),-platform=$(p))

terra-plan: terra-check-drafts terra-init ## Plan, save to stacks/<stack>/plans/<region>-<env>.tfplan, and write a readable .txt copy
	@mkdir -p $(STACK_DIR)/plans
	terraform -chdir=$(STACK_DIR) plan $(VAR_FILES) -out=$(PLAN_FILE)
	@terraform -chdir=$(STACK_DIR) show -no-color $(PLAN_FILE) > $(STACK_DIR)/$(PLAN_TEXT)
	@echo "Readable plan: $(STACK_DIR)/$(PLAN_TEXT)"
	@$(PLAN_RISKS)
	@$(MAKE) --no-print-directory terra-check-plan-policy

terra-check-plan-policy: ## Check the saved plan against the Azure policies that discover recorded. Run by plan and apply
	@test -f $(TERRAFORM_PATH)/sensors/check-plan-policy.sh || { echo "Plan policy check: $(TERRAFORM_PATH)/sensors/check-plan-policy.sh is missing. Run /azure-terraform:set-up to update the project's files."; exit 0; }
	@test -f $(STACK_DIR)/$(PLAN_FILE) || { echo "No saved plan. Run make terra-plan first."; exit 1; }
	@terraform -chdir=$(STACK_DIR) show -json $(PLAN_FILE) | bash $(TERRAFORM_PATH)/sensors/check-plan-policy.sh $(TERRAFORM_PATH)/memory/existing-azure-environment.yaml "$$(az account show --subscription '$(ARM_SUBSCRIPTION_ID)' --query name -o tsv 2>/dev/null)"

terra-show: terra-check ## Print the saved plan
	terraform -chdir=$(STACK_DIR) show $(PLAN_FILE)
	@$(PLAN_RISKS)

terra-apply: terra-check terra-check-plan-policy ## Apply the saved plan (you locally, or the pipeline). Never run by Claude. After a failed apply, run make terra-plan again first
	terraform -chdir=$(STACK_DIR) apply $(PLAN_FILE)

terra-destroy: terra-init ## Delete everything this stack created in this environment (you only). Lists it first and waits for your yes. Never run by Claude
	@echo "This deletes what stack $(STACK) created in $(ENVIRONMENT). Terraform lists it and waits for you to type yes."
	terraform -chdir=$(STACK_DIR) destroy $(VAR_FILES)
