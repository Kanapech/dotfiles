#!/usr/bin/env bash
#
# render-test.sh [machine...] — regression guard for machine-templated configs.
#
# Applies the dotfiles into a throwaway HOME per machine and asserts:
#   - required configs render non-empty on EVERY machine (guards against
#     chezmoi skipping empty-rendering templates that a required include needs)
#   - main-only files are present on `main` and ABSENT elsewhere (guards against
#     machine-specific config leaking, e.g. forced-NVIDIA env on hybrid laptops)
#
# Usage: ./scripts/render-test.sh [main msi ...]   (default: main msi)

set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
MACHINES=("$@")
[[ ${#MACHINES[@]} -eq 0 ]] && MACHINES=(main msi)

REQUIRED=(
  .config/umbriel/config.toml
  .config/umbriel/env.toml
  .config/umbriel/rules.toml
  .config/hypr/hyprland.lua
  .config/hypr/env.lua
  .config/hypr/general.lua
)
MAIN_ONLY=(
  .config/umbriel/monitors.toml
  .config/hypr/monitors.lua
  .config/hypr/workspaces.lua
)

fail=0
for m in "${MACHINES[@]}"; do
  home="$(mktemp -d)"
  mkdir -p "$home/.config/chezmoi"
  printf '[data]\nmachine = "%s"\n' "$m" > "$home/.config/chezmoi/chezmoi.toml"

  if ! HOME="$home" chezmoi --source "$REPO" apply >/dev/null 2>&1; then
    echo "[fail] $m: chezmoi apply failed"
    fail=1; rm -rf "$home"; continue
  fi

  for f in "${REQUIRED[@]}"; do
    [[ -s "$home/$f" ]] || { echo "[fail] $m: missing/empty $f"; fail=1; }
  done

  if [[ "$m" == "main" ]]; then
    for f in "${MAIN_ONLY[@]}"; do
      [[ -s "$home/$f" ]] || { echo "[fail] $m: expected present $f"; fail=1; }
    done
  else
    for f in "${MAIN_ONLY[@]}"; do
      [[ -e "$home/$f" ]] && { echo "[fail] $m: expected absent $f"; fail=1; }
    done
  fi

  rm -rf "$home"
  echo "[ok] $m"
done

if [[ $fail -eq 0 ]]; then
  echo "render-test: OK (${MACHINES[*]})"
else
  echo "render-test: FAILURES"
  exit 1
fi