"""Finder layout written directly to .DS_Store, also on headless CI runners."""
import json
from pathlib import Path

root = Path(defines["root"])
layout = json.loads((root / "Support/DMG/layout.json").read_text())
files = [str(root / "build/RocketMac.app")]
symlinks = {"Applications": "/Applications"}
icon = str(root / "Support/AppIcon.icns")
background = str(root / "build/dmg-artwork/background.tiff")
format = "UDZO"
filesystem = "HFS+"

default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
include_icon_view_settings = True
include_list_view_settings = False
# Finder's window bounds include its title bar; artwork is content only.
window_rect = ((220, 180), (layout["width"], layout["height"] + 28))
arrange_by = None
grid_spacing = 80
grid_offset = (0, 0)
scroll_position = (0, 0)
label_pos = "bottom"
text_size = 14
icon_size = layout["iconSize"]
icon_locations = {
    "RocketMac.app": (layout["appX"], layout["iconY"]),
    "Applications": (layout["applicationsX"], layout["iconY"]),
}
