#!/bin/sh
# Opens a Plannotator review page. Plannotator runs this with the page URL as
# the only argument (through PLANNOTATOR_BROWSER, which index.ts sets).
#
#   1. In Rex, with terminal-browser installed: a split to the right of the
#      pane that asked, without moving focus.
#   2. In Rex, without terminal-browser: `rex open`, which opens the page in
#      the default browser of the computer running the Rex app.
#   3. Anywhere else: the system browser.
#
# Based on https://gist.github.com/iliferov/bd6e55a4ee3c48ad4ac0bd5f8e130f2f

url="$1"
if [ -z "$url" ]; then
  echo "open-review.sh: no URL given" >&2
  exit 1
fi

PATH="$PATH:/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin"

rex=$(command -v rex 2>/dev/null)
mac_rex='/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex'
if [ -z "$rex" ] && [ -x "$mac_rex" ]; then
  rex="$mac_rex"
fi
tb=$(command -v terminal-browser 2>/dev/null)

if [ -n "${REX_BLOCK:-}" ] && [ -n "$rex" ]; then
  if [ -n "$tb" ]; then
    "$rex" split -b "$REX_BLOCK" --split=right --focus=false --shell=none -- \
      "$tb" open "$url" >/dev/null 2>&1 && exit 0
  fi
  "$rex" open "$url" >/dev/null 2>&1 && exit 0
fi

if [ "$(uname -s)" = Darwin ]; then
  exec /usr/bin/open "$url"
elif command -v xdg-open >/dev/null 2>&1; then
  exec xdg-open "$url"
fi

echo "open-review.sh: no browser found, open $url yourself" >&2
exit 1
