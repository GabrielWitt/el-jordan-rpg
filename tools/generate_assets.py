#!/usr/bin/env python3
"""Generate cohesive Zelda-like 2D top-down pixel-art assets for El Jordan RPG.

All sprites are designed on crisp integer pixel grids and upscaled 2x with
nearest-neighbor resampling so they stay razor-sharp in Godot's gl_compatibility
renderer with Nearest texture filtering.
"""

from __future__ import annotations

import os
from pathlib import Path
from typing import Dict, List, Tuple

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "sprites"

RGBA = Tuple[int, int, int, int]


def c(hex_str: str, alpha: int = 255) -> RGBA:
    h = hex_str.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), alpha)


def make_grid(rows: List[str], palette: Dict[str, RGBA], scale: int = 2) -> Image.Image:
    h = len(rows)
    w = len(rows[0])
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    for y, row in enumerate(rows):
        if len(row) != w:
            raise ValueError(f"Row {y} length {len(row)} != {w}: {row!r}")
        for x, ch in enumerate(row):
            if ch in (".", " "):
                continue
            if ch not in palette:
                raise KeyError(f"Unknown palette symbol {ch!r} at ({x}, {y})")
            px[x, y] = palette[ch]
    if scale > 1:
        img = img.resize((w * scale, h * scale), Image.NEAREST)
    return img


def save(img: Image.Image, name: str) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    img.save(OUT / name, "PNG")


def generate_tiles() -> None:
    # Grass 0
    grass_pal = {
        "a": c("#6d9142"),
        "b": c("#7aa04b"),
        "c": c("#5d7e37"),
        "d": c("#8cb058"),
        "w": c("#f7eed2"),
        "y": c("#e9bd4f"),
    }
    grass0 = [
        "abababababababab",
        "bababaaababababa",
        "aabacabaababaaba",
        "ababaaababdbabab",
        "babaabaaabaaabab",
        "aabababcaabababa",
        "abaaabaaabababaa",
        "babababaababaaba",
        "aaabdbabaaababab",
        "ababaaabababaaab",
        "babaababaaabacab",
        "aabaaabababaabab",
        "ababaabaaabababa",
        "babacabaababaaba",
        "aabaaababaabdbab",
        "babaabaaabababaa",
    ]
    save(make_grid(grass0, grass_pal, 2), "grass_0.png")

    grass1 = [
        "bababaaababababa",
        "aaababdbabaaabab",
        "ababaaabababcaab",
        "bababaabaaababab",
        "aabcaabababaaaba",
        "abaaabaaababdbab",
        "bababaababaaabab",
        "aaababaaababaaba",
        "abababcaababaaab",
        "babaaabaaabababa",
        "aabdbabaabacabab",
        "abaaababaaabaaba",
        "babababaaabababa",
        "aaabababaababaab",
        "ababaaabacabaaab",
        "babaaababababaab",
    ]
    save(make_grid(grass1, grass_pal, 2), "grass_1.png")

    grass_flower = [
        "abababaaabababab",
        "baaababaaabababa",
        "abaaabaawaabaaba",
        "babaabawywababab",
        "aaababaawaabaaab",
        "abababaaabdbabab",
        "babacabaaabaaaba",
        "aaabaabababababa",
        "abaaababaaabacab",
        "babaabaaababaaab",
        "aaabdbabaaabwaba",
        "ababaaababawywab",
        "babaaabaabaawaba",
        "aabacababaaababa",
        "abaaabaaabababaa",
        "babaabaaababdbab",
    ]
    save(make_grid(grass_flower, grass_pal, 2), "grass_flower.png")

    # Dirt path (warm Jordan sandstone earth)
    dirt_pal = {
        "a": c("#d1ae77"),
        "b": c("#c49e67"),
        "c": c("#dfbe88"),
        "d": c("#ab844e"),
    }
    dirt = [
        "aabaaababaabaaab",
        "abcbababaaabcbab",
        "baaabaadabaaabab",
        "aabaaabababaabaa",
        "ababaabcbabaabab",
        "baadabaaabaaabca",
        "aabaaabababababa",
        "ababcbabaaabaaba",
        "baaabaaababdbaba",
        "aabaababaabaaaba",
        "abcbabaaabcbabab",
        "baaababaaabaadab",
        "aabaaabdbabaabab",
        "ababaaababaaabca",
        "baadabaaabcbabaa",
        "aabaaabababaabab",
    ]
    save(make_grid(dirt, dirt_pal, 2), "dirt_path.png")

    # Riverbank sand
    sand_pal = {
        "a": c("#e4c98f"),
        "b": c("#d9bc7e"),
        "c": c("#eed6a3"),
        "d": c("#c4a568"),
    }
    sand = [
        "aaabaabaaacbaaba",
        "ababaabcbabaabab",
        "baabaaabaabaaaba",
        "aaacbabaaabdbaba",
        "ababaabaaabaabab",
        "baadabaacbabaaab",
        "aaabaabababaabab",
        "abcbabaaabaaabca",
        "baabaabaaabababa",
        "aaabdbabcbabaaab",
        "ababaabaaabaabab",
        "baabaaacbabdbaba",
        "aaabaababaaabaaa",
        "abcbabaaababaacb",
        "baabaaababaaabab",
        "aaabaaabdbabaaba",
    ]
    save(make_grid(sand, sand_pal, 2), "sand_bank.png")

    # Jordan River water frames
    water_pal = {
        "a": c("#2f7fb0"),
        "b": c("#3a8ec2"),
        "c": c("#68b5db"),
        "d": c("#256894"),
        "e": c("#b7e3f5"),
    }
    water0 = [
        "abbbabbbabbbabbb",
        "bcccabbbabbbabba",
        "beecabddabbbabbb",
        "abbbabbbabbbabbb",
        "bbabbbabbbabbbab",
        "bbabddabbbabcccb",
        "abbbabbbabbbceeb",
        "bbbabbccabbbabbb",
        "abbbabeeabddabbb",
        "bbabbbabbbabbbab",
        "abddabbbabbbabbb",
        "bbabbbabcccbabba",
        "abbbabbbbeecabbb",
        "bcccabbbabbbabdd",
        "bbabddabbbabbbab",
        "abbbabbbabbbabbb",
    ]
    water1 = [
        "abbbabddabbbabbb",
        "bbabbbabbbabcccb",
        "abbbabbbabbbceeb",
        "bcccabbbabbbabbb",
        "beecabddabbbabba",
        "abbbabbbabbbabbb",
        "bbabbbabcccbabbb",
        "bbabddabbeecabab",
        "abbbabbbabbbabbb",
        "bbabcccbabbbabdd",
        "abbbceecabbbabba",
        "bbabbbabddabbbab",
        "abddabbbabbbabbb",
        "bbabbbabcccbabba",
        "abbbabbbbeecabbb",
        "bbbabbddabbbabbb",
    ]
    save(make_grid(water0, water_pal, 2), "water_0.png")
    save(make_grid(water1, water_pal, 2), "water_1.png")

    # Cliff / Limestone rock wall
    cliff_pal = {
        "o": c("#473224"),
        "d": c("#6b4c34"),
        "m": c("#946c49"),
        "l": c("#b88e63"),
        "h": c("#d1ae82"),
    }
    cliff = [
        "oooooooooooooooo",
        "ohhhhhhhhllhhhhm",
        "olllllllmmlllllo",
        "olmmlllloolmmmlo",
        "ommmddmmommmddmo",
        "omddddmmoomdddmo",
        "odddddddoddddddo",
        "oooooooooooooolo",
        "ohhhhhhlohhhhhho",
        "ollllllmollllllo",
        "olmmllmdolmmllmo",
        "ommdmdmdomddmmmo",
        "odddddmdoddddddo",
        "odddddddoddddddo",
        "ddddddddoddddddo",
        "oooooooooooooooo",
    ]
    save(make_grid(cliff, cliff_pal, 2), "cliff_rock.png")

    # Sandstone boulder
    boulder = [
        "................",
        "......oooo......",
        "....oohhhhoo....",
        "...ohhhlllloo...",
        "..ohllhllllllo..",
        "..ollmllllmmmo..",
        ".ohlmmmmlmmmmdo.",
        ".olmmmmmmmmmmmo.",
        ".ommmddmmmdmmdo.",
        ".omddddddddmmmo.",
        "..oddddddddddo..",
        "..oddddddddddo..",
        "...oooddddooo...",
        ".....oooooo.....",
        "................",
        "................",
    ]
    save(make_grid(boulder, cliff_pal, 2), "rock_boulder.png")

    # Olive bush
    bush_pal = {
        "o": c("#273b1d"),
        "d": c("#3c5e27"),
        "m": c("#528032"),
        "l": c("#75a648"),
        "b": c("#b84339"),
    }
    bush = [
        "................",
        ".....oooooo.....",
        "...oomlllmoo....",
        "..omllmmllmdo...",
        ".omlmmllmmllmo..",
        ".olmmmmbmmlmmo..",
        "ommlmmlmmmmllmo.",
        "ommmmmmmmmmmmmo.",
        "odmmmbmmmmdmmmo.",
        "odmmmmmmmmbmmmo.",
        ".odmmmmmdmmmmdo.",
        ".odddmmmmddddo..",
        "..odddddddddo...",
        "...ooooooooo....",
        "................",
        "................",
    ]
    save(make_grid(bush, bush_pal, 2), "bush.png")

    # Wooden signpost
    sign_pal = {
        "o": c("#3a2516"),
        "d": c("#6e4728"),
        "m": c("#99673c"),
        "l": c("#ba8652"),
        "t": c("#e9dcb8"),
    }
    sign = [
        "................",
        ".......oo.......",
        "..ooooooooooo...",
        ".olllllllllllo..",
        ".ommtmmtmmmmdo..",
        ".ommtmmttmmmdo..",
        ".odmdddddddddo..",
        "..ooooooooooo...",
        "......odmo......",
        "......odmo......",
        "......odmo......",
        "......odmo......",
        "......odmo......",
        ".....oodmoo.....",
        "......oooo......",
        "................",
    ]
    save(make_grid(sign, sign_pal, 2), "signpost.png")

    # Jordan memorial stone marker
    stone_pal = {
        "o": c("#3c352d"),
        "d": c("#756c5e"),
        "m": c("#a29888"),
        "l": c("#cbc3b4"),
        "g": c("#e2c15d"),
    }
    stone = [
        "................",
        "................",
        "......oooo......",
        ".....ollllo.....",
        "....ollmmlmo....",
        "...ollmggmlmo...",
        "...olmmggmmmo...",
        "...ommmmmmmmo...",
        "..odmmmddmmmmo..",
        "..odmmmmmmmmdo..",
        "..oddddddddddo..",
        "...oddddddddo...",
        "....oooooooo....",
        "................",
        "................",
        "................",
    ]
    save(make_grid(stone, stone_pal, 2), "jordan_stone.png")

    # Campfire frames
    fire_pal = {
        "o": c("#3d3129"),
        "s": c("#8f8375"),
        "d": c("#6b4426"),
        "r": c("#d94c2b"),
        "a": c("#f08c2b"),
        "y": c("#ffe066"),
        "w": c("#fff7d1"),
    }
    fire0 = [
        "................",
        "................",
        ".......y........",
        "......yay.......",
        "......ara.......",
        ".....rayar......",
        ".....rayyar.....",
        "....rrayyarr....",
        "...osrwywrsso...",
        "..ossddrrrddso..",
        "..odssddddssdo..",
        "..oossdoodssoo..",
        "...ooossssooo...",
        "....oooooooo....",
        "................",
        "................",
    ]
    fire1 = [
        "................",
        "........y.......",
        ".......ay.......",
        "......ray.......",
        "......ryar......",
        ".....rayyar.....",
        "....rrayyarr....",
        "....rrwywwrr....",
        "...osrwywrsso...",
        "..ossddrrrddso..",
        "..odssddddssdo..",
        "..oossdoodssoo..",
        "...ooossssooo...",
        "....oooooooo....",
        "................",
        "................",
    ]
    save(make_grid(fire0, fire_pal, 2), "campfire_0.png")
    save(make_grid(fire1, fire_pal, 2), "campfire_1.png")

    # Soft shadow oval
    sh = Image.new("RGBA", (32, 16), (0, 0, 0, 0))
    d = ImageDraw.Draw(sh)
    d.ellipse((4, 3, 27, 13), fill=(30, 22, 14, 95))
    save(sh, "shadow.png")


def generate_props() -> None:
    # Israelite Linen Tent (96x80, drawn at 48x40 then 2x)
    w, h = 48, 40
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    out = c("#453020")
    linen_hi = c("#f3e8cf")
    linen_mid = c("#e0cea9")
    linen_sh = c("#bfa77e")
    stripe = c("#b04731")
    stripe_blue = c("#3b6d8c")
    wood = c("#704728")
    dark_in = c("#2e1e15")

    # Ground shadow
    d.ellipse((4, 29, 44, 38), fill=(25, 20, 12, 80))

    # Main canopy polygon
    d.polygon([(24, 5), (43, 26), (41, 34), (7, 34), (5, 26)], fill=linen_mid, outline=out)
    # Left sunlit slope
    d.polygon([(24, 6), (24, 33), (8, 33), (6, 26)], fill=linen_hi)
    # Right shaded slope
    d.polygon([(24, 6), (42, 26), (40, 33), (24, 33)], fill=linen_sh)

    # Decorative woven stripes
    d.line([(12, 19), (36, 19)], fill=stripe, width=2)
    d.line([(9, 23), (39, 23)], fill=stripe_blue, width=1)

    # Entrance opening
    d.polygon([(24, 15), (30, 33), (18, 33)], fill=dark_in, outline=out)
    # Side flaps pulled back
    d.polygon([(24, 15), (18, 33), (14, 33)], fill=linen_mid, outline=out)
    d.polygon([(24, 15), (30, 33), (34, 33)], fill=linen_sh, outline=out)

    # Center wooden pole + finial
    d.line([(24, 2), (24, 14)], fill=wood, width=2)
    d.ellipse((22, 1, 26, 5), fill=c("#e5be53"), outline=out)

    # Tent ropes & stakes
    d.line([(5, 27), (2, 35)], fill=out, width=1)
    d.line([(43, 27), (46, 35)], fill=out, width=1)
    d.rectangle((1, 34, 3, 36), fill=wood)
    d.rectangle((45, 34, 47, 36), fill=wood)

    # Bottom trim outline
    d.line([(7, 34), (41, 34)], fill=out, width=1)

    save(img.resize((w * 2, h * 2), Image.NEAREST), "tent.png")

    # Date Palm Tree (64x80, drawn at 32x40 then 2x)
    pw, ph = 32, 40
    pimg = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
    pd = ImageDraw.Draw(pimg)
    p_out = c("#2a2216")
    trunk_d = c("#6e4c2e")
    trunk_m = c("#946940")
    trunk_l = c("#b58654")
    leaf_d = c("#2f5722")
    leaf_m = c("#4c8030")
    leaf_l = c("#78ab4a")
    dates = c("#9e4624")

    # Shadow
    pd.ellipse((7, 33, 25, 39), fill=(25, 20, 12, 85))

    # Trunk with ridges
    for y in range(14, 36):
        offset = int((y - 24) * 0.08)
        x0 = 14 + offset
        col = trunk_l if (y % 3 == 0) else trunk_m
        pd.rectangle((x0, y, x0 + 4, y), fill=col)
        pd.point((x0 - 1, y), fill=p_out)
        pd.point((x0 + 5, y), fill=p_out)
        pd.point((x0 + 4, y), fill=trunk_d)
    pd.line([(13, 36), (19, 36)], fill=p_out, width=1)

    # Dates cluster
    pd.ellipse((12, 13, 15, 17), fill=dates, outline=p_out)
    pd.ellipse((17, 13, 20, 17), fill=dates, outline=p_out)

    # Fronds (layered back to front)
    fronds = [
        [(16, 12), (4, 17), (1, 22), (8, 18), (15, 14)],
        [(16, 12), (28, 17), (31, 22), (24, 18), (17, 14)],
        [(16, 11), (3, 9), (1, 13), (9, 13), (15, 13)],
        [(16, 11), (29, 9), (31, 13), (23, 13), (17, 13)],
        [(16, 10), (7, 3), (3, 5), (10, 8), (15, 12)],
        [(16, 10), (25, 3), (29, 5), (22, 8), (17, 12)],
        [(16, 10), (14, 2), (16, 1), (18, 2), (17, 10)],
    ]
    for i, poly in enumerate(fronds):
        col = leaf_m if i < 4 else leaf_l
        pd.polygon(poly, fill=col, outline=leaf_d)

    # Bright highlights on crown
    pd.ellipse((13, 8, 19, 13), fill=leaf_l, outline=leaf_d)

    save(pimg.resize((pw * 2, ph * 2), Image.NEAREST), "tree_palm.png")


def generate_characters() -> None:
    # Player (Israelite explorer hero — teal tunic, ivory shawl, brown hair, golden belt)
    p_pal = {
        "o": c("#2b1e16"),  # dark outline
        "h": c("#5c3a21"),  # hair
        "H": c("#7d5232"),  # hair highlight
        "s": c("#efc194"),  # skin
        "S": c("#d9a273"),  # skin shadow
        "e": c("#221712"),  # eye
        "t": c("#2a7578"),  # tunic main
        "T": c("#3d9599"),  # tunic light
        "d": c("#1c5254"),  # tunic dark
        "c": c("#f0e5c9"),  # ivory shawl/headband
        "b": c("#9e6b32"),  # leather belt
        "g": c("#e9c358"),  # gold buckle
        "l": c("#593a22"),  # sandals/boots
    }

    p_down_0 = [
        ".....oooooo.....",
        "....oHHhhHHo....",
        "...ohccccccho...",
        "...ohssssssho...",
        "...osseesseso...",
        "...osssssssso...",
        "....oSSssSSo....",
        "...oocTTTTcoo...",
        "..oocTTTTTTcoo..",
        "..osotTTTTtoso..",
        "..o.obgbbgbo.o..",
        "....odTTTTdo....",
        "....odttttdo....",
        "....olod dolo..." .replace(" ", "."),
        "....oloooolo....",
        "................",
    ]
    p_down_0[13] = "....olo..olo...."

    p_down_1 = [
        ".....oooooo.....",
        "....oHHhhHHo....",
        "...ohccccccho...",
        "...ohssssssho...",
        "...osseesseso...",
        "...osssssssso...",
        "....oSSssSSo....",
        "...oocTTTTcoo...",
        "..oocTTTTTTcoo..",
        "..osotTTTTtoso..",
        "...oobgbbgboo...",
        "....odTTTTdo....",
        "....odttttdo....",
        "...olo....olo...",
        "...ooo....ooo...",
        "................",
    ]

    p_up_0 = [
        ".....oooooo.....",
        "....oHHhhHHo....",
        "...oHHHHHHHHo...",
        "...ohccccccoh...",
        "...ohhhhhhhho...",
        "...ohhhhhhhho...",
        "....oHHHHHHo....",
        "...oocTTTTcoo...",
        "..oocTTTTTTcoo..",
        "..osotttttttso..",
        "..o.obbbbbbo.o..",
        "....odTTTTdo....",
        "....odttttdo....",
        "....olo..olo....",
        "....oloooolo....",
        "................",
    ]
    p_up_1 = list(p_up_0)
    p_up_1[13] = "...olo....olo..."
    p_up_1[14] = "...ooo....ooo..."

    p_right_0 = [
        ".....oooooo.....",
        "....oHHhhHHo....",
        "...ohccccccco...",
        "...ohssssssso...",
        "...ohsssseeso...",
        "...ohssssssso...",
        "....oSSsssSo....",
        "....ocTTTTcoo...",
        "...oocTTTTTco...",
        "...ostTTTTtso...",
        "....obbbbbgbo...",
        "....odTTTTdo....",
        "....odttttdo....",
        "....olo..olo....",
        "....ooo..ooo....",
        "................",
    ]
    p_right_1 = list(p_right_0)
    p_right_1[13] = "...olo...olo...."
    p_right_1[14] = "...ooo...ooo...."

    save(make_grid(p_down_0, p_pal, 2), "player_down_0.png")
    save(make_grid(p_down_1, p_pal, 2), "player_down_1.png")
    save(make_grid(p_up_0, p_pal, 2), "player_up_0.png")
    save(make_grid(p_up_1, p_pal, 2), "player_up_1.png")
    pr0 = make_grid(p_right_0, p_pal, 2)
    pr1 = make_grid(p_right_1, p_pal, 2)
    save(pr0, "player_right_0.png")
    save(pr1, "player_right_1.png")
    save(pr0.transpose(Image.FLIP_LEFT_RIGHT), "player_left_0.png")
    save(pr1.transpose(Image.FLIP_LEFT_RIGHT), "player_left_1.png")

    # NPC: Explorador Caleb (warm ochre hooded cloak, terracotta sash, beard, staff)
    n_pal = {
        "o": c("#2b1e16"),
        "c": c("#d9a441"),  # golden ochre hood
        "C": c("#efd073"),  # highlight
        "d": c("#9e6f24"),  # shade
        "s": c("#ebc096"),  # skin
        "e": c("#221712"),  # eyes
        "b": c("#6e533e"),  # beard
        "r": c("#b84339"),  # terracotta sash
        "t": c("#e8dcc0"),  # inner tunic
        "w": c("#7a4d29"),  # wooden staff
        "l": c("#593a22"),
    }
    n_down_0 = [
        ".....oooooo..oo.",
        "....oCCCCCCo.wo.",
        "...oCCccccCCowo.",
        "...ocsssssscowo.",
        "...ocseessesowo.",
        "...ocbbbbbbsowo.",
        "....obbbbbbowo..",
        "...oocrtttrcwo..",
        "..ooccrtttrcwo..",
        "..oscctrrrtdwo..",
        "..o.occtttdcwo..",
        "....odcttcd.wo..",
        "....odccccd.wo..",
        "....olo..olo.o..",
        "....ooo..ooo....",
        "................",
    ]
    n_down_1 = list(n_down_0)
    n_down_1[0] = ".....oooooo..oo."
    n_down_1[1] = "....oCCCCCCo.wo."
    n_down_1[7] = "...oocrtttrcwo.."
    n_down_1[8] = "..ooccrtttrcwo.."
    n_down_1[9] = "..osccrrrrtdwo.."
    n_down_1[10] = "...oocctttdcwo.."
    save(make_grid(n_down_0, n_pal, 2), "npc_down_0.png")
    save(make_grid(n_down_1, n_pal, 2), "npc_down_1.png")

    # Enemy: Patrullero de Jericó (bronze helmet, crimson crest, slate armor, spear)
    e_pal = {
        "o": c("#231919"),
        "r": c("#c4332b"),  # crimson crest/cape
        "R": c("#e6584f"),  # crest highlight
        "b": c("#c9974c"),  # bronze armor
        "B": c("#ecc478"),  # bronze highlight
        "d": c("#7d5827"),  # bronze dark
        "a": c("#4c4647"),  # dark slate underarmor
        "s": c("#d9a279"),  # skin
        "e": c("#1c1010"),  # eyes
        "w": c("#6e4728"),  # spear shaft
        "m": c("#cdd6db"),  # spear blade
    }
    e_down_0 = [
        "......oRRo....o.",
        ".....orrrro..omo",
        "....oBBBBBBoommo",
        "....obbbbbbo.wo.",
        "....obssssbo.wo.",
        "....osseesso.wo.",
        "....odbbbbdo.wo.",
        "...orabBBbarowo.",
        "..oorbBBBBbrowo.",
        "..orabbbbbbarwo.",
        "...o.daBBad..wo.",
        "....oabbbbao.wo.",
        "....oadbbdao.wo.",
        "....odo..odo.o..",
        "....ooo..ooo....",
        "................",
    ]
    e_down_1 = list(e_down_0)
    e_down_1[13] = "...odo....odo..."
    e_down_1[14] = "...ooo....ooo..."

    e_up_0 = [
        "......oRRo...o..",
        ".....orrrro.omo.",
        "....oBBBBBBommo.",
        "....obbbbbbo.wo.",
        "....oddddddo.wo.",
        "....orrrrrro.wo.",
        "...oorRRRRroo.o.",
        "...orrrrrrrrowo.",
        "..oorrRRRRrrowo.",
        "..orrrrrrrrrrwo.",
        "...o.rrrrrr..wo.",
        "....oabbbbao.wo.",
        "....oadbbdao.wo.",
        "....odo..odo.o..",
        "....ooo..ooo....",
        "................",
    ]
    e_up_1 = list(e_up_0)
    e_up_1[13] = "...odo....odo..."
    e_up_1[14] = "...ooo....ooo..."

    e_right_0 = [
        "......oRRo...o..",
        ".....orrrro.omo.",
        "....oBBBBBBommo.",
        "....obbbbbbo.wo.",
        "....obsssebo.wo.",
        "....osssssbo.wo.",
        "....odbbbbdo.wo.",
        "...orabBBbarowo.",
        "...orbBBBBbrowo.",
        "...orabbbbbbrwo.",
        "....odbbbbdo.wo.",
        "....oabbbbao.wo.",
        "....oadbbdao.wo.",
        "....odo..odo.o..",
        "....ooo..ooo....",
        "................",
    ]
    e_right_1 = list(e_right_0)
    e_right_1[13] = "...odo...odo...."
    e_right_1[14] = "...ooo...ooo...."

    save(make_grid(e_down_0, e_pal, 2), "enemy_down_0.png")
    save(make_grid(e_down_1, e_pal, 2), "enemy_down_1.png")
    save(make_grid(e_up_0, e_pal, 2), "enemy_up_0.png")
    save(make_grid(e_up_1, e_pal, 2), "enemy_up_1.png")
    er0 = make_grid(e_right_0, e_pal, 2)
    er1 = make_grid(e_right_1, e_pal, 2)
    save(er0, "enemy_right_0.png")
    save(er1, "enemy_right_1.png")
    save(er0.transpose(Image.FLIP_LEFT_RIGHT), "enemy_left_0.png")
    save(er1.transpose(Image.FLIP_LEFT_RIGHT), "enemy_left_1.png")


def generate_ui() -> None:
    hp_pal = {
        "o": c("#2c1317"),
        "r": c("#d9383a"),
        "h": c("#ff8a80"),
        "d": c("#961c22"),
        "e": c("#3c3032"),
    }
    heart_full = [
        "................",
        "..ooo....ooo....",
        ".orrro..orrro...",
        "orhhrrorrrrrro..",
        "orhrrrrrrrrrro..",
        "orrrrrrrrrrrdo..",
        "orrrrrrrrrrrdo..",
        ".orrrrrrrrrdo...",
        "..orrrrrrrdo....",
        "...orrrrrdo.....",
        "....orrrdo......",
        ".....ordo.......",
        "......oo........",
        "................",
        "................",
        "................",
    ]
    heart_half = [
        "................",
        "..ooo....ooo....",
        ".orrro..oeeeo...",
        "orhhrrorooooee..",
        "orhrrreeeeeeeo..",
        "orrrrreeeeeeeo..",
        "orrrrreeeeeeeo..",
        ".orrrreeeeeeo...",
        "..orrreeeeeo....",
        "...orreeeeo.....",
        "....orreeo......",
        ".....oreo.......",
        "......oo........",
        "................",
        "................",
        "................",
    ]
    heart_empty = [
        "................",
        "..ooo....ooo....",
        ".oeeeo..oeeeo...",
        "oeeeeeoeeeeeeo..",
        "oeeeeeeeeeeeeo..",
        "oeeeeeeeeeeeeo..",
        "oeeeeeeeeeeeeo..",
        ".oeeeeeeeeeeo...",
        "..oeeeeeeeeo....",
        "...oeeeeeeo.....",
        "....oeeeeo......",
        ".....oeeo.......",
        "......oo........",
        "................",
        "................",
        "................",
    ]
    save(make_grid(heart_full, hp_pal, 2), "heart_full.png")
    save(make_grid(heart_half, hp_pal, 2), "heart_half.png")
    save(make_grid(heart_empty, hp_pal, 2), "heart_empty.png")

    # Alert icon (!)
    a_pal = {
        "o": c("#291010"),
        "w": c("#fff8e7"),
        "r": c("#e03c31"),
    }
    alert = [
        "....oooo....",
        "..oowwwwoo..",
        ".owwwrrwwwo.",
        ".owwwrrwwwo.",
        "owwwwrrwwwwo",
        "owwwwrrwwwwo",
        "owwwwwwwwwwo",
        ".owwwrrwwwo.",
        ".owwwrrwwwo.",
        "..oowwwwoo..",
        "....oowwo...",
        ".....oo.....",
    ]
    save(make_grid(alert, a_pal, 2), "alert_icon.png")

    # Talk prompt icon (...)
    t_pal = {
        "o": c("#362614"),
        "w": c("#fff8e7"),
        "g": c("#d99c26"),
        "d": c("#523a1e"),
    }
    talk = [
        "..oooooooo..",
        ".oowwwwwwoo.",
        "owwwggggwwwo",
        "owwgdwgwdwwo",
        "owwgdwgwdwwo",
        "owwwggggwwwo",
        ".owwwwwwwwo.",
        "..ooowwooo..",
        "....oowo....",
        ".....oo.....",
    ]
    save(make_grid(talk, t_pal, 2), "talk_icon.png")


def generate_icon() -> None:
    # 128x128 emblem for project icon & web favicon
    img = Image.new("RGBA", (64, 64), c("#1d2b36"))
    d = ImageDraw.Draw(img)

    # Sky & sun
    d.rectangle((0, 0, 63, 36), fill=c("#2f5878"))
    d.ellipse((18, 8, 46, 36), fill=c("#f2c95c"))
    d.ellipse((22, 12, 42, 32), fill=c("#ffe896"))

    # Far hills (Jericho side)
    d.polygon([(0, 34), (16, 24), (32, 32), (48, 22), (63, 32), (63, 42), (0, 42)], fill=c("#8e6942"))

    # Grass banks & Jordan river flowing down center
    d.rectangle((0, 38, 63, 63), fill=c("#688c3e"))
    d.polygon([(24, 38), (40, 38), (52, 63), (12, 63)], fill=c("#e4c98f"))
    d.polygon([(28, 38), (36, 38), (44, 63), (20, 63)], fill=c("#3a8ec2"))
    d.line([(30, 44), (35, 44)], fill=c("#b7e3f5"), width=1)
    d.line([(26, 54), (34, 54)], fill=c("#b7e3f5"), width=1)
    d.line([(33, 59), (39, 59)], fill=c("#b7e3f5"), width=1)

    # Memorial stone silhouette in foreground
    d.rounded_rectangle((27, 46, 37, 54), radius=2, fill=c("#c9bfa9"), outline=c("#3c352d"))

    # Border frame
    d.rectangle((0, 0, 63, 63), outline=c("#e9c358"), width=2)

    img.resize((128, 128), Image.NEAREST).save(ROOT / "icon.png", "PNG")


def main() -> None:
    generate_tiles()
    generate_props()
    generate_characters()
    generate_ui()
    generate_icon()
    print(f"Generated {len(list(OUT.glob('*.png')))} sprites + icon.png")


if __name__ == "__main__":
    main()
