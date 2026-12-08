#!/usr/bin/env python3
"""Substitui os ícones de equipamento e de arma pelos recortes das folhas novas.

As folhas novas não têm rótulo por item, então o mapa abaixo liga cada peça do
jogo (manifesto de armas/equipamento) a uma célula da folha. O critério é o tipo
do objeto + a leitura de raridade pela cor/acabamento (Comum → Lendário).

    .venv/bin/python tools/apply_sheet_map.py
"""
import csv
import os
import shutil
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
ITEMS = os.path.join(ASSETS, "items")
PREVIEWS = os.path.join(ASSETS, "_previews")

# ordem do manifesto -> célula (linha, coluna) em assets/items/equipment_sheet
EQUIP = {
    # amuleto
    1: (6, 9), 2: (6, 10), 3: (6, 11), 4: (6, 12), 5: (6, 14),
    # anel
    6: (6, 1), 7: (6, 2), 8: (6, 3), 9: (6, 4), 10: (6, 5),
    # elmo
    11: (5, 1), 12: (5, 2), 13: (5, 4), 14: (5, 10), 15: (5, 9),
    # peitoral
    16: (1, 1), 17: (1, 8), 18: (1, 10), 19: (1, 2), 20: (1, 3),
    # botas
    21: (3, 4), 22: (3, 3), 23: (4, 4), 24: (3, 5), 25: (4, 5),
}

# ordem do manifesto -> célula em assets/items/equipment_sheet3
WEAPON = {
    # adaga
    6: (1, 1), 7: (1, 3), 8: (1, 6), 9: (1, 9), 10: (1, 12),
    # arco
    11: (6, 1), 12: (6, 2), 13: (6, 3), 14: (6, 4), 15: (6, 5),
    # cajado
    16: (6, 7), 17: (6, 8), 18: (6, 9), 19: (7, 4), 20: (7, 1),
    # orbe
    21: (6, 10), 22: (6, 12), 23: (6, 11), 24: (6, 13), 25: (6, 14),
    # manopla
    26: (7, 2), 27: (7, 3), 28: (7, 5), 29: (7, 6), 30: (7, 8),
    # espada
    1: (3, 1), 2: (3, 7), 3: (4, 1), 4: (4, 10), 5: (4, 11),
    # martelo
    31: (7, 11), 32: (7, 12), 33: (7, 13), 34: (7, 9), 35: (7, 14),
}


def tile(folder, cell):
    path = os.path.join(ITEMS, folder, f"r{cell[0]:02d}_c{cell[1]:02d}.png")
    if not os.path.exists(path):
        sys.exit(f"falta o recorte: {path}")
    return path


def apply(manifest, folder, mapping, out_dir, sheet_name, contact_name):
    with open(os.path.join(ASSETS, manifest), newline="", encoding="utf-8") as fh:
        rows = list(csv.DictReader(fh))

    made, skipped, thumbs = [], [], []
    for r in rows:
        ordem = int(r["ordem"])
        dest = os.path.join(out_dir, r["arquivo"])
        if ordem not in mapping:
            skipped.append(r["nome"])
            continue
        src = tile(folder, mapping[ordem])
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copyfile(src, dest)
        made.append(r["nome"])
        thumbs.append((Image.open(dest).convert("RGBA"), r["nome"], r["raridade"]))

    tw, th = 190, 230
    cols = 5
    lines = (len(thumbs) + cols - 1) // cols
    sheet = Image.new("RGBA", (tw * cols, th * lines), (14, 10, 24, 255))
    for i, (im, _n, _r) in enumerate(thumbs):
        t = im.copy()
        t.thumbnail((tw - 12, th - 12))
        sheet.paste(t, ((i % cols) * tw + (tw - t.size[0]) // 2,
                        (i // cols) * th + (th - t.size[1]) // 2), t)
    os.makedirs(PREVIEWS, exist_ok=True)
    sheet.save(os.path.join(PREVIEWS, contact_name))

    print(f"{sheet_name}: {len(made)} substituídos | {len(skipped)} mantidos com a arte antiga")
    if skipped:
        print("  mantidos:", ", ".join(skipped))


def main():
    apply("equipment/manifest.csv", "equipment_sheet", EQUIP, os.path.join(ASSETS, "equipment"),
          "equipamento", "replace_equipment.png")
    apply("weapons/manifest.csv", "equipment_sheet3", WEAPON, os.path.join(ASSETS, "weapons"),
          "armas", "replace_weapons.png")


if __name__ == "__main__":
    main()
