# Terminal Dotfiles — oh-my-zsh + oh-my-posh

A consistent terminal experience across **WSL2 (zsh)** and **Windows PowerShell**.
Both shells share a single oh-my-posh theme with identical prompt segments and
matching aliases/functions so muscle memory transfers between environments.

---

## Repository Layout

```
.
├── install.sh                              # WSL2 bootstrap
├── install.ps1                             # PowerShell bootstrap
├── theme.omp.json                          # Shared oh-my-posh theme
├── zsh/
│   ├── .zshrc                              # oh-my-zsh + oh-my-posh init
│   ├── .zsh_aliases                        # Aliases (git, kubectl, az, docker, tf…)
│   └── .zsh_functions                      # kctx, kns, azsub, tfws, dctx…
└── powershell/
    ├── Microsoft.PowerShell_profile.ps1    # PS profile: omp + PSReadLine
    ├── aliases.ps1                         # Matching PS aliases
    └── functions.ps1                       # Matching PS functions
```

---

## Quick Start

### WSL2

```bash
git clone https://github.com/ipartington/dotfiles ~/dotfiles
cd ~/dotfiles
bash install.sh
exec zsh
```

### PowerShell (Windows Terminal — run as Administrator)

```powershell
git clone https://github.com/ipartington/dotfiles "$HOME\dotfiles"
cd "$HOME\dotfiles"
.\install.ps1
```

Then open a new PowerShell window.

---

## Prompt Segments

The two-line prompt is defined in `theme.omp.json`:

**Line 1 — left to right:**

| Segment | Shows |
|---|---|
| `os` | OS icon ( / ) |
| `path` | Truncated CWD, home-folded |
| `git` | Branch + dirty/clean + ahead/behind + staged/unstaged |
| `kubectl` | Current context + namespace |
| `azure` | Active subscription name |
| `docker` | Active Docker context (hidden when `default`) |
| `terraform` | Workspace name (hidden outside tf directories) |

**Line 2 — right-aligned:**

| Segment | Shows |
|---|---|
| `node` | Node version (inside node projects only) |
| `python` | Venv + version (inside python projects only) |
| `executiontime` | Last command duration (> 2 s only) |
| `battery` | % + state icon (hidden at 100 %) |
| `time` | HH:mm |

**Line 2 left — exit code indicator:** `✓` (green) or `✗ <code>` (red).

---

## Font Setup

A **Nerd Font** is required for prompt icons.
The install scripts download **JetBrainsMono Nerd Font** automatically.

### Windows Terminal

1. Open Settings → select your WSL/PowerShell profile
2. Appearance → Font face → `JetBrainsMono Nerd Font Mono`
3. Save and restart the terminal

### VS Code integrated terminal

Add to `settings.json`:

```json
"terminal.integrated.fontFamily": "JetBrainsMono Nerd Font Mono"
```

---

## Aliases Reference

| Alias | Command |
|---|---|
| `k` | `kubectl` |
| `kgp` | `kubectl get pods` |
| `kex` | `kubectl exec -it` |
| `kctx` | Context switcher (fzf) |
| `kns` | Namespace switcher (fzf) |
| `tf` | `terraform` |
| `tfi/tfp/tfa` | init / plan / apply |
| `tfws` | Workspace switcher (fzf) |
| `azsub` | Subscription switcher (fzf) |
| `azlogin` | `az login --use-device-code` |
| `dps` | `docker ps` |
| `dex` | `docker exec -it` |
| `dctx` | Docker context switcher (fzf) |
| `g` | `git` |
| `gs` | `git status` |
| `glog` | Pretty git log graph |

---

## Functions Reference

| Function | Description |
|---|---|
| `kctx [ctx]` | Switch kubectl context (fzf if no arg) |
| `kns [ns]` | Switch kubectl namespace (fzf if no arg) |
| `azsub [sub]` | Switch Azure subscription (fzf if no arg) |
| `dctx [ctx]` | Switch Docker context (fzf if no arg) |
| `tfws [ws]` | Switch Terraform workspace (fzf if no arg) |
| `mkcd <dir>` | `mkdir` + `cd` in one |
| `extract <file>` | Universal archive extractor |
| `portcheck <port>` | Show what's listening on a port |
| `kubeforward <prefix> <lport> <rport> [ns]` | kubectl port-forward shorthand |

---

## Updating

**oh-my-posh** — updates itself on each new install run, or manually:

```bash
# WSL
sudo sh -c "curl -fsSL https://ohmyposh.dev/install.sh | bash -s -- -d /usr/local/bin"

# PowerShell
winget upgrade JanDeBloem.oh-my-posh
```

**zsh plugins** — re-run `install.sh` (it does `git pull` on existing clones).

---

## Prerequisites

### WSL2

- `curl`, `git` (usually pre-installed)
- Internet access for downloads

### PowerShell / Windows

- PowerShell 7+ recommended (`winget install Microsoft.PowerShell`)
- `winget` (pre-installed on Windows 11; Windows 10: install App Installer)
- Run `install.ps1` as **Administrator** for symlink creation

---

## Troubleshooting

**Icons show as boxes/question marks** → Font not set correctly. See Font Setup above.

**`kubectl` segment always visible / shows wrong context** → oh-my-posh reads
`~/.kube/config`. If `KUBECONFIG` env var points elsewhere, set it in `.zshrc` /
PS profile before oh-my-posh initialises.

**`az` segment not showing** → Run `az login --use-device-code` first. The
segment requires an active session in `~/.azure/`.

**`terraform` segment not showing** → Must be inside a directory with `.terraform/`
or `*.tf` files for oh-my-posh to display the segment.

**`azsub` fzf picker shows garbled output** → Ensure `jq` is installed
(`sudo apt install jq` / `winget install jqlang.jq`). The function falls back to
a simpler parser without jq.
