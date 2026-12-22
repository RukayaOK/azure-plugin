---
name: gather-requirements
description: Grill the user on what the project must do, then record the decisions in docs/design.md and make the env files. Use after read-existing-azure, when the project gains a new part, or when asked what a project needs.
---

# Gather requirements

## What it does
Grills the user until every decision this stage owns is settled, then writes them into `docs/design.md` and makes one `env.<env>.sh` per environment. Rerun it when the project gains a part: it asks only about what is new.

## Needs
`docs/design.md` and `env.example.sh` (setup-project creates them). `docs/existing-azure-environment.yaml` (read-existing-azure writes it).

## Steps

Use names on screen, never IDs.

1. **Read what is already known.** Read `docs/existing-azure-environment.yaml` and `docs/design.md`. List the `env.*.sh` file names (`ls env.*.sh`); never open one: it holds IDs.
   - If `docs/design.md` or `env.example.sh` is missing, stop and tell the user to run setup-project first.
   - If `docs/existing-azure-environment.yaml` is missing, stop and tell the user to run read-existing-azure first.
   - Reread Azure for the same subscriptions the file lists: run `../2-read-existing-azure/scripts/read-existing-azure.sh write docs/existing-azure-environment.yaml "<subscription>" ...`. Tell the user anything that changed since the last read. If it stops because it could not read any subscription, the last file is kept: give the fix it prints, and stop. If the file says `estate: none`, there is nothing to reread: carry on.
   Done when the Azure file has just been reread, or says `estate: none`, and you know which decisions are already recorded and which are open.
2. **Grill the user in rounds.** Ask from [references/questions.md](references/questions.md), section by section, following its rules. First take what the user's request already answers.
   - Each round, ask up to 5 questions that don't depend on another open question. Number each one, give your recommended answer, and word it so "yes" accepts the recommendation.
   - Ask in plain chat text, never in a question form, so it works the same in every tool.
   - Never ask for a fact you can read.
   - After each round, work out which questions are now open, and ask the next round.
   - On a rerun, ask the project rows for the new part only. Then for each pillar, ask whether the new part changes the answer, recommended no. A changed answer gets a new row in Answers, naming the part.

   Done when every row in questions.md has an answer or a skip the user chose, and the user says your summary is right.
3. **Show the draft.** Show the sections you will write in `docs/design.md`, and the env files you will make. For an existing section, show only the lines that change.
   - **What this project builds:** a table of each part, when (`now` or `later`), and which team owns it. Give each part a short name in the user's words: design uses it in every diagram. Also list the parts another team owns that this repo connects to: this repo never changes those. Then one line: test or real project.
   - **Environments:** a table of environment, regions, and subscription name.
   - **Answers:** a table with one row per answer: the question, the answer in the user's words, and whether it is theirs or your recommendation they accepted. A skipped pillar gets a row too.
   - **Must be true:** a table of ID, line, kind, and the answers it comes from.
     - IDs run MBT-01, MBT-02 and so on. A rerun carries on from the last one and never reuses one.
     - Each line is a plain business sentence someone could check, with no Azure service or setting in it.
     - Kind is `people`, or one pillar: `reliability`, `security`, `cost`, `performance` or `operations`.
     - Propose lines the user didn't state but the project clearly needs, such as surviving a data centre failure for a real project. Mark each as your recommendation, for the user to accept or drop.

   If the user declines, go back to step 2.
   Done when the user approves.
4. **Write.** Add or update the four sections in `docs/design.md`. For each environment, run `scripts/write-env-file.sh <env> <first region> "<subscription name>"`. It never replaces an existing env file.
   Done when `docs/design.md` has the four sections and the script printed "Wrote" or "Left as it is" for each environment.
5. **Report.** Tell the user what was written. Each env file still has placeholder lines, such as the state backend: tell the user to fill those in themselves, because they can hold IDs.
   Done when the user has the file names and knows which env lines are theirs to fill in.

<!-- Rounds with a recommended answer for each question: idea from Matt Pocock's grilling skill (github.com/mattpocock/skills, MIT). Written fresh here. -->
