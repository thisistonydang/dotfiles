#!/bin/bash
set -euo pipefail

# Shows an app, or hides it if it's already in front.
# TARGET is optional: a file or folder (~ is allowed) or a URL to open with the app.
bundle_id="${1:?Usage: toggle-app.sh BUNDLE_ID [TARGET]}"
target="${2:-}"

if [[ "$target" == "~" || "$target" == "~/"* ]]; then
  target="$HOME${target:1}"
fi

frontmost_bundle_id="$({ /usr/bin/osascript -l JavaScript 2>/dev/null || true; } <<'JXA'
ObjC.import('AppKit')
const app = $.NSWorkspace.sharedWorkspace.frontmostApplication
app ? ObjC.unwrap(app.bundleIdentifier) : ''
JXA
)"

if [[ "$frontmost_bundle_id" == "$bundle_id" ]]; then
  /usr/bin/osascript -l JavaScript - "$bundle_id" <<'JXA' >/dev/null
ObjC.import('AppKit')
function run(argv) {
  const apps = $.NSRunningApplication.runningApplicationsWithBundleIdentifier(argv[0])
  if (apps.count > 0) apps.objectAtIndex(0).hide
}
JXA
elif [[ "$target" =~ ^[A-Za-z][A-Za-z0-9+.-]*: ]]; then
  /usr/bin/open "$target"
elif [[ -n "$target" ]]; then
  /usr/bin/open -b "$bundle_id" "$target"
else
  /usr/bin/open -b "$bundle_id"
fi
