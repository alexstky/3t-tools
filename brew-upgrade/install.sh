#!/bin/bash
# Installs a LaunchAgent that runs brew-upgrade.sh daily at 09:00.
# Unlike cron, launchd catches up on a missed run after the Mac wakes up.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
LABEL="local.brew-upgrade"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

mkdir -p "$DIR/logs" "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$DIR/brew-upgrade.sh</string></array>
  <key>StartCalendarInterval</key><dict><key>Hour</key><integer>9</integer><key>Minute</key><integer>0</integer></dict>
  <key>StandardOutPath</key><string>$DIR/logs/brew_upgrade.log</string>
  <key>StandardErrorPath</key><string>$DIR/logs/brew_upgrade.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Installiert: $PLIST (täglich 09:00). Sofort testen: launchctl kickstart gui/$(id -u)/$LABEL"
