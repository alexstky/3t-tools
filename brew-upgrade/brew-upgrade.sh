#!/bin/bash
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

LOG_DIR="$(cd "$(dirname "$0")" && pwd)/logs"
PACKAGE_LOG="$LOG_DIR/brew_packages.log"
mkdir -p "$LOG_DIR"
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

echo "Starting Homebrew update: $TIMESTAMP"
brew update

# Versions are only visible before the upgrade
OUTDATED=$(brew outdated --verbose)

UPGRADED=""
LEFT=""
if [ -z "$OUTDATED" ]; then
  echo "[$TIMESTAMP] No packages to upgrade." >> "$PACKAGE_LOG"
else
  printf '=== Homebrew Upgrade — %s ===\n%s\n\n' "$TIMESTAMP" "$OUTDATED" >> "$PACKAGE_LOG"
  brew upgrade
  # Casks whose (un)installer needs sudo fail without a terminal and must be upgraded by hand
  LEFT=$(brew outdated --verbose | awk '{print $1}')
  UPGRADED=$(awk 'NR==FNR{left[$1];next} !($1 in left)' <(echo "$LEFT") <(echo "$OUTDATED") | sed -E 's/ \((.*)\) (<|!=) / \1 → /')
  [ -n "$LEFT" ] && echo "[$TIMESTAMP] Upgrade incomplete, still outdated: $(echo $LEFT)" >> "$PACKAGE_LOG"
fi

# Read by menubar.sh
printf '%s\n%s\n' "$TIMESTAMP" "$UPGRADED" > "$LOG_DIR/last_upgraded"
echo "$LEFT" > "$LOG_DIR/needs_manual"

if [ -n "$UPGRADED$LEFT" ]; then
  osascript -e 'on run a' -e 'display notification (item 1 of a) with title (item 2 of a) subtitle (item 3 of a)' -e 'end run' \
    "$(echo "$UPGRADED" | awk 'NF{print $1}' | paste -sd, - | sed 's/,/, /g')" \
    "brew: $(grep -c . <<< "$UPGRADED") aktualisiert" \
    "${LEFT:+Manuell nötig: $(echo $LEFT)}"
fi
open -g "swiftbar://refreshplugin?name=brew-upgrade" 2>/dev/null

brew cleanup
echo "Homebrew update complete: $(date "+%Y-%m-%d %H:%M:%S")"
