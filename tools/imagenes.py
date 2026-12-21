#!/usr/bin/env python3
"""Las imagenes de la web. Las fijas, leidas de la ROM con tools/formatos.py (cotejadas con el cartucho en
tests/test_formatos.py); las animadas, el cartucho ejecutado en tools/cartucho_run.py, jugado por tools/piloto.py
y pintado con tools/vdp.py.

    titulo.png         la presentacion: el cartucho ejecutado hasta el cuadro 90 (x2; titulo_1x1.png)
    mansionN.png       las 8 mansiones (N = 1-8), el mapa entero de 64 x 24 casillas de formatos.mansion(N)
                       con los patrones y colores de formatos.vram_juego(): el tejado azul (rondas impares) o
                       rojo (pares) y los objetos en gris, como 0x5C5C (x2; _1x1)
    sprites.png        los sprites con los colores que les pone el codigo: Mappy (5), Goro (6), los gatos (9),
                       la cara verde (2) y la campana (0x0B), a la derecha y en espejo; y el gato tumbado de
                       0x6D38, que no se carga nunca (x3; _1x1)
    caracteres.png     las dos tablas de patrones: la de la presentacion (0x2800, colores de 0x0FC0) y la de la
                       partida (0x2000, colores de 0x0F80) (x2; _1x1)
    partida.gif        la partida desde la tecla de empezar
    puerta.gif         de 90 cuadros antes a 120 despues del primer gato empujado (estado 0x1C, 0x4D5F)
    ronda.gif          la ronda 1 acabada y el paso a la 2
    (la sesion jugada se guarda en work/sesion.pkl; se borra para jugarla otra vez)

Las GIF van al ritmo del MSX (60 cuadros por segundo; se guarda uno de cada dos con su duracion doble).

Uso: imagenes.py <carpeta>
"""
import os
import sys
import zlib

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from cartucho_run import Cartucho, pulsa  # noqa: E402
import formatos as F  # noqa: E402
import piloto  # noqa: E402
import vdp  # noqa: E402

SPR = 0x1000                            # las formas de los sprites
PAT, COL = 0x2000, 0x0F80               # los patrones y colores de la partida
PAT_T, COL_T = 0x2800, 0x0FC0           # los de la presentacion


def guarda_doble(im1, sal, nombre, escala):
    from PIL import Image
    im1.save(os.path.join(sal, nombre + "_1x1.png"))
    im1.resize((im1.width * escala, im1.height * escala), Image.NEAREST).save(os.path.join(sal, nombre + ".png"))


def dibujo16(spr32, color, im, x, y):
    """Un sprite de 16x16 (32 bytes: arriba izquierda, abajo izquierda, arriba derecha, abajo derecha)."""
    px = im.load()
    for c in range(2):
        for f in range(16):
            b = spr32[16 * c + f]
            for k in range(8):
                if b & (0x80 >> k):
                    px[x + 8 * c + k, y + f] = vdp.PALETA[color]


def casilla(v, pat, col, c, px, x0, y0):
    co = v[col + (c >> 3)]
    for f in range(8):
        p = v[pat + 8 * c + f]
        for k in range(8):
            ci = co >> 4 if p & (0x80 >> k) else co & 15
            px[x0 + k, y0 + f] = vdp.PALETA[ci] if ci else (0, 0, 0)


def titulo(sal):
    g = Cartucho()
    g.arranca()
    g.cuadros(90)
    guarda_doble(vdp.imagen(bytes(g.vdp.vram), bytes(g.vdp.regs), escala=1), sal, "titulo", 2)


def mansiones(sal):
    from PIL import Image
    r = F.Rom()
    for n in range(1, 9):
        v = F.vram_juego(r)
        v[0x0F9E:0x0FA0] = bytes([0x40 if n & 1 else 0x80]) * 2      # el tejado (0x5C5C)
        v[0x0F90:0x0F94] = b"\xe1" * 4                                 # los objetos (0x5C71)
        mapa = F.mansion(n, r)
        im = Image.new("RGB", (64 * 8, 24 * 8), (0, 0, 0))
        px = im.load()
        for i, c in enumerate(mapa):
            casilla(v, PAT, COL, c, px, 8 * (i % 64), 8 * (i // 64))
        guarda_doble(im, sal, "mansion%d" % n, 2)


# (nombre, primera forma, cuantas, color): las cargas de pon_sprites 0x6A28, a la derecha y en espejo
SPRITES = [("Mappy", 0x00, 6, 5), ("Mappy", 0x18, 3, 5), ("Goro", 0x24, 7, 6), ("Goro", 0x40, 4, 6),
           ("gatos", 0x50, 6, 9), ("gatos", 0x6C, 3, 9), ("cara", 0x78, 1, 2), ("campana", 0x7C, 1, 0x0B)]


def sprites(sal):
    from PIL import Image
    r = F.Rom()
    v = F.vram_juego(r)
    im = Image.new("RGB", (11 * 18, 5 * 18), (0, 0, 0))
    filas = [[0, 1], [2, 3], [4, 5], [6, 7]]
    for y, fila in enumerate(filas):
        x = 0
        for k in fila:
            _, p0, n, col = SPRITES[k]
            for j in range(n):
                d = SPR + 8 * (p0 + 4 * j)
                dibujo16(v[d:d + 32], col, im, 18 * (x + j) + 1, 18 * y + 1)
            x += n
    dibujo16(r.m(0x6D38, 32), 9, im, 1, 18 * 4 + 1)                    # el gato tumbado, sin cargar
    guarda_doble(im, sal, "sprites", 3)


def caracteres(sal):
    from PIL import Image
    v = F.vram_juego(F.Rom())
    im = Image.new("RGB", (2 * 16 * 9 + 6, 16 * 9), (40, 40, 40))
    px = im.load()
    for j, (pat, col) in enumerate([(PAT_T, COL_T), (PAT, COL)]):
        for c in range(256):
            casilla(v, pat, col, c, px, j * (16 * 9 + 6) + 9 * (c % 16), 9 * (c // 16))
    guarda_doble(im, sal, "caracteres", 2)


# ---------------------------------------------------------------------------------------------------------
# La sesion jugada
# ---------------------------------------------------------------------------------------------------------

def sesion(tope=3000):
    """Desde la tecla de empezar hasta `tope` cuadros. Cada cuadro: el estado; uno de cada dos, la VRAM."""
    g = Cartucho()
    g.arranca()
    g.cuadros(200)
    pulsa(g, ["espacio"])
    g.cuadros(8)
    pulsa(g, [])

    def cada(g):
        m = g.mem
        e = {"cuadro": g.cuadro, "ronda": m[0xE044], "objetos": len(piloto.objetos(m)),
             "empujado": any(m[b] and m[b + 3] == 0x1C for b in [0xE720] + [0xE760 + 32 * k for k in range(6)])}
        if g.cuadro % 2 == 0:
            e["vram"] = zlib.compress(bytes(g.vdp.vram), 1)
            e["regs"] = bytes(g.vdp.regs[:8])
        return e

    hecho = []
    while len(hecho) < tope:
        hecho += piloto.jugar(g, 600, cada)
    print("sesion", len(hecho), "cuadros, ronda", hecho[-1]["ronda"], "vueltas", piloto.VUELTAS[0])
    return hecho


def gif_de(cuadros, desde, hasta, ruta):
    gif = vdp.Gif()
    for c in cuadros[max(0, desde):hasta + 1]:
        if "vram" in c:
            gif.pon(vdp.imagen(zlib.decompress(c["vram"]), c["regs"], escala=2), 2)
    gif.guarda(ruta)
    return len(gif)


def primero(cuadros, cond, desde=0):
    for i in range(max(0, desde), len(cuadros)):
        if cond(cuadros[i]):
            return i
    return None


def cortes(sal, cuadros):
    hechos = {"partida": gif_de(cuadros, 0, 1500, os.path.join(sal, "partida.gif"))}
    i = primero(cuadros, lambda e: e["empujado"])
    if i is not None:
        hechos["puerta"] = gif_de(cuadros, i - 90, i + 120, os.path.join(sal, "puerta.gif"))
    i = primero(cuadros, lambda e: e["objetos"] == 0 and e["ronda"] == 1)
    if i is not None:
        j = primero(cuadros, lambda e: e["ronda"] == 2, i) or i + 300
        hechos["ronda"] = gif_de(cuadros, i - 120, j + 240, os.path.join(sal, "ronda.gif"))
    return hechos


def main():
    sal = sys.argv[1]
    os.makedirs(sal, exist_ok=True)
    titulo(sal)
    mansiones(sal)
    sprites(sal)
    caracteres(sal)
    import pickle
    cache = os.path.join(AQUI, "..", "work", "sesion.pkl")
    if os.path.exists(cache):
        cuadros = pickle.load(open(cache, "rb"))
    else:
        cuadros = sesion()
        pickle.dump(cuadros, open(cache, "wb"))
    print(cortes(sal, cuadros))


if __name__ == "__main__":
    main()
