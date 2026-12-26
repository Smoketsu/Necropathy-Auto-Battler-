#!/usr/bin/env python3
"""pose_bake.py: give a finished pixel sprite attack animations without redrawing it.

The sprite is cut into parts (head, body, weapon arm, legs), the parts are turned
and moved by keyframed poses, and every frame is written at the sprite's own
resolution using only colours the sprite already has.

Usage:
  pose_bake.py grid  SPRITE.png OUT.png          sprite at 14x with coordinates, for writing a rig
  pose_bake.py parts RIG.json REPO OUT.png       every part tinted, to check the cuts
  pose_bake.py bake  RIG.json REPO OUT_DIR       <id>_<move>.png + <id>_<move>_fx.png + <id>.json
  pose_bake.py sheet RIG.json REPO MOVE OUT.png  every frame of one move, enlarged, to look at
  pose_bake.py test                              self-check of the cutting and turning code

REPO is the folder that the rig's "sprite" path starts from. Needs numpy and opencv.
The rig format is documented in SKILL.md.
"""
import json
import sys
from pathlib import Path

import cv2
import numpy as np

FPS = 30            # Baked frames per second; keyframe times ("t") are counted in these frames.
PAD = 44            # Empty art px added on every side of a frame, so a swung weapon is not cut off.
UPSCALE_STEPS = 3   # Scale2x passes before turning a part (3 = 8x). More is smoother but slower.
TRAIL_LIFE = 4      # Frames a slash trail stays visible behind the weapon.
TRAIL_STEPS = 14    # Points sampled along the weapon's path between two frames (fills the arc).
SCRAP = 10          # Leftover islands up to this many pixels are given to the part they touch.
ALPHA_CUT = 127     # Alpha above this is solid. Pixel art has no soft edges.


def load(path):
    """Read a PNG as an RGBA uint8 array with hard edges."""
    img = cv2.imread(str(path), cv2.IMREAD_UNCHANGED)  # img: the file as OpenCV gives it (BGR/BGRA)
    if img is None:
        sys.exit(f"cannot read {path}")
    img = cv2.cvtColor(img, cv2.COLOR_BGRA2RGBA if img.shape[2] == 4 else cv2.COLOR_BGR2RGBA)
    img[img[..., 3] <= ALPHA_CUT] = 0
    img[img[..., 3] > ALPHA_CUT, 3] = 255
    return img


def save(path, img):
    """Write an RGBA array as PNG, creating the folder if needed."""
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(path), cv2.cvtColor(img, cv2.COLOR_RGBA2BGRA))


def over(dst, src):
    """Stack the solid pixels of src on dst, in place."""
    mask = src[..., 3] > 0  # mask: where src has a pixel
    dst[mask] = src[mask]


def scale2x(img):
    """EPX/Scale2x: double the size, rounding diagonals without inventing colours."""
    key = img.view(np.uint32)[..., 0]           # key: each RGBA pixel as one number, for fast compares
    p = np.pad(key, 1, mode="edge")             # p: key with a 1 px border so neighbours always exist
    up, down = p[:-2, 1:-1], p[2:, 1:-1]        # up/down: the pixel above / below each pixel
    left, right = p[1:-1, :-2], p[1:-1, 2:]     # left/right: the pixel beside each pixel
    ok = (left != right) & (up != down)         # ok: places where a corner may be rounded
    h, w = key.shape                            # h, w: size of the input
    out = np.empty((h * 2, w * 2), np.uint32)   # out: the doubled image
    out[0::2, 0::2] = np.where(ok & (up == left), left, key)
    out[0::2, 1::2] = np.where(ok & (up == right), right, key)
    out[1::2, 0::2] = np.where(ok & (down == left), left, key)
    out[1::2, 1::2] = np.where(ok & (down == right), right, key)
    return out.view(np.uint8).reshape(h * 2, w * 2, 4)


def upscale(img):
    """Run scale2x UPSCALE_STEPS times."""
    for _ in range(UPSCALE_STEPS):
        img = scale2x(np.ascontiguousarray(img))
    return img


def matrix(pivot, deg, dx, dy, sx=1.0, sy=1.0):
    """3x3 matrix: scale, then turn `deg` clockwise about `pivot`, then move by dx, dy."""
    a = np.radians(deg)                                   # a: the angle in radians
    c, s = np.cos(a), np.sin(a)                           # c, s: cosine and sine of it
    px, py = pivot                                        # px, py: the joint, in sprite px
    turn = np.array([[c * sx, -s * sy], [s * sx, c * sy]])  # turn: scale + rotation
    move = np.array([px + dx, py + dy]) - turn @ np.array([px, py])  # move: keeps the joint in place
    return np.array([[*turn[0], move[0]], [*turn[1], move[1]], [0, 0, 1]])


def draw_part(big, mat, size):
    """Draw an upscaled part through `mat` into a size=(h, w) frame (sprite origin at PAD, PAD)."""
    h, w = size                                        # h, w: frame size
    k = 2 ** UPSCALE_STEPS                             # k: how much bigger `big` is than the sprite
    ys, xs = np.mgrid[0:h, 0:w]                        # ys, xs: every frame pixel
    pts = np.stack([xs.ravel() - PAD + .5, ys.ravel() - PAD + .5, np.ones(h * w)])  # pts: their centres
    src = np.linalg.inv(mat) @ pts                     # src: where each one comes from in the sprite
    sx = np.floor(src[0] * k).astype(int)              # sx, sy: the same, in upscaled px
    sy = np.floor(src[1] * k).astype(int)
    ok = (sx >= 0) & (sy >= 0) & (sx < big.shape[1]) & (sy < big.shape[0])  # ok: inside the part
    out = np.zeros((h * w, 4), np.uint8)               # out: the frame, flattened
    out[ok] = big[sy[ok], sx[ok]]
    return out.reshape(h, w, 4)


def cut(sprite, rig):
    """Split the sprite into {part name: RGBA layer}. Leftover pixels go to "body"."""
    h, w = sprite.shape[:2]                            # h, w: sprite size
    solid = sprite[..., 3] > 0                         # solid: where the sprite has pixels
    free = solid.copy()                                # free: pixels that no part has taken yet
    layers = {}                                        # layers: the result
    for part in rig["parts"]:                          # part: one entry of the rig, earlier ones win
        if part["name"] == "body" or "limb" in part:
            continue
        mask = np.zeros((h, w), np.uint8)              # mask: this part's area
        for poly in part["polys"]:                     # poly: a list of [x, y] corners, edges included
            cv2.fillPoly(mask, [np.array(poly, np.int32)], 1)
        mine = free & (mask > 0)                       # mine: the pixels this part takes
        free &= ~mine
        layers[part["name"]] = np.where(mine[..., None], sprite, 0).astype(np.uint8)
    body = np.where(free[..., None], sprite, 0).astype(np.uint8)  # body: everything left over
    # A scrap of a few pixels cut off from the body belongs to the part it touches (a boot, a hem).
    count, label = cv2.connectedComponents((body[..., 3] > 0).astype(np.uint8), connectivity=8)  # islands
    for n in range(1, count):                          # n: one island of leftover pixels
        isle = (label == n).astype(np.uint8)           # isle: its pixels
        if isle.sum() > SCRAP or not layers:
            continue
        ring = cv2.dilate(isle, np.ones((5, 5), np.uint8)) > 0  # ring: the island and 2 px around it
        owner = max(layers, key=lambda k: (layers[k][..., 3][ring] > 0).sum())  # owner: part it touches most
        layers[owner][isle > 0] = sprite[isle > 0]
        body[isle > 0] = 0
    # A moved arm would leave a hole in the chest: paint the hole with the nearest body colour.
    for poly in rig.get("fill", []):
        area = np.zeros((h, w), np.uint8)              # area: where holes may be painted
        cv2.fillPoly(area, [np.array(poly, np.int32)], 1)
        hole = (area > 0) & solid & (body[..., 3] == 0)  # hole: body pixels hidden under a part
        by, bx = np.nonzero(body[..., 3])              # by, bx: the body pixels that can lend a colour
        for y, x in zip(*np.nonzero(hole)):            # y, x: one hole pixel
            i = np.argmin((by - y) ** 2 * 3 + (bx - x) ** 2)  # i: nearest lender, same row preferred
            body[y, x] = sprite[by[i], bx[i]]
    layers["body"] = body
    return layers


def ease(kind, u):
    """Shape progress u (0..1) between two keyframes."""
    if kind == "in":     # slow start, fast end: a swing gathering speed
        return u * u * u
    if kind == "out":    # fast start, slow end: a swing landing, a settle
        return 1 - (1 - u) ** 3
    if kind == "snap":   # jump straight to the next pose, no in-betweens
        return 1.0 if u > 0 else 0.0
    return u * u * (3 - 2 * u)  # smooth, the default


def pose_at(keys, t, names):
    """Blend the keyframes at frame t. Returns {name: [deg, dx, dy, sx, sy]} for parts and "root"."""
    rest = [0, 0, 0, 1, 1]                             # rest: the still sprite
    after = next((i for i, k in enumerate(keys) if k["t"] >= t), len(keys) - 1)  # after: next keyframe
    b, a = keys[after], keys[max(0, after - 1)]        # a, b: the keyframes before and after t
    u = 1.0 if b["t"] == a["t"] else (t - a["t"]) / (b["t"] - a["t"])  # u: progress from a to b
    u = ease(b.get("ease", "smooth"), min(max(u, 0), 1))
    out = {}                                           # out: the blended pose
    for n in names:                                    # n: a part name, or "root"
        va, vb = (list(k["pose"].get(n, [])) for k in (a, b))  # va, vb: the pose values at a and b
        va, vb = va + rest[len(va):], vb + rest[len(vb):]
        out[n] = [p + (q - p) * u for p, q in zip(va, vb)]
    return out


def matrices(rig, pose, size):
    """World matrix of every part: its own joint, then its parents', then the root."""
    h, w = size                                        # h, w: sprite size
    by_name = {p["name"]: p for p in rig["parts"]}     # by_name: rig entries by part name
    root = matrix(rig.get("root", [w / 2, h]), *pose["root"])  # root: moves the whole figure
    done = {}                                          # done: finished matrices

    def world(name):
        if name not in done:
            p = by_name[name]                          # p: this part's rig entry
            own = matrix(p.get("pivot", [w / 2, h / 2]), *pose[name])  # own: its own turn
            done[name] = (world(p["parent"]) if p.get("parent") else root) @ own
        return done[name]

    for n in by_name:
        world(n)
    return done


def outline_gap(frame, colour):
    """Close 1 px see-through cracks that turning can open between two parts."""
    a = frame[..., 3] > 0                              # a: solid pixels
    p = np.pad(a, 1)                                   # p: a with an empty border
    crack = ~a & ((p[:-2, 1:-1] & p[2:, 1:-1]) | (p[1:-1, :-2] & p[1:-1, 2:]))  # crack: walled in on 2 sides
    frame[crack] = colour


def moved(values):
    """True once a part has left its resting place by more than a pixel or a few degrees."""
    deg, dx, dy = values[:3]                           # deg, dx, dy: turn and offset
    return abs(deg) > 8 or abs(dx) + abs(dy) > 1.5


def draw_limb(frame, limb, mats):
    """Draw a sleeve between two joints, for sprites whose arm is hidden under a cloak.

    limb: {"from": [part, x, y], "to": [part, x, y], "width": px, "colours": [outline, main, light], "bend": px}
    """
    ends = [(mats[part] @ [x, y, 1])[:2] + PAD for part, x, y in (limb["from"], limb["to"])]  # ends: both joints
    span = ends[1] - ends[0]                           # span: from shoulder to hand
    side = np.array([-span[1], span[0]]) / (np.hypot(*span) + 1e-6)  # side: sideways direction, for the elbow
    elbow = ends[0] + span / 2 + side * limb.get("bend", 0)  # elbow: the middle joint
    line = [np.rint([ends[0], elbow, ends[1]]).astype(np.int32)]  # line: the bent arm
    outline, main, light = limb["colours"]             # outline, main, light: sprite colours
    w = limb.get("width", 3)                           # w: sleeve thickness without its outline
    cv2.polylines(frame, line, False, (*outline, 255), w + 2)
    cv2.polylines(frame, line, False, (*main, 255), w)
    cv2.polylines(frame, [line[0] - [0, 1]], False, (*light, 255), 1)


def trail(size, path, ramp, now):
    """Draw a pixel slash: a band swept by the weapon, bright at its outer edge, thinning with age.

    path: [(time, base, tip), ...] along the swing, None where the trail is lifted; now: frame number.
    """
    out = np.zeros((*size, 4), np.uint8)               # out: the effect frame
    for j, col in enumerate(ramp):                     # j, col: colour band, dark (inner) to bright (outer)
        for a, b in zip(path, path[1:]):               # a, b: two neighbouring points of the swing
            if a is None or b is None or not 0 <= now - b[0] < TRAIL_LIFE:
                continue
            thin = 1 - (now - b[0]) / TRAIL_LIFE       # thin: 1 = fresh and wide, towards 0 = almost gone
            lo = 1 - (0.62 - 0.21 * j) * thin          # lo: where this band starts, from base (0) to tip (1)
            quad = [a[1] + (a[2] - a[1]) * lo, a[2], b[2], b[1] + (b[2] - b[1]) * lo]  # quad: one slice
            cv2.fillPoly(out, [np.rint(np.array(quad) + PAD).astype(np.int32)], (*col, 255))
    return out


def frames_of(rig, sprite, move):
    """All frames of one move: (character frames, effect frames)."""
    size = sprite.shape[:2]                            # size: sprite h, w
    big_size = (size[0] + 2 * PAD, size[1] + 2 * PAD)  # big_size: frame h, w
    layers = {n: upscale(l) for n, l in cut(sprite, rig).items()}  # layers: the upscaled parts
    flat = cut(sprite, rig)                            # flat: the parts at 1x, for untouched poses
    names = ["root"] + [p["name"] for p in rig["parts"]]  # names: everything a pose can move
    keys = move["keys"]                                # keys: this move's keyframes
    blade = rig.get("blade")                           # blade: {"part", "base", "tip"} for the slash trail
    chars, fxs, path = [], [], []                      # chars, fxs: the results; path: points of the slash
    dark = sprite[sprite[..., 3] > 0]                  # dark: becomes the outline colour (darkest pixel)
    dark = dark[np.argmin(dark[:, :3].sum(1))]
    for t in range(keys[-1]["t"] + 1):                 # t: frame number
        pose = pose_at(keys, t, names)                 # pose: every part's turn and offset now
        mats = matrices(rig, pose, size)               # mats: the matching matrices
        frame = np.zeros((*big_size, 4), np.uint8)     # frame: the picture being built
        for p in rig["parts"]:                         # p: parts, listed back to front
            if "limb" in p:
                if moved(pose[p["limb"]["to"][0]]):    # a hand at rest is still under the cloak
                    draw_limb(frame, p["limb"], mats)
                continue
            m = mats[p["name"]]                        # m: this part's matrix
            if np.allclose(m[:2, :2], np.eye(2), atol=1e-3):  # not turned: copy pixels 1:1, stays crisp
                layer = np.zeros_like(frame)           # layer: the part on a full-size frame
                x, y = np.rint(m[:2, 2]).astype(int) + PAD  # x, y: whole-pixel position
                x, y = np.clip(x, 0, 2 * PAD), np.clip(y, 0, 2 * PAD)
                layer[y:y + size[0], x:x + size[1]] = flat[p["name"]]
            else:
                layer = draw_part(layers[p["name"]], m, big_size)
            over(frame, layer)
        outline_gap(frame, dark)
        chars.append(frame)
        if blade:
            for step in range(1, TRAIL_STEPS + 1):     # step: slices between two frames, so the arc is round
                u = t - 1 + step / TRAIL_STEPS         # u: the in-between time
                if any(a <= u <= b for a, b in move.get("trail", [])):  # inside a trail window
                    m = matrices(rig, pose_at(keys, max(u, 0), names), size)[blade["part"]]  # m: weapon matrix
                    path.append((u, *((m @ [*blade[e], 1])[:2] for e in ("base", "tip"))))
                else:
                    path.append(None)
        fxs.append(trail(big_size, path, rig.get("ramp", [[90, 90, 120], [190, 190, 220], [255, 255, 255]]), t))
    return chars, fxs


def open_rig(rig_path, repo):
    """Load a rig and its sprite."""
    rig = json.loads(Path(rig_path).read_text())       # rig: the parsed file
    rig["moves"].setdefault("idle", {"keys": [         # idle: a slow 1 px breath, unless the rig has its own
        {"t": 0, "pose": {}}, {"t": 18, "pose": {"body": [0, 0, 1]}}, {"t": 39, "pose": {}}]})
    return rig, load(Path(repo) / rig["sprite"])


def bake(rig_path, repo, out_dir):
    """Write the strips and the timing file for every move of a rig."""
    rig, sprite = open_rig(rig_path, repo)
    h, w = sprite.shape[:2]                            # h, w: sprite size
    info = {"id": rig["id"], "name": rig["name"], "sprite": rig["sprite"], "fps": FPS, "pad": PAD,
            "w": w + 2 * PAD, "h": h + 2 * PAD, "still_w": w, "still_h": h, "moves": {}}  # info: timing file
    for name, move in rig["moves"].items():            # name, move: one attack
        chars, fxs = frames_of(rig, sprite, move)
        allowed = {tuple(c) for c in sprite.reshape(-1, 4)}  # allowed: the sprite's own colours
        used = {tuple(c) for f in chars for c in np.unique(f.reshape(-1, 4), axis=0)}  # used: baked colours
        assert used <= allowed | {(0, 0, 0, 0)}, f"{name}: new colours appeared"
        save(Path(out_dir) / f"{rig['id']}_{name}.png", np.hstack(chars))
        save(Path(out_dir) / f"{rig['id']}_{name}_fx.png", np.hstack(fxs))
        info["moves"][name] = {"frames": len(chars), **{k: v for k, v in move.items() if k != "keys"}}
        print(f"{rig['id']} {name}: {len(chars)} frames")
    (Path(out_dir) / f"{rig['id']}.json").write_text(json.dumps(info, indent=1))


def on_grey(img, k):
    """Enlarge k times on mid grey, for looking at."""
    img = cv2.resize(img, None, fx=k, fy=k, interpolation=cv2.INTER_NEAREST)  # img: enlarged
    return np.where(img[..., 3:] > 0, img[..., :3], 105).astype(np.uint8).copy()


def grid(path, out):
    """Sprite at 14x with a line every 5 px and numbers every 10."""
    k, m = 14, 26                                      # k: zoom; m: margin for the numbers
    pic = on_grey(load(path), k)                       # pic: the enlarged sprite
    h, w = pic.shape[:2]                               # h, w: its size
    page = np.full((h + m, w + m, 3), 30, np.uint8)    # page: picture plus margins
    page[m:, m:] = pic
    for v in range(0, max(h, w) // k + 1, 5):          # v: a coordinate, in sprite px
        c = (255, 90, 90) if v % 10 == 0 else (150, 150, 150)  # c: line colour, red on the tens
        if v * k < w:
            cv2.line(page, (m + v * k, m), (m + v * k, m + h), c, 1)
            cv2.putText(page, str(v), (m + v * k, 16), 0, .42, (255, 255, 255), 1)
        if v * k < h:
            cv2.line(page, (m, m + v * k), (m + w, m + v * k), c, 1)
            cv2.putText(page, str(v), (2, m + v * k + 10), 0, .42, (255, 255, 255), 1)
    cv2.imwrite(str(out), page[..., ::-1])


def parts_sheet(rig_path, repo, out):
    """Each part on its own at 8x, with its joint marked in red."""
    rig, sprite = open_rig(rig_path, repo)
    layers, cells = cut(sprite, rig), []               # layers: the parts; cells: one picture each
    for p in rig["parts"]:                             # p: one part
        if "limb" in p:
            continue
        cell = on_grey(layers[p["name"]], 8)           # cell: its picture
        if "pivot" in p:
            cv2.circle(cell, tuple(int(v * 8 + 4) for v in p["pivot"]), 6, (255, 0, 0), -1)
        cv2.putText(cell, p["name"], (4, 14), 0, .45, (255, 255, 0), 1)
        cells += [cell, np.full((cell.shape[0], 6, 3), 20, np.uint8)]
    cv2.imwrite(str(out), np.hstack(cells)[..., ::-1])


def sheet(rig_path, repo, name, out, k=3, cols=8):
    """Every frame of a move with its number. k: zoom; cols: frames per row."""
    rig, sprite = open_rig(rig_path, repo)
    chars, fxs = frames_of(rig, sprite, rig["moves"][name])
    cells = []                                         # cells: the labelled frames
    for i, (c, f) in enumerate(zip(chars, fxs)):       # i: frame number; c, f: character and effect
        both = f.copy()                                # both: effect behind the character
        over(both, c)
        cell = on_grey(both, k)
        cv2.putText(cell, str(i), (4, 16), 0, .5, (255, 255, 0), 1)
        cells.append(cell)
    cells += [np.zeros_like(cells[0])] * (-len(cells) % cols)
    rows = [np.hstack(cells[i:i + cols]) for i in range(0, len(cells), cols)]  # rows: the sheet's rows
    cv2.imwrite(str(out), np.vstack(rows)[..., ::-1])


def test():
    """Self-check: a pose of zeros must return the sprite exactly; a turned part keeps its colours."""
    rng = np.random.default_rng(1)                     # rng: fixed random numbers
    spr = np.zeros((20, 16, 4), np.uint8)              # spr: a small fake sprite
    spr[4:18, 3:13] = np.append(rng.integers(0, 255, (14, 10, 3)), np.full((14, 10, 1), 255), 2)
    rig = {"parts": [{"name": "body"}, {"name": "arm", "polys": [[[9, 6], [12, 6], [12, 12], [9, 12]]], "pivot": [9, 6]}]}
    still = {"keys": [{"t": 0, "pose": {}}, {"t": 1, "pose": {"arm": [90]}}]}  # still: frame 0 rests, 1 turns
    chars, _ = frames_of(rig, spr, still)
    assert (chars[0][PAD:PAD + 20, PAD:PAD + 16] == spr).all(), "rest pose changed the sprite"
    assert not (chars[1] == chars[0]).all(), "turning did nothing"
    assert {tuple(c) for c in chars[1].reshape(-1, 4)} <= {tuple(c) for c in spr.reshape(-1, 4)}
    print("ok")


if __name__ == "__main__":
    COMMANDS = {"grid": grid, "parts": parts_sheet, "bake": bake, "sheet": sheet, "test": test}  # by name
    if len(sys.argv) < 2 or sys.argv[1] not in COMMANDS:
        sys.exit(__doc__)
    COMMANDS[sys.argv[1]](*sys.argv[2:])
