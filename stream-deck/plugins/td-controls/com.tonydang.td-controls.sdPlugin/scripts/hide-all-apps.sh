#!/bin/bash
set -euo pipefail

mode="${1:-}"

/usr/bin/osascript -l JavaScript - "$mode" <<'JXA'
ObjC.import('AppKit')

function run(argv) {
  const dryRun = argv[0] === '--dry-run'
  const apps = $.NSWorkspace.sharedWorkspace.runningApplications
  const hidden = []

  for (let i = 0; i < apps.count; i++) {
    const app = apps.objectAtIndex(i)
    if (Number(app.activationPolicy) !== 0) continue

    const bundleId = ObjC.unwrap(app.bundleIdentifier) || '(unknown)'
    hidden.push(bundleId)
    if (!dryRun) app.hide
  }

  return hidden.join('\n')
}
JXA
