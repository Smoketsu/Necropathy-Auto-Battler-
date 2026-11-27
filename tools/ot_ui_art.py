#!/usr/bin/env python3
"""ot_ui_art.py: draws the main screen's small pixel pieces (GDD §11.2 "Art
gaps"): the grid cell overlays (hover, selected, valid drop, refused) and the
star pip, in the UI kit's palette (UiTheme: soul-teal focus, gold selection,
crimson refusal). Cut corners like every kit frame. Writes
assets/sprites/ui/*.png; rerun after changing a colour.
Usage: python3 tools/ot_ui_art.py
"""
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites" / "ui"
CELL = 48   # Cell overlay size (texels) = BoardData.CELL_PX.
CUT = 5     # Corner cut (texels).
# State -> (border RGBA, fill RGBA, corner-tick length in texels or 0 for a full border).
CELLS = {
    "cell_hover": ((89, 255, 166, 255), (89, 255, 166, 36), 12),     # soul-teal = focused
    "cell_select": ((255, 214, 102, 255), (255, 214, 102, 56), 0),   # gold = selection
    "cell_valid": ((89, 255, 166, 190), (89, 255, 166, 24), 0),      # soul-teal = a legal drop
    "cell_invalid": ((242, 89, 89, 230), (242, 89, 89, 48), 0),      # crimson = refused
}


def inside(x, y, w, h, cut):
    """True when texel (x, y) is inside a w x h box with `cut` corner cuts."""
    rx, by = w - 1 - x, h - 1 - y
    return 0 <= x < w and 0 <= y < h and x + y >= cut and rx + y >= cut and x + by >= cut and rx + by >= cut


def cell(border, fill, tick):
    """One cell overlay: a 2-texel border (or corner ticks) over a faint fill."""
    img = Image.new("RGBA", (CELL, CELL), (0, 0, 0, 0))
    for y in range(CELL):
        for x in range(CELL):
            if not inside(x, y, CELL, CELL, CUT):
                continue
            edge = not all(inside(x + dx, y + dy, CELL, CELL, CUT) for dx, dy in ((2, 0), (-2, 0), (0, 2), (0, -2)))
            near_corner = min(x, CELL - 1 - x) < tick and min(y, CELL - 1 - y) < tick
            if edge and (tick == 0 or near_corner):
                img.putpixel((x, y), border)
            elif fill[3] > 0:
                img.putpixel((x, y), fill)
    return img


def pip():
    """7 x 7 gold diamond star: dark outline, light top-left highlight."""
    rows = ["...o...", "..oGo..", ".oHGGo.", "oHGGGGo", ".oGGGo.", "..oGo..", "...o..."]
    pal = {"o": (40, 22, 10, 255), "G": (255, 196, 64, 255), "H": (255, 245, 190, 255)}
    img = Image.new("RGBA", (7, 7), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in pal:
                img.putpixel((x, y), pal[ch])
    return img


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (b, f, t) in CELLS.items():
        cell(b, f, t).save(OUT / f"{name}.png")
    pip().save(OUT / "pip_star.png")
    print("wrote", len(CELLS) + 1, "pieces to", OUT)
