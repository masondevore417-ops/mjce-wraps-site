#!/bin/bash
# Double-click this file once. It builds an "MJCE Wraps" app that opens
# index.html in its own Google Chrome window, with its own saved data.

cd "$(dirname "$0")" || exit 1
SITE="$(pwd)/index.html"
URL="file://${SITE// /%20}"
DATA="$HOME/Library/Application Support/MJCE Wraps"

echo ""
echo "Building the MJCE Wraps app..."
echo ""

if [ ! -f "$SITE" ]; then
  echo "Can't find index.html next to this file. In GitHub Desktop, click Fetch origin, then Pull origin, and try again."
  read -r -p "Press Enter to close."
  exit 1
fi

if [ ! -d "/Applications/Google Chrome.app" ] && [ ! -d "$HOME/Applications/Google Chrome.app" ]; then
  echo "Google Chrome isn't installed. Install it from google.com/chrome, then double-click this file again."
  read -r -p "Press Enter to close."
  exit 1
fi

DEST="/Applications"
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }
APP="$DEST/MJCE Wraps.app"
mkdir -p "$DATA"

TMP="$(mktemp -t mjce).applescript"
cat > "$TMP" <<EOF
do shell script "open -na 'Google Chrome' --args --app=" & quoted form of "$URL" & " --user-data-dir=" & quoted form of "$DATA"
EOF

rm -rf "$APP"
if osacompile -o "$APP" "$TMP"; then
  rm -f "$TMP"
  echo "Done! The app is in $DEST as \"MJCE Wraps\"."
  echo "Opening it now. To keep it handy, drag \"MJCE Wraps\" from that folder into your Dock."
  open "$APP"
else
  rm -f "$TMP"
  echo "Something went wrong building the app. Copy the text above and send it to Claude."
fi
echo ""
read -r -p "Press Enter to close this window."
