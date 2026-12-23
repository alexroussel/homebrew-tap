#!/usr/bin/env bash
# Installs a cask of this tap, checks and launches its app, then uninstalls it. Runs on a Mac
# where the tap is already tapped and trusted; meant for CI, as it replaces any installed copy.
#   scripts/test-cask.sh <cask>
set -euxo pipefail
cask="alexroussel/tap/$1"

brew style --cask "$cask"
brew audit --cask "$cask"
brew install --cask "$cask"

app="/Applications/$(brew info --cask --json=v2 "$cask" | jq -r '[.casks[0].artifacts[] | .app? // empty] | .[0][0]')"
test -d "$app"
bundle_id="$(defaults read "$app/Contents/Info" CFBundleIdentifier)"
binary="$app/Contents/MacOS/$(defaults read "$app/Contents/Info" CFBundleExecutable)"
codesign --verify --deep --strict "$app"
lipo -archs "$binary"
spctl -a -vv "$app" || true # rejected as long as the app is not notarized

xattr -dr com.apple.quarantine "$app" # nobody can click "Open Anyway" here
open "$app"
sleep 10
pgrep -f "$binary"
lsappinfo list | grep -F "bundleID=\"$bundle_id\""

brew uninstall --cask "$cask"
test ! -e "$app"
sleep 2
! pgrep -f "$binary"
