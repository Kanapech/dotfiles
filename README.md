# dotfiles

Personal dotfiles with a generic rice management system built on [chezmoi](https://www.chezmoi.io/).

## Setup on a new computer

1. **Clone the repo**:
   ```bash
   git clone https://github.com/yourusername/chezmoi ~/.local/share/chezmoi
   ```

2. **Run bootstrap**:
   ```bash
   cd ~/.local/share/chezmoi
   ./bootstrap.sh
   ```

   Bootstrap will:
   - Install dependencies (chezmoi, rice-switcher, etc.).
   - Prompt for your **machine name** (e.g., `main`, `laptop`, `server`).
   - Apply the dotfiles based on your machine name.
   - Install only the chosen compositor (`--compositor hyprland|umbriel`, default `hyprland`) plus the active rice's `packages = [...]` declared in its `manifest.toml` (base + inherited). Use `--no-desktop` to skip desktop packages, `--no-nvidia` to skip the NVIDIA driver step, `--no-aur` to avoid installing an AUR helper, `--display-manager auto|sddm|greetd|none` to override autologin detection, and `--rice <name>` to pick the active rice.

3. **Machine-specific configs**:
   - Templates branch on `.machine` (set during bootstrap).
   - `main` → full config (3 monitors, workspace rules, monitor-specific window rules).
   - Any other name → empty config (auto-detect monitors, no monitor-specific rules).

4. **Rice selection**:
   - Bootstrap seeds `rice.active` in `.chezmoidata.toml`.
   - Use `rice-menu` or `rice-cycle` to switch rices.

## Machine-specific templates

Templates branch on `.machine` (stored in `~/.config/chezmoi/chezmoi.toml`):

- **Hyprland**: `env.lua`, `monitors.lua`, `workspaces.lua`, `rules.lua`.
- **Umbriel**: `monitors.toml`, `rules.toml`.

To add a new machine config:
1. Set `machine` in `~/.config/chezmoi/chezmoi.toml`.
2. Add a branch in the relevant template (e.g., `{{- if eq (index . "machine" | default "default") "laptop" -}}`).
3. Re-run `chezmoi apply`.

## Adding a new rice

A rice is a directory under `~/.local/share/rices/<name>/` (source: `dot_local/share/rices/<name>/` in this repo). Each rice declares its layout in `manifest.toml` and only carries what makes it different from the shared core — everything else comes from `base/` or the compositor config.

### Layout

```
rices/<name>/
├── manifest.toml          # metadata, inherit, scripts, symlinks, validate
├── hypr/                  # Hyprland side
│   ├── keybinds.lua       # shell binds; requires base binds-core first
│   ├── rules.lua          # shell rules; requires base rules-core first
│   ├── colors.lua         # requires base colors-core
│   ├── execs.lua          # requires base execs-core (+ rice-specific startup)
│   └── general.lua        # rice-specific compositor settings (optional)
├── umbriel/               # Umbriel side
│   ├── keybinds.toml      # shell binds ([keybinds] header!)
│   └── rules.toml         # shell window/layer rules ([[window_rule]]/[[layer_rule]])
├── scripts/
│   ├── start.sh           # idempotent: starts shell processes (bar, shell, wallpaper)
│   └── stop.sh            # idempotent: kills them; NEVER kill lockers
└── <shell dirs>           # e.g. waybar/, swaync/, noctalia/ — symlinked by manifest
```

### Steps

1. **Copy the closest rice** (`cp -r rices/default rices/<name>` is a good start) and edit `manifest.toml`:
   - `packages = [...]` (top-level, before the first table): packages the rice needs; bootstrap installs them for the active rice and `rice switch` offers to install them if missing
   - `[metadata]`: author, version, description
   - `[inherit]`: `base = "base"` (gives you hypridle/hyprlock, rofi, yazi, kitty symlinks)
   - `[scripts]`: `start`/`stop` (declared; the switcher runs them by path)
   - `[symlinks]`: `"<rice-relative path>" = "~/.config/<target>"` for each shell config dir
   - `[validate]`: e.g. `lua = "luac -p hypr/*.lua"` (run by `rice doctor`)

2. **Hyprland** (`hypr/*.lua`): each file starts with `require("../../.local/share/rices/base/hypr/<x>-core")` and then adds only shell-specific binds/rules/colors/execs. Do **not** re-add core binds — they're already in the core file and you'd double-bind keys.

3. **Umbriel** (`umbriel/*.toml`): keybinds need the `[keybinds]` table header or Umbriel rejects the file. Screenshots: bind **one** system only — your shell's (`noctalia msg screenshot-*`) *or* Umbriel-native (`screenshot-output`/`screenshot-region`), never both.

4. **Scripts**: `start.sh`/`stop.sh` must be idempotent (safe to run twice) and executable (`chmod +x`). Ownership rules: start.sh owns shell processes + sunshine; execs-core owns D-Bus/keyring/cursor. Never kill lockers in stop.sh (remote-access machine).

5. **Validate and switch**:
   ```bash
   rice doctor <name>     # manifest, scripts, symlinks, custom validators
   rice switch <name>     # chezmoi apply + symlinks + stop/start
   rice list              # confirm active
   ```

No compositor-config edits are needed: `hyprland.lua.tmpl` and `config.toml.tmpl` reference the rice by `{{ .rice.active }}` via `[include.optional]`, so a missing `umbriel/` dir just means core binds only.

## Troubleshooting

### Session bounces back to the greeter
- Check the compositor logs: `journalctl --user -xeu umbriel.service` (or the hyprland equivalent).
- **Hybrid-GPU laptops**: forcing `__EGL_VENDOR_LIBRARY_FILENAMES` to the NVIDIA vendor breaks EGL when the panel (`eDP-1`) is on the Intel iGPU. The env templates gate the NVIDIA vars to `machine = main`; non-main machines use the Intel iGPU. NVIDIA stays available for games via PRIME offload.
- **Missing binaries / bad knob**: run `rice doctor` — it checks session binaries, the `/etc/rice/compositor` knob, the `rice.desktop` entry, and NVIDIA modeset.

### "include not found" / "module not found" on a non-main machine
chezmoi does **not** create files whose template renders to empty, so a required `[include]` (umbriel) or `require` (hyprland) of such a file crashes the compositor. Keep machine-specific files in `[include.optional]` and gate `require`s on `machine` so non-main machines never reference a missing file.

### Umbriel rejects rice keybinds/rules ("unknown key Mod+R")
Include files under `rices/<name>/umbriel/` must declare the right table header: `[keybinds]` for keybinds, `[[window_rule]]`/`[[layer_rule]]` for rules. A file with bare `"<chord>" = "..."` entries is invalid TOML for Umbriel and the whole config is rejected. Run `umbriel config validate` after editing.

### Stuck in a login → crash → greeter loop
SDDM autologin retries the failing session, and greetd's `[initial_session]` does the same at boot. Break the loop by switching to a TTY (Ctrl+Alt+F3), fixing the config, or removing `/etc/sddm.conf.d/autologin.conf` (SDDM) / the `[initial_session]` block in `/etc/greetd/config.toml` (greetd). Bootstrap detects the active display manager; override with `--display-manager auto|sddm|greetd|none`.
