"""list: pictures and videos that can be a wallpaper, as JSON. set PATH: use one ("" = built-in poppies)."""
import json, os, subprocess, sys

PICTURES, LIVE = (".jpg", ".jpeg", ".png", ".webp"), (".gif", ".mp4", ".webm", ".mkv", ".mov")


def listing():
    found = []
    for top in ("~/Pictures", "~/Videos"):
        base = os.path.expanduser(top)
        for folder, subs, names in os.walk(base):
            if folder[len(base):].count(os.sep) >= 2:
                subs[:] = []
            subs[:] = [s for s in subs if not s.startswith(".") and s != "Screenshots"]
            for n in sorted(names):
                ext = os.path.splitext(n)[1].lower()
                if ext in PICTURES + LIVE and len(found) < 300:
                    path = os.path.join(folder, n)
                    found.append({"name": n, "note": ("Live wallpaper  " if ext in LIVE else "Picture  ") + top, "live": ext in LIVE,
                                  "icon": path if ext in PICTURES else "video-x-generic", "wall": path})
    return found


if sys.argv[1] == "list":
    print(json.dumps(listing()))
else:
    script = ('desktops().forEach(function (d) { d.wallpaperPlugin = "com.crimson.wallpaper";'
              ' d.currentConfigGroup = ["Wallpaper", "com.crimson.wallpaper", "General"]; d.writeConfig("Media", %s); d.reloadConfig(); });') % json.dumps(sys.argv[2])
    subprocess.run(["gdbus", "call", "--session", "--dest", "org.kde.plasmashell", "--object-path", "/PlasmaShell",
                    "--method", "org.kde.PlasmaShell.evaluateScript", script], check=True)
