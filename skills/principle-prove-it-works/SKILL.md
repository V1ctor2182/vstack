---
name: principle-prove-it-works
description: "Apply after completing a task, before declaring done. Verify against the real artifact (run the feature, read the actual value, inspect the diff), not a proxy, self-report, or 'it compiles.'"
disable-model-invocation: true
---

# Prove It Works

Verify every task output by checking the real thing directly. Do not infer from proxies, self-reports, or "it compiles."

**Why:** Unverified work has unknown correctness. Indirect verification (file mtimes, output freshness, agent self-reports, cached screenshots) feels cheaper than direct observation. Acting on a wrong inference costs far more than checking the source.

Check the real thing, not a proxy:
- Check process liveness directly, not indirectly through derived state
- Read the actual value, not a cached or derived representation
- When verification fails, suspect the observation method before suspecting the system
- Verify at the address the human will open. "Live" means the public address, not a local port
- Clean up after: close the tabs you opened and remove the worktrees you made. Leave the preview server running until told

## Record a video when a person must accept it

You judge when a change needs a person to review or accept it. When it does, record a video of the real behavior and attach it where they review, not only screenshots. This is not limited to UI: a CLI flow, an agent run, a game, or a long animation counts too. Signs that it needs one: the result is judged by watching it rather than by a number or a test, the change alters an interaction, or a still image cannot show it (timing, motion, a multi-step flow). Skip it when a test or the diff proves the whole change.

- Drive the real app through the repo's control skill and record that run: Playwright's `recordVideo`, `xcrun simctl io booted recordVideo` for the iOS Simulator, or `screencapture -v` on macOS.
- Keep it to one flow from start to the end state the person waits for, 30 to 90 seconds.
- Send the video file with the reply that asks for review, and link or embed it in the PR body. Say in one line what it shows and what to watch for.

## Script the check when you can

The strongest proof is a deterministic script that re-runs the same comparison, not a one-time eyeball. Write the script, run it, and keep its output as an artifact a reviewer can re-run instead of trusting your word.

Keep the artifact visible for the human. Commit it only for large or complex work where the trail has to be auditable later, like a big port or migration (the **show-me-your-work** skill).
