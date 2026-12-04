# Fausto's workflow

A small, living guide to this Mac setup. Detailed procedures and validation
history live in `~/.config/sync/README.md`; agent rules live in
`~/.codex/AGENTS.md`, which Claude Code also imports. Use `teach` to understand code and `full-stop` to complete
substantive project changes through an open PR that you review and merge.
`fausto-mac-setup` points agents to the relevant sections of this guide and the
manual only when working on Macs, custom commands or shared configuration.

For substantial implementation, the main thread owns architecture and final
review while one bounded worker normally handles implementation. A second worker
is used only for independent work. `diagnosing-bugs` assists with hard failures;
`benchmark-checklist` checks performance evidence. Invoke `$hillclimb` explicitly
for a bounded optimization experiment. Native persistent Goals also remain
explicit; an ordinary task gets acceptance checks without an automatic Goal.

## Daily work and tools

| Work | Tools and conventions |
| --- | --- |
| Coding agents | **Claude Code desktop app** (Code tab) with the shared rules (`~/.codex/AGENTS.md`) and skills (`~/.codex/skills`); select the project there. The **ChatGPT app** (with its Codex) reads the same rules, skills and MCP choices, so switching tools needs no transfer. The Codex CLI and T3 Code are retired. |
| Reading and terminals | **VS Code** as a light reader (`code .`; Markdown and PDFs open rendered, Finder opens `.md` there); **Ghostty → fish**, with Ghostty's native tabs and splits (Herdr was retired on 2026-12-04). Terminal editor: `nano`. |
| Search and Git | `rg`, `fd`, `bat`, `eza`, `fzf`, `z`/`zi` (zoxide), `git`, `gh`. |
| Python/notebooks | `uv sync`, `uv run …`, Ruff/Pyright; JupyterLab with the project's `.venv` kernel (VS Code only displays notebooks). Jupytext pairing is opt-in; dependencies stay per-project. |
| Course C/C++ | OrbStack's Linux `amsc` container; projects under `~/shared-folder`; `amsc` opens a shell in it. |
| Pro engineering | ParaView, Blender, `openfoam2306`; setup/debugging in the detailed manual. |
| Math PDFs | `tectonic --keep-logs document.tex`; `pandoc document.md --pdf-engine=tectonic -o document.pdf`. First use downloads support files; `--only-cached` checks offline Tectonic compilation. |
| Desktop/web | Karabiner, Hammerspoon, Raycast, Wispr Flow, Helium web apps. Sign-ins and privacy permissions stay local. |
| Agent tools | MCPs: Context7 everywhere. Browser automation: the `playwright-cli` skill and tool, driving Helium. Language servers: enabled per project (`pyright-lsp` for Python). Notion, Firecrawl and other connectors come from the Claude account: toggle them per session in the message box's **+ → Connectors**. Change a Mac's MCPs with `codex-technical.py set-mcp NAME on|off`. |

## Keep work running

| Command | Purpose | Default / power |
| --- | --- | --- |
| `awake start [duration]` | Local work; leaves Tailscale untouched | **3h30m**, battery or AC; unplugging does not stop it |
| `remote start [duration]` | Keep awake and connect Tailscale for remote access | **12h**, AC only; unplugging restores settings |

Use `awake status` / `awake stop` or `remote status` / `remote stop`.
Durations accept `30m`, `5h`, `1h30m` (1s–7d); starting again resets the deadline.
One mode at a time; start/stop need administrator authorization. **Expiry
requests native sleep**; stop restores settings without forcing sleep.
Start/stop run only the root-owned copy in `/Library/PrivilegedHelperTools`;
run `awake install` once per Mac and again whenever `start` says the script
changed (it shows the diff, then asks for the password).

Both keep the Mac running with the lid closed. To follow a closed-lid run from
the Claude iPhone app, `awake` is enough (it reaches the session through
Anthropic, not Tailscale); use `remote` only for SSH or Screen Sharing. On
battery a closed, awake Mac keeps draining and warming, so plug it in.

The Claude Code app's "Keep computer awake while Claude works" setting is on.
After a usage limit the app does not resume on its own: resume the session
manually. Lock/display sleep is fine; logout/reboot ends the session.
Closed-lid battery work still needs verification; one Air
expiry/sleep/restoration passed. Neither command wakes a sleeping Mac.

## Macs and access

Account/home: `faustozamparelli`, `/Users/faustozamparelli`; DNS suffix:
`tailed8082.ts.net`. Identify the current host first; Fausto places work on other Macs explicitly.

| Name / SSH alias | Tailscale IP | Role |
| --- | --- | --- |
| `studio` | `100.95.1.50` | Preferred remote host (another city: always Tailscale) |
| `air` / `air-ts` | `100.82.17.2` | Minimal shared setup |
| `pro` / `pro-ts` | `100.122.185.114` | Shared setup plus engineering tools |

**Find a route with `mac-reach NAME`** (read-only). It prints the first SSH
alias that answers; then use `ssh -o BatchMode=yes ALIAS …`. On the target
itself it prints `local` and exits 3. If nothing answers, it says why (for
example, local Tailscale stopped). Routes in order,
all trusting the same canonical host key:

| Alias | Path | Use when |
| --- | --- | --- |
| `NAME` | Tailscale MagicDNS name | Normal route, any network |
| `NAME-ip` | Tailscale IP above | The name does not resolve (another VPN owns DNS, MagicDNS still starting) |
| `NAME-lan` | Bonjour `NAME.local` | Same home network only |

Pro and Air often share eduroam, which blocks SSH between devices, so even
there they reach each other through Tailscale. For a person, Screen Sharing is
the non-SSH fallback. Each Mac's HostName and LocalHostName equal its name.
Screen Sharing is on for all three: `open vnc://NAME.tailed8082.ts.net` (or
`NAME.local` on the same LAN).
It must be switched on in System Settings > Sharing (enabling the launchd job
by command alone leaves logins "not permitted"); the user must be in
`com.apple.access_screensharing`. Each Mac's Screen Sharing app saves a host
after one successful login.
Each Mac has its own SSH key, commented `faustozamparelli@NAME` and titled
`NAME` on GitHub; every Mac authorizes the other two.
Send remote scripts through `ssh -o BatchMode=yes studio /bin/sh -s`;
remote PATH may need `/opt/homebrew/bin`.

Agents may start and stop Tailscale. When a route is down, run
`/usr/local/bin/tailscale up --accept-routes` (or `remote start`), and run
`tailscale down` afterwards only if they started it. The flag matters on Pro,
where a plain `up` refuses because accepted routes are a saved setting. MagicDNS
names can take a few seconds to resolve after connecting, so retry first.

Studio must run only its root `tailscaled` (`studio`, 100.95.1.50). If its GUI
Tailscale.app identity `mac-studio` (100.122.117.87) shows online, SSH to
`studio` times out because replies leave through the wrong tunnel; `mac-reach`
warns about this. Recover through the GUI identity's IP:
`ssh -o HostKeyAlias=studio.tailed8082.ts.net faustozamparelli@100.122.117.87`,
quit the app (`osascript -e 'quit app "Tailscale"'`, run detached because the
session drops), then over `studio` run
`/usr/local/bin/tailscale down --accept-risk=lose-ssh` so it stays stopped.
That CLI talks to the GUI client; the daemon needs `--socket=/var/run/tailscaled.socket`.

Laptop Tailscale is normally off. Preserve user-opened VPN sessions; restore
agent-opened Air state. Wake recovery is unverified. Desktop control additionally
needs a console login and privacy permissions; SSH alone is insufficient.

## Dotfiles, apps and sync

The private bare repository is `~/.config/git/dotfiles`, with `$HOME` as its
work tree. Fish's `bare` alias targets it; it is **not** a standalone executable.
Other shells/agents use `git -C "$HOME" --git-dir="$HOME/.config/git/dotfiles" --work-tree="$HOME" …`.

| Occasion | Command | What it bundles |
| --- | --- | --- |
| Forgot a command | `mac help` | What to run and when: awake/remote, Studio, reading agent work, sync |
| Inspect or diagnose | `mac status` | Startup jobs, update results, app/package drift, extension state and manual steps |
| Receive changes | `mac sync` | Fast-forward clean dotfiles, apply setup, exchange menu shortcuts and extension choices |
| Publish configuration changes | `mac save` | Capture/apply, exchange data, validate, stage, commit and push |
| Request software updates | `mac update` | Existing updater safeguards: download while open, install after closing |

Each bundle ends with `ACTION REQUIRED` or `ROUTINE COMPLETE` and saves its
latest transcript, including failures, in `~/Library/Logs/mac-routines/`.
Unresolved detectable manual steps repeat until cleared. `mac status` is read-only
and can return nonzero for reported problems. `mac sync` stops on dirty/staged
files or a failed pull. `mac save` stages broadly; review unfinished work first.
It does not pull or upgrade installed software.

`bare` stays plain Git; `bcp` remains compatible. `sync-maintain` and `mac-sync`
are lower-level setup tools, not extra daily steps. `mac-app firefox` installs,
shares and publishes an app choice; `gcp` saves the current ordinary repository.

`bcp`/`gcp` stage broadly. Agents stage task paths, check, commit/push and
reconcile reachable Macs while preserving independent edits. Keep secrets,
accounts, caches and runtime state out of Git. `mac-sync --nuke` removes
uncurated formulae; use deliberately.

Apps are shared by default; Air stays minimal. `mac-app local …` adds Pro/Studio
extras; `skip` excludes; `share` promotes; `remove` records retirement. Global
retirement also removes obsolete config/helpers and retains the retirement row.
CLI tools are shared only through `packages.txt`; other `brew install` stays local.

Login/hourly sync exchanges macOS **App Shortcuts** on a separate Git branch
and checks manifests; it does not pull executable config or install apps.
Air/Pro's `mac-update` checks every 30 minutes while awake: one active daily pass
upgrades formulae/downloads app updates, then runs `brew cleanup` and
`brew autoremove`; queued apps install after closing. Installer casks that update
themselves (Karabiner, Tailscale) are recognised by their app's version.
`HOMEBREW_NO_ASK=1` in fish/zsh makes interactive `brew upgrade` skip its prompt.
Use `--status`, `--dry-run`, `--now`. Studio has no schedule; native/App Store/
privileged updates have separate rules.

Only reviewed app preferences are shared. Helium shares web-app names/URLs;
install missing web apps manually when prompted. Use `helium-extension add/remove ID`
(or a store URL) for shared extension choices; `list` inspects them. Manual
sync/save exchanges the private `helium-extensions` data branch; later command
timestamps win, with offline edits and removals retained. Policy changes need
administrator authorization; policy alone does not prove a completed download.
Install TwitchNoSub manually on each Mac. Browser sessions and extension data
stay local. No extension watcher or new maintenance timer is installed.

## Shortcuts

| Keys | Action |
| --- | --- |
| Right Command | Super (Karabiner); `§` holds Wispr Flow dictation |
| Super-M | Toggle current/last app on the same display between split and maximized; Super-Shift-M swaps sides; Super-minus/plus moves the boundary |
| Ctrl-Option-H/L | Send the focused window to the previous/next display, including Sidecar; wraps around |
| Ctrl-Option-B | Toggle optional physical-monitor DDC brightness keys; off by default, excludes Sidecar |
| Cmd-h/l; Cmd-Shift-h/l | Previous/next Ghostty tab; move the tab left/right |
| Cmd-t/w; Cmd-q | New tab / close split or tab; quit Ghostty |
| Cmd-b/n; Alt-h/j/k/l | Split right/down; focus splits (add Shift to resize) |
| Tab / Shift-Tab / Ctrl-r | Fish fuzzy completion / native completion / history search |

Screens are ordered left to right in macOS Display Settings (top to bottom when
vertically aligned), supporting the built-in display and two externals. Moved
windows maximize; moving a split member releases its neighbor. Screen Sharing
keeps its native sizing and is excluded from automatic layouts and display shortcuts. Super controls
the split toggle and boundary. Optional brightness keys follow the focused
physical monitor; Shift gives smaller steps. Pro has the 85 KB
`m1ddc` CLI; install it elsewhere with `brew install m1ddc` only when wanted.
No extra app is used, and no brightness listener/helper runs while the mode is off.
DDC/CI support depends on the monitor/connection; physical-monitor writes still
need a live check. **Sidecar brightness uses the iPad's own Control Center.**

Window automation requires Hammerspoon Accessibility permission. The complete
keymap is `~/.config/keymaps/registry.tsv`; update implementation and registry
together, then run `keymap-docs` and `keymap-docs --check`.
Fish also keeps `l`/`ls`, `py`, `cl`, `sv` (activate `.venv`) and `keymap-docs`.

## Where to look

- Apps, CLI tools, per-Mac extras/skip lists: `~/.config/mac-setup/{apps.tsv,packages.txt,machines/}`; removals: `retired-apps.tsv`.
- Fish, terminal, windows, keys: `~/.config/{fish,ghostty,karabiner,keymaps}/`, `~/.hammerspoon/init.lua`.
- VS Code: `~/Library/Application Support/Code/User/`; extension lists: `~/.config/sync/vscode-{extensions,disabled-extensions}.txt`.
- Shared preferences, web apps, agent tool choices: `~/.config/sync/{app-preferences,helium-apps,codex-technical}.json` and matching Python helpers. Use `codex-technical.py set-mcp` / `set-plugin` for local toggles; credentials remain local.
- Full procedures, limitations and evidence: `~/.config/sync/README.md`, `~/.codex/AGENTS.md`. Select relevant checks from `~/.config/mac-setup/justfile` (`just --justfile ~/.config/mac-setup/justfile check` runs the suite).

## New Mac bootstrap

Sign in to the Mac App Store. Install Homebrew, authenticate, then check out:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install git gh
gh auth login
gh auth setup-git
mkdir -p "$HOME/.config/git"
git clone --bare https://github.com/faustozamparelli/Dotfiles.git "$HOME/.config/git/dotfiles"
git --git-dir="$HOME/.config/git/dotfiles" --work-tree="$HOME" config --local status.showUntrackedFiles no
git --git-dir="$HOME/.config/git/dotfiles" --work-tree="$HOME" checkout
~/.config/sync/install-agent.sh
```

If checkout conflicts, move only the listed stock files aside and retry.
Finish the detailed manual's **New Mac** steps (fish login shell,
sign-ins and privacy permissions). Keep this guide short; add mechanics and
validation evidence to the existing detailed manual.

## Studio worker

From Pro/Air, default substantial project work to Studio when reachable and
sufficiently free: long agent runs, builds/tests, simulations and data processing.
Keep quick questions, maintenance of the caller Mac and explicitly local outputs
on the caller. Explicit placement wins. Check available capacity, active work
and repository state; continue the existing Studio session where possible. If Studio is unavailable,
report it before starting heavy work locally. Full projects, datasets and heavy
outputs stay there; copy back only requested deliverables.

Studio follows Pro's curated extras through symlinked machine manifests. Keep
repositories in `~/Developer/<repo>` and use session worktrees for independent
changes. The app creates them in `<repo>/.claude/worktrees` (git-ignored per
repo); use `git -C ~/Developer/<repo> worktree list` to find an agent's exact
directory. Open that directory when reviewing its files.

Studio keeps Tailscale connected continuously. On Pro/Air in Milan, enable
Tailscale when needed: eduroam does not permit direct LAN peer access.

From Air/Pro, pick the **studio** SSH connection in the app's New session
picker before starting work (aliases `studio`, `pro` and `air` are in
`~/.ssh/config`). The Remote Control app setting lets the Claude iPhone/iPad app
and other devices continue a session.
Screen Sharing: `open vnc://studio.tailed8082.ts.net` with Tailscale connected.
`ssh studio` uses Tailscale; `ssh studio-lan` uses `studio.local` on a reachable
local network, sharing the verified host identity. `studio-ts` is explicit VPN.
Studio uses its system Tailscale daemon; leave the duplicate GUI client off.
Review through the app's PR panel and GitHub. A laptop clone needs a pull to see
published changes. Closing the laptop ends its viewer connection; Studio work
can continue. Keep Studio logged in and awake; lock instead of logging out.
After a reboot, FileVault may require local unlock before remote tools work.

For later cleanup, inventory Git status, untracked files, worktrees and active
sessions before removing a project; preserve unpublished work and outputs.

### Review Studio results

Review iterations primarily in the Claude Code app, including file previews and
the browser pane for runnable web outputs. Use project branches/PRs for review
in the app or GitHub as the output becomes satisfactory. Clone into the requesting
Mac's `~/Developer` when you want to read the codebase locally.

Only when you ask to run/review outputs yourself locally, prepare a self-contained
review ZIP with required data, portable paths and opening instructions. Publish
it as a GitHub Release asset preserving repository visibility, then download and
extract it into a distinct directory under the requesting Mac's `~/Developer`,
without overwriting existing work. Keep large generated files out of Git history
and identify the source commit and any uncommitted inputs. Full datasets stay on
Studio unless requested for the local review.

Agent handoffs should name the host, exact checkout/branch, report and output
paths, changed/untracked files, checks, and run/preview instructions. Reuse living
reports instead of generating a new workflow/status document for each run.
