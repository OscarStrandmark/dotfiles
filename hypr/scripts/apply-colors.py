#!/usr/bin/env python3
import re
from pathlib import Path

HOME = Path.home()
HYPR = HOME / ".config/hypr"
TARGETS = {
    "waybar-colors.css": HOME / ".config/waybar/colors.css",
    "mako-config": HOME / ".config/mako/config",
    "hyprlock-colors.conf": HYPR / "hyprlock-colors.conf",
    "anyrun-colors.css": HOME / ".config/anyrun/colors.css",
    "qt6ct-colors.conf": HOME / ".config/qt6ct/colors/bluloco.conf",
    "kdeglobals": HOME / ".config/kdeglobals",
    "kde-scheme.colors": HOME / ".local/share/color-schemes/Bluloco.colors",
    "sddm-silent.conf": HYPR / "generated/sddm-bluloco.conf",
    "satty-config.toml": HOME / ".config/satty/config.toml",
    "kitty-theme.conf": HOME / ".config/kitty/rice-theme.conf",
    "nvim-palette.lua": HOME / ".config/nvim/lua/rice_palette.lua",
    "gtk.css": [HOME / ".config/gtk-3.0/gtk.css", HOME / ".config/gtk-4.0/gtk.css"],
}

def librewolf_chrome():
    ini = HOME / ".config/librewolf/librewolf/profiles.ini"
    if not ini.exists():
        return None
    text = ini.read_text()
    match = re.search(r"^\[Install[^\]]*\][^\[]*?^Default=(.+)$", text, re.M) or re.search(r"^Path=(.+)$(?=[^\[]*^Default=1)", text, re.M)
    return ini.parent / match.group(1).strip() / "chrome" if match else None


chrome = librewolf_chrome()
if chrome:
    TARGETS["librewolf-userChrome.css"] = chrome / "userChrome.css"
    TARGETS["librewolf-userContent.css"] = chrome / "userContent.css"

colors = dict(re.findall(r'^\s*(\w+)\s*=\s*"([0-9a-fA-F]{6})"', (HYPR / "colors.lua").read_text(), re.M))
wallpaper = re.search(r"^\s*path\s*=\s*(\S+)", (HYPR / "hyprpaper.conf").read_text(), re.M).group(1)
colors["wallpaper"] = Path(wallpaper).name

for name, dest in TARGETS.items():
    template = HYPR / "templates" / name
    if not template.exists():
        continue
    text = re.sub(r"\{\{(\w+)\}\}", lambda m: colors[m.group(1)], template.read_text())
    for path in dest if isinstance(dest, list) else [dest]:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        print(f"wrote {path}")
