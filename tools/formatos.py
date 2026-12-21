#!/usr/bin/env python3
"""Los datos del cartucho leidos de la ROM sin ejecutarla, tal como los usa el codigo.

    vram_juego()      los patrones, colores y sprites que dejan 0x62DB, 0x63C3 y 0x6A28 (con los espejos
                      de 0x6A89), y las letras del titulo de 0x6239/0x62B9
    mansion(ronda)    el mapa de 64 x 24 casillas de 0xE880 al empezar una ronda: la mansion de 0x6D98
                      (0x5C5C), los objetos de 0x523F (0x5202), las puertas de 0x7198 (0x4CCA), las camas
                      de 0x7278 (0x5488) y las trampillas de 0x61C1 (0x6191)
    textos()          los textos de la ROM, con lo que significa cada patron
    voces()           las 13 voces del sonido: notas, unidad y envolvente

tests/test_formatos.py coteja vram_juego() y mansion() con el cartucho ejecutado.
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class Rom:
    def __init__(self, ruta=None):
        if ruta is None:
            ruta = os.path.join(RAIZ, "mappy.rom")
            if not os.path.exists(ruta):
                ruta = os.path.join(RAIZ, "work", "mappy.bin")
        self.b = open(ruta, "rb").read()

    def m(self, a, n=1):
        return self.b[a - 0x4000:a - 0x4000 + n]

    def u8(self, a):
        return self.b[a - 0x4000]

    def w(self, a):
        return self.b[a - 0x4000] | self.b[a - 0x3FFF] << 8


def espejo16(b):
    """16 bytes con los bits al reves (0x6AC6)."""
    return bytes(int("{:08b}".format(x)[::-1], 2) for x in b)


def sprite_espejo(s):
    """Un sprite de 16x16 en espejo (0x6A89): cada mitad de 16 bytes da la vuelta y cambia de lado."""
    return espejo16(s[16:32]) + espejo16(s[0:16])


# Las cargas de 0x6239-0x63CF y 0x6A28: (origen, destino en la VRAM, bytes) y las de espejo.
CARGAS_JUEGO = [(0x63F0, 0x2000, 0x38), (0x6428, 0x2040, 0x18), (0x6540, 0x2300, 0xB0),
                (0x65F0, 0x2400, 0x20), (0x6610, 0x2440, 0x20), (0x6630, 0x2480, 0x20),
                (0x6650, 0x24C0, 0x20), (0x64C0, 0x2500, 0x60), (0x64C0, 0x2580, 0x60),
                (0x64C0, 0x2600, 0x60), (0x64C0, 0x2680, 0x60), (0x6520, 0x2700, 0x20),
                (0x6670, 0x2740, 0x20), (0x6440, 0x2780, 0x80), (0x6690, 0x2100, 0x08),
                (0x66D8, 0x2180, 0x158),
                (0x6690, 0x2800, 0x08), (0x6760, 0x2808, 0xD8), (0x6690, 0x2900, 0x08),
                (0x66D8, 0x2980, 0x158), (0x6830, 0x2B00, 0x1F8), (0x6698, 0x2D00, 0x40),
                (0x62C6, 0x0FC0, 0x15), (0x63D0, 0x0F80, 0x20),
                (0x6AD8, 0x1000, 0xC0), (0x6B98, 0x1120, 0xE0), (0x6C78, 0x1280, 0xC0),
                (0x6D58, 0x13C0, 0x20), (0x6D78, 0x13E0, 0x20)]
ESPEJOS = [(0x6AD8, 0x10C0, 3), (0x6B98, 0x1200, 4), (0x6C78, 0x1360, 3)]
HISCORE = [(0x2140, 0x62A9), (0x2940, 0x62A9)]


def vram_juego(rom=None):
    rom = rom or Rom()
    v = bytearray(0x4000)
    for o, d, n in CARGAS_JUEGO:
        v[d:d + n] = rom.m(o, n)
    for d0, t in HISCORE:
        for k in range(8):
            v[d0 + 8 * k:d0 + 8 * k + 8] = rom.m(rom.w(t + 2 * k), 8)
    for o, d, n in ESPEJOS:
        for k in range(n):
            v[d + 32 * k:d + 32 * k + 32] = sprite_espejo(rom.m(o + 32 * k, 32))
    return v


def _nibbles(rom, p, base):
    fila = []
    for k in range(28):
        x = rom.u8(p + k)
        fila += [base + (x >> 4), base + (x & 15)]
    return fila + [0] * 8


def mansion(ronda, rom=None, quedan=0xFF):
    """El mapa de 0xE880 (64 x 24) al empezar la ronda (1, 2, ...), con todo puesto como en 0x416A.
    `quedan`: los bits de 0xE04D-0xE050 (todo a 1 al empezar una ronda)."""
    rom = rom or Rom()
    r8 = (ronda - 1) & 7
    p = rom.w(0x6D98 + 2 * r8)
    filas = [[0] * 64, [0] * 64]
    for _ in range(4):
        filas.append(_nibbles(rom, p, 0xF0))
        p += 28
    pared = [5] + [0] * 54 + [6] + [0] * 8
    for _ in range(4):
        filas.append(_nibbles(rom, p, 0))
        p += 28
        filas += [list(pared) for _ in range(3)]
    filas.append(_nibbles(rom, p, 0))
    filas.append(_nibbles(rom, p, 0))
    mapa = bytearray(sum(filas, []))
    assert len(mapa) == 64 * 24

    def pon(dir_, v):
        mapa[dir_ - 0xE880] = v
    # los objetos robados (0x51A5 / 0x5202)
    a = 0x523F
    k = 0
    while rom.u8(a) != 0xFF:
        clase, cas = rom.u8(a), rom.w(a + 1)
        if quedan >> k & 1:
            d = rom.m(0x5258 + 4 * clase, 4)
            pon(cas, d[0])
            pon(cas + 1, d[1])
            pon(cas + 0x40, d[2])
            pon(cas + 0x41, d[3])
        a += 3
        k += 1
    # las puertas (0x4C4C / 0x4CCA)
    a = rom.w(0x7198 + 2 * r8)
    k = 0
    while rom.u8(a) != 0xFF:
        micro = rom.u8(a) if quedan >> k & 1 else 0
        sentido, cas = rom.u8(a + 1), rom.w(a + 2)
        if micro:
            tabla = 0x4E9C if sentido == 0 else 0x4EA5
        else:
            tabla = 0x4EAE if sentido == 0 else 0x4ED2
        de = cas - (0x40 if sentido == 0 else 0x42)
        for f in range(3):
            for c in range(3):
                pon(de + 0x40 * f + c, rom.u8(tabla + 3 * f + c))
        a += 4
        k += 1
    # las camas elasticas (0x542A / 0x5488)
    a = rom.w(0x7278 + 2 * r8)
    while rom.w(a) != 0xFFFF:
        cas = rom.w(a)
        for c in range(4):
            pon(cas + c, 0xA0 + c)
        a += 2
    # las trampillas (0x6145 / 0x6191), en las rondas 7-8 de cada 8
    if r8 & 6 == 6:
        for k, t in enumerate((0x61C1, 0x61C5)):
            if quedan >> k & 1:
                cas = rom.w(t + (0 if ronda & 1 else 2))
                pon(cas, 8 + k)
                pon(cas + 1, 8 + k)
    return mapa


# Lo que es cada patron en los textos (para leerlos): letras y cifras en ASCII, y los propios.
PROPIOS = {0x3A: "00", 0x3C: "x", 0x3E: ".", 0x3F: "10", 0x40: "(c)", 0x5B: "!", 0xFF: ""}


def letra(b, titulo=False):
    if titulo and 0x01 <= b <= 0x1A:
        return chr(0x40 + b)
    if 0x28 <= b <= 0x2F:
        return "HI-SCORE"[b - 0x28]
    if b in PROPIOS:
        return PROPIOS[b]
    if 0x20 <= b <= 0x5A:
        return chr(b)
    return "[%02X]" % b


def texto(rom, a, titulo=False):
    out = []
    while rom.u8(a) != 0xFF:
        out.append(letra(rom.u8(a), titulo))
        a += 1
    return "".join(out), a + 1


# (direccion, donde se pinta, para que) de cada texto terminado en 0xFF
TEXTOS = [(0x431E, "0x4302", "fin de partida"), (0x432A, "0x4302", "linea en blanco"),
          (0x4427, "0x435A/0x765A", "cabecera"), (0x4430, "0x4402", "copyright"),
          (0x4447, "0x4402", "derechos"), (0x445B, "0x4402", "titulo"),
          (0x73D4, "0x7397", "parpadeo"), (0x73E0, "0x7397", "puntuacion maxima"),
          (0x75D8, "0x759A", "vidas"), (0x75DC, "0x759A", "ronda")]


def textos(rom=None):
    rom = rom or Rom()
    return [(a, texto(rom, a, titulo=(a == 0x445B))[0], quien, que) for a, quien, que in TEXTOS]


def carteles(rom=None):
    """Los carteles de puntos: los de la onda (0x517D) y los de los objetos (0x5379, 0x5381)."""
    rom = rom or Rom()
    onda = ["".join(letra(x) for x in rom.m(0x517D + 4 * k, 3)) for k in range(10)]
    objetos = ["".join(letra(x) for x in rom.m(0x5379 + 2 * k, 2)) for k in range(4)]
    racha = ["".join(letra(x) for x in rom.m(0x5381 + 2 * k, 2)) for k in range(5)]
    return onda, objetos, racha


def puntos(rom=None):
    """Los puntos de la onda (0x50A5) y de los objetos (0x5371), en puntos (BCD en decenas)."""
    rom = rom or Rom()
    bcd = lambda v: int("%x" % v) * 10
    return ([bcd(rom.w(0x50A5 + 2 * k)) for k in range(10)],
            [bcd(rom.w(0x5371 + 2 * k)) for k in range(4)])


NOMBRES_VOCES = ["vida extra", "aviso de prisa (sirena)", "aviso de prisa", "aviso de prisa",
                 "ronda superada", "Mappy atrapado", "objeto cogido", "la onda",
                 "musica de la partida 1", "musica de la partida 2", "musica de la prisa 1",
                 "musica de la prisa 2", "cama elastica"]


def voces(rom=None):
    """Cada voz recorrida como la lee 0x7909: [(orden, valor)], hasta 0xFF o un salto (0xFC)."""
    rom = rom or Rom()
    out = []
    for i in range(13):
        a = rom.w(0x7A41 + 2 * i)
        ord_ = []
        while True:
            c = rom.u8(a)
            if c == 0xFF:
                ord_.append(("fin", None))
                break
            if c == 0xFE:
                ord_.append(("unidad", rom.u8(a + 1)))
                a += 2
            elif c == 0xFD:
                ord_.append(("envolvente", rom.w(a + 1)))
                a += 3
            elif c == 0xFC:
                ord_.append(("salta", rom.w(a + 1)))
                break
            elif c & 0xFC == 0xEC:
                ord_.append(("silencio", (c & 3) + 1))
                a += 1
            else:
                ord_.append(("nota", (c >> 2, (c & 3) + 1)))
                a += 1
        out.append((i, rom.w(0x7A41 + 2 * i), ord_))
    return out


def traducciones():
    """{direccion: (original, castellano, ingles)} de tools/traducciones.tsv."""
    out = {}
    with open(os.path.join(RAIZ, "tools", "traducciones.tsv"), encoding="utf-8") as f:
        for ln in f.read().splitlines():
            if ln and not ln.startswith("#"):
                a, o, es, en = ln.split("\t")
                out[int(a, 16)] = (o, es, en)
    return out
