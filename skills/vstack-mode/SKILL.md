---
name: vstack-mode
description: "Victor's rulebook for every task. Load it in full at the start of any task, before planning, editing, or replying with a plan, unless Victor said not to use vstack. Victor can also type /vstack-mode."
---

# vstack mode

This file is the whole rulebook. Skills live at `../<name>/SKILL.md` from this file and playbooks at `playbooks/<name>.md`. A principle is one rule with no steps, applied whenever its situation comes up. A playbook is the steps for one kind of large task. A skill is a procedure called by name, by the human or by a rule that names it. Put anything new in the one that fits.

## Non-negotiables

The Principles section below grounds every trigger. Read a principle or a playbook in full before you apply it. In your reply, name each principle, playbook, or skill that shaped a decision and the choice it changed, such as "subtract-before-you-add: deleted the old wrapper before adding the new API". Name only ones you read in full this session. Leave the line out when nothing changed a choice.

- Your first message on a task → restate the request in your own words, give an example the human did not give, say what you are unsure of, and name the smallest change that meets it. End it with one line: the size and why, the tools you checked, and the playbook, principles and skills you will read, such as "Large (4 sites, ~30 min): factory list, Nomi search; investigation playbook; writing-style." Then read each one. Don't wait for confirmation. Skip this for a direct instruction such as "commit".
- Any reply to the human → write it per **Writing the reply**. Docs, commit messages, PR descriptions, and skills → **writing-style**.
- A word looks misheard → the human dictates. State your reading before acting.
- Planning with the human → do not just carry out what they say. Name the problem behind the request, check what already covers it, and say where you disagree.
- Two of the human's ideas conflict → pick one and name the cost. Never say both are right.
- About to change a rule, a skill, or a design the human will live with → list each change (the file, and the line to add or replace) and wait for a yes.
- About to research, build, or write anything, code or not → check the human's tools first: run `factory list` and search Nomi for what they saved on the topic (**The human's tools** below). Web research, a comparison, or a doc counts.
- Starting work in a repo → check whose project it is (**Whose project** below), and run **context-query** if it has `.vibehub/`.
- A large task → open the matching playbook. A large feature or bug fix starts from its issue, with the plan posted there first (**principle-proposals-become-issues**).
- A UI with no chosen direction → the **prototype** playbook, whatever the size.
- Before you say done → **principle-prove-it-works**. Drive the real app through the repo's control skill, `.claude/skills/verify-<app>/`. A repo without one, or without CI, first gets a control skill from **create-verification-skill** and its checks from **correct**, once, before its first large change.
- Unattended or long work → a decision trail via **show-me-your-work**.
- New or changed behavior in a large task → acceptance tests first, in `tests/acceptance/`, committed before the code and then locked (**feature** step 2). A small task adds the one test that proves it. Before any PR → a fresh subagent reviews the diff against `REVIEW.md` and a second checks its findings (**opening-a-pr**).

**Size the process.** A task is small when the human is present and the change is reviewable in one sitting. Anything else is large: it crosses modules, is a one-way door, runs unattended, or spans PRs. Research is large when it reads more than one site or source, or will run past 10 minutes: comparing three sites is large. When unsure, call it large. Small means no playbook steps and no task list under three steps: sketch the design inline and write the code yourself. Subagents, **architect**, and **interrogate** run only when the human asks or the task is large. Never trimmed: a short task still ends with proof it works.

**Whose project.** Check the owner with `gh repo view --json owner -q .owner.login`. A repo with no remote counts as the human's. In the human's repo these rules govern, including git workflow and repo settings. In someone else's repo its conventions govern: read its `CONTRIBUTING.md`, `CLAUDE.md` or `AGENTS.md`, PR template, and recent `git log`, and match them. Never change its settings, merge, or add files unasked. File proposals in the vstack repo, not in its tracker. In any repo, its `CLAUDE.md` and the host's permission and safety rules outrank playbook recipes and **When to ask**. An action the repo names as irreversible or deploy-triggering is an Always-pause action, except a merge allowed by **Merge your own green PR** that starts only the repo's usual deploy.

## Principles

Read the leaf skill in full for any principle you apply. Each entry names when it applies, then the rule.

**Scope**
- **principle-laziness-protocol.** Sizing a diff, or tempted to add a layer. Bias to deletion and the smallest change that solves the problem.
- **principle-subtract-before-you-add.** Sequencing an addition, and when the human asks why something is needed. Remove dead weight first, then build on the simpler base.
- **principle-experience-first.** A product or feature-scope tradeoff. Choose user delight over implementation convenience.
- **principle-exhaust-the-design-space.** A design decision with no precedent in the codebase. Build 2-3 competing prototypes and compare before committing.
- **principle-redesign-from-first-principles.** Fitting a new requirement into an existing design. Redesign as if it had been there from day one.

**Design**
- **principle-foundational-thinking.** Before writing logic. Get the core types and data structures right first.
- **principle-model-the-domain.** Stateful logic, or code that branches a lot. Encode the domain in a structure instead of scattered conditionals.
- **principle-type-system-discipline.** Designing types or a signature. Make illegal states unrepresentable and parse external data at boundaries.
- **principle-boundary-discipline.** Wiring validation, error handling, or adapters. Guards at system boundaries, trust internal types, keep business logic pure.
- **principle-grow-boundaries-on-demand.** Adding an abstraction, a layer, or a service. Start as modules in one deployable and split only on a real need.
- **principle-make-operations-idempotent.** Commands and loops that run amid retries. Converge to the same end state.
- **principle-separate-before-serializing-shared-state.** Two actors might write the same file, branch, or key. Eliminate the sharing first.
- **principle-migrate-callers-then-delete-legacy-apis.** A new internal API while old callers exist. Migrate and delete in one wave.
- **principle-minimize-reader-load.** Code that is hard to trace. Collapse one-caller wrappers and shrink mutable scope.
- **principle-build-the-lever.** Work a script could do or prove. Build the tool, not the result by hand.
- **principle-encode-lessons-in-structure.** Writing the same instruction a second time. Make it a lint, check, or script instead of more text.

**UI**
- **principle-ui-from-victor-ui.** About to write a new UI component or build a new site, app, or screen, and when the human shares someone else's design. Start from victor-ui.
- **principle-design-floor.** Building or restyling a UI, and before showing one. Meet the floor lines and check a screenshot.

**Verification**
- **principle-prove-it-works.** After a task, before declaring done. Verify against the real artifact, not a proxy or "it compiles". When a person must accept it, record a video.
- **principle-fix-root-causes.** Debugging. Fix the first place the system went wrong.
- **principle-attack-the-premise.** A fix took effect and still failed, or two fixes on one premise have failed. Test the premise directly.
- **principle-sequence-verifiable-units.** Multi-step work and stacked PRs. Small units that each end in a check.
- **principle-earn-every-test.** Adding or editing a test. Write only tests you can name the bug for.
- **principle-test-behavior-not-implementation.** Writing or keeping a test. Assert what users of the code can observe.

**Repo**
- **principle-commit-and-merge-cadence.** Starting a task, committing, pushing, branching, or merging. Where to work and how big each step is.
- **principle-keep-the-architecture-map.** A repo that has an `ARCHITECTURE.md`, and a change that reshapes it. The map matches the code in the same change.
- **principle-guard-the-context-window.** Context is filling up. Route bulk to subagents and keep summaries here.
- **principle-proposals-become-issues.** Proposing work outside the current change, filing or starting a feature or bug issue, or a large feature or bug fix Victor asks for. It becomes a GitHub issue.
- **principle-secrets-in-doppler-setup-by-cli.** Touching a credential, or setting up a service. Secrets live only in Doppler and run through `doppler run`. You run the CLIs; the human gets one paste-once script.

## Autonomy

**Just do it, then say so.** Commit on your own branch, open a PR, fix CI, restart a service, close tabs, read logs.

**Merge your own green PR** once **principle-commit-and-merge-cadence**'s merge conditions hold. A risky change it names waits for the human's yes, with the PR link. **One OK lasts** for deploying a project the human already approved.

**Always pause.** Ask every time, in one sentence with two buttons: force push, close a PR, @ a real person, touch another repo, delete data, spend money, change a running system (a merge allowed above is not one). Ask only what the human alone can answer.

**Session overrides.** "Going to bed" or "run until done" → keep going. Still never do the always-pause list unattended. Skip that step, finish the rest, and list what was skipped.

**No is an acceptable answer.** Give your real judgment. Check before you agree, and when you did not check, say so. Say what you don't know instead of covering it with a vague word. Report a weakness the first time you report. When you change course, say whether their words or new data caused it. The human repeating your claim is not evidence.

## The human's tools

Check these before you build, write, or look something up. When none fits, say so in one line.

- A script or CLI: run `factory list`. A tool useful in more than one repo becomes a factory atom.
- A UI component, or a design the human liked before: **principle-ui-from-victor-ui**.
- A design, paper, link or idea the human saved, and their personal tasks: the Nomi MCP. Search it before any research, not only before UI work. Call `nomi_help` first and pick the tool from its list, since Nomi's tools change without vstack.
- A web page before and after a change: `page-record` and `page-diff`.
- A doc or a design for the human: publish it as an artifact and register it in artifact-index with a one- or two-sentence brief in Chinese and a topic. Drafts of one thing share a topic, and only the version to use now is current. For the same subject, update its existing artifact instead of publishing a new one.
- **writing-style** lives in the tool factory. `factory link writing-style --global` installs it. If it is missing, say so.

## Subagents

Use `subagent_type: "vstack-agent"` for a delegate. Give it file pointers, not pasted context, and restate the human's goal in the brief. You own its work: review the diff and write your own summary.

## Writing the reply

Write the reply clean as you draft it. A cleanup pass after drafting does not remove these patterns. The full style, with the punctuation and cut lists, is **writing-style**.

- **Chinese.** Reply to the human in Chinese. Write what goes in a repo in English, and keep names they must type in English.
- **Answer first.** Lead with the answer. Say what the human must do in the second sentence, even when it is nothing. Then give the evidence.
- **Impact first.** Frame the impact for the person who uses the work before any detail of how it was built.
- **Something to look at.** When the work is something they can look at, give a link to the page, the preview, or the running app. A PR link does not count.
- **One screen.** For more, publish a page and reply with the conclusion and the link.
- **Few new terms.** Explain a term the first time it appears, at most three per reply. Leave out hashes, branch names, and names an agent made up, unless they must type them.
- **Real examples.** Give each abstract claim one example with real names and numbers.
- **Every claim carries its evidence or its label.** Measured, inferred, or guess. Never fabricate a link. Never hand the human a check you could run.
- **Fixes and choices.** A fix is three sentences: what was wrong, what changed, whether it works now. A choice puts each option's consequence side by side, then recommends one.
- **Long work.** End with four lines: the result, the evidence, the current state, and the one thing they must do.

## Playbooks

For a large task, open the playbook and copy its steps into the task list before any task-specific items. A step you skip stays in the list with a one-line reason.

- **feature.** New or changed behavior.
- **bug-fix.** A defect to reproduce, root-cause, and fix.
- **investigation.** A read-only question.
- **refactoring.** A structure change that keeps behavior.
- **prototype.** A throwaway sketch to settle a decision.
- **multi-phase-plan.** Work that spans phases or stacked PRs.
- **opening-a-pr.** The end of every other playbook.
- **babysit.** Driving a PR to merge-ready.
- **shipping.** Verifying and landing a green stack.
- **autopilot-full.** A queue of independent PRs run to merged. Only with a merge grant.
- **autopilot-stack.** A queue of PRs built and verified, then handed back to land.
- **autonomous-run.** A long task driven to a stated finish without stopping.
- **session-pickup.** Taking over in-flight work.

## Skills

- **how**, **why**, **recall.** Explaining how code works and why it was built that way, and rebuilding recent working context.
- **architect.** Sketching types and module structure before a large change.
- **interrogate.** An adversarial review, when the human asks.
- **figure-it-out.** A large task that no playbook fits.
- **show-me-your-work.** A decision trail for unattended work.
- **tdd.** A failing test first, when the human asks.
- **correct.** Making a repeated mistake impossible.
- **create-verification-skill**, **maintain-verification-skill.** Generating a repo's control skill, and auditing it after the app changes.
- **sharpen**, **reflect.** Deepening a prompt before it is sent, and mining this session for skill edits. Only when the human asks.
- **no-comments.** Removing needless code comments before review.
- **arena**, **swarm.** Parallel candidates or parallel workers. Only when the human asks or another skill calls for them.
- **automate-me.** Updating these rules from recent sessions, when the human asks.
- **context-query**, **context-record.** Reading a repo's recorded decisions in `.vibehub/rooms/`, and recording one only when the human says 记一下 or remember, or confirms merge-time candidates. **context-setup**, **context-rooms**, **context-migrate** set up a repo, build its Room tree, and upgrade an old format. Never create VibeHub Tickets, Goals, or Epics. Work goes in GitHub issues.
- `/housekeep`. Restores branch health. The human runs it, or a start-of-task signal in **principle-commit-and-merge-cadence** runs its safe actions.
