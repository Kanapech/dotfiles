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
#                  [--display-manager auto|sddm|greetd|none]
#                  [--no-desktop] [--no-nvidia] [--no-aur]
#                  [--rice-base PATH] [--rice NAME] [--ssh]
#
# Defaults: compositor=hyprland, autologin=on, display-manager=auto,
#           desktop=on, nvidia=on, aur=on, HTTPS clones.
# --display-manager auto detects the active display manager via systemd and
# asks interactively when that fails; --no-autologin skips the config step.
# Only the chosen compositor and the active rice's declared packages are
# installed; --no-desktop skips all desktop packages, --no-nvidia skips the
# NVIDIA driver step, and --no-aur avoids auto-installing an AUR helper.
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
DISPLAY_MANAGER="auto"
DESKTOP=1
NVIDIA=1
AUR=1
RICE_BASE="$HOME/.local/share/rices"
RICE=""
CHEZMOI_SRC="$HOME/.local/share/chezmoi"
RS_DIR="$HOME/.config/fish/functions/rice_switcher"

# ── Args ──────────────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --compositor)   [[ $# -ge 2 ]] || { echo "[error] --compositor needs a value" >&2; exit 1; }; COMPOSITOR="$2"; shift 2 ;;
    --no-autologin) AUTOLOGIN=0; shift ;;
    --display-manager) [[ $# -ge 2 ]] || { echo "[error] --display-manager needs a value" >&2; exit 1; }; DISPLAY_MANAGER="$2"; shift 2 ;;
    --no-desktop)   DESKTOP=0; shift ;;
    --no-nvidia)    NVIDIA=0; shift ;;
    --no-aur)       AUR=0; shift ;;
    --rice-base)    [[ $# -ge 2 ]] || { echo "[error] --rice-base needs a value" >&2; exit 1; }; RICE_BASE="$2"; shift 2 ;;
    --rice)         [[ $# -ge 2 ]] || { echo "[error] --rice needs a value" >&2; exit 1; }; RICE="$2"; shift 2 ;;
    --ssh)          DOTFILES_REPO="git@github.com:Kanapech/dotfiles.git"; RICE_SWITCHER_REPO="git@github.com:Kanapech/rice-switcher.git"; shift ;;
    -h|--help)      awk 'NR>1{if(/^#/){sub(/^# ?/,"");print}else{exit}}' "$0"; exit 0 ;;
    *)              echo "[error] unknown arg: $1" >&2; exit 1 ;;
  esac
done

case "$COMPOSITOR" in
  hyprland|umbriel) ;;
  *) echo "[error] --compositor must be hyprland or umbriel" >&2; exit 1 ;;
esac

case "$DISPLAY_MANAGER" in
  auto|sddm|greetd|none) ;;
  *) echo "[error] --display-manager must be auto, sddm, greetd, or none" >&2; exit 1 ;;
esac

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

# ── 1. Ensure dotfiles at ~/.local/share/chezmoi ──────────────────────────
if [[ ! -d "$CHEZMOI_SRC/.git" ]]; then
  log "Cloning dotfiles into $CHEZMOI_SRC"
  git clone "$DOTFILES_REPO" "$CHEZMOI_SRC"
fi

# ── 2. Core dependencies ──────────────────────────────────────────────────
log "Installing core dependencies (fish dasel jq chezmoi lua)"
if command -v dasel >/dev/null; then
  log "dasel already installed — no AUR helper needed"
  pkg_install fish jq chezmoi lua
elif [[ "$AUR" -eq 1 ]]; then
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
else
  warn "--no-aur set and dasel is missing — dasel is AUR-only, install it manually"
  pkg_install fish jq chezmoi lua
fi
for b in fish dasel jq chezmoi luac; do
  command -v "$b" >/dev/null || warn "$b not found after install"
done

# ── Rice package resolution (manifest packages = [...]) ────────────────────
manifest_packages() {
  [[ -f "$1" ]] || return 0
  dasel query -i toml -o json 'packages' < "$1" 2>/dev/null \
    | jq -r 'if type == "array" then .[] else empty end' 2>/dev/null || true
}

rice_packages() {
  local dir="$CHEZMOI_SRC/dot_local/share/rices/$1"
  local seen=" "
  while [[ -n "$dir" && -f "$dir/manifest.toml" && "$seen" != *" $dir "* ]]; do
    seen+="$dir "
    manifest_packages "$dir/manifest.toml"
    local base
    base="$(dasel query -i toml -o json 'inherit.base' < "$dir/manifest.toml" 2>/dev/null | tr -d '"' || true)"
    [[ -z "$base" || "$base" == "null" ]] && break
    dir="$CHEZMOI_SRC/dot_local/share/rices/$base"
  done | awk 'NF && !seen[$0]++'
}

ACTIVE_RICE="$RICE"
if [[ -z "$ACTIVE_RICE" ]]; then
  ACTIVE_RICE="$(sed -n 's/^active = "\(.*\)"/\1/p' "$CHEZMOI_SRC/.chezmoidata.toml" 2>/dev/null | head -1)"
fi
[[ -z "$ACTIVE_RICE" ]] && ACTIVE_RICE="noctalia"

# ── 3. Desktop packages (chosen compositor + active rice deps) ─────────────
if [[ "$DESKTOP" -eq 1 ]]; then
  if ! command -v dasel >/dev/null; then
    warn "dasel unavailable — cannot read rice packages; installing compositor only"
    pkg_install "$COMPOSITOR" || warn "some desktop packages failed to install"
  else
    active_pkgs=()
    mapfile -t active_pkgs < <(rice_packages "$ACTIVE_RICE")
    log "Installing desktop packages (compositor: $COMPOSITOR, rice: $ACTIVE_RICE: ${active_pkgs[*]:-none})"
    pkg_install "$COMPOSITOR" "${active_pkgs[@]}" || warn "some desktop packages failed to install"
  fi
fi

# ── 3b. GPU: NVIDIA drivers + modeset check ────────────────────────────────
if [[ "$DESKTOP" -eq 1 && "$NVIDIA" -eq 1 ]]; then
  has_nvidia=0
  for dev in /sys/bus/pci/devices/*/vendor; do
    [[ -r "$dev" ]] || continue
    [[ "$(cat "$dev")" == "0x10de" ]] && { has_nvidia=1; break; }
  done
  if [[ "$has_nvidia" -eq 1 ]]; then
    if pacman -T nvidia-utils >/dev/null 2>&1; then
      log "NVIDIA GPU detected — driver provider already installed, skipping"
    else
      log "NVIDIA GPU detected — installing nvidia + nvidia-utils"
      pkg_install nvidia nvidia-utils || warn "NVIDIA drivers failed to install"
    fi
    modeset="$(cat /sys/module/nvidia_drm/parameters/modeset 2>/dev/null || echo unknown)"
    if [[ "$modeset" != "Y" ]]; then
      warn "nvidia_drm.modeset='$modeset' (not Y) — enable nvidia_drm.modeset=1 in kernel cmdline and reboot; compositor may fail otherwise"
    fi
  fi
fi

# ── 4. Clone rice-switcher ────────────────────────────────────────────────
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

# ── Display manager autologin helpers ─────────────────────────────────────
detect_display_manager() {
  local unit=""
  if command -v systemctl >/dev/null 2>&1; then
    unit="$(systemctl show -p Id --value display-manager.service 2>/dev/null || true)"
  fi
  if [[ -z "$unit" && -L /etc/systemd/system/display-manager.service ]]; then
    unit="$(basename "$(readlink -f /etc/systemd/system/display-manager.service)")"
  fi
  case "$unit" in
    sddm.service)   echo sddm;   return 0 ;;
    greetd.service) echo greetd; return 0 ;;
  esac
  # Fall back to installed binaries when no active unit is known.
  local has_sddm=0 has_greetd=0
  command -v sddm   >/dev/null 2>&1 && has_sddm=1
  command -v greetd >/dev/null 2>&1 && has_greetd=1
  if [[ "$has_sddm" -eq 1 && "$has_greetd" -eq 0 ]]; then echo sddm;   return 0; fi
  if [[ "$has_greetd" -eq 1 && "$has_sddm" -eq 0 ]]; then echo greetd; return 0; fi
  return 1
}

resolve_display_manager() {
  [[ "$DISPLAY_MANAGER" == "auto" ]] || return 0
  local detected
  if detected="$(detect_display_manager)"; then
    DISPLAY_MANAGER="$detected"
    log "Detected display manager: $DISPLAY_MANAGER"
    return 0
  fi
  if [[ -t 0 ]]; then
    log "Could not auto-detect the display manager."
    local choice
    while true; do
      read -r -p "Display manager for autologin [sddm/greetd/none] (default: sddm): " choice || choice=""
      choice="${choice:-sddm}"
      case "$choice" in
        sddm|greetd|none) DISPLAY_MANAGER="$choice"; return 0 ;;
        *) warn "invalid choice: $choice" ;;
      esac
    done
  fi
  warn "could not auto-detect the display manager; assuming sddm (pass --display-manager sddm|greetd|none to override)"
  DISPLAY_MANAGER="sddm"
}

configure_sddm_autologin() {
  sudo mkdir -p /etc/sddm.conf.d
  sudo tee /etc/sddm.conf.d/autologin.conf >/dev/null <<EOF
[Autologin]
User=$(whoami)
Session=rice
EOF
}

configure_greetd_autologin() {
  local user; user="$(whoami)"
  local cfg="/etc/greetd/config.toml"
  local launch="/usr/local/bin/rice-session-launch"
  local tmp; tmp="$(mktemp)"
  if [[ -f "$cfg" ]]; then
    # Keep the user's greeter/default_session; only set/update [initial_session].
    awk -v cmd="$launch" -v user="$user" '
      BEGIN { in_sec=0; seen=0; has_cmd=0; has_user=0 }
      function finish_section() {
        if (!has_cmd)  { print "command = \"" cmd "\"";  has_cmd=1 }
        if (!has_user) { print "user = \"" user "\""; has_user=1 }
      }
      /^[[:space:]]*\[/ {
        if (in_sec) finish_section()
        in_sec = 0
        if ($0 ~ /^[[:space:]]*\[initial_session\][[:space:]]*$/) { seen=1; in_sec=1 }
        print; next
      }
      in_sec && /^[[:space:]]*command[[:space:]]*=/ { if (!has_cmd)  { print "command = \"" cmd "\"";  has_cmd=1 };  next }
      in_sec && /^[[:space:]]*user[[:space:]]*=/    { if (!has_user) { print "user = \"" user "\""; has_user=1 }; next }
      { print }
      END {
        if (in_sec) finish_section()
        if (!seen) { print ""; print "[initial_session]"; print "command = \"" cmd "\""; print "user = \"" user "\"" }
      }
    ' "$cfg" > "$tmp"
  else
    local default_session=""
    if [[ -x /usr/bin/noctalia-greeter-session ]]; then
      default_session="/usr/bin/noctalia-greeter-session"
    elif command -v tuigreet >/dev/null 2>&1; then
      default_session="$(command -v tuigreet) --time"
    elif command -v regreet >/dev/null 2>&1; then
      default_session="$(command -v regreet)"
    elif command -v gtkgreet >/dev/null 2>&1; then
      default_session="$(command -v gtkgreet) -l"
    fi
    {
      if [[ -n "$default_session" ]]; then
        printf '[default_session]\ncommand = "%s"\nuser = "greeter"\n\n' "$default_session"
      fi
      printf '[initial_session]\ncommand = "%s"\nuser = "%s"\n' "$launch" "$user"
    } > "$tmp"
    [[ -n "$default_session" ]] || warn "no greeter found for /etc/greetd/config.toml — set [default_session] manually (autologin still works until logout)"
  fi
  sudo install -d -m 0755 /etc/greetd
  sudo install -m 0644 -o root -g root "$tmp" "$cfg"
  rm -f "$tmp"
}

# ── 9. System pieces (sudo) ───────────────────────────────────────────────
log "Installing system pieces"
sudo mkdir -p /etc/rice /usr/local/share/wayland-sessions

sudo tee /usr/local/bin/rice-session-launch >/dev/null <<'EOF'
#!/bin/bash
# Launch the compositor chosen by `rice session <hyprland|umbriel>`
choice="$(cat /etc/rice/compositor 2>/dev/null)"
case "$choice" in
    umbriel)  [[ -x /usr/bin/start-umbriel ]]  && exec /usr/bin/start-umbriel ;;
    hyprland) [[ -x /usr/bin/start-hyprland ]] && exec /usr/bin/start-hyprland ;;
esac
# Missing/unknown compositor choice: fall back to whichever one is installed.
[[ -x /usr/bin/start-umbriel ]]  && exec /usr/bin/start-umbriel
[[ -x /usr/bin/start-hyprland ]] && exec /usr/bin/start-hyprland
exec /usr/bin/start-hyprland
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
  resolve_display_manager
  case "$DISPLAY_MANAGER" in
    sddm)
      log "Configuring SDDM autologin"
      configure_sddm_autologin
      ;;
    greetd)
      log "Configuring greetd autologin ([initial_session])"
      configure_greetd_autologin
      ;;
    none)
      log "Skipping autologin configuration"
      ;;
  esac
fi

# ── 10. Verify ────────────────────────────────────────────────────────────
log "Verifying"
fish --no-config -c "source $RS_DIR/rice.fish; rice status"  || true
fish --no-config -c "source $RS_DIR/rice.fish; rice doctor" || true

log "Done. Log out/in to pick up the 'Rice' session entry."