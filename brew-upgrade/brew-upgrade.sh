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

if [ -z "$OUTDATED" ]; then
  echo "[$TIMESTAMP] No packages to upgrade." >> "$PACKAGE_LOG"
else
  printf '=== Homebrew Upgrade — %s ===\n%s\n\n' "$TIMESTAMP" "$OUTDATED" >> "$PACKAGE_LOG"
  # Casks whose (un)installer needs sudo fail without a terminal and must be upgraded by hand
  if ! brew upgrade; then
    LEFT=$(brew outdated --quiet | tr '\n' ' ')
    echo "[$TIMESTAMP] Upgrade incomplete, still outdated: $LEFT" >> "$PACKAGE_LOG"
    osascript -e "display notification \"Manuell: brew upgrade $LEFT\" with title \"brew upgrade unvollständig\""
  fi
fi

brew cleanup
echo "Homebrew update complete: $(date "+%Y-%m-%d %H:%M:%S")"
