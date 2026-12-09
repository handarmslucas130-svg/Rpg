"""Gera o catalogo da loja dentro de godot/scripts/game_state.gd.

Le assets/shop/catalogo.csv, mantem so armas e equipamentos vendaveis e
escreve o const SHOP_ITEMS com preco, capitulo, icone e bonus derivados da
raridade. Assim o APK leva os 56 itens sem precisar de CSV em runtime.
"""
import csv
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV = os.path.join(ROOT, "assets", "shop", "catalogo.csv")
GS = os.path.join(ROOT, "godot", "scripts", "game_state.gd")

POWER = {"Comum": 6, "Incomum": 14, "Raro": 34, "Épico": 90, "Lendário": 180}
WEAPONS = {"Espada", "Adaga", "Arco", "Cajado", "Manopla", "Martelo", "Orbe", "Pistola"}
SLOT_KEY = {
    "Espada": "weapon", "Adaga": "weapon", "Arco": "weapon", "Cajado": "weapon",
    "Manopla": "weapon", "Martelo": "weapon", "Orbe": "weapon", "Pistola": "weapon",
    "Elmo": "helmet", "Peitoral": "chest", "Botas": "boots", "Cinto": "belt",
    "Anel": "ring", "Amuleto": "amulet",
}


def stats(slot, power):
    if slot in WEAPONS:
        if slot in ("Cajado", "Orbe"):
            return {"atk": power // 2, "esp": power}
        return {"atk": power, "esp": power // 4}
    if slot == "Elmo":
        return {"hp": power * 4, "def": power // 2}
    if slot == "Peitoral":
        return {"hp": power * 5, "def": power // 2}
    if slot == "Botas":
        return {"def": power // 2, "sorte": power // 3}
    if slot == "Cinto":
        return {"hp": power * 4, "def": power // 4}
    if slot == "Anel":
        return {"esp": power, "sorte": power // 4}
    if slot == "Amuleto":
        return {"hp": power * 4, "mana": power}
    return {}


def q(s):
    return '"' + s.replace('\\', '\\\\').replace('"', '\\"') + '"'


rows = []
with open(CSV, encoding="utf-8-sig", newline="") as f:
    for r in csv.DictReader(f):
        if r["vendavel_loja"].strip() != "sim":
            continue
        if r["tipo"].strip() not in ("arma", "equipamento"):
            continue
        slot = r["slot"].strip()
        if slot not in SLOT_KEY:
            continue
        p = POWER.get(r["raridade"].strip(), 6)
        s = stats(slot, p)
        icon = "res://" + r["icone"].strip()
        rows.append({
            "id": r["id"].strip(), "name": r["nome"].strip(),
            "rarity": r["raridade"].strip(), "slot": slot,
            "slot_key": SLOT_KEY[slot], "cost": int(r["preco_ouro"]),
            "min_level": int(r["cap_desbloqueio"]), "icon": icon, **s,
        })
rows.sort(key=lambda x: (x["min_level"], x["cost"], x["name"]))

lines = ["const SHOP_ITEMS: Array = ["]
for it in rows:
    fields = [
        f'"id": {q(it["id"])}', f'"name": {q(it["name"])}',
        f'"rarity": {q(it["rarity"])}', f'"slot": {q(it["slot"])}',
        f'"slot_key": {q(it["slot_key"])}', f'"cost": {it["cost"]}',
        f'"min_level": {it["min_level"]}', f'"icon": {q(it["icon"])}',
    ]
    for k in ("atk", "hp", "def", "esp", "sorte", "mana"):
        if it.get(k):
            fields.append(f'"{k}": {it[k]}')
    lines.append("\t{" + ", ".join(fields) + "},")
lines.append("]")
block = "\n".join(lines)

text = open(GS, encoding="utf-8").read()
start = text.index("const SHOP_ITEMS: Array = [")
end = text.index("\n]", start) + 2
text = text[:start] + block + text[end:]
open(GS, "w", encoding="utf-8").write(text)
print(f"gravados {len(rows)} itens em {GS}")
