#!/usr/bin/env python3
"""ot_splash.py: draws the boot splash (project.godot boot_splash/image, also the
Web page's loading picture through $GODOT_SPLASH): the game's title in the UI
kit's style on the dark violet background (DECISIONS X8). The title is Jacquard
24 at the TITLE tier's 43 px in kit gold, "NECROPATHY" above it in Jersey 10 at
19 px, both with a one-texel shadow, between two gold kit dividers with cut ends
and a bone-white diamond, inside a cut-corner frame. Drawn at art size, then
scaled x2 with nearest-neighbour so the pixels stay sharp.
Usage: python3 tools/ot_splash.py   (writes assets/ui/splash.png)
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "ui" / "splash.png"
W, H = 400, 150          # Art size (texels); written at x2.
SCALE = 2                # Nearest-neighbour zoom of the written file.
BG = (20, 13, 31)        # Dark violet (UiTheme.BG without alpha); project.godot boot_splash/bg_color matches.
FRAME = (107, 79, 168)   # Kit violet frame.
GOLD = (255, 214, 102)   # UiTheme.TEXT_GOLD.
DIM = (173, 163, 189)    # UiTheme.TEXT_DIM.
SHADOW = (8, 5, 14)      # Text shadow.
BONE = (235, 230, 214)   # Divider diamond (UiTheme.TEXT).
CUT = 6                  # Corner cut of the frame (texels).


def cut_frame(d: ImageDraw.ImageDraw) -> None:
    """A 1-texel cut-corner frame two texels inside the edge."""
    m = 2
    pts = [(m + CUT, m), (W - 1 - m - CUT, m), (W - 1 - m, m + CUT), (W - 1 - m, H - 1 - m - CUT),
           (W - 1 - m - CUT, H - 1 - m), (m + CUT, H - 1 - m), (m, H - 1 - m - CUT), (m, m + CUT), (m + CUT, m)]
    d.line(pts, fill=FRAME, width=1)


def divider(d: ImageDraw.ImageDraw, y: int) -> None:
    """A gold rule with tapered ends and a diamond in the middle."""
    x0, x1, cx = 70, W - 70, W // 2
    d.line([(x0 + 3, y), (cx - 6, y)], fill=GOLD)
    d.line([(cx + 6, y), (x1 - 3, y)], fill=GOLD)
    for k in range(3):
        d.point([(x0 + k, y), (x1 - k, y)], fill=GOLD if k == 2 else FRAME)
    d.polygon([(cx, y - 3), (cx + 3, y), (cx, y + 3), (cx - 3, y)], fill=BONE)


def text(d: ImageDraw.ImageDraw, font: ImageFont.FreeTypeFont, s: str, y: int, col: tuple) -> None:
    """Centred text at top `y` with a one-texel shadow (no anti-aliasing: the fonts are pixel fonts)."""
    w = d.textlength(s, font=font)
    x = round((W - w) / 2)
    d.text((x + 1, y + 1), s, font=font, fill=SHADOW)
    d.text((x, y), s, font=font, fill=col)


def main() -> None:
    img = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(img)
    d.fontmode = "1"  # Hard pixels.
    title = ImageFont.truetype(str(ROOT / "assets" / "fonts" / "Jacquard24-Regular.ttf"), 43)
    sub = ImageFont.truetype(str(ROOT / "assets" / "fonts" / "Jersey10-Regular.ttf"), 19)
    cut_frame(d)
    text(d, sub, "N E C R O P A T H Y", 22, DIM)
    divider(d, 48)
    text(d, title, "Ossuary Tactics", 56, GOLD)
    divider(d, 112)
    img.resize((W * SCALE, H * SCALE), Image.NEAREST).save(OUT)
    print("wrote", OUT)


if __name__ == "__main__":
    main()
