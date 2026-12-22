# What to ask about

Ask in the user's words, never in Azure words. Each answer must be specific enough to pick a setting later. The design stage picks the settings, not this one.

Base each recommendation on the user's words and the Recommended column here. The Azure file says what exists, not what the user wants: an empty subscription means a new project, not a test.

## The project

| Ask | Why |
|---|---|
| What will this repo build now? List it in your own words. It can be anything, and any mix | The scope. Only these parts get designed and built |
| Is anything planned on top of it later? | Design leaves room for it, such as address space |
| Is it a throwaway test or a real project? | Recommend real, unless the user's request says test. A test gets one question per pillar and lighter defaults. It skips nothing |

## Environments and regions

| Ask | Recommended |
|---|---|
| Which environments? | dev and prod for a real project, dev alone for a test |
| Which region, or regions, for each environment? One environment can be in several | The region closest to the users that meets any data rule |
| Which subscription does each environment use? | Offer the names in `docs/existing-azure-environment.yaml`. One subscription to start is fine |

## People

| Ask | The answer decides |
|---|---|
| Who uses it, and what do they do with it? | What each part must let a person do |
| Who needs access to what is inside it? | Groups and roles |
| Who must not have access? | What is closed off: the internet, other teams, other environments |
| Which team owns each part this repo builds? Does another team own anything it connects to, such as the network or policies? | What this repo builds, and what it only connects to and never changes. Recommend one team owning everything, unless the user names others |

## The five pillars

From Microsoft's Well-Architected Framework: https://learn.microsoft.com/azure/well-architected/

| Pillar | Ask | The answer decides |
|---|---|---|
| Reliability | What does an hour of downtime cost? How much data could you lose: none, an hour, a day? | Zones, redundancy, backup, a second region |
| Security | How sensitive is the data? Who reaches it, and from where? Must it stay in one country? | Private or public access, sign-in, allowed regions |
| Cost | Is there a budget? No recommendation: ask for the user's figure, or "none" | Sizes, and what can be smaller or off outside production |
| Performance | How much load: users, requests or data? Steady or spiky? No recommendation: ask for the user's figure, or "none" | Sizing and scaling |
| Operations | Who must know when it breaks, and how fast? How long must logs be kept? | Alerts and who gets them, log retention |

Security is always asked. Only the user skips a pillar.

## Pushing on a vague answer

A vague answer can't pick a setting. Ask again with a concrete case:

| Vague | Ask instead |
|---|---|
| "It should be reliable" | "If it's down for an hour on a Monday morning, what happens?" |
| "It should be secure" | "Who must not be able to reach it?" |
| "Not too expensive" | "Is there a monthly figure it must stay under?" |
