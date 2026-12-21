#!/usr/bin/env bash
#
# bootstrap.sh — one-command setup for a new Arch Linux PC.
#
# Idempotent: safe to re-run. Creates/repairs everything needed for the
# rice-switcher + chezmoi dotfile system to work from a fresh clone.
#
# Run as your NORMAL user — do NOT use sudo. Package installs (paru/pacman)
# and the system-file step use sudo internally; chezmoi and clones stay
# user-owned. If launched under sudo, it re-executes as the invoking user.
#
# Usage:
#   ./bootstrap.sh [--compositor hyprland|umbriel] [--no-autologin]
#                  [--no-desktop] [--rice-base PATH] [--rice NAME] [--ssh]
#
# Defaults: compositor=hyprland, autologin=on, desktop=on, HTTPS clones.
# --ssh uses git@github.com URLs (needs your SSH key set up first).
#
set -euo pipefail

# ── Drop root: if launched under sudo, re-exec as the invoking user ───────
if [[ $EUID -eq 0 ]] && [[ -n "${SUDO_USER:-}" ]] && [[ "$SUDO_USER" != "root" ]]; then
  exec sudo -u "$SUDO_USER" "$0" "$@"
fi

# ── Config ────────────────────────────────────────────────────────────────
DOTFILES_REPO="https://github.com/Kanapech/dotfiles.git"
RICE_SWITCHER_REPO="https://github.com/Kanapech/rice-switcher.git"

COMPOSITOR="hyprland"
AUTOLOGIN=1
DESKTOP=1
RICE_BASE="$HOME/.local/share/rices"
RICE=""

# ── Args ──────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --compositor)   [[ $# -ge 2 ]] || { echo "[error] --compositor needs a value" >&2; exit 1; }; COMPOSITOR="$2"; shift 2 ;;
    --no-autologin) AUTOLOGIN=0; shift ;;
    --no-desktop)   DESKTOP=0; shift ;;
    --rice-base)    [[ $# -ge 2 ]] || { echo "[error] --rice-base needs a value" >&2; exit 1; }; RICE_BASE="$2"; shift 2 ;;
    --rice)         [[ $# -ge 2 ]] || { echo "[error] --rice needs a value" >&2; exit 1; }; RICE="$2"; shift 2 ;;
    --ssh)          DOTFILES_REPO="git@github.com:Kanapech/dotfiles.git"; RICE_SWITCHER_REPO="git@github.com:Kanapech/rice-switcher.git"; shift ;;
    -h|--help)      awk 'NR>1{if(/^#/){sub(/^# ?/,"");print}else{exit}}' "$0"; exit 0 ;;
    *)              echo "[error] unknown arg: $1" >&2; exit 1 ;;
  esac
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[warn]\033[0m %s\n' "$*" >&2; }

# ── Package manager ───────────────────────────────────────────────────────
pkg_install() {
  local pkgs=("$@")
  if command -v paru >/dev/null; then
    paru -S --needed "${pkgs[@]}"
  elif command -v yay >/dev/null; then
    yay -S --needed "${pkgs[@]}"
  else
    sudo pacman -S --needed "${pkgs[@]}"
  fi
}

# ── 1. Core dependencies ──────────────────────────────────────────────────
log "Installing core dependencies (fish dasel jq chezmoi lua)"
if ! command -v paru >/dev/null && ! command -v yay >/dev/null; then
  log "No AUR helper found — installing paru (official repo, needed for dasel)"
  sudo pacman -S --needed paru || warn "could not install paru"
fi
if command -v paru >/dev/null || command -v yay >/dev/null; then
  pkg_install fish dasel jq chezmoi lua
else
  warn "no paru/yay — dasel (AUR) may not install via pacman alone"
  pkg_install fish jq chezmoi lua
fi
for b in fish dasel jq chezmoi luac; do
  command -v "$b" >/dev/null || warn "$b not found after install"
done

# ── 2. Desktop dependencies (optional) ────────────────────────────────────
if [[ "$DESKTOP" -eq 1 ]]; then
  log "Installing desktop packages"
  pkg_install hyprland rofi waybar swaync wlogout hyprpaper hyprlock hypridle noctalia umbriel \
    || warn "some desktop packages failed to install"
fi

# ── 2b. GPU: NVIDIA drivers + modeset check ───────────────────────────────
if command -v lspci >/dev/null && lspci | grep -qi nvidia; then
  log "NVIDIA GPU detected — installing drivers"
  pkg_install nvidia nvidia-utils || warn "NVIDIA drivers failed to install"
  modeset="$(cat /sys/module/nvidia_drm/parameters/modeset 2>/dev/null || echo unknown)"
  if [[ "$modeset" != "Y" ]]; then
    warn "nvidia_drm.modeset='$modeset' (not Y) — enable nvidia_drm.modeset=1 in kernel cmdline and reboot; compositor may fail otherwise"
  fi
fi

# ── 3. Ensure dotfiles at ~/.local/share/chezmoi ──────────────────────────
CHEZMOI_SRC="$HOME/.local/share/chezmoi"
if [[ ! -d "$CHEZMOI_SRC/.git" ]]; then
  log "Cloning dotfiles into $CHEZMOI_SRC"
  git clone "$DOTFILES_REPO" "$CHEZMOI_SRC"
fi

# ── 4. Clone rice-switcher ────────────────────────────────────────────────
RS_DIR="$HOME/.config/fish/functions/rice_switcher"
if [[ ! -d "$RS_DIR/.git" ]]; then
  log "Cloning rice-switcher into $RS_DIR"
  mkdir -p "$(dirname "$RS_DIR")"
  git clone "$RICE_SWITCHER_REPO" "$RS_DIR"
fi

# ── 5. Fish config (sourcing loop) ────────────────────────────────────────
FISH_CONFIG="$HOME/.config/fish/config.fish"
MARKER="# >>> rice-switcher bootstrap >>>"
if [[ ! -f "$FISH_CONFIG" ]]; then
  log "Writing $FISH_CONFIG"
  mkdir -p "$(dirname "$FISH_CONFIG")"
  cat > "$FISH_CONFIG" <<EOF
$MARKER
for f in ~/.config/fish/functions/rice_switcher/*.fish
    source \$f
end
fish_add_path -g -p ~/.local/bin
EOF
elif ! grep -qF "$MARKER" "$FISH_CONFIG"; then
  log "Appending rice sourcing loop to $FISH_CONFIG"
  cat >> "$FISH_CONFIG" <<EOF

$MARKER
for f in ~/.config/fish/functions/rice_switcher/*.fish
    source \$f
end
EOF
fi

# ── 6. Seed runtime state (skip first-run prompt) ─────────────────────────
RS_CONFIG_DIR="$HOME/.config/rice-switcher"
mkdir -p "$RS_CONFIG_DIR"
if [[ ! -f "$RS_CONFIG_DIR/config.fish" ]]; then
  log "Seeding RICE_BASE=$RICE_BASE"
  echo "set -gx RICE_BASE $RICE_BASE" > "$RS_CONFIG_DIR/config.fish"
fi

# ── 7. Seed rice.active + chezmoi init/apply ──────────────────────────────
if [[ -n "$RICE" ]]; then
  log "Seeding rice.active = $RICE"
  sed -i "s/^active = .*/active = \"$RICE\"/" "$CHEZMOI_SRC/.chezmoidata.toml"
fi
log "chezmoi init (prompts for 'machine' once per machine)"
chezmoi init || warn "chezmoi init reported issues"
log "chezmoi apply"
chezmoi apply --no-tty || warn "chezmoi apply reported issues"

# ── 8. rice switch ────────────────────────────────────────────────────────
ACTIVE=$(sed -n 's/^active = "\(.*\)"/\1/p' "$CHEZMOI_SRC/.chezmoidata.toml")
[[ -z "$ACTIVE" ]] && ACTIVE="noctalia"
log "rice switch $ACTIVE"
fish --no-config -c "source $RS_DIR/rice.fish; rice switch $ACTIVE" \
  || warn "rice switch reported issues (check: rice status / rice doctor)"

# ── 9. System pieces (sudo) ───────────────────────────────────────────────
log "Installing system pieces"
sudo mkdir -p /etc/rice /usr/local/share/wayland-sessions

sudo tee /usr/local/bin/rice-session-launch >/dev/null <<'EOF'
#!/bin/bash
# Launch the compositor chosen by `rice session <hyprland|umbriel>`
choice="$(cat /etc/rice/compositor 2>/dev/null)"
case "$choice" in
    umbriel) exec /usr/bin/start-umbriel ;;
    *)       exec /usr/bin/start-hyprland ;;
esac
EOF
sudo chmod +x /usr/local/bin/rice-session-launch

sudo tee /usr/local/share/wayland-sessions/rice.desktop >/dev/null <<'EOF'
[Desktop Entry]
Name=Rice
Comment=Compositor selected by rice-switcher
Exec=/usr/local/bin/rice-session-launch
Type=Application
EOF

echo "$COMPOSITOR" | sudo tee /etc/rice/compositor >/dev/null

if [[ "$AUTOLOGIN" -eq 1 ]]; then
  sudo mkdir -p /etc/sddm.conf.d
  sudo tee /etc/sddm.conf.d/autologin.conf >/dev/null <<EOF
[Autologin]
User=$(whoami)
Session=rice
EOF
fi

# ── 10. Verify ────────────────────────────────────────────────────────────
log "Verifying"
fish --no-config -c "source $RS_DIR/rice.fish; rice status"  || true
fish --no-config -c "source $RS_DIR/rice.fish; rice doctor" || true

log "Done. Log out/in to pick up the 'Rice' session entry."