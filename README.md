# Sombra do Monarca — workspace de arte

Arte e balanceamento do idle RPG Android **Sombra do Monarca**. O design do jogo
(personagens, fórmulas, bestiário, 6 telas, roadmap) está no documento
*"Sombra do Monarca — Design de Jogo (Idle RPG Android)"* e a matemática de
progressão está na planilha *"Sombra do Monarca — Balanceamento (monstros e chefes)"*.

## Estrutura

```
.
├── index.html        página inicial do jogo (heróis, dungeons, como jogar)
├── galeria.html      galeria de arte (gerada por tools/make_gallery.py)
├── game/             demo jogável no navegador (HTML/CSS/JS)
├── godot/            jogo Android em Godot 4.3 (o app real)
├── android/          protótipo Kotlin antigo, sem código-fonte
├── assets/           árvore de arte — ver assets/README.md
│   ├── _sources/     folhas de origem (ex.: monsters.png)
│   └── shop/         catalogo.csv, o que a tela de loja consome
├── mockups/          telas de referência (time.html, time.png)
├── tools/            scripts de processamento de imagem
├── .github/workflows/  CI: build, testes e emulador Android
└── .venv/            Pillow + numpy (recriar com: python3 -m venv .venv && .venv/bin/pip install pillow numpy)
```

## Scripts

Todos rodam com o Python do venv: `.venv/bin/python tools/<script>.py`

| Script | Para quê |
|---|---|
| `cutout_background.py` | remove fundo chapado e grava PNG com alpha suave, sem halo, centralizado em canvas quadrado |
| `make_cards.py` | monta as 8 cartas 720×1000 com moldura por raridade |
| `split_bosses.py` | corta a folha 5×6 dos 30 bosses nas pastas por fase |
| `split_grid.py` | corta qualquer grade a partir de um manifesto CSV (40 armas, 30 equipamentos) |
| `make_shop.py` | gera `assets/shop/catalogo.csv` — 126 itens com preço, capítulo, fonte e ícone |
| `make_shop_godot.py` | leva as 56 armas e peças vendáveis do catálogo para o `const SHOP_ITEMS` do Godot |
| `make_gallery.py` | gera `galeria.html` varrendo `assets/` e os manifestos (nada de lista na mão) |

Exemplo de recorte em lote:

```
.venv/bin/python tools/cutout_background.py assets/_sources/*.jpg --out assets/enemies --skip bg_dungeon
```

## Jogo Android

O app Godot tem 8 heróis, 8 dungeons com fundo de cena, loja com 56 itens e
ícones, mochila com botão **Equipar**, melhorias de ouro, atributos, salvamento
atômico e ajustes de acessibilidade. As telas ficam no menu: **Personagem**,
**Loja**, **Mochila** e **Ajustes**.

Build local (JDK 17, Android SDK 34 e templates de exportação 4.3):

```bash
/tmp/Godot_v4.3-stable_linux.x86_64 --headless --path godot --import
/tmp/Godot_v4.3-stable_linux.x86_64 --headless --path godot --export-debug "Android" build/sombra.apk
```

O APK sai em `build/sombra.apk`. O CI também gera e assina um APK a cada push
para `main` (artifact `sombra-apk`).

## Site

`python3 -m http.server 3000` na raiz. Abra `http://localhost:3000/`:

- `index.html` — página inicial do jogo.
- `galeria.html` — galeria de arte gerada a partir de `assets/`.
- `game/` — demo jogável no navegador.

## Halo de recorte

O recorte marca o fundo com flood fill e, na faixa de 3 px junto à silhueta, aplica
alfa proporcional à distância da cor do fundo **e descontamina a cor**
(`fundo + (cor - fundo) / alfa`). Sem isso os pixels de antialias ficam opacos com a
cor do fundo e viram um anel claro em volta do sprite. Ajustes:

```
--spread 3     largura da faixa de borda em px
--ramp 2.4     onde o alfa chega a 100% (múltiplo de --thresh)
--bg R G B     cor do fundo, se o automático errar
--hard         volta ao recorte de borda dura (sem descontaminação)
```

## Convenções

- Nome de arquivo em minúsculas, sem acento, com prefixo que ordena
  (`01_sable.png`, `bg_E_caverna.jpg`, `ic_sword.png`).
- Sprite de personagem: PNG com transparência, corpo inteiro, canvas quadrado.
- Fundo de cena: JPG 9:16 (752×1392) — nunca PNG, para não pesar no APK.
