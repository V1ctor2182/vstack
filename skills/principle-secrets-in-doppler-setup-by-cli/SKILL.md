---
name: principle-secrets-in-doppler-setup-by-cli
description: "Apply whenever work touches a credential, API key, or token, and whenever you set up or configure a service (a host, a database, CI, a third-party account). Secrets live only in Doppler and reach code through `doppler run`. Setup runs through CLIs you run yourself; when Victor must act, he gets one script he pastes once."
disable-model-invocation: true
---

# Secrets in Doppler, setup by CLI

Victor wants two things from setup work: no secret sitting in a file or a chat, and no afternoon spent copying values between browser tabs and a terminal.

## Secrets live in Doppler

Every credential, API key, and token lives in Doppler, one Doppler project per repo, with `dev` and `prd` configs. Code reads environment variables and runs under `doppler run -- <command>`.

- **Never write a secret to a file.** No `.env`, `.dev.vars`, `credentials.json`, or key file in a repo, committed or not. A repo may keep a `.env.example` with names and no values.
- **Never show a secret.** Not in chat, a commit, a log, a PR, a CLAUDE.md, or memory. Check that a secret exists with `doppler secrets get NAME --plain >/dev/null`, not by printing it.
- **Hosts and CI get secrets from Doppler.** Use Doppler's integration for the host (Vercel, Railway, GitHub Actions, AWS) when it has one. Otherwise store one read-only service token for one config (`doppler configs tokens create ... --plain`) as the host's only secret, and run the app under `doppler run`.
- **A new secret goes straight into Doppler.** Pipe it from the CLI that made it: `some-cli token create | doppler secrets set NAME >/dev/null`. It never passes through your context or a temp file.
- **A `.env` you find gets moved, not copied.** Load it with `doppler secrets upload <file> -p <project> -c dev`, check the app runs under `doppler run`, then ask Victor before you delete the file. A secret that was ever committed to git is exposed: tell Victor and ask before rotating it, since rotating changes a running system.

## Setup by CLI

To create, configure, connect, or deploy a service, use its CLI or API and run it yourself on Victor's Mac. Install a missing CLI with `brew`. Don't hand Victor steps you can run.

When a step needs Victor himself, such as a browser login, a token only his account can make, or an approval screen, write one script he pastes once and that runs to the end:

- `set -euo pipefail` at the top. Safe to rerun: each step checks before it acts (`gh auth status || gh auth login`, `doppler projects get app || doppler projects create app`).
- Values move between tools by pipe, never by Victor's hands. A value that only a web page shows: the script opens the page with `open <url>`, waits with one `read -rp`, then reads the clipboard with `pbpaste` straight into the next command and clears the clipboard after.
- One pause per thing only Victor can do. No "copy this, then paste it there" between steps.
- Clicks that only a web page can do come after the script as a short numbered list, each with a direct link. Never in the middle of it.
- After he runs it, check the result yourself (the CLI's status command, `doppler secrets get NAME --plain >/dev/null`) and report what works.

Bad: eight commands, a `doppler secrets set` that waits for a pasted token, then "paste the clipboard into the settings page". Good:

```bash
set -euo pipefail
command -v doppler >/dev/null || brew install dopplerhq/cli/doppler
doppler me >/dev/null 2>&1 || doppler login
doppler projects get app >/dev/null 2>&1 || doppler projects create app
open https://railway.com/account/tokens
read -rp "Create a token on the page that opened, copy it, then press Enter. "
pbpaste | doppler secrets set RAILWAY_TOKEN -p app -c prd >/dev/null
pbcopy </dev/null
echo "Done. RAILWAY_TOKEN is in Doppler (app/prd)."
```

This is [Build the Lever](../principle-build-the-lever/SKILL.md) applied to setup: the script is the artifact that does the work and can run again.
