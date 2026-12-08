# Assets — Sombra do Monarca

Árvore única de arte do projeto. Tudo aqui é arte **original**, gerada para o jogo;
as folhas de referência enviadas no chat (heróis, 100 monstros, 30 bosses, armas,
itens) servem só como direção de arte e **não entram no APK**.

```
assets/
├── heroes/       corpo inteiro e as 6 poses do protagonista (idle, ataque, habilidade, dano, vitória, derrota)
├── faces/        retratos 1:1 dos 8 heróis (card e tela de Time)
├── enemies/      inimigos de apoio recortados
├── icons/        ícones de habilidade, item e o ícone do app
├── cards/        cartas 720×1000 prontas por herói
├── weapons/      40 armas (8 tipos × 5 raridades) + manifest.csv
├── equipment/    30 peças de equipamento (6 slots × 5 raridades) + manifest.csv
├── shop/         catalogo.csv — 70 itens com preço, capítulo, fonte e ícone
├── scenes/       um fundo 9:16 por fase (E → Monarca)
├── ui/           fundo de invocação (gacha), explosão e os 4 fundos de aba (Base, Dungeons, Upgrades, Sombras)
├── bosses/       30 bosses recortados da folha 5×6, por fase (E, D, C, B, A, S, Nacional, Monarca)
├── monsters/     100 monstros recortados da folha 10×10, por fase (E, D, C, B, A, S, Nacional, Monarca) + manifest.csv + _contact.png
├── items/        recortes avulsos das folhas novas (equipment_sheet, _sheet3) + index.csv cada
├── _sources/     downloads originais, sem recorte: imagens, poses, weapons/, equipment/, sheets/ (as 4 folhas enviadas)
└── _previews/    folhas de contato: heroes, faces, enemies, cutouts (ícones), cards, scenes
```

## O que vai para o app

| Arquivo | Tamanho | Destino no Android |
|---|---|---|
| `heroes/sable.png` | 1381×1381 PNG-alpha | `res/drawable-nodpi/hero_sable.png` |
| `heroes/sable_attack.png` | 1342×1342 PNG-alpha | `res/drawable-nodpi/hero_sable_attack.png` |
| `heroes/sable_skill.png` · `_hurt` · `_victory` · `_defeat` | ~1400×1400 PNG-alpha | `res/drawable-nodpi/hero_sable_<pose>.png` |
| `weapons/<tipo>/<n>_<nome>.png` (40) | ~360–530 px PNG-alpha | `res/drawable-nodpi/wpn_<n>_<slug>.png` |
| `equipment/<slot>/<n>_<nome>.png` (30) | ~300–500 px PNG-alpha | `res/drawable-nodpi/eqp_<n>_<slug>.png` |
| `bosses/<fase>/<n>_<nome>.png` (30) | canvas quadrado PNG-alpha | `res/drawable-nodpi/boss_<n>_<slug>.png` |
| `monsters/<fase>/<n>_<nome>.png` (100) | canvas quadrado PNG-alpha | `res/drawable-nodpi/mob_<n>_<slug>.png` |
| `items/<folha>/rNN_cNN.png` | ~150–300 px PNG-alpha | spares da loja e do loot |
| `faces/*_face.png` (8) | ~1170×1170 PNG-alpha | `res/drawable-nodpi/face_<heroi>.png` |
| `enemies/enemy_*.png` (3) | ~1090×1090 PNG-alpha | `res/drawable-nodpi/enemy_<tipo>.png` |
| `icons/ic_*.png` (9) | ~780–1190 px, PNG-alpha | reduzir para 128 px em `res/drawable-xxhdpi/` |
| `icons/ic_launcher.png` | 1186×1186 PNG opaco | foreground do ícone adaptativo |
| `cards/0N_<heroi>.png` (8) | 720×1000 PNG opaco | grid da tela de Time |
| `scenes/bg_<fase>_*.jpg` (7) | 752×1392 | fundo da tela Base, por capítulo |
| `scenes/bg_A_abismo.jpg` | 752×1392 | fundo da fase A (abismos e oceano profundo) |
| `ui/base_cidade.jpg` | 752×1392 | fundo da aba Base |
| `ui/portal_dungeons.jpg` | 752×1392 | fundo da aba Dungeons |
| `ui/forja_upgrades.jpg` | 752×1392 | fundo da aba Upgrades |
| `ui/exercito_sombras.jpg` | 752×1392 | fundo da aba Sombras |
| `ui/gacha_bg.jpg` | 752×1392 | fundo da tela de invocação |
| `ui/gacha_burst.png` | 1024×1024 PNG-alpha | camada aditiva da animação de invocação |

## Recorte sem halo

Todo PNG com alpha daqui saiu de `tools/cutout_background.py` com borda suave e
descontaminação de cor (o procedimento está no README da raiz). Se um sprite novo
aparecer com friso claro em volta, rode de novo com `--spread 4` antes de acusar a arte.

## Armas

`weapons/manifest.csv` liga cada uma das 40 armas da aba **Armas** da planilha ao
recorte: `folha` (a imagem-fonte em `_sources/weapons/`), `linha`/`coluna` na grade
e o `arquivo` de destino. Uma folha por tipo, cinco itens por folha na ordem de
raridade (Comum → Lendário). Para recortar de novo:

```
.venv/bin/python tools/split_grid.py assets/weapons/manifest.csv --rows 1 --cols 5 --chroma --edge 8
```

## Loja

`shop/catalogo.csv` é o que a tela de loja consome — uma linha por item:

```
id,tipo,slot,nome,raridade,cap_desbloqueio,preco_ouro,vendavel_loja,icone,fonte
arm-01,arma,Espada,Espada Enferrujada,Comum,1,117,sim,assets/weapons/espada/01_espada-enferrujada.png,Loja (Rank E+)
```

Regenerar depois de mexer em manifesto ou preço:
`.venv/bin/python tools/make_shop.py` (70 itens: 56 à venda, 14 Lendários só por drop).

## Pendências conhecidas

- **30 bosses**: cortados de `_sources/sheets/bosses_sheet.png` com
  `.venv/bin/python tools/cut_boss_cards.py assets/_sources/sheets/bosses_sheet.png`.
  O nome impresso em cada card é apagado por heurística (linha de glifos claros +
  canto pintado com a cor do card). Sobra pouca coisa: uma cantoneira cinza fina em
  alguns cards e um fantasma de texto em 2 deles.
- **Cintos e pistolas**: ficaram com a arte antiga gerada. As folhas novas não têm
  5 cintos nem arma de fogo, então substituir só parte deixaria o conjunto misturado.
- **Painéis**: as folhas novas desenham um painel escuro atrás de parte dos itens.
  Com tolerância curta o painel fica em ~metade dos ícones e a arte sai inteira; com
  tolerância larga o painel sai todo, mas come o aço escuro. Ficou a primeira opção.
- **Folha 2**: os itens vêm em cartões e o nome fica impresso **fora** do cartão.
  `.venv/bin/python tools/cut_card_sheet.py assets/_sources/sheets/equipment_sheet2.png`
  detecta cada cartão pela borda, ignora o nome por construção e grava 96 cartões
  em `assets/items/equipment_sheet2/`. O painel do cartão fica na imagem (é o fundo
  do ícone); se quiser só o item, é preciso uma folha sem cartão.
- **Heróis 2–8** continuam só com retrato (busto).
- **Heróis 2–8**: só existem retratos (busto). Faltam os sprites de corpo inteiro —
  hoje só o protagonista tem corpo inteiro e pose de ataque.

- **Armas**: a folha `manopla` traz uma chama espectral no lugar da manopla
  espectral — vale regerar quando quiser refinar.
- **Equipamento**: os dois elmos do topo (Rúnico e do Abismo) ficaram parecidos,
  e os dois peitorais finais também; a progressão de raridade lê bem pela cor, mas
  não pela silhueta.
- **Loja**: a aba Loja diz Incomum 2.199 e Raro 58.344, enquanto a fórmula item a
  item (abas Armas/Equipamento) dá 2.139 e 42.964. O catálogo usa o valor item a
  item; vale alinhar a aba Loja a ele.
- **Poses**: são geradas a partir da arte do Sable, então a proporção varia um
  pouco entre elas (1.000–1.520 px de canvas) — normalizar por altura antes de
  empacotar no jogo.

## NÃO usar

`_sources/` e `_previews/` são material de trabalho (JPEG sem transparência e
folhas de contato). Nada dali deve ir para o APK.
