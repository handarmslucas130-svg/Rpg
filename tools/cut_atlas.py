#!/usr/bin/env python3
"""Fatiador genérico de folhas de ícones.

Corta uma folha em grade, remove o fundo chapado com o mesmo recorte sem halo de
`cutout_background.py`, descarta células vazias e grava um índice CSV com a
posição de cada peça.

Uso:
    .venv/bin/python tools/cut_atlas.py assets/_sources/sheets/equipment_sheet.png \
        --rows 8 --cols 14 --out assets/items/equipment_sheet --name equipment_sheet
    .venv/bin/python tools/cut_atlas.py folha.png --rows 8 --cols 14 --crop-bottom 0.22
"""
import argparse
import csv
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout_background import contact_sheet, cutout_image

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("--rows", type=int, required=True)
    ap.add_argument("--cols", type=int, required=True)
    ap.add_argument("--out", default=None, help="pasta de saída")
    ap.add_argument("--name", default=None, help="prefixo dos arquivos (padrão: nome da folha)")
    ap.add_argument("--crop-top", type=float, default=0.0, help="fração da célula a descartar no topo")
    ap.add_argument("--crop-bottom", type=float, default=0.0, help="fração da célula a descartar no rodapé (rótulos)")
    ap.add_argument("--pad", type=float, default=0.05)
    ap.add_argument("--thresh", type=int, default=30)
    ap.add_argument("--chroma", action="store_true")
    ap.add_argument("--edge", type=int, default=3)
    ap.add_argument("--min-blob", type=float, default=0.15)
    ap.add_argument("--solid-bg", action="store_true",
                    help="remove o painel da célula por cor (não só o fundo conectado)")
    ap.add_argument("--solid-tol", type=int, default=None,
                    help="tolerância da cor do painel (padrão: thresh/3)")
    ap.add_argument("--min-alpha", type=float, default=0.004,
                    help="descarta célula com menos que essa fração de pixels opacos")
    ap.add_argument("--contact", default=None)
    args = ap.parse_args()

    sheet = args.sheet
    stem = args.name or os.path.splitext(os.path.basename(sheet))[0]
    out = args.out or os.path.join(ROOT, "assets", "items", stem)
    os.makedirs(out, exist_ok=True)

    img = Image.open(sheet).convert("RGB")
    cw, ch = img.size[0] / args.cols, img.size[1] / args.rows
    print(f"{os.path.basename(sheet)}: {img.size[0]}x{img.size[1]} | célula {cw:.1f}x{ch:.1f}")

    rows, thumbs, empty = [], [], 0
    for r in range(1, args.rows + 1):
        for c in range(1, args.cols + 1):
            left = round((c - 1) * cw)
            right = round(c * cw)
            top = round((r - 1) * ch + ch * args.crop_top)
            bottom = round(r * ch - ch * args.crop_bottom)
            cell = cutout_image(img.crop((left, top, right, bottom)), thresh=args.thresh,
                                pad_pct=args.pad,                                 chroma=args.chroma, edge=args.edge,
                                min_blob=args.min_blob, solid_bg=args.solid_bg,
                                solid_tol=args.solid_tol)[0]

            alpha = cell.getchannel("A")
            cover = sum(alpha.histogram()[1:]) / (cell.size[0] * cell.size[1])
            if cover < args.min_alpha:
                empty += 1
                continue

            rel = f"r{r:02d}_c{c:02d}.png"
            cell.save(os.path.join(out, rel))
            rows.append({"arquivo": rel, "linha": r, "coluna": c,
                         "cobertura": round(cover, 4), "px": f"{cell.size[0]}x{cell.size[1]}"})
            thumbs.append(cell)

    with open(os.path.join(out, "index.csv"), "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=["arquivo", "linha", "coluna", "cobertura", "px"])
        w.writeheader()
        w.writerows(rows)

    contact = args.contact or os.path.join(out, "_contact.png")
    if thumbs:
        contact_sheet(thumbs, contact, tw=150, cols=max(4, args.cols))
    print(f"{len(rows)} peças em {out} | células vazias: {empty}")
    print(f"índice: {os.path.join(out, 'index.csv')} | conferência: {contact}")


if __name__ == "__main__":
    main()
