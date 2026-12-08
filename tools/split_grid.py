#!/usr/bin/env python3
"""Corta uma folha em grade (rows x cols) usando um manifesto CSV.

Cada linha do manifesto descreve um recorte:

    folha,tipo,raridade,ordem,nome,arquivo,linha,coluna
    _sources/weapons/espada.png,Espada,Comum,1,Espada Enferrujada,espada/01_espada-enferrujada.png,1,1

`folha` é relativa a assets/. O recorte reaproveita o mesmo tratamento de
`cutout_background.py`: fundo chapado -> alfa suave + descontaminação de cor,
recorte no conteúdo e canvas quadrado (é o que evita o halo).

Uso:
    .venv/bin/python tools/split_grid.py assets/weapons/manifest.csv --rows 1 --cols 5
    .venv/bin/python tools/split_grid.py assets/weapons/manifest.csv --rows 1 --cols 5 --preview
"""
import argparse
import csv
import os
import sys
from collections import OrderedDict

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout_background import contact_sheet, cutout_image

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("manifest")
    ap.add_argument("--out", default=os.path.join(ASSETS, "weapons"))
    ap.add_argument("--rows", type=int, default=1)
    ap.add_argument("--cols", type=int, default=5)
    ap.add_argument("--label", type=float, default=0.0,
                    help="fração da altura da célula a descartar no topo (nome impresso)")
    ap.add_argument("--pad", type=float, default=0.06)
    ap.add_argument("--thresh", type=int, default=30)
    ap.add_argument("--chroma", action="store_true", help="remover croma verde (cartões verdes atrás do item)")
    ap.add_argument("--edge", type=int, default=3, help="zerar N px de borda da célula (padrão 3)")
    ap.add_argument("--min-blob", type=float, default=0.2,
                    help="apagar peças soltas menores que essa fração da maior (padrão 0.2)")
    ap.add_argument("--contact")
    ap.add_argument("--preview", action="store_true")
    args = ap.parse_args()

    with open(args.manifest, newline="", encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))

    sheets = OrderedDict()
    for item in rows:
        sheets.setdefault(item["folha"], []).append(item)

    thumbs, made = [], 0
    for sheet_rel, items in sheets.items():
        path = os.path.join(ASSETS, sheet_rel)
        if not os.path.exists(path):
            print(f"FALTA a folha: {path}")
            continue
        img = Image.open(path)
        cw, ch = img.size[0] / args.cols, img.size[1] / args.rows
        print(f"{sheet_rel}: {img.size[0]}x{img.size[1]} | célula {cw:.0f}x{ch:.0f}")

        for item in items:
            col, row = int(item["coluna"]), int(item["linha"])
            box = (int((col - 1) * cw), int((row - 1) * ch + ch * args.label),
                   int(col * cw), int(row * ch))
            cell = cutout_image(img.crop(box), thresh=args.thresh, pad_pct=args.pad,
                                chroma=args.chroma, edge=args.edge,
                                min_blob=args.min_blob)[0]
            if not args.preview:
                dest = os.path.join(args.out, item["arquivo"])
                os.makedirs(os.path.dirname(dest), exist_ok=True)
                cell.save(dest)
                made += 1
            thumbs.append(cell)

    if thumbs:
        contact = args.contact or os.path.join(args.out, "_contact.png")
        os.makedirs(os.path.dirname(contact), exist_ok=True)
        contact_sheet(thumbs, contact, tw=200, cols=min(args.cols, 5))
        print(f"\n{made} arquivos em {args.out}")
        print(f"conferência: {contact}")


if __name__ == "__main__":
    main()
