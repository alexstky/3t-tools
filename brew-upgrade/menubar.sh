#!/bin/bash
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
LOG_DIR="$(dirname "$(realpath "$0")")/logs"
BREW=$(command -v brew)

# Re-check so an entry disappears once it has been upgraded by hand
NEEDS=$(cat "$LOG_DIR/needs_manual" 2>/dev/null)
[ -n "$NEEDS" ] && MANUAL=$(brew outdated --quiet $NEEDS 2>/dev/null)

{ read -r RUN; UPGRADED=$(cat); } < "$LOG_DIR/last_upgraded" 2>/dev/null
COUNT=0
[ "${RUN%% *}" = "$(date +%F)" ] && ! [ "$LOG_DIR/seen" -nt "$LOG_DIR/last_upgraded" ] && COUNT=$(grep -c . <<< "$UPGRADED")

# No output hides the menu bar item; manual upgrades can't be dismissed, only done
if [ -n "$MANUAL" ]; then
  echo "🍺 ⚠️"
elif [ "$COUNT" -gt 0 ]; then
  echo "🍺 $COUNT"
else
  exit 0
fi
echo "---"

if [ -n "$MANUAL" ]; then
  echo "Manuell upgraden (Passwort nötig) | color=red"
  for p in $MANUAL; do
    echo "↻ $p | bash=$BREW param1=upgrade param2=$p terminal=true refresh=true"
  done
  echo "---"
fi

echo "Letzter Lauf: ${RUN:-noch keiner}"
if [ -n "$(tr -d '[:space:]' <<< "$UPGRADED")" ]; then
  grep . <<< "$UPGRADED"
else
  echo "Keine Updates"
fi
[ "$COUNT" -gt 0 ] && echo "---" && echo "✓ Gesehen | bash=/usr/bin/touch param1=$LOG_DIR/seen terminal=false refresh=true"
exit 0
