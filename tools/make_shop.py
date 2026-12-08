#!/usr/bin/env python3
"""Monta o catálogo da loja (assets/shop/catalogo.csv) a partir dos manifestos
de armas e equipamento + as tabelas de preço/fonte da planilha de balanceamento.

Saída, uma linha por item:

    id,tipo,slot,nome,raridade,cap_desbloqueio,preco_ouro,vendavel_loja,icone,fonte

Preços por raridade vêm da fórmula das abas Armas/Equipamento
(12 * 1,22^cap * fator). Lendário nunca é vendido: é drop de chefe.

Uso:
    .venv/bin/python tools/make_shop.py
"""
import csv
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, "assets")
OUT = os.path.join(ASSETS, "shop", "catalogo.csv")

CAP = {"Comum": 1, "Incomum": 11, "Raro": 21, "Épico": 36, "Lendário": 71}

PRECO = {
    "arma": {"Comum": 117, "Incomum": 2139, "Raro": 42964, "Épico": 2313270, "Lendário": None},
    "equipamento": {"Comum": 88, "Incomum": 1604, "Raro": 31246, "Épico": 1696398, "Lendário": None},
}

FONTE = {
    "arma": {
        "Comum": "Loja (Rank E+)",
        "Incomum": "Loja (Rank D+) · monstro comum",
        "Raro": "Loja (Rank C+) · elite",
        "Épico": "Loja (Rank B+) · chefe Rank B+",
        "Lendário": "Só chefe (Rank A+, 2%) · Monarca garante",
    },
    "equipamento": {
        "Comum": "Loja (Rank E+)",
        "Incomum": "Loja (Rank D+) · elite",
        "Raro": "Loja (Rank C+) · chefe Rank C",
        "Épico": "Loja (Rank B+) · chefe Rank B+",
        "Lendário": "Só chefe (Rank S+)",
    },
}


def load(manifest):
    with open(os.path.join(ASSETS, manifest), newline="", encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


def main():
    rows = []
    for kind, manifest in (("arma", "weapons/manifest.csv"), ("equipamento", "equipment/manifest.csv")):
        for item in load(manifest):
            rar = item["raridade"]
            preco = PRECO[kind][rar]
            rows.append({
                "id": f"{kind[:3]}-{int(item['ordem']):02d}",
                "tipo": kind,
                "slot": item["tipo"],
                "nome": item["nome"],
                "raridade": rar,
                "cap_desbloqueio": CAP[rar],
                "preco_ouro": preco if preco is not None else "—",
                "vendavel_loja": "não" if preco is None else "sim",
                "icone": f"assets/{'weapons' if kind == 'arma' else 'equipment'}/{item['arquivo']}",
                "fonte": FONTE[kind][rar],
            })

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", newline="", encoding="utf-8") as fh:
        writer = csv.DictWriter(fh, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)

    loja = [r for r in rows if r["vendavel_loja"] == "sim"]
    print(f"{len(rows)} itens no catálogo ({len(loja)} à venda, {len(rows)-len(loja)} só por drop)")
    for rar in CAP:
        n = sum(1 for r in loja if r["raridade"] == rar)
        print(f"  {rar:9s} cap {CAP[rar]:3d}  {n:2d} itens à venda")
    print(f"catálogo: {OUT}")


if __name__ == "__main__":
    main()
