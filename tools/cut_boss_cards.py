#!/usr/bin/env python3
"""Corta a folha dos 30 bosses detectando, card a card, onde termina o nome
impresso — cada card da folha cola o rótulo em uma altura um pouco diferente,
então um corte fixo não resolve.

Para cada célula da grade 5x6:
1. mede a "atividade clara" das primeiras linhas na metade esquerda (é ali que
   fica o texto do nome);
2. corta abaixo dessa faixa;
3. remove o fundo com o mesmo recorte sem halo dos outros sprites;
4. descarta pedaços soltos pequenos (sobra do card vizinho).

Uso:
    .venv/bin/python tools/cut_boss_cards.py assets/_sources/sheets/bosses_sheet.png
    .venv/bin/python tools/cut_boss_cards.py folha.png --preview
"""
import argparse
import csv
import os
import sys

import numpy as np
from scipy import ndimage

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout_background import cutout_image

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "assets", "bosses", "manifest.csv")
COLS, ROWS = 5, 6


def label_bottom(cell, band=0.40, bright=130, thr=0.05, max_drop=0.30):
    """Fim da barra do nome, se ela estiver colada no topo do card.

    Procura a primeira faixa de pixels claros na metade esquerda (onde fica o
    texto). Só aceita se começar no topo e terminar antes de `max_drop`; assim
    arte clara no meio do card não é confundida com o rótulo.
    """
    a = np.asarray(cell.convert("RGB")).astype(np.float32)
    h, w = a.shape[:2]
    lum = a.mean(axis=2)[: int(h * band), : int(w * 0.52)]
    act = (lum > bright).mean(axis=1)
    hits = np.where(act > thr)[0]
    if len(hits) == 0:
        return 0
    start, prev = hits[0], hits[0]
    for i in hits[1:]:
        if i - prev > 3:                      # fim da primeira faixa
            break
        prev = i
    if start > h * 0.16 or prev > h * max_drop:
        return 0
    return int(prev) + 3


def strip_labels(cell):
    """Apaga nome e cantoneiras impressos no card.

    O texto do nome é uma faixa clara, larga e baixa (poucos pixels de altura).
    Procura componentes claros com esse formato no topo do card e apaga, junto
    com pedaços minúsculos colados nas bordas (a cantoneira do card vizinho).
    """
    a = np.asarray(cell.convert("RGBA")).copy()
    h, w = a.shape[:2]
    lum = a[..., :3].mean(axis=2)
    lbl, n = ndimage.label(lum > 140)

    # letras: componentes pequenos e altos (cada glifo vem separado)
    glyphs = []
    for i, sl in enumerate(ndimage.find_objects(lbl), start=1):
        if sl is None:
            continue
        bh = sl[0].stop - sl[0].start
        bw = sl[1].stop - sl[1].start
        area = int((lbl[sl] == i).sum())
        if (sl[0].start < h * 0.34 and sl[1].start < w * 0.62
                and 7 <= bh <= 19 and 3 <= bw <= 18 and 12 <= area <= 140):
            glyphs.append((sl[1].start, sl[0].start, bw, bh))

    # agrupa em linhas e apaga a faixa inteira (texto + barra escura atrás)
    killed, used = 0, [False] * len(glyphs)
    for i, (x, y, bw, bh) in enumerate(glyphs):
        if used[i]:
            continue
        line = [(x, y, bw, bh)]
        used[i] = True
        for j in range(i + 1, len(glyphs)):
            if used[j]:
                continue
            x2, y2, bw2, bh2 = glyphs[j]
            if abs(y2 - y) <= 5 and x2 - (x + bw) < 40:
                line.append(glyphs[j])
                used[j] = True
        if len(line) >= 5:
            x0 = min(p[0] for p in line) - 8
            x1 = max(p[0] + p[2] for p in line) + 8
            y0 = min(p[1] for p in line) - 4
            y1 = max(p[1] + p[3] for p in line) + 4
            a[max(0, y0):min(h, y1), max(0, x0):min(w, x1), 3] = 0
            killed += 1

    # farelos soltos minúsculos (cantoneira do card vizinho)
    for i, sl in enumerate(ndimage.find_objects(lbl), start=1):
        if sl is None:
            continue
        area = int((lbl[sl] == i).sum())
        if area < (w * h) * 0.0012:
            mask = ndimage.binary_dilation(lbl[sl] == i, iterations=1)
            a[sl[0].start:sl[0].stop, sl[1].start:sl[1].stop, 3][mask] = 0

    return Image.fromarray(a, "RGBA"), killed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("--out", default=os.path.join(ROOT, "assets", "bosses"))
    ap.add_argument("--thresh", type=int, default=42)
    ap.add_argument("--pad", type=float, default=0.05)
    ap.add_argument("--min-blob", type=float, default=0.15)
    ap.add_argument("--band", type=float, default=0.40, help="até onde procurar o nome (fração da altura)")
    ap.add_argument("--max-drop", type=float, default=0.30, help="corte máximo para tirar o nome (fração da altura)")
    ap.add_argument("--wipe-bg", default="0.52,0.16",
                    help='canto a pintar com a cor do card antes do corte, "fx,fy" (tira nome+barra)')
    ap.add_argument("--preview", action="store_true")
    args = ap.parse_args()

    img = Image.open(args.sheet).convert("RGB")
    cw, ch = img.size[0] / COLS, img.size[1] / ROWS
    with open(MANIFEST, newline="", encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))
    print(f"folha {img.size[0]}x{img.size[1]} | célula {cw:.1f}x{ch:.1f}")

    made, thumbs = 0, []
    for item in rows:
        col = int(item.get("coluna_celula") or item["coluna_folha"])
        row = int(item.get("linha_celula") or item["linha_folha"])
        box = (round((col - 1) * cw), round((row - 1) * ch), round(col * cw), round(row * ch))
        cell = img.crop(box)
        if args.wipe_bg:
            fx, fy = [float(v) for v in args.wipe_bg.split(",")]
            px = cell.load()
            seal = px[2, 2]  # cor do canto do card = cor de fundo dele
            for yy in range(0, int(cell.size[1] * fy)):
                for xx in range(0, int(cell.size[0] * fx)):
                    px[xx, yy] = seal

        drop = label_bottom(cell, args.band, max_drop=args.max_drop)
        if drop:
            cell = cell.crop((6, drop, cell.size[0] - 6, cell.size[1] - 4))
        else:
            cell = cell.crop((6, 3, cell.size[0] - 6, cell.size[1] - 4))

        out = cutout_image(cell, thresh=args.thresh, pad_pct=args.pad,
                           min_blob=args.min_blob)[0]
        # o recorte devolve RGB por dentro, então o nome só pode ser apagado agora
        out, _killed = strip_labels(out)
        bbox = out.getbbox()
        if bbox:
            content = out.crop(bbox)
            side = int(max(content.size) * 1.10)
            canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
            canvas.paste(content, ((side - content.size[0]) // 2,
                                   (side - content.size[1]) // 2), content)
            out = canvas
        if out.getbbox() is None:
            print(f"  vazio: {item['nome']}")
            continue
        if not args.preview:
            dest = os.path.join(args.out, item["arquivo"])
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            out.save(dest)
            made += 1
        thumbs.append(out)

    tw, th = 200, 240
    contact = Image.new("RGBA", (tw * COLS, th * ROWS), (14, 10, 24, 255))
    for i, t in enumerate(thumbs):
        c = t.copy()
        c.thumbnail((tw - 8, th - 8))
        contact.paste(c, ((i % COLS) * tw + (tw - c.size[0]) // 2,
                          (i // COLS) * th + (th - c.size[1]) // 2), c)
    path = os.path.join(args.out, "_contact.png")
    os.makedirs(args.out, exist_ok=True)
    contact.save(path)
    print(f"{made} arquivos em {args.out} | conferência: {path}")


if __name__ == "__main__":
    main()
