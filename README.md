# Sombra do Monarca — workspace de arte

Arte e balanceamento do idle RPG Android **Sombra do Monarca**. O design do jogo
(personagens, fórmulas, bestiário, 6 telas, roadmap) está no documento
*"Sombra do Monarca — Design de Jogo (Idle RPG Android)"* e a matemática de
progressão está na planilha *"Sombra do Monarca — Balanceamento (monstros e chefes)"*.

## Estrutura

```
.
├── index.html        galeria de arte (serve em http://localhost:3000)
├── assets/           árvore de arte — ver assets/README.md (heróis, 40 armas, 30 equipamentos, bosses, cenas)
│   └── shop/         catalogo.csv, o que a tela de loja consome
├── tools/            scripts de processamento de imagem
├── server.pid        pid do servidor estático da galeria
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
| `make_shop.py` | gera `assets/shop/catalogo.csv` — 70 itens com preço, capítulo, fonte e ícone |
| `make_gallery.py` | gera `index.html` varrendo `assets/` e os manifestos (nada de lista na mão) |

Exemplo de recorte em lote:

```
.venv/bin/python tools/cutout_background.py assets/_sources/*.jpg --out assets/enemies --skip bg_dungeon
```

## Galeria

`index.html` na raiz, servido por `python3 -m http.server 3000` (o `server.pid`
guarda o processo). Ele lê as imagens de `assets/_sources/`.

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
