#!/bin/bash
# Sets up everything on a new Mac: SwiftBar with the plugins in swiftbar/ and the daily brew upgrade.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
[ -f "$DIR/.env" ] && source "$DIR/.env"

[ -d /Applications/SwiftBar.app ] || brew install --cask swiftbar

OLD=$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)
[ -n "$OLD" ] && [ "$OLD" != "$DIR/swiftbar" ] && echo "SwiftBar-Pluginordner war: $OLD"
defaults write com.ameba.SwiftBar PluginDirectory "$DIR/swiftbar"

# Machine-specific links stay out of git via the local exclude file, not .gitignore
for p in "${SWIFTBAR_EXTRA_PLUGINS[@]}"; do
  name=$(basename "$p")
  ln -sfn "$p" "$DIR/swiftbar/$name"
  [ -d "$DIR/.git" ] && { grep -qxF "swiftbar/$name" "$DIR/.git/info/exclude" 2>/dev/null || echo "swiftbar/$name" >> "$DIR/.git/info/exclude"; }
done
osascript -e 'quit app "SwiftBar"' 2>/dev/null || true
sleep 1
open -a SwiftBar

"$DIR/brew-upgrade/install.sh"
