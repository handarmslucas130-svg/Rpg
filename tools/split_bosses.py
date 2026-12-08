#!/usr/bin/env python3
"""Corta a folha dos 30 bosses (grade 5 colunas x 6 linhas) em arquivos
individuais, organizados por fase.

A folha do chat numera os bosses de 1 a 30 (ordem "em uso"), que não é a ordem
de progressão do jogo. O manifesto guarda as duas:

    linha_celula / coluna_celula  -> posição na folha em uso (coluna 1..5 topo->base)
    linha_folha  / coluna_folha   -> posição na grade antiga (mantida por compatibilidade)

O script usa linha_celula/coluna_celula quando existem.

Uso:
    .venv/bin/python tools/split_bosses.py assets/_sources/bosses_sheet.png
    .venv/bin/python tools/split_bosses.py folha.png --label 0.12 --keep-canvas
    .venv/bin/python tools/split_bosses.py folha.png --preview   # só confere o alinhamento

Saída:
    assets/bosses/<Fase>/<ordem>_<nome>.png   (30 PNGs com alpha, quadrados)
    assets/bosses/_contact.png                (conferência)
"""
import argparse
import csv
import os
import sys

try:
    from PIL import Image
except ImportError:
    sys.exit("Instale o Pillow primeiro:  .venv/bin/pip install pillow")

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout_background import cutout_image  # mesmo recorte sem halo dos outros sprites

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "assets", "bosses", "manifest.csv")
COLS, ROWS = 5, 6


def load_manifest(path):
    with open(path, newline="", encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


def cell_position(item):
    """Prefere a posição na folha em uso; cai para a grade antiga."""
    if item.get("linha_celula") and item.get("coluna_celula"):
        return int(item["coluna_celula"]), int(item["linha_celula"])
    return int(item["coluna_folha"]), int(item["linha_folha"])


def crop_cell(img, col, row, label, pad, crop_bottom=0.0):
    w, h = img.size
    cw, ch = w / COLS, h / ROWS
    left = int(round((col - 1) * cw))
    right = int(round(col * cw))
    top = int(round((row - 1) * ch + ch * label))
    bottom = int(round(row * ch - ch * crop_bottom))
    dx = int(round(cw * pad))
    dy = int(round(ch * pad))
    return img.crop((left + dx, top + dy, right - dx, bottom - dy))


def wipe(rgba, spec):
    """Apaga uma área em frações da imagem: "x0,y0,x1,y1". Usado para tirar o
    nome impresso no canto do card."""
    if not spec:
        return rgba
    import numpy as np
    x0, y0, x1, y1 = [float(v) for v in spec.split(",")]
    a = np.asarray(rgba).copy()
    h, w = a.shape[0], a.shape[1]
    a[int(y0 * h):int(y1 * h), int(x0 * w):int(x1 * w), 3] = 0
    return Image.fromarray(a, "RGBA")


def knock_out_black(cell, thresh, pad_pct=0.06, min_blob=0.0):
    """Fundo da folha -> alfa suave + descontaminação (sem halo)."""
    canvas, coverage, _box, note = cutout_image(cell, thresh=thresh, pad_pct=pad_pct,
                                                min_blob=min_blob)
    if note == "sem fundo detectado":
        print("  aviso: célula sem fundo preto detectável", flush=True)
    return canvas


def square_canvas(cell, margin=0.06):
    """Recorta sobra transparente e centraliza num canvas quadrado."""
    bbox = cell.getbbox()
    if bbox:
        cell = cell.crop(bbox)
    side = int(max(cell.size) * (1 + margin * 2))
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(cell, ((side - cell.size[0]) // 2, (side - cell.size[1]) // 2), cell)
    return canvas


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet", help="imagem da folha dos bosses")
    ap.add_argument("--out", default=os.path.join(ROOT, "assets", "bosses"))
    ap.add_argument("--label", type=float, default=0.11,
                    help="fração da altura da célula ocupada pelo nome impresso (padrão 0.11)")
    ap.add_argument("--pad", type=float, default=0.0,
                    help="margem interna em fração da célula (padrão 0.0)")
    ap.add_argument("--thresh", type=int, default=20, help="limiar do fundo preto (padrão 20)")
    ap.add_argument("--min-blob", type=float, default=0.0,
                    help="apaga pedaços soltos menores que essa fração do maior (tira o nome impresso)")
    ap.add_argument("--crop-bottom", type=float, default=0.0,
                    help="fração da célula a descartar no rodapé (tira o topo do card seguinte)")
    ap.add_argument("--wipe", default="",
                    help='área a apagar em frações "x0,y0,x1,y1" (ex.: 0,0,0.62,0.17 tira o nome)')
    ap.add_argument("--keep-canvas", action="store_true",
                    help="não normaliza para quadrado; grava a célula como veio")
    ap.add_argument("--preview", action="store_true", help="só gera a folha de conferência")
    args = ap.parse_args()

    img = Image.open(args.sheet).convert("RGBA")
    rows = load_manifest(MANIFEST)
    print(f"folha: {img.size[0]}x{img.size[1]}  |  células de "
          f"{img.size[0]/COLS:.0f}x{img.size[1]/ROWS:.0f}")

    thumbs, made = [], 0
    for item in rows:
        col, row = cell_position(item)
        cell = crop_cell(img, col, row, args.label, args.pad, args.crop_bottom)
        cell = knock_out_black(cell, args.thresh, 0.0 if args.keep_canvas else 0.06, args.min_blob)
        cell = wipe(cell, args.wipe)
        if not args.keep_canvas:
            bbox = cell.getbbox()
            if bbox:
                content = cell.crop(bbox)
                side = int(max(content.size) * 1.12)
                canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
                canvas.paste(content, ((side - content.size[0]) // 2,
                                       (side - content.size[1]) // 2), content)
                cell = canvas

        if not args.preview:
            dest = os.path.join(args.out, item["arquivo"])
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            cell.save(dest)
            made += 1
        thumbs.append(cell)

    tw = 220
    th = int(tw * 1.2)
    contact = Image.new("RGBA", (tw * COLS, th * ROWS), (14, 10, 24, 255))
    for i, cell in enumerate(thumbs):
        t = cell.copy()
        t.thumbnail((tw, th))
        contact.paste(t, ((i % COLS) * tw + (tw - t.size[0]) // 2,
                          (i // COLS) * th + (th - t.size[1]) // 2), t)
    os.makedirs(args.out, exist_ok=True)
    contact_path = os.path.join(args.out, "_contact.png")
    contact.save(contact_path)

    print(f"{made} arquivos gravados em {args.out}")
    print(f"conferência: {contact_path}")


if __name__ == "__main__":
    main()
