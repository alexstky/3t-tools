#!/bin/bash
# Sets up everything on a new Mac: SwiftBar with the plugins in swiftbar/ and the daily brew upgrade.
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"

[ -d /Applications/SwiftBar.app ] || brew install --cask swiftbar

OLD=$(defaults read com.ameba.SwiftBar PluginDirectory 2>/dev/null || true)
[ -n "$OLD" ] && [ "$OLD" != "$DIR/swiftbar" ] && echo "SwiftBar-Pluginordner war: $OLD"
defaults write com.ameba.SwiftBar PluginDirectory "$DIR/swiftbar"
osascript -e 'quit app "SwiftBar"' 2>/dev/null || true
sleep 1
open -a SwiftBar

"$DIR/brew-upgrade/install.sh"
