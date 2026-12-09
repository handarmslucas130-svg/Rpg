#!/usr/bin/env python3
"""Gera a galeria de arte (galeria.html) a partir do que existe em assets/.

Varre as pastas e os manifestos, então a galeria nunca fica desatualizada:
qualquer sprite novo aparece sozinho. Rode depois de gerar/recortar arte:

    .venv/bin/python tools/make_gallery.py
"""
import csv
import glob
import html
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "galeria.html")

CSS = """
:root{
  --bg:#0a0810; --panel:#141020; --panel-2:#1b1530;
  --line:#2a2140; --violet:#9d6bff; --gold:#e0b45c; --crimson:#d8415a;
  --text:#ece8f6; --muted:#8f86a8;
}
*{box-sizing:border-box}
body{margin:0;background:radial-gradient(1200px 600px at 50% -10%,#241a3d 0%,transparent 70%),var(--bg);
  color:var(--text);font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Inter,Roboto,sans-serif;-webkit-font-smoothing:antialiased}
header{padding:44px 28px 26px;text-align:center;border-bottom:1px solid var(--line)}
h1{margin:0 0 8px;font-size:34px;letter-spacing:.5px;font-weight:800;
  background:linear-gradient(100deg,#fff 10%,var(--violet) 55%,#6b3fd4 100%);
  -webkit-background-clip:text;background-clip:text;color:transparent}
header p{margin:0;color:var(--muted);font-size:14px}
.badge{display:inline-block;margin-top:14px;padding:5px 12px;border-radius:999px;border:1px solid var(--line);
  background:var(--panel);color:var(--violet);font-size:12px;letter-spacing:.6px;text-transform:uppercase}
nav{max-width:1180px;margin:0 auto;padding:18px 24px 0;display:flex;flex-wrap:wrap;gap:8px}
nav a{font-size:12px;color:var(--muted);text-decoration:none;border:1px solid var(--line);
  border-radius:999px;padding:5px 11px;background:rgba(20,16,32,.6)}
nav a:hover{color:var(--text);border-color:var(--violet)}
main{max-width:1180px;margin:0 auto;padding:26px 24px 80px}
h2{font-size:13px;text-transform:uppercase;letter-spacing:2.2px;color:var(--muted);
  margin:44px 0 18px;padding-bottom:10px;border-bottom:1px solid var(--line)}
h2 span{color:#5d557802;font-size:11px}
h2 em{font-style:normal;color:var(--violet);letter-spacing:0}
.grid{display:grid;gap:16px;grid-template-columns:repeat(auto-fill,minmax(160px,1fr))}
.grid.big{grid-template-columns:repeat(auto-fill,minmax(220px,1fr))}
figure{margin:0;background:var(--panel);border:1px solid var(--line);border-radius:14px;overflow:hidden;
  transition:transform .18s ease,border-color .18s ease}
figure:hover{transform:translateY(-3px);border-color:var(--violet)}
.thumb{aspect-ratio:1/1;background:var(--panel-2);display:flex;align-items:center;justify-content:center;overflow:hidden}
.thumb.tall{aspect-ratio:752/1392}
.thumb.card{aspect-ratio:720/1000}
.thumb img{width:100%;height:100%;object-fit:contain;display:block}
figcaption{padding:10px 12px 12px}
.name{font-size:13px;font-weight:650;margin-bottom:3px}
.file{font-family:ui-monospace,SFMono-Regular,Menlo,monospace;font-size:10.5px;color:var(--violet);word-break:break-all}
.rar{float:right;font-size:9.5px;font-weight:800;letter-spacing:.06em;text-transform:uppercase;
  padding:2px 6px;border-radius:6px;border:1px solid currentColor;opacity:.85}
.rar.Comum{color:#9aa0b5}.rar.Incomum{color:#5fd38d}.rar.Raro{color:#4a9bff}
.rar.Épico{color:#a855f7}.rar.Lendário{color:#f2b33d}
footer{text-align:center;color:var(--muted);font-size:12px;padding:0 24px 60px;line-height:1.6}
.pend{border:1px dashed var(--line);border-radius:14px;padding:16px;color:var(--muted);font-size:13px;line-height:1.5}
a.plain{color:var(--violet)}
"""


def fig(src, name, file, use="", rarity=None, thumb=""):
    rar = f'<span class="rar {html.escape(rarity)}">{html.escape(rarity)}</span>' if rarity else ""
    cap = f'<div class="use" style="font-size:11.5px;color:#8f86a8;margin-top:5px">{html.escape(use)}</div>' if use else ""
    return (f'<figure><div class="thumb {thumb}"><img loading="lazy" src="{src}" alt="{html.escape(name)}"></div>'
            f'<figcaption><div class="name">{rar}{html.escape(name)}</div>'
            f'<div class="file">{html.escape(file)}</div>{cap}</figcaption></figure>')


def manifest(path):
    p = os.path.join(ROOT, path)
    if not os.path.exists(p):
        return []
    with open(p, newline="", encoding="utf-8") as fh:
        return list(csv.DictReader(fh))


def section(title, count, items):
    if not items:
        return ""
    return (f'<h2>{html.escape(title)} <em>· {count}</em></h2>\n'
            f'<div class="grid">\n' + "\n".join(items) + "\n</div>\n")


def main():
    sections = []
    nav = []

    # ---- heróis / poses ----
    poses = []
    for f in sorted(glob.glob("assets/heroes/*.png")):
        n = os.path.basename(f)[:-4]
        use = {"sable": "idle · tela Time e Base", "sable_attack": "ataque",
               "sable_skill": "invocação", "sable_hurt": "dano",
               "sable_victory": "vitória", "sable_defeat": "derrota"}.get(n, "")
        poses.append(fig(f, n.replace("_", " ").title(), os.path.basename(f), use))
    if poses:
        nav.append("Heróis")
        sections.append(section("Poses do protagonista", len(poses), poses))

    # ---- retratos ----
    faces = [fig(f, os.path.basename(f)[:-4].replace("_face", "").title(),
                 os.path.basename(f), "retrato 1:1 · carta e tela Time")
             for f in sorted(glob.glob("assets/faces/*.png"))]
    if faces:
        nav.append("Retratos")
        sections.append(section("Retratos dos 8 heróis", len(faces), faces))

    # ---- cartas ----
    cards = []
    for f in sorted(glob.glob("assets/cards/*.png")):
        n = os.path.basename(f)[:-4]
        cards.append(fig(f, n.split("_", 1)[1].title(), os.path.basename(f), "carta 720×1000", thumb="card"))
    if cards:
        nav.append("Cartas")
        sections.append(section("Cartas de herói", len(cards), cards))

    # ---- inimigos ----
    enemies = [fig(f, os.path.basename(f)[:-4].replace("enemy_", "").title(),
                   os.path.basename(f), "sprite de inimigo")
               for f in sorted(glob.glob("assets/enemies/*.png"))]
    if enemies:
        nav.append("Inimigos")
        sections.append(section("Inimigos de apoio", len(enemies), enemies))

    # ---- armas ----
    CAP = {"Comum": 1, "Incomum": 11, "Raro": 21, "Épico": 36, "Lendário": 71}
    weapons = manifest("assets/weapons/manifest.csv")
    items = []
    for r in weapons:
        cap = r.get("cap_desbloqueio") or CAP.get(r["raridade"], "")
        items.append(fig(f"assets/weapons/{r['arquivo']}", r["nome"], r["arquivo"],
                         f"{r['tipo']} · desbloqueia no cap. {cap}", rarity=r["raridade"]))
    if items:
        nav.append("Armas")
        sections.append(section("Armas (8 tipos × 5 raridades)", len(items), items))

    # ---- equipamento ----
    equip = manifest("assets/equipment/manifest.csv")
    items = [fig(f"assets/equipment/{r['arquivo']}", r["nome"], r["arquivo"],
                 f"{r['tipo']} · desbloqueia no cap. {CAP.get(r['raridade'], '')}", rarity=r["raridade"])
             for r in equip]
    if items:
        nav.append("Equipamento")
        sections.append(section("Equipamento (6 slots × 5 raridades)", len(items), items))

    # ---- itens avulsos (folhas novas) ----
    atlas = sorted(glob.glob("assets/items/*/_contact.png"))
    if atlas:
        nav.append("Itens")
        items = [fig(f, f"Folha {os.path.basename(os.path.dirname(f))}", "contact.png",
                     "conferência do recorte da folha", thumb="tall") for f in atlas]
        sections.append(section("Itens das folhas novas", len(items), items))

    # ---- ícones ----
    icons = []
    for f in sorted(glob.glob("assets/icons/*.png")):
        n = os.path.basename(f)[:-4]
        icons.append(fig(f, n.replace("ic_", "").title(), os.path.basename(f), "ícone de UI / item"))
    if icons:
        nav.append("Ícones")
        sections.append(section("Ícones", len(icons), icons))

    # ---- cenários ----
    scenes = []
    for f in sorted(glob.glob("assets/scenes/*.jpg")):
        n = os.path.basename(f)[:-4]
        parts = n.replace("bg_", "").split("_")
        fase, resto = parts[0], " ".join(parts[1:]).title()
        scenes.append(fig(f, f"Fase {fase} · {resto}", os.path.basename(f),
                          "fundo 9:16 de fase", thumb="tall"))
    if scenes:
        nav.append("Cenários")
        sections.append(section("Cenários por fase (9:16)", len(scenes), scenes))

    # ---- UI e fundos de tela ----
    UI_USE = {
        "gacha_bg": "fundo da tela de invocação",
        "gacha_burst": "camada aditiva da invocação",
        "base_cidade": "aba Base · cidade do caçador",
        "portal_dungeons": "aba Dungeons · salão dos portais",
        "forja_upgrades": "aba Upgrades · forja arcana",
        "exercito_sombras": "aba Sombras · exército das sombras",
    }
    ui = []
    for f in sorted(glob.glob("assets/ui/*.jpg")) + sorted(glob.glob("assets/ui/*.png")):
        n = os.path.basename(f)[:-4]
        ui.append(fig(f, n.replace("_", " ").title(), os.path.basename(f),
                      UI_USE.get(n, "UI"), thumb="tall"))
    if ui:
        nav.append("UI")
        sections.append(section("UI e fundos de tela", len(ui), ui))

    # ---- bosses (pendente) ----
    bosses = manifest("assets/bosses/manifest.csv")
    boss_files = glob.glob("assets/bosses/*/*.png")
    if boss_files:
        nav.append("Bosses")
        items = []
        for r in bosses:
            src = f"assets/bosses/{r['arquivo']}"
            if os.path.exists(os.path.join(ROOT, src)):
                items.append(fig(src, r["nome"], r["arquivo"], f"fase {r['fase']} · boss {r['ordem']}"))
        if items:
            sections.append(section("Bosses (folha 5×6)", len(items), items))
    if bosses and not boss_files:
        nav.append("Bosses")
        sections.append('<h2>Bosses <em>· 0 de 30</em></h2>\n'
                        f'<div class="pend">Os 30 bosses estão mapeados em '
                        f'<span class="file">assets/bosses/manifest.csv</span> (fase, ordem, célula da folha), '
                        f'mas a folha 5×6 ainda não chegou como arquivo no workspace — '
                        f'por isso as pastas por fase estão vazias.</div>\n')

    # ---- monstros (folha 10×10) ----
    monsters = manifest("assets/monsters/manifest.csv")
    monster_files = glob.glob("assets/monsters/*/*.png")
    if monster_files:
        nav.append("Monstros")
        items = []
        for r in monsters:
            src = f"assets/monsters/{r['arquivo']}"
            if os.path.exists(os.path.join(ROOT, src)):
                items.append(fig(src, r["nome"], r["arquivo"],
                                 f"fase {r['fase']} · monstro {r['ordem']}"))
        if items:
            sections.append(section("Monstros (folha 10×10)", len(items), items))

    # ---- mock ----
    mock = []
    png = "mockups/time.png"
    if os.path.exists(os.path.join(ROOT, png)):
        mock.append(f'<figure><div class="thumb tall"><img loading="lazy" src="{png}" alt="Mock da tela Time"></div>'
                    f'<figcaption><div class="name">Tela Time (mock)</div>'
                    f'<div class="file">mockups/time.html</div>'
                    f'<div class="use"><a class="plain" href="mockups/time.html">abrir o mock</a> · '
                    f'exports em <span class="file">mockups/export/</span></div></figcaption></figure>')
    if mock:
        nav.append("Mock")
        sections.append(section("Telas", len(mock), mock))

    total = sum(1 for f in glob.glob("assets/**/*.png", recursive=True) + glob.glob("assets/**/*.jpg", recursive=True))
    nav_html = "".join(f'<a href="#{s.lower().replace(" ", "-")}">{s}</a>' for s in nav)

    page = f"""<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Sombra do Monarca — Galeria de Arte</title>
<style>{CSS}</style>
</head>
<body>
<header>
  <h1>Sombra do Monarca</h1>
  <p>Galeria de arte do projeto — {total} imagens em assets/</p>
  <span class="badge">heróis · armas · equipamento · cenários · ícones · mock</span>
</header>
<nav><a href="index.html">Início</a><a href="game/">Jogar</a>{nav_html}</nav>
<main>
{''.join(sections)}
</main>
<footer>
  <p>Gerada por <span class="file">tools/make_gallery.py</span> a partir do que existe em <span class="file">assets/</span>.<br>
  Fundo escuro de propósito: halo de recorte aparece na hora.</p>
</footer>
</body>
</html>
"""
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(page)
    print(f"galeria: {OUT}")
    print(f"seções: {len(sections)} | imagens contadas: {total}")


if __name__ == "__main__":
    main()
