## Azure Terraform

- Infra folder: `<infra folder>`
- Run Terraform through the Makefile. `make terra-help` lists the targets.
- AI agents stop at a plan. People run apply.
- Subscription and tenant IDs live only in `env.<env>.sh`. Everywhere else, including chat, refer to them by variable name.
