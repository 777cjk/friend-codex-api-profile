#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
home="${FRIEND_CODEX_HOME:-$HOME/Library/Application Support/FriendCodex/home}"
mkdir -p "$home/bin"
chmod 700 "$home" "$home/bin"
cp "$root/bin/friend-codex-token" "$home/bin/friend-codex-token"
chmod 700 "$home/bin/friend-codex-token"
for profile in friend-api-base friend-api-fast; do
  sed "s#__FRIEND_CODEX_HOME__#$home#g" "$root/profiles/$profile.config.toml" > "$home/$profile.config.toml"
  chmod 600 "$home/$profile.config.toml"
done
cat <<MSG
Installed FriendCodex profiles in:
  $home

Next:
  security add-generic-password -a "$USER" -s friend-codex-api-token -w 'YOUR_TOKEN' -U
  $root/bin/friend-codex stable
MSG
