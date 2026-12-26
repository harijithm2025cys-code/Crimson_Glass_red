"""Prints the installed applications as JSON, the way a menu would list them."""
import configparser, json, os

home = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")
dirs = [home] + (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":")
dirs += ["/var/lib/snapd/desktop", "/var/lib/flatpak/exports/share"]
lang = (os.environ.get("LANG") or "").split(".")[0]
seen, apps = set(), []
for base in dirs:
    root = os.path.join(base, "applications")
    for folder, _, names in os.walk(root):
        for name in names:
            path = os.path.join(folder, name)
            ident = os.path.relpath(path, root).replace("/", "-")
            if not name.endswith(".desktop") or ident in seen:
                continue
            seen.add(ident)
            c = configparser.ConfigParser(interpolation=None, strict=False)
            try:
                c.read(path, encoding="utf-8")
                e = c["Desktop Entry"]
            except Exception:
                continue
            if e.get("Type") != "Application" or e.get("NoDisplay") == "true" or e.get("Hidden") == "true":
                continue
            if "OnlyShowIn" in e and "KDE" not in e["OnlyShowIn"].split(";"):
                continue
            if "KDE" in e.get("NotShowIn", "").split(";"):
                continue
            apps.append({"name": e.get("Name[%s]" % lang) or e.get("Name", name), "note": e.get("GenericName") or e.get("Comment", ""),
                         "icon": e.get("Icon", "application-x-executable"), "path": path, "words": e.get("Keywords", "")})
print(json.dumps(sorted(apps, key=lambda a: a["name"].lower())))
