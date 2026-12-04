# Fausto's Terminal Workspace Manual

This is the detailed manual for the dotfiles setup shared by the MacBook Air,
MacBook Pro and Mac Studio. It explains the working model, the custom keymaps
and the procedures for safely changing or synchronizing the configuration.
Dated incident history and validation logs live in Git, not here.

The canonical overview and tool map is `~/README.md`; `mac help` prints a
what-to-run-when guide. The `fausto-mac-setup` skill routes Mac tasks to the
relevant sections here. `teach` handles learning and `full-stop` handles
project changes through an open PR. Fausto reads code and documents in VS Code
and runs terminal commands in Ghostty tabs and splits; agents write the code.

## App Sync

`mac-app` installs and publishes application choices on this Mac. On other
Macs, review incoming dotfiles, then run `mac-sync --pull` to apply them:

```sh
mac-app firefox
mac-app share --mas 497799835 Xcode
mac-app local transmission
mac-app temporary handbrake
mac-app skip firefox
mac-app remove firefox
```

Homebrew casks are the default source. App Store apps use their numeric ID,
and exceptional direct downloads use a reviewed checksum-pinned installer.
Shared command-line utilities are curated in `~/.config/mac-setup/packages.txt`;
other formulae stay temporary and local. The sync removes apps only when they
are explicitly recorded for retirement. **Mac Synchronization** below has the
full manifest rules.

### Automatic app updates

On Air and Pro, `mac-update` checks eligibility every 30 minutes while awake
and starts one Homebrew update pass per local calendar day when the desktop is
unlocked and keyboard/mouse activity occurred within ten minutes. It does not
wake the Mac or prevent sleep. The approved policy is to download while working
and finish after closing, never quitting or restarting apps automatically:

- `brew update` refreshes metadata, unpinned formulae upgrade, and outdated
  cask archives download with `brew fetch --cask` even for open apps (this
  does not replace the installed app). Closed apps then upgrade with
  `--no-quit`; open apps wait in a persistent pending queue that later active
  checks finish the same day without another download pass. If another tool
  changes the target version, the queue waits for the next daily download.
- Installer/service casks download but need their native updater or
  interactive approval. Login-item stanzas and app-only ShipIt helpers are
  allowed for closed apps; VPNs, other services and arbitrary lifecycle
  scripts stay deferred. Sudo is disabled for this job.
- Offline metadata refreshes retry at the next eligible check; failed
  downloads or installs retry on the next daily pass. Pins and direct
  installers (Task Timer, OpenFOAM v2306) keep their reviewed versions.
  Formula upgrades can affect live command-line environments; no service
  restart is requested.

`mac-update --install` installs the Aqua-only login agent. Setup and each
daily pass enable bundled [Sparkle](https://sparkle-project.org/documentation/customization/)
automatic checks/downloads with a daily interval, including directly installed
apps and nested frameworks such as Helium's. Where Microsoft AutoUpdate exists
(Pro), setup enables its automatic mode ([preferences](https://learn.microsoft.com/en-us/microsoft-365-apps/mac/mau-preferences)).
Air lacks Microsoft AutoUpdate, so Excel there needs an interactive installer
update, and macOS blocks writing ProtonVPN's sandboxed preferences, so enable
its updater inside the app. App Store updates use Apple's own Automatic Updates
setting: enable it in App Store > Settings on Pro (or
`sudo defaults write /Library/Preferences/com.apple.commerce AutoUpdate -bool true`).
The job never runs privileged `mas update`, macOS upgrades or arbitrary
package-manager self-updates. Studio has no update schedule.

Inspect with `mac-update --status` (its `pending` field lists cached versions
awaiting installation), `mac-update --dry-run`, and
`tail -100 ~/Library/Logs/mac-update.log`. `mac-update --now` requests an extra
download pass with the same safeguards. State is machine-local in
`~/.local/state/app-updates/`. Remove the schedule with
`launchctl bootout gui/$(id -u)/com.fausto.app-updates` and delete
`~/Library/LaunchAgents/com.fausto.app-updates.plist`. Test with
`/usr/bin/python3 ~/.config/sync/test-app-updates.py`.

## Ghostty Terminal Workspace

Ghostty opens Fish directly. A window holds tabs and each tab holds one or
more splits; new tabs and splits start in the focused split's directory.
There is no terminal multiplexer, so closing a tab or quitting Ghostty ends the
programs running in it. `window-save-state = always` restores windows, tabs,
splits and directories after a relaunch, but not running programs; rerun long
commands. Open a project with `code path/to/project`. Shell and Git use
`/usr/bin/nano` when they need an editor.

The custom keys are in the table below. Ghostty's own defaults stay available:
`Cmd-k` clears the screen and scrollback, `Cmd-j` scrolls to the selection,
`Cmd-d`/`Cmd-Shift-d` also split right/down, `Cmd-[`/`Cmd-]` cycle splits,
`Cmd-1..9` select a tab, `Cmd-f` searches scrollback and `Cmd-q` quits. `Cmd-n`
creates a split, so open a second window from the Ghostty menu. List every
binding with `ghostty +list-keybinds`. Ghostty uses a non-blinking cursor and
keeps vsync on.

Ghostty reads its configuration at launch; `Cmd-Shift-,` reloads it. Check an
edit first with `ghostty +validate-config --config-file=$HOME/.config/ghostty/config`.
Its saved window state is machine-local; only `~/.config/ghostty/config` and its
themes belong in dotfiles.

## Windows on One Desktop

The `com.fausto.window-workflow` LaunchAgent runs Hammerspoon with
`~/.hammerspoon/init.lua` at login. Normal resizable windows maximize when
shown or focused, except an active split pair. Dialogs, launchers and
fixed-size utility windows keep their native size. System Settings, Screen
Sharing (`com.apple.ScreenSharing`, which keeps its native session sizing) and
windows without settable AXSize/AXFullScreen are left unmanaged. Command-Tab
behaves normally and no fullscreen Spaces are created.

Super is Right Command (Control + Option + Command), supplied by Karabiner.
Super-M puts the current app on the left and the most recently focused other
app **on that display** on the right; press it again to maximize both.
Super-Shift-M swaps the sides; Super-minus/plus moves the boundary by five
percentage points (plus is = without Shift), limited to 25-75 percent.
Dragging the inner edge also resizes the neighbor. Closing, minimizing or
hiding either member maximizes the survivor.

Ctrl-Option-H/L sends the focused window to the previous/next display, wrapping
around in Display Settings order (left to right, top to bottom for vertical
screens), including Sidecar. The moved window maximizes and keeps focus; moving
a split member ends the split and maximizes its neighbor.

Physical-monitor brightness is optional and **off at startup**.
Ctrl-Option-B enables the normal brightness keys for the session; they target
the focused monitor through [m1ddc](https://github.com/waydabber/m1ddc) by
display UUID, and Shift uses one unit instead of five. Off means no event tap,
timer or helper process; a display change or DDC failure turns it off. DDC/CI
must be supported by the monitor; there is no software-dimming fallback, and
Sidecar/AirPlay displays are excluded (adjust iPad brightness in its Control
Center). `brew install m1ddc` is an optional machine-local install (Pro only);
`mac-sync --nuke` may remove it. Physical DDC writes have not been verified.

`window-defaults.sh` sets zero window animation, disables Dock animations,
Stage Manager and tile margins, and sets title-bar double-click to Fill; some
apps read these only at next launch. Reduce Motion is left unchanged.
Hammerspoon's Accessibility permission is machine-local (System Settings >
Privacy & Security > Accessibility). Studio's desktop behavior needs a console
login to verify.

Inspect with `hs -c 'print(hs.accessibilityState()); print(hs.inspect(hs.spaces.allSpaces()))'`.
Exercise the layout with `hs -c 'windowWorkflow.toggle()'`,
`hs -c 'windowWorkflow.resize(0.05)'` and `hs -c 'windowWorkflow.finish()'`.
Run `lua ~/.config/sync/test-window-workflow.lua` for the display/brightness checks.

## Keyboard Layers

The configuration assigns each modifier a stable job:

- `Right Cmd` (`Super`): global macOS split toggle and boundary controls.
- `Ctrl-Option-h/l`: send windows between displays; `Ctrl-Option-b`: optional physical-monitor DDC brightness mode.
- `Cmd`: frequent Ghostty tab and split operations (VS Code mirrors them for editors).
- `Alt`: directional Ghostty split focus; adding Shift resizes.
- `Ctrl` keys retain conventional terminal and editor behavior.

The notation `Cmd-b` means hold Command while pressing `b`.

## Custom Keymap Reference

This table is generated from `~/.config/keymaps/registry.tsv`. Agents must
update the registry and implementation together, then run `keymap-docs`.

<!-- KEYMAPS:START -->
| Layer | Category | Key | Behavior |
|---|---|---|---|
| Karabiner | Super | `Right Cmd` | Hold the global Super modifier |
| Karabiner | Key | `§` | Hold the § key for Wispr Flow dictation |
| Karabiner | Fn | `Fn-h` | Move left with a physical arrow equivalent |
| Karabiner | Fn | `Fn-j` | Move down with a physical arrow equivalent |
| Karabiner | Fn | `Fn-k` | Move up with a physical arrow equivalent |
| Karabiner | Fn | `Fn-l` | Move right with a physical arrow equivalent |
| Ghostty | Command | `Cmd-a` | Leave the current editing mode |
| Ghostty | Command | `Cmd-h` | Select the previous tab |
| Ghostty | Command | `Cmd-l` | Select the next tab |
| Ghostty | Command | `Cmd-Shift-h` | Move the current tab left |
| Ghostty | Command | `Cmd-Shift-l` | Move the current tab right |
| Ghostty | Command | `Cmd-t` | Create a tab in the current directory |
| Ghostty | Command | `Cmd-w` | Close the current split, or the tab when it has one split |
| Ghostty | Command | `Cmd-b` | Create a split on the right |
| Ghostty | Command | `Cmd-n` | Create a split below |
| Ghostty | Alt | `Alt-h` | Focus the split to the left |
| Ghostty | Alt | `Alt-j` | Focus the split below |
| Ghostty | Alt | `Alt-k` | Focus the split above |
| Ghostty | Alt | `Alt-l` | Focus the split to the right |
| Ghostty | Alt | `Alt-Shift-h` | Resize the split left |
| Ghostty | Alt | `Alt-Shift-j` | Resize the split down |
| Ghostty | Alt | `Alt-Shift-k` | Resize the split up |
| Ghostty | Alt | `Alt-Shift-l` | Resize the split right |
| Fish | Completion | `Tab` | Search command completions with fzf and Carapace |
| Fish | Completion | `Shift-Tab` | Open the native Fish completion menu |
| Fish | Control | `Ctrl-r` | Search command history with fzf |
| VS Code | Command | `Cmd-h` | Select the previous editor tab |
| VS Code | Command | `Cmd-l` | Select the next editor tab |
| VS Code | Command | `Cmd-Shift-h` | Move the current editor tab left |
| VS Code | Command | `Cmd-Shift-l` | Move the current editor tab right |
| VS Code | Command | `Cmd-b` | Split the editor to the right |
| VS Code | Command | `Cmd-n` | Split the editor below |
| VS Code | Command | `Cmd-w` | Close the active editor tab |
| VS Code | Command | `Cmd-t` | Show the terminal in an editor tab or return to the previous file |
| VS Code | Command | `Cmd-Shift-t` | Open a terminal beside the editor |
| VS Code | Command | `Cmd-j` | Show or hide the file explorer |
| VS Code | Command | `Cmd-Shift-j` | Show or hide the secondary sidebar |
| VS Code | Command | `Cmd-k` | Show or hide Source Control |
| Hammerspoon | Super | `Super-m` | Toggle current and last-used app between split and maximized |
| Hammerspoon | Super | `Super-Shift-m` | Swap the left and right split windows |
| Hammerspoon | Super | `Super--` | Move the split boundary left by five percentage points |
| Hammerspoon | Super | `Super-+ (=/+ key, no Shift)` | Move the split boundary right by five percentage points |
| Hammerspoon | Control-Alt | `Ctrl-Alt-h` | Send the focused window to the previous display, wrapping around |
| Hammerspoon | Control-Alt | `Ctrl-Alt-l` | Send the focused window to the next display, wrapping around |
| Hammerspoon | Control-Alt | `Ctrl-Alt-b` | Toggle optional physical-monitor DDC brightness keys (off by default; excludes Sidecar) |
| VS Code | Command | `Cmd-0` | Reset zoom to the configured default |
<!-- KEYMAPS:END -->

## Shell and Command-Line Tools

Fish is the interactive shell. Carapace supplies completions in Ghostty and VS
Code terminals: `Tab` opens an fzf picker over Carapace's suggestions,
`Shift-Tab` opens Fish's native menu, and `Ctrl-r` opens an fzf history picker
that places the chosen command on the prompt without running it. After editing
`~/.config/fish/config.fish`, open a new shell or run
`source ~/.config/fish/config.fish`. Fish startup only initializes PATH,
Pure/Carapace/fzf/zoxide and OrbStack integration; it never starts sync or
upgrades.

Aliases: `l`/`ls` (`eza -a --git`), `c` (`code`), `cl` (`clear`), `py` and
`python` (the shared Homebrew Python maintained by `mac-sync`), `sv` (activate
`.venv`), `bare` (Git on the dotfiles repository), `keymap-docs` and `amsc`.
`z name` jumps with zoxide. `gcp` stages all changes in a normal repository,
asks for a message and pushes; `bcp` does the same for the dotfiles (see
**Mac Synchronization**). Both are broad, so check `git status` first. `rm`
bypasses the Trash; use Finder or macOS's `/usr/bin/trash` for recoverable
deletion. The shared formulae are listed in `packages.txt`.

Python projects keep their dependencies in uv (`uv add`, `uv run`, `uv sync`),
never global installs; `jupyter lab` opens JupyterLab. `just` runs project
recipes; this setup's recipes live in `~/.config/mac-setup/justfile`
(`just --justfile ~/.config/mac-setup/justfile check` runs the read-only
validation suite, `sync` runs `mac-sync --no-pull`, `--list` shows the rest).
Jupytext pairing is opt-in per notebook
(`jupytext --set-formats ipynb,py:percent notebook.ipynb`, then
`jupytext --sync notebook.py` after script edits); `mac-sync` restores
JupyterLab's Jupytext extension after upgrades.

### VS Code

VS Code is a reader: Fausto reads Markdown, PDFs and agent-written code there,
and agents write and run the code. It is a shared app; the bare repository
tracks `~/Library/Application Support/Code/User/{settings,keybindings,tasks}.json`
plus `~/.config/sync/vscode-extensions.txt` and `vscode-disabled-extensions.txt`.
`mac-sync` installs listed extensions and uninstalls disabled ones on every
Mac; to bring one back, move its line to `vscode-extensions.txt`. Extension
binaries, credentials, workspace storage, logs and caches stay local.

The shared list keeps only PDF Preview Dark (PDFs open inside VS Code and
follow the theme; the toolbar restores original colours) and Remote - SSH (to
open a checkout on Studio without cloning it). Python, Pylance, Ruff, Jupyter,
Colab, clangd, C/C++ and Dev Containers are disabled. AI features, telemetry,
experiments and Git autofetch are off; there is no Vim emulation. Syntax
highlighting, Markdown preview, notebook viewing and Git diffs are built in.
Open a project folder, not the whole home or iCloud directory. Generated
directories and virtual environments are excluded from watching and search.

Markdown opens as the rendered preview from Explorer, and Finder opens `.md`
files in VS Code (`~/.config/mac-setup/default-apps.sh`, run by `mac-sync`).
Use **View: Reopen Editor With... → Text Editor** to edit source. The tracked
CSS-only extension `fausto.markdown-preview-wrap`
(`~/.config/sync/vscode-markdown-preview-wrap`) wraps code blocks, long tokens
and tables; `install-vscode-local.py` packages and installs it during
`mac-sync`. Reload VS Code after first installation.

For a CPU spike, run `code --status` while it happens, use **Developer: Open
Process Explorer**, and **Help: Start Extension Bisect** if the extension host
is responsible.

### AMSC course container

C and C++ course work uses the professor's Linux image in OrbStack's `amsc`
container, not Mac compilers or shared Mac packages. Projects live under
`~/shared-folder`. The `amsc` alias starts the container and opens the course
Bash shell in `/shared-folder`. Run library-specific `module load` commands
before builds; do not compile the Linux course stack with macOS clang.

On Apple Silicon this Intel image cannot use GDB's local `run`. Use Rosetta's
remote debug server, built with `-g`:

```sh
# In the AMSC terminal, after loading GCC and the project's library modules:
ROSETTA_DEBUGSERVER_PORT=54329 /absolute/linux/path/to/executable
```

Optional editor integration, only if the clangd and Dev Containers extensions
are reinstalled: `amsc-clangd.sh` runs Linux clangd inside the running
container for `~/shared-folder` (native clangd elsewhere) and reports when the
container is stopped. **Dev Containers: Attach to Running Container... → amsc**
uses `~/.config/mac-setup/vscode-amsc.json`, merged locally by `vscode-amsc.py`
during sync (rerun `mac-sync --no-pull` after creating a new container). For
exact flags use a project `compile_commands.json` (CMake:
`-DCMAKE_EXPORT_COMPILE_COMMANDS=ON` inside the container). Select **AMSC:
connect to Rosetta debug server** in Run and Debug; the launch template is
`~/.config/mac-setup/vscode-amsc-launch.json`.

### Agents

The Claude Code desktop app (Code tab) is the main entry point for coding
agents. Fausto also uses the ChatGPT app and switches between the two, so
`~/.codex` (`AGENTS.md`, personal skills, `config.toml`) and
`codex-technical.json`/`.py` stay: they keep MCP and plugin choices consistent
for both tools. The Codex CLI cask is retired. Give agents a concrete outcome,
relevant files, constraints and how to verify; ask them to inspect first when
the problem is not yet understood.

## Mac Synchronization

### Routine commands

`mac help` explains what to run when. The routine family is `mac status`,
`mac sync`, `mac save` and `mac update`:

- `mac sync` rejects dirty or staged dotfiles, fast-forwards once, then applies
  the checkout. Pull errors stop it before application.
- `mac save` reuses `bcp` (capture, apply, keymap validation, staging, commit
  and push). It stages maintained configuration broadly, so review unfinished
  edits first.
- `mac update` calls `mac-update --now`.
- `mac status` reports loaded plists (and fails on an unreadable or malformed
  launchd plist while continuing the other inspections).

Each bundle ends with an action panel and keeps its latest full transcript
under `~/Library/Logs/mac-routines/`. `manual-actions.py` lists missing web
apps and TwitchNoSub, pending extension choices, failed updates and installers
needing interaction; `bcp`, `mac-sync` and maintenance print it at their
reporting step, and the bundles print it even after an earlier failure. A
successful exit does not erase manual tasks. Lower-level commands remain for
diagnosis.

Background-items metadata in System Settings can list retired apps
(OmniWM, Vorssaint); an entry is not evidence of a live process. Use
`mac status` for the loaded plist inventory.

### Manifests and the sync job

The three Macs share one app manifest, `~/.config/mac-setup/apps.tsv`. Apps
are shared by default; formulae are shared only when listed in `packages.txt`.
Per-Mac extras and skip lists live in `~/.config/mac-setup/machines/`; Studio's
manifests are symlinks to Pro's, so both carry the same extras. The Air is the
minimal Mac: it uses only the common list, and any managed install there joins
the common set. `local` is for extra apps and refuses an already shared app;
`skip` excludes a shared app on one Mac; sharing a formerly local app removes
its machine rows. Do not promote heavy tools into the common list just to
match Studio to Pro. Apps installed outside `mac-app` are not enrolled.

`mac-app` records, commits and pushes app changes. `mac-app remove` deletes the
row from `apps.tsv`, records it in `retired-apps.tsv`, and runs `mac-sync`
locally; run `mac-sync` manually on the other Macs to apply it. Ordinary
manifest edits never uninstall software, and sharing or installing a retired
app again clears its retirement entry.

An existing bundle in `/Applications` or `~/Applications` satisfies its
manifest entry even if installed outside Homebrew; sync does not adopt or
reinstall it. Formula checks use one installed-Homebrew inventory, including
aliases, and install only what is missing. To add a shared formula, add its name
to `packages.txt`, run `mac-sync --no-pull`, then `bcp`; a plain `brew install`
stays local and temporary. `mac-sync --nuke` removes temporary top-level
formulae and orphaned dependencies while keeping those the curated set needs;
it never touches casks or App Store apps. `mac-sync --timing` (optionally with
`--quiet`) reports seconds per stage.

`~/.config/sync/install-agent.sh` also works over SSH without a desktop login,
loading the hourly agent in the background user domain. Without a desktop
session, missing App Store apps are deferred rather than hanging on `mas`; log
in to the desktop and App Store, then rerun `mac-sync`. Retirement over SSH
moves bundles into unique `~/.Trash/mac-sync-retired.*` folders; if
administrator rights are needed it uses only cached authorization (`sudo -v`
beforehand) and scheduled runs never prompt.

The login/hourly LaunchAgent runs `mac-sync --scheduled --quiet`: it exchanges
menu-shortcut data and checks local manifests, and never pulls executable
configuration, installs software or removes retired data. A plain `mac-sync`
applies the current local checkout; `mac-sync --pull` fetches first and refuses
while tracked or staged work is dirty. **Security baseline** has the exit codes.

`sync-maintain` runs the convergence check, regenerates keymap docs and stages
maintained dotfile paths. Tracked helpers are staged with `git add -u`; new
helper files need an explicit add so scratch files stay local. `bcp` then asks
for a commit message and pushes; it stops on maintenance, staging, diff or
commit failures, and a clean tree still retries a failed push. Run
`source ~/.config/fish/config.fish` in existing shells after function changes.

To review differences between Macs, compare `machines/*.tsv` and `*.skip`
(intended installs, not a live inventory) with
`brew list --formula --installed-on-request` against `packages.txt`, using
`brew info` for aliases and `brew uses --installed <formula>` for dependents.
`brew list --cask` shows unlisted cask receipts; a renamed or self-updated app
can satisfy a manifest under an older token. Ordinary sync does not remove
extras, and uncommitted dotfile edits block automatic pulls.

### Machine-specific apps

Pro (and therefore Studio) keeps Affinity, Blender, ParaView, OpenFOAM v2306,
UTM and DaVinci Resolve in `machines/fausto-s-macbook-pro.tsv`, never in
`apps.tsv` or the Air's manifest:

```fish
mac-app local paraview ParaView
mac-app local blender Blender
mac-app local --direct openfoam2306 "OpenFOAM v2306"
```

OpenFOAM uses OrbStack, not a Homebrew formula. Its reviewed
`direct/openfoam2306.sh` installer creates `~/.local/bin/openfoam2306`, which
pins the official `opencfd/openfoam-default` arm64 image to
`sha256:7df8c49ff2f966deb0d8afba54a5deb19befc93ea4346e974f0f13869572c289`,
mounts the current directory at `/home/openfoam` and runs as the Mac UID/GID.
It includes `~/.orbstack/bin` so SSH sessions find Docker without Fish startup.
Start OrbStack first; the launcher pulls the pinned image if absent and errors
if the engine is stopped. Maintenance only restores the launcher and never
probes OrbStack or pulls images. The entrypoint runs under Bash because
Ubuntu's `/bin/sh` would run `bash -c` commands twice. Containers are
disposable; case files stay in the directory. Try it with:

```fish
mkdir -p ~/Documents/OpenFOAM/cavity-check
cd ~/Documents/OpenFOAM/cavity-check
openfoam2306 -c 'cp -r "$FOAM_TUTORIALS/incompressible/icoFoam/cavity/cavity/." . && blockMesh && icoFoam && checkMesh'
```

`openfoam2306` alone opens a shell; `-build-info` prints the release. For a
slow manual download, keep the partial file outside Homebrew's cache and add
the manifest entry only after checksum verification, otherwise scheduled sync
may start a competing download.

### Retired apps and tools

`retired-apps.tsv` makes manual `mac-sync` remove an app everywhere and stops
later syncs from reinstalling it. Named app data is cleaned too; privileged
helpers need `sudo -v` first, and Full Disk Access may be needed for sandbox
data. Scheduled checks never remove apps. Retirement keeps user documents
(PDFs, Obsidian vaults). Lasting notes:

| Retired | What still matters |
| --- | --- |
| Codex CLI cask | ChatGPT app and `~/.codex` stay (see **Agents**). The `codex-app` cask is discontinued upstream; ChatGPT replaces it. |
| T3 Code | Replaced by the Claude Code desktop app and Remote Control. `~/.t3` stays on each Mac for manual deletion after checking `git worktree list` for unpushed work. |
| Peekaboo | Replaced by the Claude desktop app's computer use. Its MCP entries are in `remove_mcp_servers`; restart agent sessions to refresh tools. |
| Herdr | Ghostty tabs and splits replace it with the same Cmd/Alt keys. `Ctrl-h`/`Ctrl-l` are backspace and clear again; `Cmd-a` sends a plain Escape. Sync skips a Mac while any Herdr process runs; after `herdr server stop` the next sync removes it. |
| QGIS, SolidCraft | App and MCP server both retired (`remove_mcp_servers`). |
| Neovim, VS Code Vim, Lua LS, Tree-sitter CLI | VS Code uses standard editing. |
| `trash`, `vtsls`, `typescript`, `pyright` formulae | macOS ships `/usr/bin/trash`; editor language servers are no longer needed. |
| C/C++ formulae, shared scientific Python | The `amsc` container and per-project uv environments replace them. |
| OmniWM, BetterDisplay, MonitorControl | Hammerspoon and optional `m1ddc` replace them. |
| Beeper, CodexBar, Obsidian, Spotify, Vorssaint, MagHue, MuPDF, Highlights, Negative, Sioyek, Pi, Zed, Fusion, Safari extension apps (uBlock Origin Lite, Picture-In-Picture, Accelerate) | Removed with their app data; messaging moved to Helium web apps. |

The ChatGPT retirement path, kept for reference, uses a normal cask uninstall
plus named ChatGPT paths, never Homebrew's broad zap list, which includes
Codex data. ChatGPT, Claude and Notion are currently shared casks.

`python3 ~/.config/mac-setup/cleanup-orphan-app-data.py --delete` removes only
a reviewed list of obsolete app-data folders after checking bundles,
executables and processes; without `--delete` it archives locally for review.
It never removes project or document directories. Manual `mac-sync` also sends
SIGTERM to reviewed orphaned helpers (Wispr's companion, Helium or VS Code
crash reporters) only after their main app is gone, rechecking user,
executable, parent PID 1 and app state first. No watcher or timer is added.

### Helium extension choices

`helium-extension add/remove ID` (a Chrome Web Store URL also works; `--name`
sets a display name) records a timestamped event, exchanges it immediately
with the `helium-extensions` data branch of the private Dotfiles remote, and
applies macOS managed policy locally. `helium-extension list` only inspects.
Manual `mac-sync`, and therefore the sync/save bundles, exchange and apply the
list; scheduled runs never do and never request administrator authorization.

The first enrollment imports this Mac's store extensions once; existing shared
choices, including deletions, take precedence. After that use add/remove: UI
changes are not timestamped automatically, and `list` reports unshared UI
installs. The later timestamp wins per ID, so Mac clocks must be correct; a
stable device ID breaks ties. Offline edits are saved, retried without
force-pushing, and never touch the dotfiles index or HEAD. Keep local state in
`~/Library/Application Support/mac-sync/helium-extensions/`.

Only IDs, names, timestamps and removals leave the Mac; profiles, cookies,
credentials, extension settings and pinning do not. TwitchNoSub is a
user-approved manual-install exception reported at the end of routine bundles.
Policy uses bare IDs in `ExtensionInstallForcelist` (explicit Chrome URLs are
rejected by Helium's unmanaged-Mac filter) and `ExtensionSettings` with
`removed` for removals. The helper merges only managed IDs into
`/Library/Managed Preferences/net.imput.helium.plist`, creating the directory
if needed and keeping other keys. Changed policy needs ordinary sudo; no
passwordless rule or privileged helper is installed. Helium may need
`helium://policy` → Reload policies or a relaunch, and managed extensions can
only be removed with the command. A policy write alone does not prove
installation.

### Helium web apps

`~/.config/sync/helium-apps.json` shares Helium web-app names and HTTPS launch
URLs (Gmail, Slack, SoundCloud, WeBeep, WhatsApp Web, Telegram Web, Discord,
Messenger). App bundles, registrations and sign-ins stay local. Install web
apps normally in Helium, then run `bcp`; `sync-maintain` captures new apps and
names, and an app missing on one Mac never deletes it from the list.

After a reviewed `mac-sync --pull`, the end of `mac-sync` or `bcp` prints a
reminder for each missing app:

```text
INSTALL Gmail WEB APP
```

Open that URL in Helium and install it as a web app; the reminder then
disappears. Apps match by exact URL or by the same name and hostname, so
launch paths may differ. Apps in other browsers do not count. Reminders stay
visible with `--quiet`; scheduled runs write them to
`~/Library/Logs/mac-sync.log`; `bcp` defers them until after the push. Keep
`helium-apps.py` (`capture`, `report`, `check`). There is no automatic web-app
installation or removal.

### macOS App Shortcuts

Edit shortcuts in System Settings > Keyboard > Keyboard Shortcuts > App
Shortcuts. `mac-sync` captures additions, changes and removals at login and
hourly; run it for an immediate exchange. Apps may need reopening to refresh
menus. `~/.config/sync/app-shortcuts.py` syncs only `NSUserKeyEquivalents` and
the App Shortcuts application list; other shortcut categories, modifier keys
and Services stay local.

If macOS refuses changes to `com.apple.universalaccess`, grant the terminal
running `bcp` (for example Ghostty) Full Disk Access, reopen it and rerun. The
sync keeps local state and reports failure until then.

Shortcut data is pushed automatically to the separate `app-shortcuts` branch
(only `shortcuts.json`); this never touches the working dotfiles branch.
`~/Library/Application Support/mac-sync/app-shortcuts/` holds the baseline,
pending edits and a bare Git transport; keep it, because it distinguishes a
deletion from a Mac that has not yet received a shortcut. A file named `paused`
there pauses sync on that Mac. Independent edits merge; for the same app and
menu title the later edit wins. Deletions stay recorded, pushes retry without
force, and offline Macs keep pending edits. Convergence is hourly, not live.

### Portable app settings

`~/.config/sync/app-preferences.json` shares a reviewed whitelist of interface,
behavior and performance preferences for shared apps (local-only apps are
excluded). `app-preferences.py apply` runs during `mac-sync`; `capture` runs in
`sync-maintain`. Publish with `bcp` from any Mac; there is no master Mac.
Choose sharing per app:

```sh
python3 ~/.config/sync/app-preferences.py list
python3 ~/.config/sync/app-preferences.py enable Raycast
python3 ~/.config/sync/app-preferences.py disable Raycast
bcp
```

Disabling leaves each Mac's current settings intact. Fausto selected Raycast
and Tailscale (Dock visibility only); QuickRecorder, MacWhisper and OrbStack
sharing are off. Full plists and databases stay local; Qalculate's numeric and
formatting preferences are tracked in `~/.config/qalculate/qalc.cfg`.

| Shared app | Settings route and current coverage |
| --- | --- |
| Ghostty, Karabiner-Elements, Visual Studio Code, Hammerspoon | Tracked configuration; privacy permissions stay local. |
| ChatGPT, Claude Code | `codex-technical.json` (plugin choices, MCP servers) and the Claude desktop profile; account connections stay local. |
| QuickRecorder | Encoder, HDR/audio, mouse/background and menu/Dock visibility. Recording areas, microphones and save locations stay local. |
| MacWhisper | App visibility, playback window and completion sound. Models, recordings and credentials stay local. |
| Raycast | Selected interface/navigation preferences. Extensions, aliases and hotkeys need its native export or [Cloud Sync](https://manual.raycast.com/cloud-sync). |
| OrbStack | Menu-bar visibility. VM/container data, limits and networking stay local. |
| Tailscale | Dock visibility only. Identity, routes and connections stay local. |
| Helium | Menu shortcuts, store-extension choices and web-app reminders. Profiles and history stay local. |
| Wispr Flow | Its [account sync](https://docs.wisprflow.ai/articles/5284722493-sync-flow-across-your-devices); shortcuts, microphones and sounds are per-device. |
| Anki | [AnkiWeb](https://docs.ankiweb.net/manual/syncing) for collections. |
| Excel, ProtonVPN, MySielteID, Solves, GitHub Copilot CLI | No reviewed portable profile. |

### Codex technical setup

`~/.config/sync/codex-technical.json` tracks shared plugin/app choices, MCP
servers, the default `high` reasoning effort, features and `air`/`pro`/`studio`
overrides. It never contains credentials. `mac-sync` applies it; `sync-maintain`
captures local on/off changes into that Mac's override instead of changing
every Mac's defaults. `codex-technical.py apply` also mirrors the effective MCP
servers into Claude Code's user scope (see **Claude Code setup**).

MCP servers: Context7 is shared and on for all Macs. Other shared remote
endpoints are defined but off. Browser automation uses the `playwright-cli`
formula and its bundled skill instead of the Playwright MCP (fewer tokens: page
snapshots go to `.playwright-cli/`, which the global gitignore excludes).
`~/.codex/skills/playwright-cli` is a tracked symlink into the formula, so the
skill always matches the installed version; `PLAYWRIGHT_MCP_EXECUTABLE_PATH`
(Claude settings `env` and fish) points it at Helium. Language-server plugins
are enabled per project at local scope; their programs (`pyright`) are shared
formulae. Retired servers (Playwright, QGIS, SolidCraft, Peekaboo, Exa and others) are listed in
`remove_mcp_servers`, so `apply` drops them from both tools. App-specific
servers are never installed on other Macs by a toggle; missing executables are
disabled.

Document, spreadsheet, presentation, visualization and plugin-management
plugins stay enabled. ChatGPT email/Calendar, unused app plugins and rare
cloud MCPs are disabled without disconnecting their ChatGPT.com accounts. The
profile also sets per-app `enabled` controls from reviewed public connector
IDs, since account-managed plugins can otherwise appear enabled; app tools
default to off. See the [configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference).

Change a tool on just this Mac, then publish with the usual workflow:

```sh
python3 ~/.config/sync/codex-technical.py set-mcp context7 on
python3 ~/.config/sync/codex-technical.py set-plugin gmail@openai-curated-remote off
python3 ~/.config/sync/codex-technical.py set-feature computer_use off
python3 ~/.config/sync/codex-technical.py apply
```

Edit the shared JSON entries deliberately to change defaults for all Macs. MCP
headers, OAuth state, API keys and unreviewed local servers stay local and are
never committed; disabled tools keep their credentials. A local stdio server
overrides a same-named shared remote endpoint, and new local command
definitions need review before tracking. `codex-technical.py restore-plugins`
installs missing enabled plugins only. Plugin-provided skills (such as PDF) are
installed by their plugins, not Git. Caches, conversations, account state,
models, thread choices and trusted project paths stay untracked; the shared
reasoning effort is a default, not an override.

### New Mac

1. Follow the root dotfiles bootstrap instructions until the bare repository
   exists.
2. Run `~/.config/sync/install-agent.sh`.
3. Run `mac sync`.
4. Make Homebrew Fish the account login shell:

   ```fish
   grep -qxF /opt/homebrew/bin/fish /etc/shells; or \
       echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells
   chsh -s /opt/homebrew/bin/fish
   ```

5. Open Ghostty and verify that it starts Fish, and that `Cmd-t` and `Cmd-b`
   open a tab and a split.
6. Handle manual sign-ins, licenses, App Store authentication, and macOS
   privacy permissions (Hammerspoon Accessibility, Full Disk Access for the
   terminal when sync asks).

## Machine operating reference

Consult this section for Mac access/power work; the short always-loaded
preferences live in `~/.codex/AGENTS.md`. Commands and inventory are in
`~/README.md`; executable behavior is defined by the existing scripts.

- Identify the current host first; use local commands when already on the
  target. Mac names are `studio`, `air`, `pro`, account `faustozamparelli`,
  home `/Users/faustozamparelli`. Requested SSH, transfers and desktop
  automation are authorized. Never transfer private keys or disable host checks.
- Select a route with `mac-reach NAME` before work: it tries `NAME`
  (Tailscale MagicDNS; `*-ts` are explicit synonyms), `NAME-ip` (Tailscale
  IP, no DNS) and `NAME-lan` (Bonjour), all with canonical HostKeyAlias trust,
  and prints the first alias that answers. A failed remote
  command is not a reason to execute the same task through another route.
- Pro/Air on eduroam cannot rely on peer LAN access. Prefer Tailscale, then
  usable LAN. SSH through Air still depends on Tailscale.
  For Studio scripts use `ssh -o BatchMode=yes studio /bin/sh -s` with a
  literal quoted heredoc. Remote PATH can be minimal; use absolute paths or
  include Homebrew and `/usr/local/bin`. Air's login shell is fish.
- Desktop/browser tools stay on their own host. Use explicit SSH for remote
  commands; forward dev ports with `ssh -N -L 127.0.0.1:LOCAL:127.0.0.1:REMOTE studio`.
  Sessions do not replicate files: start a session on Studio through its SSH
  connection in the app's New session picker; review published branches/PRs in
  the app's PR panel or GitHub, or clone locally when needed. Requested
  runnable review bundles go under the caller’s `~/Developer`. Do not copy live
  app databases or profiles.
- Studio uses the root Tailscale daemon at `100.95.1.50`, always connected.
  Do not reconnect the duplicate GUI client. Check the daemon with the CLI's
  `--socket=/var/run/tailscaled.socket`, not the GUI client's stopped identity.
  Studio may idle with its monitor off/disconnected; keep system sleep=0.
  User accepts an unlocked desktop and declines a VM/Apple Remote Desktop.
  FileVault stays ON: full reboot/power loss needs preboot unlock. No
  independent wake relay exists; do not promise remote wake from true sleep.
- Laptop VPN stays manual. Preserve a user-opened session; agents may start
  Air's VPN when needed and must restore its original stopped/closed state.
  On Pro use an available or user-chosen session. No AC autoconnect, watcher,
  persistent caffeinate or sleep override outside bounded requested sessions.
  The retired Air watcher must stay retired; `retire-tailscale-power.sh`
  handles old copies without disturbing manual VPN sessions.
- `awake start [duration]` defaults to 3h30m on battery/AC, never manages VPN;
  `remote start [duration]` defaults to 12h, AC and Tailscale required. Shared
  helper/state; stop the owning mode before switching. Renewing resets the
  deadline while retaining the original snapshot. Normal sudo only, and
  only on the root-owned helper; `install` is the single step that copies
  the user-writable `~/.local/bin/remote` into it. Expiry
  requests native sleep; stop restores without forcing sleep. Logout/reboot
  restore settings; unplug also ends remote. No unattended wake or lid-close
  guarantee. Inspect `status`, source `~/.local/bin/remote`, and
  `/var/db/com.fausto.remote-mode/last-result.json`; run `test-remote-mode.py`
  for logic checks. Preserve independent assertions and original power settings.
- Air's approved pmset baseline: battery `sleep 1 standby 1 powernap 0
  tcpkeepalive 0 womp 0 ttyskeepawake 0`; AC `sleep 1 standby 1 powernap 0
  tcpkeepalive 1 womp 1 ttyskeepawake 1`. Keep hibernation mode 3 and other
  active-use settings. `air-power-setup` reproduces it with sudo; inspect power
  source using `pmset -g batt`. Closed-lid and wake recovery need live evidence;
  do not keep Air awake to conceal a failed wake path.
- Prefer CLI, app-specific MCP and browser routes for desktop tasks. The UI
  fallback is the Claude desktop app's built-in computer use. Keep macOS
  privacy permissions machine-local.
- Math PDFs use shared `tectonic`/`pandoc`, not full TeX Live. Compile the
  `~/.config/mac-setup/latex-smoke.tex` fixture into a temporary directory;
  warm the cache then verify `--only-cached`. Inspect warnings/rendering.
  LuaLaTeX, Biber and shell-escape workflows require a project-specific review.

### Project placement and handoff

Studio is not the default (its Wi-Fi was weak): work stays on the session's
Mac and Fausto sends work to another Mac explicitly, by picking its SSH
connection in the app's New session picker. Agents may suggest Studio for long
runs. When work is placed on Studio, check capacity, active jobs and
repository state, and continue the existing Studio session for the same task;
start a new one only on request.

Keep full projects, datasets and heavy outputs on Studio. Follow **Studio
worker** and **Review Studio results** in `~/README.md` for checkout locations,
session worktrees, requested local clones and self-contained GitHub Release bundles.
Preserve repository visibility and existing local work. Include host, exact
checkout/branch, changed/untracked files, report/output paths, checks, and a
runnable command or preview/port with stop instructions in project handoffs.
Preserve scientific evidence and provisional-result labels.

### Claude Code setup

Claude Code is used through its desktop app (Code tab) and shares the Codex
workflow files: `~/.claude/CLAUDE.md` imports `~/.codex/AGENTS.md` and adds
Claude-only model, effort and context rules. Personal skills stay canonical in
`~/.codex/skills`; `~/.claude/skills/NAME` are tracked relative symlinks, and
`mac-sync` links newly added skills and removes links to retired ones.
Claude-managed entries there (`synced`, `.trash`) stay local.

`~/.claude/settings.json` sets Opus at medium effort and, through
`CLAUDE_CODE_SUBAGENT_MODEL`/`CLAUDE_CODE_SUBAGENT_EFFORT`, the same default for
subagents; an agent's own `model`/`effort` frontmatter wins over these.
`~/.claude/agents/Explore.md` replaces the built-in Explore with read-only Haiku
at low effort; `reviewer.md` is a read-only Opus reviewer at high effort. A
model chosen for a session overrides the settings default. Credentials,
sessions, projects and caches under `~/.claude` stay untracked, and `sandbox`
in `settings.json` is not shared.

Claude Code, the Claude desktop app and ChatGPT are shared Homebrew casks
(`claude-code`, `claude`, `chatgpt`); remove any native Claude Code install
(`~/.local/bin/claude`, `~/.local/share/claude`) so `/opt/homebrew/bin/claude`
is the only one on PATH. `codex-technical.py apply` mirrors the MCP servers
effective on this Mac into Claude Code's user scope (`claude mcp add-json
--scope user`). Only servers named in `codex-technical.json` are managed; a
local stdio override, headers, bearer-token variable or env go into
machine-local `~/.claude.json`, never into the snapshot. Gmail, Calendar and
Notion reach Claude as claude.ai connectors.

The Claude desktop app's portable settings live in `app-preferences.json`
(`claudeDesktopPreferences`, `claudeSshConnections`): Remote Control connects
new sessions and excludes no folders, so every Mac's Code sessions appear in
the other Macs' sidebars while their Mac is awake. "Stay reachable" is off
because it holds the app's idle-sleep block even with no agent running. Each
Mac gets the other two as SSH connections in the New session picker (added,
never removed). `app-preferences.py apply` writes them only while the app is
closed and otherwise reports them as deferred. Running sessions keep their own
Remote Control switch; accounts, sessions, folder grants and window state stay
local.

Desktop control: Codex computer use (`features.computer_use` and the
`computer-use@openai-bundled` plugin) is on for all Macs; `mac-sync` applies
the setting and `codex-technical.py restore-plugins` installs the plugin.
Claude Code's built-in computer use loads only in interactive CLI sessions; in
SDK-driven sessions it is not set up, and its standalone `--computer-use-mcp`
server refuses app grants ("not wired to a session"). The desktop app's
computer use stays inside the Claude app. Use desktop control only when no CLI
or app MCP covers the task.

## Agent Contract

Agents working on this setup must follow these rules:

1. Read the short global preferences, this contract and the relevant manual
   sections before changing this setup; do not load unrelated history.
2. Use the bare dotfiles repository; do not recreate tracked configuration.
3. Use VS Code to read and review (it runs no language servers) and Ghostty
   tabs and splits for terminal work; agents write and run the code.
4. Keep this as the only Markdown file under `~/.config`. Update it instead of
   adding repository-specific agent or README files.
5. Do not sync secrets, tokens, browser profiles, histories, caches, keychains,
   databases, or machine-local state.
6. Prefer Homebrew for packages and casks.
7. Treat applications as shared unless Fausto uses a local or skip command;
   keep formulae local unless deliberately added to `packages.txt`.
8. Only entries explicitly recorded in `retired-apps.tsv` may cause app
   removal during sync.
9. Publish completed agent-made Mac changes automatically after relevant checks:
   stage the task's portable configuration, manifests, scripts and documentation,
   commit, and push the bare dotfiles repository without asking again. Preserve
   unrelated or unfinished edits and exclude secrets and machine-local state.
   `mac-app` publishes its manifest targets; App Shortcuts sync publishes only
   its separate `app-shortcuts` data branch.
10. Global app retirement also removes its unused tracked configuration,
    app-specific helpers/tests, keybindings and sync/capture hooks. Publish these
    deletions with the retirement entry, which prevents later reinstall. Missing
    software on one Mac or an offline Mac does not establish global retirement.

For every custom keybinding change:

1. Update `~/.config/keymaps/registry.tsv`, preserving unique IDs.
2. Update the relevant VS Code, Karabiner, Ghostty, Fish, or Hammerspoon
   configuration and include its `km:<id>` marker.
3. Keep modifier roles consistent with the Keyboard Layers section.
4. Run `~/.config/keymaps/keymap-docs` to regenerate the table in this file.
5. Run `~/.config/keymaps/keymap-docs --check` and relevant configuration tests.

Do not add an undocumented binding, reuse a key in one layer, or assign a
modifier a new role without explicit approval.

For periodic sync maintenance:

1. Run `sync-maintain`.
2. Inspect `bare status` and relevant diffs.
3. Report installations and any one-time permissions still needed.
4. Commit and push the completed changes automatically after checks. For a
   scoped agent task, use explicit paths and a descriptive message so unrelated
   concurrent edits stay intact; `bcp` remains available for interactive use.
5. Reconcile reachable Macs with the published version and report any network,
   permission or push failure. Never silently leave completed changes unpublished.

For a new Mac, verify `bare pull --ff-only` and `bare status`, run the installer
and maintenance script, then report missing manual sign-ins and permissions.

## Maintenance Checks

For personal skill edits, run
`uv run --no-project --with pyyaml python ~/.codex/skills/.system/skill-creator/scripts/quick_validate.py ~/.codex/skills/NAME`
for each changed personal skill. Maintenance stages the personal skills listed
explicitly in `maintain.sh`; managed skills and plugin caches stay untracked.

Use these after changing the setup:

```fish
keymap-docs --check
bash -n ~/.local/bin/mac-app ~/.local/bin/mac-sync ~/.config/sync/*.sh ~/.config/mac-setup/*.sh
python3 ~/.config/sync/test-mac-sync.py
python3 ~/.config/sync/test-bcp.py
python3 ~/.config/sync/test-vscode-local.py
python3 ~/.config/sync/test-background-cleanup.py
python3 ~/.config/sync/test-helium-apps.py
/usr/bin/python3 ~/.config/sync/test-helium-extensions.py
/usr/bin/python3 ~/.config/sync/test-mac-commands.py
/usr/bin/python3 ~/.config/sync/test-manual-actions.py
python3 ~/.config/sync/helium-apps.py check
jq empty ~/.config/karabiner/karabiner.json
plutil -lint ~/.config/mac-setup/com.fausto.mac-sync.plist
mac-sync --no-pull
ghostty +validate-config --config-file=$HOME/.config/ghostty/config
fish --no-execute ~/.config/fish/config.fish
```

The full suite needs Homebrew's Python first on PATH (Apple's Python cannot run
the `tomllib` checks):
`PATH=/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:$PATH just --justfile ~/.config/mac-setup/justfile check`.

Some health output is informational. Report exact failures instead of hiding
them. Keep the setup small: add a plugin or tool only when it removes recurring
friction that existing tools cannot solve clearly.

The custom `research-handoff` skill is retired on all Macs; after `bare pull`,
`python3 ~/.config/sync/codex-technical.py apply` removes a local copy.

## Security baseline

The scheduled `mac-sync --scheduled --quiet` job exchanges shortcut JSON on
its separate branch, then checks local manifests for missing apps and
packages. It does not fetch or execute incoming dotfiles, install apps or
extensions, rewrite app preferences or delete retired data.
`~/.local/state/mac-sync/check.json` suppresses repeated unchanged reports.
`mac-sync --check` checks without even exchanging shortcut data. Manual checks
return 1 for manifest drift; scheduled checks report drift without failing.
Exit 2 means an execution error. A plain `mac-sync` applies the current
checkout without pulling; `--pull` is explicit and refuses incoming changes
while tracked or staged work is dirty. `mac-update` keeps its own policy.

`python3 ~/.config/mac-setup/security-baseline.py user` restricts known
credential files to 0600. Its explicit `system` mode requires sudo; it removes
the obsolete Vorssaint sudo rule (archived root-only in
`/var/db/com.fausto.mac-security/`), protects Studio's daemon directory without
restarting Tailscale, enables the firewall with SSH/Tailscale exceptions, and
removes the Public Folder SMB share and guest access. It installs no daemon or
passwordless sudo permission. FileVault enrollment and recovery are
machine-local. Fausto declined Time Machine and extra cross-Mac copies:
GitHub and iCloud are the recovery routes, only pushed content is recoverable
from GitHub, and loss of local-only work is accepted.

Verify with `python3 ~/.config/sync/test-sync-check.py`, the sync tests,
`mac-sync --check`, `fdesetup status`, and the firewall/ownership checks.

### Studio worker setup

Studio is an always-on worker. Its `machines/mac-studio.{tsv,skip}` link to
Pro's manifests; the Air stays minimal. Repositories live in `~/Developer`;
review Studio's actual checkout through VS Code Remote - SSH or published
branches rather than syncing live repositories through cloud folders.
`~/README.md` (**Studio worker**) covers worktrees and review.

Tailscale: Studio has two Tailscale identities on the same Mac. The canonical
`studio` (100.95.1.50) is the root system daemon and must stay connected.
`sudo /usr/bin/python3 ~/.config/mac-setup/studio-worker-setup.py` sets
KeepAlive with 10-second throttling on that daemon, enables its launchd label
before bootstrap, and preserves sleep=0 and autorestart=1; no polling job is
added. The duplicate GUI client `mac-studio` (100.122.117.87) must stay
stopped: its network extension has reconnected on its own before and broke
`ssh studio`. If that happens, recover through `studio-ip`/`studio-lan` or the
GUI IP, quit the app and run `tailscale down --accept-risk=lose-ssh` against
the GUI client. Deleting the `mac-studio` node in the admin console is left to
Fausto; `mac-reach` warns when it is online. Check the daemon with
`/Applications/Tailscale.app/Contents/MacOS/Tailscale --socket=/var/run/tailscaled.socket status --json`.

SSH: shared config pins canonical Studio trust with HostKeyAlias and defines
`NAME-ts`, `NAME-ip` and `NAME-lan` (`NAME.local`) aliases for every Mac. Cross-Mac
LAN routes are only verified when the Macs share a network. Pro and Studio
advertise the same login public key; separating them needs a deliberate
rotation, not deletion of a working authorization.

Power and desktop: Studio keeps system sleep=0 and display sleep 0 with wake
for network on and the screen lock off; the monitor may be turned off. A
sleeping Studio cannot receive its own wake request, and no other always-on
device exists at its location, so remote wake from true sleep is not
available ([background](https://tailscale.com/blog/wake-on-lan-tailscale-upsnap)).
FileVault stays on: after a reboot or power loss, the preboot unlock must
happen before SSH works again. Do not disable encryption or enable automatic
login to hide this. Fausto accepted an unlocked desktop and declined Apple
Remote Desktop's lock screen and a VM; no screen curtain or lock bypass is
installed. Screen Sharing over Tailscale (port 5900) works. Password-free
desktop resumption after display sleep is unverified (macOS still reported
`CGSSessionScreenIsLocked=true` in an earlier check).
