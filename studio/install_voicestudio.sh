#!/bin/bash
# Installs VoiceStudio 0.5.8 (Apple Silicon) from its GitHub release. Run:  bash studio/install_voicestudio.sh
# Stops on any problem. Installs only an app that macOS accepts as signed and notarized.
set -euo pipefail
VER=0.5.8
SHA=378db9d7bf71a69a227b0f442d40acfe957a09d1a8ce17566059b235b8ed209e   # digest GitHub listed for the DMG, 2026-12-06
URL="https://github.com/debpalash/VoiceStudio/releases/download/v$VER/VoiceStudio-$VER-mac-arm64.dmg"
APP=/Applications/VoiceStudio.app

[ "$(uname -m)" = arm64 ] || { echo "Needs an Apple Silicon Mac"; exit 1; }
[ ! -e "$APP" ] || { echo "$APP already exists; nothing changed"; exit 1; }
free=$(df -g /Applications | awk 'NR==2 {print $4}'); [ "$free" -ge 15 ] || { echo "Only ${free} GB free; need 15"; exit 1; }

tmp=$(mktemp -d); mnt="$tmp/mnt"
trap 'hdiutil detach "$mnt" -quiet 2>/dev/null || true; rm -rf "$tmp"' EXIT

echo "Downloading about 285 MB..."
curl -fL --progress-bar -o "$tmp/vs.dmg" "$URL"
echo "$SHA  $tmp/vs.dmg" | shasum -a 256 -c - || { echo "Download does not match the published checksum; stopped"; exit 1; }

hdiutil attach "$tmp/vs.dmg" -nobrowse -readonly -quiet -mountpoint "$mnt"
echo "Checking the signature..."
codesign --verify --deep --strict "$mnt/VoiceStudio.app"
spctl --assess --type execute -vv "$mnt/VoiceStudio.app"    # fails unless macOS accepts it (signed + notarized)

ditto "$mnt/VoiceStudio.app" "$APP"
echo "Installed. Opening VoiceStudio; its first start downloads more files (about 10 GB in total)."
open "$APP"
