#!/usr/bin/env bash
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideDisablePlugin>true</swiftbar.hideDisablePlugin>
# ponytail: undocumented endpoint Claude Code's /usage uses; breaks if Anthropic changes it
creds=$(security find-generic-password -s "Claude Code-credentials" -w 2>/dev/null)
token=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["claudeAiOauth"]["accessToken"])' "$creds" 2>/dev/null)
[ -z "$token" ] && { echo "Claude ?"; echo "---"; echo "Kein OAuth-Token im Schlüsselbund"; exit 0; }

curl -s --max-time 10 https://api.anthropic.com/api/oauth/usage \
  -H "Authorization: Bearer $token" \
  -H "anthropic-beta: oauth-2025-04-20" | python3 -c '
import json, sys
from datetime import datetime
try:
    d = json.load(sys.stdin)
    s, w = d["five_hour"], d["seven_day"]
except Exception:
    print("Claude ?\n---\nAbruf fehlgeschlagen (Token abgelaufen? Claude Code einmal starten)")
    sys.exit()
def reset(x):
    r = x.get("resets_at")
    return datetime.fromisoformat(r).astimezone().strftime("%a %H:%M") if r else "–"
def color(p):
    return "red" if p >= 90 else "orange" if p >= 70 else None
sp, wp = s["utilization"], w["utilization"]
top = max(sp, wp)
c = color(top)
print(f"✳ {sp:.0f}% · {wp:.0f}%" + (f" | color={c}" if c else ""))
print("---")
print(f"Session (5h): {sp:.0f}% – Reset {reset(s)}")
print(f"Woche (7d): {wp:.0f}% – Reset {reset(w)}")
print("Aktualisieren | refresh=true")
'
