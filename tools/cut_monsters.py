#!/usr/bin/env python3
"""Recorta os 100 monstros de monsters.png em assets/monsters/<fase>/.

A folha é 10 colunas x 10 linhas, mas a faixa do título ocupa o topo (~67 px),
então a linha 0 (monstros 1-10) tem o sprite mais baixo e é cortada
separadamente; as linhas 1-9 seguem fronteiras verticais de ~68 px.
As fases vêm da aba "Monstros" da planilha de balanceamento, por posição.
"""
import csv
import os
import re
import sys
import unicodedata

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cutout_background import contact_sheet, cutout_image
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHEET = os.path.join(ROOT, "assets", "_sources", "monsters.png")
OUT_ROOT = os.path.join(ROOT, "assets", "monsters")

# Fronteiras de coluna (vales profundos na projeção horizontal do alfa).
XB = [0, 133, 266, 396, 536, 667, 805, 936, 1075, 1209, 1344]
# Fronteiras de linha (linha 0 = 0..143 inclui título; conteúdo da linha 0 = 67..143).
YB = [0, 143, 211, 279, 347, 415, 483, 551, 619, 687, 755]

# Fase por posição (0..99), derivada da aba Monstros (ordem de progressão).
PHASES = (["E"] * 12 + ["D"] * 12 + ["C"] * 14 + ["B"] * 14 +
          ["A"] * 16 + ["S"] * 16 + ["Nacional"] * 10 + ["Monarca"] * 6)

# Nomes impressos na folha (visão), por posição 1..100.
SHEET_NAMES = [
    "Rei Humildade", "Dragão Ancião", "Lich Supremo", "Colosso de Pedra", "Deusa da Guerra",
    "Sombra de Crepúsculo", "Troll Gigante", "Cavaleiro Espectral", "Rainha Aranha", "Mago dos Trevos",
    "Sombra de Gelo", "Serpente Colossal", "Hydra Infernal", "Anjo Caído", "Dragão Negro",
    "Rei Devorador", "Esqueleto Guerreiro", "Monstro", "Minotauro", "Arqueiro Mortífero",
    "Elemental do Fogo", "Guardião de Pedra", "Senhor das Kengas", "Símbolo Proibido", "Gigante de Gelo",
    "Demônio dos Chifres", "Cavaleiro Divino", "Vampiro Sombrio", "Escorpião da Morte", "Monstro do Pântano",
    "Sol das Sombras", "Dragão de Sangue", "Guerreiro Orc", "Behemoth", "Inquisidor Sombrio",
    "Mago Sombrio", "Cérbero Vermelho", "Fênix Esmeralda", "Yeti de Gelo", "Lorde Vampiro",
    "Rainha das Fadas", "General Sombrio", "Abominação", "Rei Vermim", "Colosso de Ferro",
    "Cavaleiro da Morte", "Esfinge Alada", "Rei Orc", "Serpente do Abismo", "Sentinela Mala",
    "Guardião da Cripta", "Golem de Cristal", "Ceifador de Almas", "Necromante Sanguinário", "Guerreiro das Sombras",
    "Mytic de Tuongmacido", "Carniçal Ardorol", "Súcubo Real", "Elfo Macabro", "Deus da Guerra Caído",
    "Dragão Esmeralda", "Aranha Fundo do Solo", "Gigante de Planta", "Espírito Vingativo", "Morte dos Monstros",
    "Besta de Lava", "Guaxinim de Ouro", "Guiverne do Abismo", "Senhor das Matas", "Sacerdote de Fogo",
    "Sombra de Mineral", "Rei Lagarto", "Basilísco Ancião", "Hydra Sombria", "Lorde Demônio",
    "Monstro Contramigdal", "Centauro Gigantesco", "Colosso de Aço", "Dragão Celestial", "Guardião de Portão",
    "Demônio de Sangue", "Horta de Gelo", "Guerreiro de Ferro", "Golem de Marro", "Bruxa das Trevas",
    "Senhor dos Lobos", "Medivoro TTR", "Lantis de Pedra", "Duende de Fogo", "Espectro Monarca",
    "Rei de Gelo", "Imperatriz dos Ventos", "Colosso Sombrio", "Deus de Pedra", "Besta Divina",
    "Dragão da Apocalipse", "Guardião do Trono", "Senhor Supremo", "Imperator Sombrio", "Deus Monarca",
]


def slugify(s):
    s = unicodedata.normalize("NFKD", s).encode("ascii", "ignore").decode("ascii")
    s = s.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s).strip("-")
    return s


def cell_bounds(row, col):
    """Return (x0, y0, x1, y1) for a sheet cell, with the row-0 title handled."""
    x0, x1 = XB[col], XB[col + 1]
    if row == 0:
        y0, y1 = 67, 143
    else:
        y0, y1 = YB[row], YB[row + 1]
    return x0, y0, x1, y1


def main():
    img = Image.open(SHEET)
    os.makedirs(OUT_ROOT, exist_ok=True)
    for phase in ("E", "D", "C", "B", "A", "S", "Nacional", "Monarca"):
        os.makedirs(os.path.join(OUT_ROOT, phase), exist_ok=True)

    manifest_rows = []
    thumbs = []
    empty = 0
    for row in range(10):
        for col in range(10):
            pos = row * 10 + col + 1
            phase = PHASES[pos - 1]
            name = SHEET_NAMES[pos - 1]
            sl = slugify(name)

            x0, y0, x1, y1 = cell_bounds(row, col)
            cell = img.crop((x0 + 2, y0 + 2, x1 - 2, y1 - 2)).convert("RGB")
            # drop the printed name (top 18% of the cell)
            cell = cell.crop((0, int(cell.height * 0.18), cell.width, cell.height))

            canvas, *_ = cutout_image(cell, thresh=30, pad_pct=0.08,
                                     spread=3, edge=2, min_blob=0.1)

            bbox = canvas.getchannel("A").getbbox() if canvas is not None else None
            cover = (sum(canvas.getchannel("A").histogram()[1:]) /
                     (canvas.width * canvas.height)) if bbox else 0.0
            if not bbox or cover < 0.004:
                empty += 1
                print(f"  VAZIO pos {pos} ({name}) cover={cover:.4f}")
                continue

            fname = f"{pos:02d}_{sl}.png"
            rel = f"{phase}/{fname}"
            canvas.save(os.path.join(OUT_ROOT, rel))
            manifest_rows.append({
                "fase": phase, "ordem": pos, "nome": name,
                "arquivo": rel, "linha_folha": row + 1, "coluna_folha": col + 1,
            })
            thumbs.append(canvas)

    mpath = os.path.join(OUT_ROOT, "manifest.csv")
    with open(mpath, "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=["fase", "ordem", "nome", "arquivo",
                                           "linha_folha", "coluna_folha"])
        w.writeheader()
        for r in manifest_rows:
            w.writerow(r)
    print(f"recortados: {len(manifest_rows)} | vazios: {empty} | manifest: {mpath}")

    contact_sheet(thumbs, os.path.join(OUT_ROOT, "_contact.png"), tw=120, cols=10)
    print(f"contato: {os.path.join(OUT_ROOT, '_contact.png')}")


if __name__ == "__main__":
    main()
