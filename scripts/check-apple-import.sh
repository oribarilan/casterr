#!/bin/zsh
# Runs the real "Send My Shows to Casterr" shortcut on the paired iPhone and checks what Casterr received.
#   DEVELOPMENT_TEAM=<team id> scripts/check-apple-import.sh   build and install the Debug app, then check
#   scripts/check-apple-import.sh --no-install                 check with the Debug app already on the phone
#   scripts/check-apple-import.sh --check <file>               only check a payload file on this Mac
# Once: add the shortcut on the phone and allow it to read Podcasts. Keep the phone unlocked while it runs.
# The Debug app saves what it received to Documents/last-apple-import.json and waits on its list, so nothing is
# followed. PHONE picks the iPhone; by default it's the first paired one that is available.
set -euo pipefail
cd "${0:A:h}/.."

shortcut_version=$(sed -n 's/^VERSION = \([0-9]*\)$/\1/p' shortcuts/make-shortcut.py)

# Checks the payload: the shortcut's version, no show lost, and every feed a podcast feed named like its show.
check() {
  python3 - "$1" "$shortcut_version" <<'PY'
import json, re, sys, unicodedata, urllib.request
import xml.etree.ElementTree as ET

payload, expected = json.load(open(sys.argv[1])), int(sys.argv[2])
problems = []
if payload.get("version") != expected:
    problems.append(f"the phone's shortcut is version {payload.get('version')}, the repository's is {expected}: "
                    "add the new shortcut to the phone again")
shows = payload.get("shows", [])
if payload.get("count") != len(shows):
    problems.append(f"the library has {payload.get('count')} shows but {len(shows)} arrived")

def plain(title):
    title = unicodedata.normalize("NFKC", title).casefold()
    return " ".join(re.sub(r"[^\w\s]", " ", title).split())

without_feed = []
for show in shows:
    name, feed = show.get("name", ""), show.get("feed", "")
    if not feed:
        without_feed.append(name)
        continue
    try:
        request = urllib.request.Request(feed, headers={"User-Agent": "Casterr phone check"})
        channel = ET.fromstring(urllib.request.urlopen(request, timeout=30).read()).find("channel")
        title = channel.findtext("title", "").strip()
    except Exception as error:
        problems.append(f"{name}: its feed didn't load as a podcast feed ({error})")
        continue
    if not (plain(title) == plain(name) or plain(title) in plain(name) or plain(name) in plain(title)):
        problems.append(f"{name}: its feed is named {title!r}")
    else:
        print(f"ok  {name}")

print(f"{len(shows)} shows, {len(shows) - len(without_feed)} with a feed")
for name in without_feed:
    print(f"no feed (Casterr looks it up by Apple ID): {name}")
for problem in problems:
    print(f"FAIL {problem}", file=sys.stderr)
sys.exit(1 if problems else 0)
PY
}

if [[ "${1:-}" == "--check" ]]; then
  check "${2:?Give the payload file}"
  exit
fi

phone=${PHONE:-$(xcrun devicectl list devices 2>/dev/null | awk '/available \(paired\)/ && /iPhone/ { for (i = 1; i <= NF; i++) if ($i == "(UDID)") { print $(i - 1); exit } }')}
[[ -n "$phone" ]] || { echo "No paired iPhone is available. Connect and unlock it." >&2; exit 1 }
container=(--device "$phone" --domain-type appDataContainer --domain-identifier sh.oribi.Casterr)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [[ "${1:-}" != "--no-install" ]]; then
  : "${DEVELOPMENT_TEAM:?Set DEVELOPMENT_TEAM to your team ID, or pass --no-install}"
  xcodegen generate --quiet
  echo "Building the Debug app..."
  xcodebuild build -scheme Casterr -configuration Debug -destination "id=$phone" -derivedDataPath "$work/build" \
    -allowProvisioningUpdates DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" -quiet
  xcrun devicectl device install app --device "$phone" "$work/build/Build/Products/Debug-iphoneos/Casterr.app" >/dev/null
fi

# Empty the last payload, so an old one can't pass.
: > "$work/empty.json"
xcrun devicectl device copy to "${container[@]}" --source "$work/empty.json" \
  --destination Documents/last-apple-import.json >/dev/null
echo "Running the shortcut on the phone..."
xcrun devicectl device process launch --device "$phone" \
  --payload-url "shortcuts://run-shortcut?name=Send%20My%20Shows%20to%20Casterr" com.apple.shortcuts >/dev/null

for _ in {1..24}; do
  sleep 5
  xcrun devicectl device copy from "${container[@]}" --source Documents/last-apple-import.json \
    --destination "$work/payload.json" >/dev/null 2>&1 || continue
  if [[ -s "$work/payload.json" ]]; then
    check "$work/payload.json"
    exit
  fi
done
echo "Casterr received nothing in 2 minutes. Is the shortcut added, and the phone unlocked?" >&2
exit 1
