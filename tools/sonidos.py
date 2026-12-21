#!/usr/bin/env python3
"""Los sonidos del cartucho, sacados ejecutando su motor: 0x784F una vez por cuadro, como lo llama la
interrupcion (0x40BF), con la peticion puesta en 0xF000 + voz; lo que escribe al PSG (WRTPSG) va a
tools/psg_sintesis.py.

El motor (0x7817 lo pone a cero y deja R7 = 0xB8: tres tonos, sin ruido) recorre las 13 voces de 0x7A41 y da
los tres canales del PSG a las tres primeras que suenen. Una pieza acaba cuando ninguna de sus voces suena
(0xF100 + voz a 0). La partida pide su musica cada turno, asi que vuelve a empezar al acabar; aqui se oye una vez.

    vida_extra       voz 0
    aviso_prisa      voces 1, 2 y 3 (la 2 y la 3 son la misma)
    ronda_superada   voz 4
    atrapado         voz 5
    objeto           voz 6
    onda             voz 7 (en la partida se corta cuando la onda sale de la pantalla)
    musica           voces 8 y 9
    musica_prisa     voces 10 y 11: la misma melodia con la unidad 3 en vez de 4
    cama             voz 12

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)

MOTOR, PON = 0x784F, 0x7817
PIEZAS = [("vida_extra", [0]), ("aviso_prisa", [1, 2, 3]), ("ronda_superada", [4]), ("atrapado", [5]),
          ("objeto", [6]), ("onda", [7]), ("musica", [8, 9]), ("musica_prisa", [10, 11]), ("cama", [12])]
TOPE = 60 * 240


def captura(voces, tope=TOPE):
    """El motor por cuadros con las voces pedidas, hasta que ninguna suena: las escrituras al PSG de cada cuadro."""
    from cartucho_run import Cartucho
    g = Cartucho()
    escr = []
    base = g._bios

    def bios():
        if g.pc == 0x0093 and g.a < 14:
            escr.append((g.a, g.e))
        base()
    g._bios = bios
    g.llama(PON)
    escr.clear()
    for v in voces:
        g.mem[0xF000 + v] = 1
    out = []
    for c in range(tope):
        escr.clear()
        g.llama(MOTOR)
        out.append(list(escr))
        if c > 0 and not any(g.mem[0xF100 + v] for v in voces):
            escr.clear()
            g.llama(MOTOR)                   # el cuadro siguiente escribe la copia ya callada
            out.append(list(escr))
            break
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for nombre, voces in PIEZAS:
        cuadros = captura(voces)
        assert not ps.sonido_mudo(cuadros), nombre
        ruta = os.path.join(carpeta, nombre + ".mp3")
        ps.a_mp3(ps.sintetiza(cuadros, 60, {7: 0xB8}), ruta)
        print(ruta, len(cuadros), "cuadros", "%.1f s" % (len(cuadros) / 60))


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "docs/audio")
