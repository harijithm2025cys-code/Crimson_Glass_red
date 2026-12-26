CRIMSON GLASS - Kubuntu 26.04 LTS (Plasma 6.6)

INSTALL    ./install.sh          (normal user; asks for your password for packages)
           then log out and in
UNDO       ./uninstall.sh        (restores the settings saved at first install)
AFTER A PLASMA UPDATE, run install.sh again so the lock screen matches the new version.

KEYS (Win = Meta)
  Win+D desktop      Win+L lock         Win+E files       Win+Tab overview
  Win+Up maximize    Win+Down minimize  Win+Left/Right snap   Alt+F4 close

Layouts are inspired by Caelestia Shell (github.com/caelestia-dots), GPL-3.0; see LICENSE.
Terminal settings in files/terminal come from caelestia-dots/caelestia.

Top panel: point at the small red bar at the top of the screen to open Dashboard, Media,
Performance and Weather. In Performance, click or scroll the Storage card to switch disks.

Dock: push the pointer against the bottom edge to show it. Click or scroll the numbers to switch
workspaces (Win+Ctrl+Left/Right also works). Point at the Wi-Fi, Bluetooth, volume or battery
icon for its popup. Scroll on volume or battery to change volume or brightness.

Terminal: Kitty with a cursor trail (now the default terminal).
Alt+Tab: a quick tap switches windows; hold the keys to see the switcher.
Point at the app name beside the workspaces for Minimize, Maximize and Close.

Super (Windows) key: opens the launcher. Type to search apps, or / for commands.
Wallpaper: live poppies with day, date and time at bottom left. To use your own
higher-resolution picture, replace
~/.local/share/plasma/wallpapers/com.crimson.wallpaper/contents/images/poppies.jpg

Kitty: your sticker is ~/.config/fastfetch/sticker.png (replace it with any PNG).
Wallpaper: put pictures, GIFs or videos in ~/Pictures or ~/Videos, then Super and type /wallpaper or /live.
Tiling: up to four windows arrange themselves. Meta+Shift+T (or /tile) turns this off and on.
