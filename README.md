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
