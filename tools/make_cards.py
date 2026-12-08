#!/usr/bin/env python3
"""Monta as cartas de herói (720x1000) a partir dos retratos recortados.

Cada carta traz moldura e chip na cor da raridade, estrelas, nome e classe,
com scrim em degradê no rodapé para o texto ficar legível sobre a arte.
"""
import json
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FACES = os.path.join(ROOT, "assets", "faces")
OUT = os.path.join(ROOT, "assets", "cards")
PREVIEWS = os.path.join(ROOT, "assets", "_previews")

W, H = 720, 1000
BG_TOP = (11, 7, 20)
BG_BOT = (26, 16, 48)

RARITY = {
    "Raro": (74, 155, 255, 3),
    "Épico": (168, 85, 247, 4),
    "Lendário": (242, 179, 61, 5),
}

HEROES_DATA = [
    ("01", "sable", "Sable", "Ceifador de Sombras", "Lendário"),
    ("02", "seraphine", "Seraphine", "Maga Arcana", "Épico"),
    ("03", "bjorn", "Bjorn", "Berserker", "Épico"),
    ("04", "elyra", "Elyra", "Arqueira de Elite", "Épico"),
    ("05", "kael", "Kael", "Assassino", "Épico"),
    ("06", "aurelia", "Aurelia", "Clériga da Aurora", "Raro"),
    ("07", "vesper", "Vesper", "Pistoleiro das Sombras", "Raro"),
    ("08", "noctis", "Noctis", "Cavaleiro Abissal", "Lendário"),
]

FONT_PATHS = [
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
]


def font(size):
    for p in FONT_PATHS:
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    return ImageFont.load_default(size=size)


def star(draw, cx, cy, r, fill):
    """Estrela de 5 pontas desenhada como polígono (não depende de fonte)."""
    import math
    pts = []
    for i in range(10):
        ang = -math.pi / 2 + i * math.pi / 5
        rad = r if i % 2 == 0 else r * 0.42
        pts.append((cx + rad * math.cos(ang), cy + rad * math.sin(ang)))
    draw.polygon(pts, fill=fill)


def vgradient(size, top, bottom):
    img = Image.new("RGB", size, top)
    d = ImageDraw.Draw(img)
    for y in range(size[1]):
        t = y / max(size[1] - 1, 1)
        d.line([(0, y), (size[0], y)],
               fill=(int(top[0] + (bottom[0] - top[0]) * t),
                     int(top[1] + (bottom[1] - top[1]) * t),
                     int(top[2] + (bottom[2] - top[2]) * t)))
    return img


def make_card(idx, slug, name, klass, rarity):
    color, stars = RARITY[rarity][:3], RARITY[rarity][3]
    card = vgradient((W, H), BG_TOP, BG_BOT).convert("RGBA")
    d = ImageDraw.Draw(card)

    # halo superior na cor da raridade
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for r in range(320, 0, -8):
        a = int(18 * (1 - r / 320))
        gd.ellipse([W // 2 - r, -160 - r // 2, W // 2 + r, -160 + r // 2],
                   fill=(color[0], color[1], color[2], a))
    card.alpha_composite(glow)

    # retrato — recortado no conteúdo e normalizado pela altura, para todos
    # os heróis terem a mesma presença na carta
    path = os.path.join(FACES, f"{slug}_face.png")
    if os.path.exists(path):
        art = Image.open(path).convert("RGBA")
        bbox = art.getbbox()
        if bbox:
            art = art.crop(bbox)
        target_h = int(H * 0.80)
        scale = target_h / art.size[1]
        art = art.resize((int(art.size[0] * scale), target_h), Image.LANCZOS)
        if art.size[0] > W - 24:
            s2 = (W - 24) / art.size[0]
            art = art.resize((W - 24, int(art.size[1] * s2)), Image.LANCZOS)
        card.alpha_composite(art, ((W - art.size[0]) // 2, H - art.size[1] - 96))
    else:
        d.text((W // 2, H // 2), "sem retrato", font=font(28), fill=(120, 110, 140), anchor="mm")

    # scrim do rodapé
    scrim = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scrim)
    start = H - 430
    for y in range(start, H):
        t = (y - start) / (H - start)
        sd.line([(0, y), (W, y)], fill=(9, 6, 16, int(255 * min(1, t * 1.25))))
    card.alpha_composite(scrim)

    # moldura
    d.rounded_rectangle([8, 8, W - 9, H - 9], radius=26,
                        outline=(color[0], color[1], color[2], 255), width=6)
    d.rounded_rectangle([20, 20, W - 21, H - 21], radius=20,
                        outline=(color[0], color[1], color[2], 90), width=2)

    # chip de raridade
    chip_font = font(24)
    tw = d.textlength(rarity.upper(), font=chip_font)
    cw, chh = tw + 40, 44
    d.rounded_rectangle([40, 40, 40 + cw, 40 + chh], radius=12,
                        fill=(color[0], color[1], color[2], 235))
    d.text((40 + cw / 2, 40 + chh / 2 + 1), rarity.upper(), font=chip_font,
           fill=(12, 8, 18), anchor="mm")

    # estrelas
    r_star = 13
    gap = 30
    x0 = W - 46 - (stars - 1) * gap
    for i in range(stars):
        star(d, x0 + i * gap, 62, r_star, (color[0], color[1], color[2], 255))

    # nome + classe
    d.text((44, H - 168), name, font=font(52), fill=(255, 255, 255), anchor="ls")
    d.text((44, H - 112), klass, font=font(28), fill=(196, 186, 220), anchor="ls")

    # linha de base
    d.line([(44, H - 92), (W - 44, H - 92)], fill=(color[0], color[1], color[2], 120), width=2)
    d.text((44, H - 70), f"#{idx}", font=font(20), fill=(120, 110, 145), anchor="ls")

    os.makedirs(OUT, exist_ok=True)
    dest = os.path.join(OUT, f"{idx}_{slug}.png")
    card.convert("RGB").save(dest, quality=95)
    return dest, card


def main():
    made = []
    for idx, slug, name, klass, rarity in HEROES_DATA:
        dest, _ = make_card(idx, slug, name, klass, rarity)
        made.append(dest)
        print("ok", os.path.relpath(dest, ROOT))

    # folha de conferência
    cols, tw = 4, 300
    th = int(tw * H / W)
    rows = (len(made) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * tw, rows * th), (8, 6, 14))
    for i, p in enumerate(made):
        t = Image.open(p)
        t = t.resize((tw - 8, th - 8), Image.LANCZOS)
        sheet.paste(t, ((i % cols) * tw + 4, (i // cols) * th + 4))
    os.makedirs(PREVIEWS, exist_ok=True)
    contact = os.path.join(PREVIEWS, "cards_contact.png")
    sheet.save(contact)
    print(f"\n{len(made)} cartas em {OUT}")
    print("conferência:", contact)


if __name__ == "__main__":
    main()
