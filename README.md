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

## Troubleshooting

### Session bounces back to the greeter
- Check the compositor logs: `journalctl --user -xeu umbriel.service` (or the hyprland equivalent).
- **Hybrid-GPU laptops**: forcing `__EGL_VENDOR_LIBRARY_FILENAMES` to the NVIDIA vendor breaks EGL when the panel (`eDP-1`) is on the Intel iGPU. The env templates gate the NVIDIA vars to `machine = main`; non-main machines use the Intel iGPU. NVIDIA stays available for games via PRIME offload.
- **Missing binaries / bad knob**: run `rice doctor` — it checks session binaries, the `/etc/rice/compositor` knob, the `rice.desktop` entry, and NVIDIA modeset.

### "include not found" / "module not found" on a non-main machine
chezmoi does **not** create files whose template renders to empty, so a required `[include]` (umbriel) or `require` (hyprland) of such a file crashes the compositor. Keep machine-specific files in `[include.optional]` and gate `require`s on `machine` so non-main machines never reference a missing file.

### Stuck in a login → crash → greeter loop
SDDM autologin retries the failing session. Break the loop by switching to a TTY (Ctrl+Alt+F3), fixing the config, or removing `/etc/sddm.conf.d/autologin.conf`.
