#!/usr/bin/env bash
set -euo pipefail
gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript '
desktops().forEach(function (d) { if (d.wallpaperPlugin === "com.crimson.wallpaper") d.wallpaperPlugin = "org.kde.image"; });
panels().forEach(function (p) {
  if (p.widgets().some(function (w) { return w.type === "com.crimson.launcher"; })) p.addWidget("org.kde.plasma.kickoff");
  var mine = p.widgets().filter(function (w) { return w.type.indexOf("com.crimson.") === 0; });
  if (p.location === "top" && mine.length && mine.length === p.widgets().length) p.remove();
  else mine.forEach(function (w) { w.remove(); }); });' >/dev/null || true
data="${XDG_DATA_HOME:-$HOME/.local/share}"; conf="${XDG_CONFIG_HOME:-$HOME/.config}"
rm -rf "$data"/plasma/plasmoids/com.crimson.* "$data"/kwin*/effects/crimson_* "$data/plasma/shells/org.kde.plasma.desktop" "$data/color-schemes/CrimsonGlass.colors" "$data"/konsole/CrimsonGlass.*
rm -rf "$data"/kwin*/scripts/crimson_tile
kwriteconfig6 --file kwinrc --group Plugins --key crimson_tileEnabled false
sed -i '/# crimson-glass/d' "$HOME/.bashrc"
command -v plasma-apply-desktoptheme >/dev/null && plasma-apply-desktoptheme default >/dev/null || true
rm -rf "$data/plasma/desktoptheme/CrimsonGlass" "$data/plasma/wallpapers/com.crimson.wallpaper"
rules=$(kreadconfig6 --file kwinrulesrc --group General --key rules | tr ',' '\n' | grep -vx crimson-glass | paste -sd, -) || rules=""
kwriteconfig6 --file kwinrulesrc --group General --key rules "$rules"
kwriteconfig6 --file kwinrulesrc --group General --key count "$(awk -F, '{print NF}' <<<"$rules")"
grep -qs '^# Crimson Glass' "$conf/kitty/kitty.conf" && rm -f "$conf/kitty/kitty.conf"
if [ -d "$data/crimson-backup" ]; then cp -r "$data/crimson-backup/." "$conf/"; fi
echo "Removed. Log out and log in again."
