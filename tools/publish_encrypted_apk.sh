#!/usr/bin/env bash
# Encrypts a universal APK with AES-256 and publishes it as the asset app.apk.enc of a
# release of this repo, where the Agent testers workflow downloads it (input apk_release_tag)
# and decrypts it with the ARTIFACT_PASSPHRASE secret.
#
# Usage: tools/publish_encrypted_apk.sh <universal.apk> <tag> <passphrase-file>
#   passphrase-file: a local file (chmod 600) whose first line is the passphrase, the same value
#   as the ARTIFACT_PASSPHRASE secret. The passphrase is never put on a command line.
#   ./setup.sh creates it (~/.mobile-agent-testers/appalexhu_wordy-testers.apk-passphrase) together
#   with the secret. If the secret was set some other way, set both again from one new value:
#     (umask 077; openssl rand -hex 32 > ~/.mobile-agent-testers/appalexhu_wordy-testers.apk-passphrase)
#     gh secret set ARTIFACT_PASSPHRASE -R appalexhu/wordy-testers < ~/.mobile-agent-testers/appalexhu_wordy-testers.apk-passphrase
#
# The repo is public, so the release and its asset are public too: only the passphrase
# protects the APK. Env: REPO (default appalexhu/wordy-testers).
set -euo pipefail
[ $# -eq 3 ] || { echo "Usage: $0 <universal.apk> <tag> <passphrase-file>" >&2; exit 2; }
APK=$1 TAG=$2 PASSFILE=$3
REPO=${REPO:-appalexhu/wordy-testers}

[[ "$TAG" =~ ^[A-Za-z0-9._-]{1,100}$ ]] || { echo "Tag: letters, digits, dot, dash and underscore only" >&2; exit 2; }
[ -f "$APK" ] || { echo "No such APK: $APK" >&2; exit 2; }
[ "$(head -c 2 "$APK")" = PK ] || { echo "$APK is not an APK (zip)" >&2; exit 2; }
[ -f "$PASSFILE" ] || { echo "No such passphrase file: $PASSFILE" >&2; exit 2; }
MODE=$(stat -f '%Lp' "$PASSFILE" 2>/dev/null || stat -c '%a' "$PASSFILE")
case "$MODE" in ?00) ;; *) echo "$PASSFILE is readable by others (mode $MODE): chmod 600 it first" >&2; exit 2 ;; esac
[ "$(head -n 1 "$PASSFILE" | tr -d '\r\n' | wc -c | tr -d ' ')" -ge 32 ] || { echo "The passphrase must be at least 32 characters (openssl rand -hex 32)" >&2; exit 2; }

# The emulator is x86_64: an APK with native code but no x86_64 libraries will not install
LISTING=$(unzip -l "$APK")
if grep -q ' lib/' <<<"$LISTING"; then
  grep -q ' lib/x86_64/' <<<"$LISTING" || { echo "$APK has no lib/x86_64: build a universal APK (bundletool build-apks --mode=universal)" >&2; exit 2; }
fi

command -v gh >/dev/null || { echo "Install the GitHub CLI" >&2; exit 2; }
OPENSSL=$(command -v openssl)
WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
ENC="$WORK/app.apk.enc"

# Same parameters as the workflow's "Decrypt APK" step: keep them in sync
"$OPENSSL" enc -aes-256-cbc -pbkdf2 -iter 100000 -md sha256 -salt -in "$APK" -out "$ENC" -pass "file:$PASSFILE"
"$OPENSSL" enc -d -aes-256-cbc -pbkdf2 -iter 100000 -md sha256 -in "$ENC" -out "$WORK/check.apk" -pass "file:$PASSFILE"
cmp -s "$APK" "$WORK/check.apk" || { echo "Round trip failed: not uploading" >&2; exit 1; }
rm -f "$WORK/check.apk"

SHA=$(shasum -a 256 "$APK" | cut -d' ' -f1)
if gh release view "$TAG" -R "$REPO" >/dev/null 2>&1; then
  gh release upload "$TAG" "$ENC" -R "$REPO" --clobber
else
  gh release create "$TAG" "$ENC" -R "$REPO" --prerelease --latest=false \
    --title "Encrypted test build $TAG" \
    --notes "AES-256 encrypted APK for the agent testers workflow. Useless without the passphrase."
fi
echo "Uploaded app.apk.enc to $REPO release $TAG (APK SHA-256 $SHA)."
echo "The run's summary shows the same SHA-256 after decryption. Run with: -f apk_release_tag=$TAG"
