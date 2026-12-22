# One file per environment: copy to env.<env>.sh, e.g. env.dev.sh. Never committed.
# The environment name comes from the file name. Run with: make terra-<target> ENV=<env>
# Plain KEY=value lines: no quotes, no export.
# Comments go on their own line: make keeps spaces before an inline # as part of the value.
# Nothing here is needed on day one. Each value is filled in when a step finds or decides it.
# The stack is not set here. Pick it per run: make terra-<target> STACK=<stack>. With one stack, it's picked for you.

# Default region for a run, same name as the stack's vars/ folder, e.g. uksouth.
# The design step chooses it. For another region, run with: make terra-<target> LOCATION=<region>
LOCATION=<location>

# Subscription the workload deploys into. read-existing-azure lists the subscriptions; you put its ID here.
# az account show must match it.
ARM_SUBSCRIPTION_ID=<workload subscription id>
# Subscriptions the platform look-ups read from (subscription var column in the plugin's knowledge/azure/patterns/platform/README.md). Read only.
# If everything is in one subscription, use the same ID in all three.
ARM_CONNECTIVITY_SUBSCRIPTION_ID=<connectivity subscription id>
ARM_MANAGEMENT_SUBSCRIPTION_ID=<management subscription id>

# Remote state (memory/azure-decisions.yaml "state"). Set LOCAL=true only for throwaway local testing.
LOCAL=false
ARM_BACKEND_SUBSCRIPTION_ID=<state subscription id>
BACKEND_RESOURCE_GROUP=<state resource group>
BACKEND_STORAGE_ACCOUNT=<state storage account>
# Container for workload stacks, e.g. tfstate-workloads
BACKEND_CONTAINER=<state container>
# Prefix for the state key: <area>/ plus a slash, e.g. workload/ or shared/<name>/
BACKEND_KEY_PREFIX=<workload>/
