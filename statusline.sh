#!/usr/bin/env bash
# Claude Code statusline: cache hit rate · hourly quota + reset
input=$(cat)

transcript=$(printf '%s' "$input" | /usr/bin/python3 -c 'import json,sys;d=json.load(sys.stdin);print(d.get("transcript_path",""))')

D=$'\033[2m'; G=$'\033[32m'; Y=$'\033[33m'; R=$'\033[31m'; N=$'\033[0m'
S="$D · $N"

# Only show for the z.ai coding-plan gateway
base_url="${ANTHROPIC_BASE_URL:-}"
[ -z "$base_url" ] && base_url=$(/usr/bin/python3 -c 'import json;print(json.load(open("'$HOME'/.claude/settings.json")).get("env",{}).get("ANTHROPIC_BASE_URL",""))' 2>/dev/null)
case "$base_url" in
  *z.ai*) ;;
  *) exit 0 ;;
esac

rate=$(/usr/bin/python3 - "$transcript" <<'PYEOF'
import json, sys
inp = rd = wr = 0
try:
    for line in open(sys.argv[1]):
        try:
            d = json.loads(line)
        except ValueError:
            continue
        if d.get("isSidechain"):  # subagent calls have their own cache
            continue
        u = d.get("message", {}).get("usage")
        if not u:
            continue
        i = u.get("input_tokens", 0) or 0
        c = u.get("cache_read_input_tokens", 0) or 0
        k = u.get("cache_creation_input_tokens", 0) or 0
        if i + c + k == 0:
            continue
        inp += i; rd += c; wr += k
except OSError:
    pass
total = inp + rd + wr
print(f"{rd/total*100:.0f}%" if total else "–")
PYEOF
)
case "$rate" in
  [0-9]*) [ "${rate%\%}" -ge 80 ] && col=$G || col=$Y ;;
  *) col=$R ;;
esac
printf '⚡ %s%s%s cache' "$col" "$rate" "$N"

/usr/bin/python3 - <<'PYEOF'
import json, os, subprocess, time

cache = os.path.expanduser("~/.claude/cache/statusline-quota.json")
tok = ""
try:
    tok = json.load(open(os.path.expanduser("~/.claude/settings.json")))["env"]["ANTHROPIC_AUTH_TOKEN"]
except Exception:
    pass

data = None
now = time.time()
try:
    if now - os.path.getmtime(cache) < 60:
        data = json.load(open(cache))
except (OSError, ValueError):
    pass

if data is None and tok:
    try:
        out = subprocess.run(
            ["curl", "-s", "-m", "8",
             "-H", f"Authorization: Bearer {tok}",
             "https://api.z.ai/api/monitor/usage/quota/limit"],
            capture_output=True, text=True, timeout=10).stdout
        d = json.loads(out)
        if d.get("success"):
            data = d["data"]
            tmp = cache + ".tmp"
            json.dump(data, open(tmp, "w"))
            os.replace(tmp, cache)
    except Exception:
        pass

limits = {l.get("unit"): l for l in (data or {}).get("limits", [])}
hourly = limits.get(3) or limits.get(2) or limits.get(1)
if not hourly:
    raise SystemExit

limit = hourly.get("usage", 1)
pct = hourly.get("percentage")
if pct is None and limit:
    pct = 100 * hourly.get("currentValue", 0) / limit
color = "\033[32m" if pct < 60 else ("\033[33m" if pct < 85 else "\033[31m")

ts = hourly.get("nextResetTime")
reset = ""
if ts:
    dt = max(0, ts / 1000 - now)
    h, m = int(dt // 3600), int(dt % 3600 // 60)
    reset = f"{h}h{m:02d}m" if h else f"{m}m"

tail = f" · resets in {reset}" if reset else ""
print(f"\033[2m · \033[0m{color}{round(pct)}%\033[0m\033[2m 5hr limit{tail}\033[0m")
PYEOF
