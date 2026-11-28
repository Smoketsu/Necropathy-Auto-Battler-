#!/usr/bin/env python3
"""ot_bond_badges.py: the badges of the later-class Bonds (DECISIONS B4).

Each badge is a crop of its classes' own 32 x 32 icon badges (same purple
chamfered frame, same pixel scale, no resampling): a pair is split on the
diagonal (the setter top-left, the finisher bottom-right) with a gold seam;
a capstone is four quadrants of four of its classes, seamed in a gold cross.
Run from the repo root: python3 tools/ot_bond_badges.py
"""
from PIL import Image

ICONS = "assets/sprites/icons/"  # Icon folder (input and output).
BORDER = (122, 66, 173)  # Frame colour of every badge (RGB).
SEAM = (214, 170, 80, 255)  # Gold seam between the crops (RGBA).

# Badge stem -> classes: two (setter, finisher: diagonal) or four (quadrants TL, TR, BL, BR).
BADGES = {
    "syn_pinned_down": ["iron_revenant", "archer"],
    "syn_anchor_and_stone": ["spawn_of_the_deep", "corpse_catapult"],
    "syn_broken_guard": ["bound_oni", "warrior"],
    "syn_searchlight": ["gargoyle", "ghost_saucer"],
    "syn_carrion_swarm": ["abomination", "grave_drone"],
    "syn_fallen_choir": ["banshee", "fallen_seraph"],
    "syn_black_ice": ["frost_wraith", "powder_wraith"],
    "syn_blood_in_the_water": ["rogue", "blood_spawn"],
    "syn_aegis_of_tartarus": ["warder", "myrmidon_shade"],
    "syn_unhallowed_legion": ["archfiend", "bound_oni", "ossuary_oak", "spawn_of_the_deep"],
    "syn_rain_of_ruin": ["fallen_seraph", "grave_drone", "iron_revenant", "ghost_saucer"],
}


def inside(px: tuple) -> bool:
    """True for a pixel inside the frame (not transparent, not the border)."""
    return px[3] > 0 and px[:3] != BORDER


def badge(classes: list) -> Image.Image:
    """The composed badge of `classes`."""
    srcs = [Image.open(ICONS + c + ".png").convert("RGBA") for c in classes]
    out = srcs[0].copy()
    w, h = out.size
    for y in range(h):
        for x in range(w):
            if not inside(out.getpixel((x, y))):
                continue
            if len(srcs) == 2:
                d = x + y - (w - 1)  # Signed distance from the anti-diagonal.
                if d == 0:
                    out.putpixel((x, y), SEAM)
                elif d > 0 and inside(srcs[1].getpixel((x, y))):
                    out.putpixel((x, y), srcs[1].getpixel((x, y)))
            else:
                if x == w // 2 or y == h // 2:
                    out.putpixel((x, y), SEAM)
                    continue
                q = (1 if x > w // 2 else 0) + (2 if y > h // 2 else 0)  # Quadrant index.
                # Each quadrant shows its class's centre, shifted into place.
                sx = x + (w // 4 if q in (0, 2) else -w // 4)
                sy = y + (h // 4 if q in (0, 1) else -h // 4)
                px = srcs[q].getpixel((sx, sy))
                if inside(px):
                    out.putpixel((x, y), px)
    return out


if __name__ == "__main__":
    for stem, cls in BADGES.items():
        badge(cls).save(ICONS + stem + ".png")
        print("wrote", ICONS + stem + ".png")
