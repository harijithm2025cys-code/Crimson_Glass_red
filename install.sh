#!/usr/bin/env bash
# Crimson Glass for Kubuntu 26.04 (Plasma 6). Run as your normal user, not with sudo.
set -euo pipefail
[ "$(id -u)" -ne 0 ] || { echo "Do not run with sudo."; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"; f="$here/files"
data="${XDG_DATA_HOME:-$HOME/.local/share}"; conf="${XDG_CONFIG_HOME:-$HOME/.config}"
command -v kwriteconfig6 >/dev/null || { echo "Plasma 6 not found."; exit 1; }
sudo apt-get install -y network-manager bluez konsole starship fastfetch qml6-module-org-kde-coreaddons qml6-module-org-kde-ksysguard qml6-module-org-kde-plasma-plasma5support pciutils wireplumber kitty pulseaudio-utils qml6-module-qtmultimedia

backup="$data/crimson-backup"
if [ ! -d "$backup" ]; then
  mkdir -p "$backup"
  for x in kdeglobals kwinrc kglobalshortcutsrc konsolerc starship.toml fastfetch/config.jsonc plasma-org.kde.plasma.desktop-appletsrc plasmashellrc plasmarc kitty/kitty.conf kwinrulesrc; do
    if [ -e "$conf/$x" ]; then mkdir -p "$backup/$(dirname "$x")"; cp "$conf/$x" "$backup/$x"; fi
  done
fi

city="${CITY:-}"
[ -n "$city" ] || { [ -t 0 ] && read -rp "City for weather [New Delhi]: " city; } || true
if [ -n "$city" ]; then
  python3 - "$city" "$f/common/Location.js" <<'PY' || echo "City not found, keeping New Delhi."
import json, sys, urllib.parse, urllib.request
r = json.load(urllib.request.urlopen("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + urllib.parse.quote(sys.argv[1]), timeout=15))["results"][0]
open(sys.argv[2], "w").write(".pragma library\nvar name = %s;\nvar latitude = %f;\nvar longitude = %f;\n" % (json.dumps(r["name"]), r["latitude"], r["longitude"]))
PY
fi

mkdir -p "$data/color-schemes" "$data/konsole" "$data/plasma/plasmoids" "$data/kwin/effects" "$data/plasma/shells" "$conf/fastfetch"
cp "$f/CrimsonGlass.colors" "$data/color-schemes/"
cp "$f/CrimsonGlass.colorscheme" "$f/CrimsonGlass.profile" "$data/konsole/"
for p in com.crimson.dashboard com.crimson.connect com.crimson.workspaces com.crimson.launcher; do
  rm -rf "$data/plasma/plasmoids/$p"; cp -r "$f/plasmoids/$p" "$data/plasma/plasmoids/"
done
cp "$f"/common/* "$data/plasma/plasmoids/com.crimson.dashboard/contents/ui/"
for k in kwin kwin-wayland kwin-x11; do mkdir -p "$data/$k/effects"; cp -r "$f"/effects/crimson_* "$data/$k/effects/"; done

# Lock screen: a user copy of Plasma's shell with the Caelestia-style lock screen in it.
shell="$data/plasma/shells/org.kde.plasma.desktop"
rm -rf "$shell"; cp -r /usr/share/plasma/shells/org.kde.plasma.desktop "$shell"
cp "$f/lockscreen/LockScreenUi.qml" "$f/lockscreen/Blob.qml" "$f/common/Location.js" "$shell/contents/lockscreen/"

mkdir -p "$data/plasma/wallpapers"
rm -rf "$data/plasma/wallpapers/com.crimson.wallpaper"; cp -r "$f/wallpaper" "$data/plasma/wallpapers/com.crimson.wallpaper"
# Tinted glass for the usual system apps (Kitty has its own). Existing window rules are kept.
rules=$(kreadconfig6 --file kwinrulesrc --group General --key rules)
case ",$rules," in *,crimson-glass,*) ;; *) rules="${rules:+$rules,}crimson-glass" ;; esac
kwriteconfig6 --file kwinrulesrc --group General --key rules "$rules"
kwriteconfig6 --file kwinrulesrc --group General --key count "$(awk -F, '{print NF}' <<<"$rules")"
rule() { kwriteconfig6 --file kwinrulesrc --group crimson-glass --key "$1" "$2"; }
rule Description "Crimson Glass transparency"
rule wmclass "(dolphin|systemsettings|kate|kwrite|ark|kcalc|konsole|filelight|discover|plasma-systemmonitor)"
rule wmclassmatch 3; rule wmclasscomplete false
rule opacityactive 90; rule opacityactiverule 2; rule opacityinactive 84; rule opacityinactiverule 2
mkdir -p "$data/plasma/desktoptheme" "$conf/kitty"
rm -rf "$data/plasma/desktoptheme/CrimsonGlass"; cp -r "$f/desktoptheme/CrimsonGlass" "$data/plasma/desktoptheme/"
command -v plasma-apply-desktoptheme >/dev/null && plasma-apply-desktoptheme CrimsonGlass || true
cp "$f/terminal/kitty.conf" "$conf/kitty/kitty.conf"
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
# A quick tap of Alt+Tab just switches; the switcher appears only when the keys are held.
kwriteconfig6 --file kwinrc --group TabBox --key DelayTime 250
cp "$f/terminal/starship.toml" "$conf/starship.toml"
cp "$f/terminal/config.jsonc" "$conf/fastfetch/config.jsonc"
# Your own sticker is kept if you have already put one there.
[ -e "$conf/fastfetch/sticker.png" ] || cp "$f/terminal/sticker.png" "$conf/fastfetch/sticker.png"
mkdir -p "$HOME/Pictures/Wallpapers"
for k in kwin kwin-wayland kwin-x11; do mkdir -p "$data/$k/scripts"; rm -rf "$data/$k/scripts/crimson_tile"; cp -r "$f/kwin-script/crimson_tile" "$data/$k/scripts/"; done
kwriteconfig6 --file kwinrc --group Plugins --key crimson_tileEnabled true
sed -i '/# crimson-glass/d' "$HOME/.bashrc" 2>/dev/null || true
if true; then
  printf '\n# crimson-glass\ncase $- in *i*) if command -v fastfetch >/dev/null; then if [ -n "$KITTY_WINDOW_ID" ]; then fastfetch --kitty-direct "$HOME/.config/fastfetch/sticker.png" --logo-width 18 --logo-height 9 --logo-position top; else fastfetch; fi; fi; command -v starship >/dev/null && eval "$(starship init bash)";; esac # crimson-glass\n' >> "$HOME/.bashrc"
fi
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile CrimsonGlass.profile
command -v plasma-apply-colorscheme >/dev/null && plasma-apply-colorscheme CrimsonGlass || true

for e in crimson_thanos crimson_shatter crimson_ink; do kwriteconfig6 --file kwinrc --group Plugins --key "${e}Enabled" true; done
for e in scale fade glide squash magiclamp; do kwriteconfig6 --file kwinrc --group Plugins --key "${e}Enabled" false; done
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true

# Windows-style keys (Meta = Windows key). Most are already Plasma defaults.
key() { kwriteconfig6 --file kglobalshortcutsrc --group "$1" --key "$2" "$3,none,$4"; }
key kwin "Show Desktop" "Meta+D" "Peek at Desktop"
key kwin "Overview" "Meta+Tab" "Toggle Overview"
key kwin "Window Close" "Alt+F4" "Close Window"
key kwin "Window Maximize" "Meta+Up" "Maximize Window"
key kwin "Window Minimize" "Meta+Down" "Minimize Window"
key kwin "Window Quick Tile Left" "Meta+Left" "Quick Tile Window to the Left"
key kwin "Window Quick Tile Right" "Meta+Right" "Quick Tile Window to the Right"
key ksmserver "Lock Session" "Meta+L" "Lock Session"

# Free the keys above from their old Plasma actions so they do not clash.
key kwin "Window Quick Tile Top" "none" "Quick Tile Window to the Top"
key kwin "Window Quick Tile Bottom" "none" "Quick Tile Window to the Bottom"
key kwin "Walk Through Windows" "Alt+Tab" "Walk Through Windows"
key plasmashell "next activity" "none" "Walk through activities"

# Five workspaces, like Caelestia (only ever adds, never removes).
have=$(gdbus call --session --dest org.kde.KWin --object-path /VirtualDesktopManager --method org.freedesktop.DBus.Properties.Get org.kde.KWin.VirtualDesktopManager count 2>/dev/null | grep -o '[0-9]*' | tail -1) || have=""
if [ -n "$have" ]; then
  while [ "$have" -lt 5 ]; do
    gdbus call --session --dest org.kde.KWin --object-path /VirtualDesktopManager --method org.kde.KWin.VirtualDesktopManager.createDesktop "$have" "Desktop $((have + 1))" >/dev/null || break
    have=$((have + 1))
  done
fi

# Your taskbar becomes a centred, auto-hiding dock. The dashboard gets its own hidden bar at the top.
layout=$(gdbus call --session --dest org.kde.plasmashell --object-path /PlasmaShell --method org.kde.PlasmaShell.evaluateScript '
var launch = "com.crimson.launcher", dash = "com.crimson.dashboard", net = "com.crimson.connect", ws = "com.crimson.workspaces", hasTop = false, main = null;
panels().forEach(function (p) {
  var own = false;
  p.widgets().forEach(function (w) {
    if (w.type === dash) { if (p.location === "top") { hasTop = true; own = true; p.height = 24; } else w.remove(); } });
  if (!own && (!main || p.location === "bottom")) main = p; });
if (!main) { main = new Panel; main.addWidget("org.kde.plasma.kickoff"); main.addWidget("org.kde.plasma.icontasks"); main.addWidget("org.kde.plasma.systemtray"); main.addWidget("org.kde.plasma.digitalclock"); }
main.widgets().forEach(function (w) { if (w.type === "org.kde.plasma.pager" || w.type === "org.kde.plasma.panelspacer") w.remove(); });
main.widgets().forEach(function (w) { if (w.type === "org.kde.plasma.kickoff" || w.type === "org.kde.plasma.kicker" || w.type === "org.kde.plasma.kickerdash") w.remove(); });
desktops().forEach(function (d) { d.wallpaperPlugin = "com.crimson.wallpaper"; });
function has(t) { return main.widgets().some(function (w) { return w.type === t; }); }
if (!has(ws)) main.addWidget(ws);
if (!has(launch)) main.addWidget(launch).globalShortcut = "Alt+F1";
if (!has(net)) main.addWidget(net);
var rank = {"com.crimson.launcher": 0, "com.crimson.workspaces": 1, "org.kde.plasma.icontasks": 2, "org.kde.plasma.taskmanager": 2, "org.kde.plasma.systemtray": 4, "org.kde.plasma.digitalclock": 5, "com.crimson.connect": 6, "org.kde.plasma.showdesktop": 7};
var list = main.widgets().slice();
list.sort(function (a, b) { var x = a.type in rank ? rank[a.type] : 3, y = b.type in rank ? rank[b.type] : 3; return x - y; });
main.location = "bottom"; main.height = 52; main.alignment = "center"; main.lengthMode = "fit"; main.floating = true; main.hiding = "autohide";
if (!hasTop) {
  var t = new Panel; t.location = "top"; t.height = 24; t.alignment = "center";
  t.lengthMode = "fit"; t.hiding = "autohide"; t.floating = true; t.addWidget(dash); }
var top = panels().filter(function (p) { return p.location === "top" && p.widgets().some(function (w) { return w.type === dash; }); });
print("ORDER " + main.id + " " + list.map(function (w) { return w.id; }).join(";") + " END TOP " + (top.length ? top[0].id : 0) + " END");') || layout=""

# Plasma only takes a new widget order while the shell is stopped.
if [[ $layout =~ ORDER\ ([0-9]+)\ ([0-9\;]+)\ END\ TOP\ ([0-9]+)\ END ]]; then
  cid=${BASH_REMATCH[1]} order=${BASH_REMATCH[2]} topid=${BASH_REMATCH[3]}
  kquitapp6 plasmashell >/dev/null 2>&1 || true
  for _ in $(seq 20); do pgrep -u "$(id -u)" -x plasmashell >/dev/null || break; sleep 0.5; done
  pkill -u "$(id -u)" -x plasmashell 2>/dev/null && sleep 1 || true
  # Written while the shell is stopped so that auto-hide is kept: 1 = hide automatically.
  for id in "$cid" "$topid"; do
    [ "$id" -gt 0 ] || continue
    view() { kwriteconfig6 --file plasmashellrc --group PlasmaViews --group "Panel $id" --key "$1" "$2"; }
    view panelVisibility 1; view floating 1; view panelLengthMode 1
  done
  kwriteconfig6 --file plasma-org.kde.plasma.desktop-appletsrc --group Containments --group "$cid" --group General --key AppletOrder "$order"
  systemctl --user start plasma-plasmashell.service 2>/dev/null || setsid -f plasmashell >/dev/null 2>&1
else
  echo "Log in to Plasma and run install.sh again to set up the bars."
fi

echo "Done. Log out and log in again."
