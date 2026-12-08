#!/usr/bin/env python3
"""Fatiador de folhas de cartão (item dentro de um cartão, nome impresso fora).

A grade da folha não serve como recorte direto: o item transborda a célula e o
nome fica impresso no vão entre cartões. Este script usa a grade só para achar a
região, depois detecta o cartão dentro da célula (maior bloco que não é fundo) e
recorta só ele — o nome fica de fora por construção — com o mesmo recorte sem
halo de `cutout_background.py`.

Uso:
    .venv/bin/python tools/cut_card_sheet.py assets/_sources/sheets/equipment_sheet2.png \
        --out assets/items/equipment_sheet2
"""
import argparse
import csv
import os
import sys

import numpy as np
from scipy import ndimage as ndi

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout_background import contact_sheet, cutout_image

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def find_cards(img, bg, min_side, open_px, tol):
    """Todas as caixas de cartão da folha, em ordem de leitura.

    O cartão é quase da cor do fundo: o que o separa é a borda fina mais clara.
    A abertura apaga o texto do nome e os brilhos soltos antes de rotular.
    """
    a = np.asarray(img).astype(np.int16)
    mask = np.abs(a - bg).max(axis=2) > tol
    mask = ndi.binary_opening(mask, structure=np.ones((open_px, open_px)))
    lab, _ = ndi.label(mask)
    boxes = []
    for i, sl in enumerate(ndi.find_objects(lab)):
        if sl is None:
            continue
        h, w = sl[0].stop - sl[0].start, sl[1].stop - sl[1].start
        if min(h, w) < min_side:
            continue
        area = int((lab[sl] == i + 1).sum())
        if area < 0.55 * h * w:
            continue
        boxes.append((sl[0].start, sl[1].start, h, w))
    boxes.sort(key=lambda b: b[0] + b[2] / 2)
    if not boxes:
        return []
    pitch = max(1.0, np.median([b[2] for b in boxes]))
    rows, cur, centre = [], [], None
    for b in boxes:
        yc = b[0] + b[2] / 2
        if cur and abs(yc - centre) > 0.45 * pitch:
            rows.append(sorted(cur, key=lambda t: t[1]))
            cur, centre = [], None
        if centre is None:
            centre = yc
        else:
            centre = (centre * len(cur) + yc) / (len(cur) + 1)
        cur.append(b)
    if cur:
        rows.append(sorted(cur, key=lambda t: t[1]))
    return rows


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("--out", default=None)
    ap.add_argument("--name", default=None, help="prefixo dos arquivos (padrão: nome da folha)")
    ap.add_argument("--margin", type=int, default=5, help="px de folga em volta da célula")
    ap.add_argument("--min-side", type=int, default=40, help="lado mínimo do cartão")
    ap.add_argument("--open", type=int, default=9, help="kernel que apaga o texto do nome")
    ap.add_argument("--tol", type=int, default=8, help="diferença mínima para a cor do fundo")
    ap.add_argument("--thresh", type=int, default=35)
    ap.add_argument("--solid-tol", type=int, default=16)
    ap.add_argument("--pad", type=float, default=0.04)
    args = ap.parse_args()

    stem = args.name or os.path.splitext(os.path.basename(args.sheet))[0]
    out = args.out or os.path.join(ROOT, "assets", "items", stem)
    os.makedirs(out, exist_ok=True)

    img = Image.open(args.sheet).convert("RGB")
    a = np.asarray(img).astype(np.int16)
    edges = np.concatenate([a[:4].reshape(-1, 3), a[-4:].reshape(-1, 3),
                            a[:, :4].reshape(-1, 3), a[:, -4:].reshape(-1, 3)])
    bg = np.median(edges, axis=0)
    grid = find_cards(img, bg, args.min_side, args.open, args.tol)
    print(f"{os.path.basename(args.sheet)}: {img.size[0]}x{img.size[1]} | fundo {bg} | "
          f"{len(grid)} linhas de cartão: {[len(r) for r in grid]}")

    rows, thumbs = [], []
    for r, line in enumerate(grid, start=1):
        for c, (y, x, h, w) in enumerate(line, start=1):
            card = img.crop((max(0, x - 2), max(0, y - 2),
                             min(img.size[0], x + w + 2), min(img.size[1], y + h + 2)))
            piece = cutout_image(card, thresh=args.thresh, pad_pct=args.pad, edge=3,
                                 min_blob=0.1, solid_bg=True, solid_tol=args.solid_tol)[0]
            rel = f"r{r:02d}_c{c:02d}.png"
            piece.save(os.path.join(out, rel))
            alpha = piece.getchannel("A")
            cover = sum(alpha.histogram()[1:]) / (piece.size[0] * piece.size[1])
            rows.append({"arquivo": rel, "linha": r, "coluna": c,
                         "cobertura": round(cover, 4), "px": f"{piece.size[0]}x{piece.size[1]}"})
            thumbs.append(piece)

    with open(os.path.join(out, "index.csv"), "w", newline="", encoding="utf-8") as fh:
        wr = csv.DictWriter(fh, fieldnames=["arquivo", "linha", "coluna", "cobertura", "px"])
        wr.writeheader()
        wr.writerows(rows)

    if thumbs:
        cols = max(len(r) for r in grid)
        contact_sheet(thumbs, os.path.join(out, "_contact.png"), tw=150, cols=cols)
    print(f"{len(rows)} cartões em {out}")
    print(f"índice: {os.path.join(out, 'index.csv')} | conferência: {os.path.join(out, '_contact.png')}")


if __name__ == "__main__":
    main()
