#!/usr/bin/env python3
"""
Procedural Pixel-Art Asset Pipeline for ECHOES OF THE ABYSS.
Generates cohesive dark-fantasy spritesheets, 5 regional tile atlases,
12 enemy strips, 4 boss strips, interactive objects, and Android app icon.
All assets are original and can be replaced directly without changing gameplay code.
"""
import math
import os
import random
from PIL import Image, ImageDraw

OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "assets", "sprites")
ROOT_DIR = os.path.dirname(os.path.dirname(__file__))
os.makedirs(OUT_DIR, exist_ok=True)


def clamp(v):
    return max(0, min(255, int(v)))


def shift_col(col, delta):
    r, g, b = col[:3]
    a = col[3] if len(col) > 3 else 255
    return (clamp(r + delta), clamp(g + delta), clamp(b + delta), a)


def mix_col(c1, c2, t):
    return (
        clamp(c1[0] * (1 - t) + c2[0] * t),
        clamp(c1[1] * (1 - t) + c2[1] * t),
        clamp(c1[2] * (1 - t) + c2[2] * t),
        255,
    )


def px(img, x, y, col):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def rect(draw, x, y, w, h, col):
    if w > 0 and h > 0:
        draw.rectangle([x, y, x + w - 1, y + h - 1], fill=col)


# ---------------------------------------------------------------------------
# 1. PROTAGONIST: THE WANDERER (32x32 x 12 frames = 384x32)
# Frames: 0:idle0, 1:idle1, 2:run0, 3:run1, 4:run2, 5:run3,
#         6:jump, 7:fall, 8:atk0, 9:atk1, 10:dash, 11:wall/hurt
# ---------------------------------------------------------------------------
def draw_wanderer_frame(img, idx):
    ox = idx * 32
    d = ImageDraw.Draw(img)
    cloak_dark = (28, 34, 52, 255)
    cloak_mid = (46, 58, 86, 255)
    cloak_light = (82, 104, 146, 255)
    hood_trim = (156, 178, 212, 255)
    scarf = (118, 212, 218, 255)
    scarf_hi = (196, 250, 252, 255)
    body_dark = (18, 19, 28, 255)
    eye = (220, 255, 252, 255)
    blade = (212, 232, 248, 255)
    blade_glow = (120, 224, 242, 255)

    bob = 0
    if idx == 1:
        bob = 1
    elif idx in (3, 5):
        bob = -1

    cx = ox + 16
    base_y = 30

    # Cape / scarf trailing
    trail = 0
    if idx in (2, 3, 4, 5):
        trail = 3 + (idx % 2)
    elif idx == 10:
        trail = 8
    elif idx == 7:
        trail = 2

    # Draw flowing cloak tail
    for i in range(6 + trail):
        tx = cx - 4 - i
        ty = base_y - 16 + bob + int(math.sin(i * 0.7 + idx) * (1.2 if idx != 10 else 0.5))
        h = max(2, 6 - i // 2)
        c = cloak_dark if i > 3 else cloak_mid
        if idx == 10 and i > 4:
            c = (118, 212, 218, 190 - min(140, i * 14))
        rect(d, tx, ty, 2, h, c)

    # Legs
    leg_l = 0
    leg_r = 0
    if idx == 2:
        leg_l, leg_r = -3, 3
    elif idx == 3:
        leg_l, leg_r = -1, 1
    elif idx == 4:
        leg_l, leg_r = 3, -3
    elif idx == 5:
        leg_l, leg_r = 1, -1
    elif idx == 6:
        leg_l, leg_r = -2, 2
    elif idx == 7:
        leg_l, leg_r = -1, 3

    if idx != 10:
        rect(d, cx - 3 + leg_l, base_y - 6, 3, 6, body_dark)
        rect(d, cx + 1 + leg_r, base_y - 6, 3, 6, body_dark)
        # Boots rim
        px(img, cx - 3 + leg_l, base_y - 1, cloak_light)
        px(img, cx + 1 + leg_r, base_y - 1, cloak_light)
    else:
        # Dash horizontal streak legs
        rect(d, cx - 9, base_y - 9, 8, 3, cloak_dark)

    # Torso cloak
    torso_y = base_y - 17 + bob
    lean = 2 if idx == 10 else (1 if idx in (2, 3, 4, 5, 8, 9) else 0)
    rect(d, cx - 5 + lean, torso_y, 10, 12, cloak_dark)
    rect(d, cx - 4 + lean, torso_y + 1, 8, 10, cloak_mid)
    rect(d, cx - 3 + lean, torso_y + 1, 4, 9, cloak_light)
    # Tattered hem
    for hx in range(-5, 5, 2):
        rect(d, cx + hx + lean, torso_y + 11, 2, 2 if (hx + idx) % 4 == 0 else 1, cloak_dark)

    # Luminous scarf collar
    rect(d, cx - 5 + lean, torso_y, 10, 2, scarf)
    rect(d, cx - 4 + lean, torso_y, 6, 1, scarf_hi)

    # Hooded head
    head_y = torso_y - 9
    rect(d, cx - 5 + lean, head_y + 1, 10, 9, cloak_dark)
    rect(d, cx - 4 + lean, head_y, 8, 9, cloak_mid)
    rect(d, cx - 3 + lean, head_y, 6, 2, hood_trim)
    # Hood horn / crest point
    rect(d, cx - 7 + lean, head_y + 2, 3, 2, cloak_mid)
    px(img, cx - 8 + lean, head_y + 3, cloak_dark)
    # Shadowed face + glowing eyes
    rect(d, cx - 2 + lean, head_y + 3, 6, 5, body_dark)
    rect(d, cx + 1 + lean, head_y + 4, 2, 2, eye)
    px(img, cx - 1 + lean, head_y + 4, eye)

    # Weapon / Slash arcs
    if idx == 8:
        # Windup blade back
        rect(d, cx - 9, torso_y + 2, 6, 2, blade)
        px(img, cx - 10, torso_y + 1, blade_glow)
    elif idx == 9:
        # Dramatic forward crescent slash
        for a in range(-10, 11):
            ay = torso_y + 5 + a
            ax = cx + 6 + int(math.cos(a * 0.14) * 9)
            rect(d, ax - 2, ay, 3, 1, blade_glow)
            px(img, ax, ay, (255, 255, 255, 255))
        rect(d, cx + 4, torso_y + 4, 10, 2, blade)
    elif idx == 11:
        # Wall slide / hurt flash outline
        rect(d, cx - 6, torso_y + 1, 2, 8, blade_glow)
        rect(d, cx + 4, torso_y + 2, 2, 6, hood_trim)
    else:
        # Resting short sword at back
        for s in range(7):
            px(img, cx - 5 - s // 2, torso_y + 3 - s, blade if s % 2 == 0 else cloak_light)


def generate_wanderer():
    img = Image.new("RGBA", (32 * 12, 32), (0, 0, 0, 0))
    for i in range(12):
        draw_wanderer_frame(img, i)
    img.save(os.path.join(OUT_DIR, "wanderer.png"))


# ---------------------------------------------------------------------------
# 2. REGIONAL TILE ATLASES (16x16 tiles, 8x2 = 128x32)
# Tile indices (col, row):
# (0,0) solid_top    (1,0) solid_mid    (2,0) brick        (3,0) pillar
# (4,0) oneway_plat  (5,0) spikes       (6,0) breakable    (7,0) bg_wall
# (0,1) arch_l       (1,1) arch_r       (2,1) deco_glow    (3,1) hazard_fluid
# (4,1) gate_bar     (5,1) moss_hang    (6,1) dark_fill    (7,1) edge_trim
# ---------------------------------------------------------------------------
REGION_PALETTES = {
    "forgotten": {
        "base": (44, 50, 62),
        "dark": (26, 30, 40),
        "light": (82, 92, 110),
        "top": (74, 128, 96),
        "top_hi": (124, 186, 134),
        "glow": (120, 224, 210),
        "accent": (110, 102, 86),
    },
    "drowned": {
        "base": (34, 58, 66),
        "dark": (18, 34, 42),
        "light": (64, 106, 116),
        "top": (54, 152, 138),
        "top_hi": (120, 232, 206),
        "glow": (88, 240, 220),
        "accent": (46, 126, 148),
    },
    "cathedral": {
        "base": (58, 48, 52),
        "dark": (30, 24, 28),
        "light": (106, 86, 84),
        "top": (152, 114, 70),
        "top_hi": (212, 174, 108),
        "glow": (244, 168, 84),
        "accent": (132, 54, 62),
    },
    "crystal": {
        "base": (46, 38, 72),
        "dark": (24, 18, 44),
        "light": (92, 74, 136),
        "top": (124, 92, 204),
        "top_hi": (208, 172, 255),
        "glow": (196, 124, 255),
        "accent": (106, 216, 246),
    },
    "throne": {
        "base": (34, 28, 40),
        "dark": (14, 10, 20),
        "light": (72, 58, 84),
        "top": (168, 132, 68),
        "top_hi": (240, 206, 128),
        "glow": (236, 92, 128),
        "accent": (196, 152, 74),
    },
}


def generate_region_tiles(name, pal):
    rng = random.Random(hash(name) & 0xFFFF)
    img = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base = pal["base"] + (255,)
    dark = pal["dark"] + (255,)
    light = pal["light"] + (255,)
    top = pal["top"] + (255,)
    top_hi = pal["top_hi"] + (255,)
    glow = pal["glow"] + (255,)
    accent = pal["accent"] + (255,)

    def fill_noisy_stone(tx, ty):
        ox, oy = tx * 16, ty * 16
        rect(d, ox, oy, 16, 16, base)
        for y in range(16):
            for x in range(16):
                r = rng.random()
                if r < 0.14:
                    px(img, ox + x, oy + y, dark)
                elif r > 0.88:
                    px(img, ox + x, oy + y, light)
        # subtle cracks
        for i in range(4):
            px(img, ox + 3 + i, oy + 7 + (i % 2), dark)
            px(img, ox + 10 + (i % 3), oy + 11 + i % 3, dark)

    # (0,0) solid_top
    fill_noisy_stone(0, 0)
    rect(d, 0, 0, 16, 4, top)
    rect(d, 0, 0, 16, 2, top_hi)
    for x in range(0, 16, 3):
        rect(d, x, 3, 2, 2 + rng.randint(0, 2), top)
    rect(d, 0, 15, 16, 1, dark)

    # (1,0) solid_mid
    fill_noisy_stone(1, 0)
    rect(d, 16, 0, 16, 1, shift_col(dark, 6))
    rect(d, 16, 15, 16, 1, dark)

    # (2,0) brick
    ox = 32
    rect(d, ox, 0, 16, 16, dark)
    for row in range(4):
        by = row * 4
        offset = 4 if row % 2 == 1 else 0
        for col in range(-1, 3):
            bx = ox + col * 8 + offset
            x0 = max(ox, bx + 1)
            x1 = min(ox + 15, bx + 7)
            if x0 < x1:
                d.rectangle([x0, by + 1, x1, by + 3], fill=base)
                d.line([x0, by + 1, x1, by + 1], fill=light)

    # (3,0) pillar
    ox = 48
    rect(d, ox, 0, 16, 16, dark)
    rect(d, ox + 2, 0, 12, 16, base)
    rect(d, ox + 3, 0, 2, 16, light)
    rect(d, ox + 11, 0, 2, 16, shift_col(dark, 8))
    rect(d, ox + 7, 0, 2, 16, accent)

    # (4,0) oneway_plat
    ox = 64
    rect(d, ox, 0, 16, 6, dark)
    rect(d, ox, 1, 16, 4, base)
    rect(d, ox, 0, 16, 2, top_hi)
    rect(d, ox + 2, 6, 2, 2, dark)
    rect(d, ox + 12, 6, 2, 2, dark)

    # (5,0) spikes
    ox = 80
    for s in range(4):
        sx = ox + s * 4
        d.polygon([(sx, 15), (sx + 2, 3), (sx + 4, 15)], fill=light)
        d.polygon([(sx + 1, 15), (sx + 2, 6), (sx + 3, 15)], fill=glow)
        px(img, sx + 2, 3, (255, 255, 255, 255))

    # (6,0) breakable
    ox = 96
    fill_noisy_stone(6, 0)
    d.line([ox + 2, 2, ox + 13, 13], fill=(12, 10, 16, 255), width=2)
    d.line([ox + 12, 2, ox + 3, 13], fill=glow, width=1)
    rect(d, ox, 0, 16, 1, light)
    rect(d, ox, 15, 16, 1, dark)

    # (7,0) bg_wall
    ox = 112
    rect(d, ox, 0, 16, 16, shift_col(dark, -8))
    for y in range(0, 16, 4):
        rect(d, ox, y, 16, 1, shift_col(dark, -2))
    for x in range(0, 16, 8):
        rect(d, ox + x, 0, 1, 16, shift_col(dark, -2))

    # Row 1
    # (0,1) arch_l
    ox, oy = 0, 16
    rect(d, ox, oy, 16, 16, base)
    d.pieslice([ox, oy, ox + 30, oy + 30], 180, 270, fill=(0, 0, 0, 0))
    rect(d, ox, oy, 16, 2, light)

    # (1,1) arch_r
    ox, oy = 16, 16
    rect(d, ox, oy, 16, 16, base)
    d.pieslice([ox - 14, oy, ox + 16, oy + 30], 270, 360, fill=(0, 0, 0, 0))
    rect(d, ox, oy, 16, 2, light)

    # (2,1) deco_glow (crystal/lantern/brazier)
    ox, oy = 32, 16
    rect(d, ox + 5, oy + 10, 6, 6, dark)
    d.polygon([(ox + 8, oy + 2), (ox + 4, oy + 10), (ox + 12, oy + 10)], fill=glow)
    d.polygon([(ox + 8, oy + 4), (ox + 6, oy + 10), (ox + 10, oy + 10)], fill=(255, 255, 255, 220))

    # (3,1) hazard_fluid
    ox, oy = 48, 16
    rect(d, ox, oy + 3, 16, 13, shift_col(glow, -60))
    rect(d, ox, oy + 2, 16, 2, glow)
    for x in range(0, 16, 4):
        px(img, ox + x + 1, oy + 1, (255, 255, 255, 210))

    # (4,1) gate_bar
    ox, oy = 64, 16
    rect(d, ox + 2, oy, 3, 16, light)
    rect(d, ox + 7, oy, 3, 16, glow)
    rect(d, ox + 12, oy, 3, 16, light)
    rect(d, ox, oy + 4, 16, 2, dark)
    rect(d, ox, oy + 11, 16, 2, dark)

    # (5,1) moss_hang
    ox, oy = 80, 16
    for x in range(1, 15, 2):
        ln = rng.randint(4, 13)
        rect(d, ox + x, oy, 1, ln, top if x % 4 == 1 else top_hi)

    # (6,1) dark_fill
    ox, oy = 96, 16
    rect(d, ox, oy, 16, 16, shift_col(dark, -10))

    # (7,1) edge_trim
    ox, oy = 112, 16
    rect(d, ox, oy, 16, 16, base)
    rect(d, ox, oy, 16, 2, accent)
    rect(d, ox, oy + 14, 16, 2, dark)

    img.save(os.path.join(OUT_DIR, f"tiles_{name}.png"))


# ---------------------------------------------------------------------------
# 3. ENEMIES (24x24 frames, 4 cols x 12 rows = 96x288)
# 0: Husk Crawler       1: Spore Bat          2: Ash Stalker
# 3: Mire Jelly         4: Vine Whipper       5: Drowned Knight
# 6: Iron Sentinel      7: Censer Acolyte     8: Bell Gargoyle
# 9: Crystal Mite      10: Prism Wisp        11: Void Shade
# ---------------------------------------------------------------------------
ENEMY_SPECS = [
    ("crawler", (102, 114, 128), (156, 232, 200)),
    ("bat", (86, 68, 108), (242, 126, 164)),
    ("stalker", (76, 86, 102), (244, 198, 110)),
    ("jelly", (66, 178, 168), (172, 255, 240)),
    ("vine", (54, 134, 86), (168, 244, 132)),
    ("drowned_knight", (56, 88, 102), (108, 238, 224)),
    ("sentinel", (134, 118, 104), (255, 166, 86)),
    ("acolyte", (118, 56, 66), (255, 212, 116)),
    ("gargoyle", (88, 82, 92), (244, 96, 96)),
    ("mite", (136, 96, 204), (222, 186, 255)),
    ("wisp", (112, 198, 244), (255, 255, 255)),
    ("shade", (40, 26, 62), (255, 92, 148)),
]


def generate_enemies():
    img = Image.new("RGBA", (24 * 4, 24 * 12), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for row, (kind, body, eye) in enumerate(ENEMY_SPECS):
        b_dark = shift_col(body, -36)
        b_mid = body + (255,)
        b_hi = shift_col(body, 40)
        e_col = eye + (255,)
        for f in range(4):
            ox, oy = f * 24, row * 24
            cx, cy = ox + 12, oy + 12
            bob = -1 if f in (1, 3) else 0
            if kind in ("bat", "wisp", "jelly", "gargoyle"):
                # Flying silhouettes
                wing = 4 if f % 2 == 0 else -2
                if kind == "wisp":
                    d.ellipse([cx - 5, cy - 5 + bob, cx + 5, cy + 5 + bob], fill=b_mid)
                    d.ellipse([cx - 3, cy - 3 + bob, cx + 3, cy + 3 + bob], fill=e_col)
                    for r in range(3):
                        px(img, cx - 7 + f * 2 + r * 3, cy + 7 + (r % 2), b_hi)
                elif kind == "jelly":
                    d.pieslice([cx - 7, cy - 7 + bob, cx + 7, cy + 5 + bob], 180, 360, fill=b_mid)
                    d.pieslice([cx - 5, cy - 5 + bob, cx + 5, cy + 3 + bob], 180, 360, fill=b_hi)
                    for tx in (-4, -1, 2, 5):
                        rect(d, cx + tx, cy + bob, 2, 6 + (f + tx) % 3, e_col)
                else:
                    # Bat / Gargoyle wings
                    d.polygon([(cx - 3, cy + bob), (cx - 11, cy - wing + bob), (cx - 6, cy + 5 + bob)], fill=b_dark)
                    d.polygon([(cx + 3, cy + bob), (cx + 11, cy - wing + bob), (cx + 6, cy + 5 + bob)], fill=b_dark)
                    d.ellipse([cx - 5, cy - 4 + bob, cx + 5, cy + 5 + bob], fill=b_mid)
                    rect(d, cx - 3, cy - 2 + bob, 2, 2, e_col)
                    rect(d, cx + 1, cy - 2 + bob, 2, 2, e_col)
                    if kind == "gargoyle":
                        rect(d, cx - 5, cy - 7 + bob, 2, 3, b_hi)
                        rect(d, cx + 3, cy - 7 + bob, 2, 3, b_hi)
            elif kind in ("crawler", "mite"):
                # Low armored skitterer
                rect(d, cx - 8, cy + 1 + bob, 16, 7, b_dark)
                rect(d, cx - 7, cy - 1 + bob, 14, 6, b_mid)
                rect(d, cx - 5, cy - 3 + bob, 10, 3, b_hi)
                step = 1 if f % 2 == 0 else -1
                for lx in (-7, -2, 3, 7):
                    rect(d, cx + lx, cy + 7, 2, 4 + (step if lx < 0 else -step), b_dark)
                rect(d, cx + 2, cy + 1 + bob, 2, 2, e_col)
                rect(d, cx + 5, cy + 1 + bob, 2, 2, e_col)
            else:
                # Bipedal / tall enemies
                leg = 2 if f % 2 == 0 else -2
                rect(d, cx - 4 + leg // 2, oy + 16, 3, 7, b_dark)
                rect(d, cx + 1 - leg // 2, oy + 16, 3, 7, b_dark)
                rect(d, cx - 6, oy + 7 + bob, 12, 10, b_dark)
                rect(d, cx - 5, oy + 8 + bob, 10, 8, b_mid)
                rect(d, cx - 4, oy + 8 + bob, 4, 7, b_hi)
                rect(d, cx - 4, oy + 2 + bob, 8, 6, b_mid)
                rect(d, cx + 1, oy + 4 + bob, 2, 2, e_col)
                # Weapon
                if kind in ("drowned_knight", "sentinel", "stalker"):
                    rect(d, cx + 6, oy + 6 + bob - (1 if f == 2 else 0), 2, 12, b_hi)
                    rect(d, cx + 5, oy + 10 + bob, 4, 2, e_col)
                elif kind in ("acolyte", "shade", "vine"):
                    rect(d, cx + 6, oy + 4 + bob, 3, 3, e_col)
    img.save(os.path.join(OUT_DIR, "enemies.png"))


# ---------------------------------------------------------------------------
# 4. BOSSES (48x48 frames, 4 cols x 4 rows = 192x192)
# 0: Warden of the Gate (Forgotten/Cathedral)
# 1: Leviathan Bloom    (Drowned Gardens)
# 2: Archon of Cinders  (Iron Cathedral)
# 3: The Hollow Sovereign (Hollow Throne)
# ---------------------------------------------------------------------------
BOSS_SPECS = [
    ("warden", (68, 78, 98), (110, 238, 224), (192, 198, 212)),
    ("bloom", (42, 122, 114), (124, 255, 206), (244, 116, 172)),
    ("archon", (112, 58, 54), (255, 168, 68), (224, 184, 110)),
    ("sovereign", (46, 32, 66), (255, 78, 126), (238, 202, 112)),
]


def generate_bosses():
    img = Image.new("RGBA", (48 * 4, 48 * 4), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for row, (name, body, glow, trim) in enumerate(BOSS_SPECS):
        b_dark = shift_col(body, -34)
        b_mid = body + (255,)
        b_hi = shift_col(body, 36)
        g_col = glow + (255,)
        t_col = trim + (255,)
        for f in range(4):
            ox, oy = f * 48, row * 48
            cx = ox + 24
            bob = -2 if f in (1, 3) else 0
            # Aura / cape
            d.polygon([(cx - 16, oy + 44), (cx - 10, oy + 14 + bob), (cx + 10, oy + 14 + bob), (cx + 16, oy + 44)], fill=b_dark)
            # Torso armor
            rect(d, cx - 12, oy + 16 + bob, 24, 22, b_mid)
            rect(d, cx - 9, oy + 18 + bob, 18, 18, b_hi)
            rect(d, cx - 4, oy + 20 + bob, 8, 10, g_col)
            # Crown / horns
            rect(d, cx - 8, oy + 6 + bob, 16, 12, b_dark)
            rect(d, cx - 7, oy + 7 + bob, 14, 10, b_mid)
            rect(d, cx - 11, oy + 2 + bob, 4, 8, t_col)
            rect(d, cx + 7, oy + 2 + bob, 4, 8, t_col)
            rect(d, cx - 2, oy + 1 + bob, 4, 6, t_col)
            # Glowing eyes
            rect(d, cx - 5, oy + 11 + bob, 4, 3, g_col)
            rect(d, cx + 1, oy + 11 + bob, 4, 3, g_col)
            # Giant weapon swing by frame
            swing = -6 if f == 2 else (4 if f == 3 else 0)
            rect(d, cx + 13, oy + 8 + bob + swing, 5, 30, t_col)
            rect(d, cx + 14, oy + 10 + bob + swing, 3, 24, g_col)
            # Shoulder pauldrons
            rect(d, cx - 16, oy + 15 + bob, 7, 8, t_col)
            rect(d, cx + 9, oy + 15 + bob, 7, 8, t_col)
    img.save(os.path.join(OUT_DIR, "bosses.png"))


# ---------------------------------------------------------------------------
# 5. OBJECTS (24x24 frames, 8 cols x 1 row = 192x24)
# 0: checkpoint_off  1: checkpoint_on   2: ability_shrine  3: lore_tablet
# 4: relic_orb       5: health_shard    6: npc_sage        7: void_bolt
# ---------------------------------------------------------------------------
def generate_objects():
    img = Image.new("RGBA", (24 * 8, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # 0: checkpoint_off
    rect(d, 5, 19, 14, 5, (52, 58, 72, 255))
    rect(d, 8, 8, 8, 12, (74, 82, 102, 255))
    d.polygon([(12, 3), (8, 9), (16, 9)], fill=(96, 108, 128, 255))

    # 1: checkpoint_on
    ox = 24
    rect(d, ox + 5, 19, 14, 5, (64, 72, 92, 255))
    rect(d, ox + 8, 8, 8, 12, (88, 106, 128, 255))
    d.ellipse([ox + 6, 2, ox + 18, 14], fill=(96, 232, 218, 110))
    d.polygon([(ox + 12, 3), (ox + 8, 9), (ox + 16, 9)], fill=(180, 255, 246, 255))

    # 2: ability_shrine
    ox = 48
    rect(d, ox + 4, 20, 16, 4, (58, 48, 78, 255))
    rect(d, ox + 9, 12, 6, 9, (112, 92, 152, 255))
    d.ellipse([ox + 6, 2, ox + 18, 14], fill=(198, 132, 255, 220))
    d.ellipse([ox + 9, 5, ox + 15, 11], fill=(255, 255, 255, 255))

    # 3: lore_tablet
    ox = 72
    rect(d, ox + 6, 6, 12, 16, (68, 76, 92, 255))
    rect(d, ox + 8, 8, 8, 12, (46, 52, 66, 255))
    for ly in (10, 13, 16):
        rect(d, ox + 9, ly, 6, 1, (148, 222, 226, 255))

    # 4: relic_orb
    ox = 96
    d.ellipse([ox + 5, 5, ox + 19, 19], fill=(242, 188, 78, 220))
    d.ellipse([ox + 8, 8, ox + 16, 16], fill=(255, 244, 196, 255))

    # 5: health_shard
    ox = 120
    d.polygon([(ox + 12, 4), (ox + 6, 11), (ox + 12, 20), (ox + 18, 11)], fill=(238, 82, 108, 255))
    d.polygon([(ox + 12, 6), (ox + 9, 11), (ox + 12, 16), (ox + 15, 11)], fill=(255, 192, 204, 255))

    # 6: npc_sage
    ox = 144
    rect(d, ox + 7, 10, 10, 14, (58, 52, 68, 255))
    rect(d, ox + 8, 11, 8, 12, (98, 84, 116, 255))
    rect(d, ox + 8, 4, 8, 7, (78, 68, 92, 255))
    rect(d, ox + 10, 6, 4, 2, (242, 214, 122, 255))
    rect(d, ox + 17, 6, 2, 18, (156, 132, 92, 255))
    rect(d, ox + 17, 4, 2, 3, (124, 232, 228, 255))

    # 7: void_bolt
    ox = 168
    d.ellipse([ox + 3, 5, ox + 21, 19], fill=(168, 96, 255, 180))
    d.ellipse([ox + 7, 8, ox + 17, 16], fill=(246, 226, 255, 255))

    img.save(os.path.join(OUT_DIR, "objects.png"))


# ---------------------------------------------------------------------------
# 6. APP ICON (192x192)
# ---------------------------------------------------------------------------
def generate_icon():
    img = Image.new("RGBA", (192, 192), (10, 12, 22, 255))
    d = ImageDraw.Draw(img)
    # Abyssal gradient background
    for y in range(192):
        t = y / 191.0
        col = mix_col((14, 18, 36), (34, 18, 52), t)
        d.line([0, y, 191, y], fill=col)
    # Glowing archway
    d.ellipse([28, 22, 164, 178], fill=(22, 34, 58, 255), outline=(108, 222, 218, 255), width=6)
    d.ellipse([48, 44, 144, 164], fill=(12, 14, 26, 255))
    # Wanderer silhouette
    d.polygon([(96, 72), (62, 164), (130, 164)], fill=(38, 48, 76, 255))
    d.ellipse([74, 56, 118, 102], fill=(28, 36, 58, 255))
    # Luminous eyes & scarf
    d.rectangle([82, 94, 110, 104], fill=(118, 224, 220, 255))
    d.ellipse([82, 74, 92, 84], fill=(226, 255, 252, 255))
    d.ellipse([100, 74, 110, 84], fill=(226, 255, 252, 255))
    # Crescent void energy
    d.arc([34, 34, 158, 158], 200, 340, fill=(196, 124, 255, 220), width=5)
    img.save(os.path.join(ROOT_DIR, "icon.png"))


def main():
    generate_wanderer()
    for name, pal in REGION_PALETTES.items():
        generate_region_tiles(name, pal)
    generate_enemies()
    generate_bosses()
    generate_objects()
    generate_icon()
    print("Generated all pixel-art spritesheets and icon.png in", OUT_DIR)


if __name__ == "__main__":
    main()
