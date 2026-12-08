#!/usr/bin/env python3
"""Remove o fundo chapado de artes de jogo e grava PNG com transparência,
com borda suave e SEM halo.

Como funciona
1. flood fill a partir das bordas marca o fundo conectado (o fundo é chapado);
2. os pixels na faixa de borda (até `--spread` px do fundo) recebem alfa
   proporcional à distância da cor do fundo — é o antialias que o flood fill
   deixava opaco e virava anel claro/escuro;
3. descontaminação: nessa faixa a cor é refeita como
   `fundo + (cor - fundo) / alfa`, que remove a cor do fundo embutida no pixel
   (é isso que causa o halo quando o sprite é reduzido ou composto sobre outro fundo);
4. recorta o conteúdo e centraliza num canvas quadrado com margem, para todos
   os sprites ficarem com o mesmo enquadramento.

Uso:
    .venv/bin/python tools/cutout_background.py assets/_sources/*.jpg --out assets/icons --skip bg_dungeon
    .venv/bin/python tools/cutout_background.py assets/_sources/faces/*.jpg --out assets/faces \
        --contact assets/_previews/faces_contact.png
    .venv/bin/python tools/cutout_background.py folha.png --out /tmp/teste --hard   # sem borda suave
"""
import argparse
import os
import sys

try:
    import numpy as np
    from PIL import Image, ImageDraw, ImageFilter
except ImportError:
    sys.exit("Instale as dependências:  .venv/bin/pip install pillow numpy")

MAGIC = (255, 0, 255)
SEEDS = [(0, 0), (1, 0), (0, 1), (1, 1)]


def drop_small_blobs(rgba, min_frac):
    """Apaga pedaços soltos menores que min_frac da maior peça — lascas de célula
    vizinha que entram no recorte. Peças grandes (par de adagas, por exemplo) ficam."""
    if not min_frac:
        return rgba
    from scipy import ndimage
    a = np.asarray(rgba.getchannel("A"))
    lbl, n = ndimage.label(a > 40)
    if n < 2:
        return rgba
    areas = ndimage.sum(np.ones_like(lbl), lbl, range(1, n + 1))
    biggest = areas.max()
    out = np.asarray(rgba).copy()
    for i, area in enumerate(areas, start=1):
        if area < biggest * min_frac:
            out[lbl == i, 3] = 0
    return Image.fromarray(out, "RGBA")


def green_mask(px):
    """Croma verde saturado (#00FF00 e afins), usado quando o gerador desenha
    cartões/painéis verdes em vez de um fundo verde de imagem inteira."""
    g = px[..., 1]
    # pega do verde neon ao verde escuro de contorno/poça
    return (g > 32) & (g - np.maximum(px[..., 0], px[..., 2]) > 16)


def border_seeds(w, h):
    pts = list(SEEDS)
    pts += [(w - 1, 0), (w - 2, 0), (w - 1, h - 1), (w - 2, h - 2), (0, h - 1), (1, h - 2)]
    pts += [(w // 2, 0), (w // 2, h - 1), (0, h // 2), (w - 1, h // 2)]
    pts += [(w // 4, 0), (3 * w // 4, 0), (w // 4, h - 1), (3 * w // 4, h - 1)]
    return pts


def cutout_image(img, thresh=30, pad_pct=0.08, spread=3, ramp=2.4, soft=True, bg_rgb=None,
                 chroma=False, edge=0, min_blob=0.0, solid_bg=False, solid_tol=None):
    img = img.convert("RGB")
    w, h = img.size

    work = img.copy()
    for seed in border_seeds(w, h):
        try:
            ImageDraw.floodfill(work, seed, MAGIC, thresh=thresh)
        except Exception:
            pass

    px = np.asarray(img, dtype=np.float32)
    border_bg = np.all(np.asarray(work) == np.array(MAGIC, dtype=np.uint8), axis=2)
    if solid_bg:
        # painel/chapado da célula: apaga por cor, mesmo quando está fechado por uma borda
        c0 = px[0, 0]
        # tolerância curta de propósito: o painel é chapado, a arte não
        tol = solid_tol if solid_tol is not None else max(10, thresh // 3)
        solid = np.abs(px - c0).max(axis=2) < tol
        border_bg = border_bg | solid
    greens = green_mask(px) if chroma else np.zeros(border_bg.shape, dtype=bool)
    bg = border_bg | greens
    coverage = bg.mean()
    if coverage < 0.02:
        # nada foi marcado como fundo: não arrisca estragar a arte
        out = Image.fromarray(np.dstack([px, np.full((h, w), 255, np.float32)]).astype(np.uint8), "RGBA")
        return out, coverage, (w, h), "sem fundo detectado"

    # cores de fundo possíveis (escuro conectado, verde de croma, cor forçada)
    cands = []
    if bg_rgb is not None:
        cands.append(np.array(bg_rgb, dtype=np.float32))
    if border_bg.any():
        cands.append(np.median(px[border_bg], axis=0))
    if greens.any():
        cands.append(np.median(px[greens], axis=0))
    if not cands:
        cands.append(np.median(px[bg], axis=0))
    cands = np.stack(cands)
    dists = np.sqrt(((px[..., None, :] - cands[None, None, :, :]) ** 2).sum(axis=3))
    dist = dists.min(axis=2)
    bgcol = cands[dists.argmin(axis=2)]  # cor do fundo mais próxima, por pixel

    if soft:
        grown = Image.fromarray((bg * 255).astype(np.uint8), "L")
        grown = grown.filter(ImageFilter.MaxFilter(2 * spread + 1))
        near = np.asarray(grown) > 0
        band = near & ~bg

        lo = thresh * 0.5
        hi = max(lo + 1.0, thresh * ramp)
        a = np.full((h, w), 255.0, dtype=np.float32)
        a[band] = np.clip((dist[band] - lo) / (hi - lo), 0.0, 1.0) * 255.0
        a[bg] = 0.0
        # descontaminação da cor na faixa de borda
        af = np.clip(a / 255.0, 1e-3, 1.0)[..., None]
        colour = np.clip(bgcol + (px - bgcol) / af, 0.0, 255.0)
        colour[bg] = px[bg]  # pixel 100% transparente: cor não importa, mantém a original
    else:
        a = np.where(bg, 0.0, 255.0).astype(np.float32)
        colour = px

    rgba = Image.fromarray(np.dstack([colour, a]).astype(np.uint8), "RGBA")
    rgba = drop_small_blobs(rgba, min_blob)

    if edge:
        # descarta restos de célula vizinha grudados na borda da célula
        cut = np.asarray(rgba).copy()
        cut[:edge, :, 3] = 0
        cut[-edge:, :, 3] = 0
        cut[:, :edge, 3] = 0
        cut[:, -edge:, 3] = 0
        rgba = Image.fromarray(cut, "RGBA")

    alpha_bbox = rgba.getchannel("A").getbbox()
    if not alpha_bbox:
        return rgba, coverage, (w, h), "só fundo"
    content = rgba.crop(alpha_bbox)

    side = int(max(content.size) * (1 + 2 * pad_pct))
    canvas = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    canvas.paste(content, ((side - content.size[0]) // 2, (side - content.size[1]) // 2), content)
    return canvas, coverage, content.size, ""


def cutout(path, **kw):
    return cutout_image(Image.open(path), **kw)


def contact_sheet(thumbs, path, tw=220, cols=7):
    th = tw
    rows = (len(thumbs) + cols - 1) // cols
    sheet = Image.new("RGBA", (tw * cols, th * rows), (12, 9, 22, 255))
    for i, im in enumerate(thumbs):
        t = im.copy()
        t.thumbnail((tw - 10, th - 10))
        sheet.paste(t, ((i % cols) * tw + (tw - t.size[0]) // 2,
                        (i // cols) * th + (th - t.size[1]) // 2), t)
    sheet.save(path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--out", default="assets/icons")
    ap.add_argument("--thresh", type=int, default=30, help="tolerância do flood fill (padrão 30)")
    ap.add_argument("--pad", type=float, default=0.08, help="margem do canvas (padrão 0.08)")
    ap.add_argument("--spread", type=int, default=3, help="largura da faixa de borda em px (padrão 3)")
    ap.add_argument("--ramp", type=float, default=2.4, help="fim do alfa suave, múltiplo de --thresh (padrão 2.4)")
    ap.add_argument("--hard", action="store_true", help="borda dura (sem alfa suave nem descontaminação)")
    ap.add_argument("--bg", nargs=3, type=int, metavar=("R", "G", "B"), help="cor do fundo, se o automático falhar")
    ap.add_argument("--chroma", action="store_true", help="remover também croma verde saturado")
    ap.add_argument("--edge", type=int, default=0, help="zerar N px de borda (tira resto de célula vizinha)")
    ap.add_argument("--min-blob", type=float, default=0.0,
                    help="apagar peças menores que essa fração da maior (ex.: 0.2)")
    ap.add_argument("--contact", help="caminho da folha de conferência (padrão: <out>/_contact.png)")
    ap.add_argument("--skip", nargs="*", default=[])
    args = ap.parse_args()

    os.makedirs(args.out, exist_ok=True)
    thumbs, done = [], 0
    for path in args.files:
        name = os.path.splitext(os.path.basename(path))[0]
        if any(s in name for s in args.skip):
            print(f"pulado: {name}")
            continue
        canvas, coverage, box, note = cutout_image(Image.open(path), args.thresh, args.pad,
                                                  args.spread, args.ramp, not args.hard, args.bg,
                                                  args.chroma, args.edge, args.min_blob)
        dest = os.path.join(args.out, name + ".png")
        canvas.save(dest)
        done += 1
        thumbs.append(canvas)
        extra = f"  [{note}]" if note else ""
        print(f"{name:22s} conteudo {box[0]}x{box[1]} -> canvas {canvas.size[0]}x{canvas.size[1]}"
              f"  fundo ~{coverage*100:.0f}%{extra}")

    if thumbs:
        cpath = args.contact or os.path.join(args.out, "_contact.png")
        os.makedirs(os.path.dirname(cpath) or ".", exist_ok=True)
        contact_sheet(thumbs, cpath)
        print(f"\n{done} PNGs em {args.out}  |  conferência: {cpath}")


if __name__ == "__main__":
    main()
