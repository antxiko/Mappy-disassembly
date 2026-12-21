"""tools/formatos.py lee la ROM sin ejecutarla; aqui se coteja con el cartucho ejecutado (tools/cartucho_run.py).
Va aparte del gate (tarda): python3 -m unittest tests.test_formatos"""

import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
from cartucho_run import Cartucho, pulsa  # noqa: E402

_C = {}


def arranque():
    """La VRAM cuando el arranque llega a 0x4049 (graficos, colores y sprites ya subidos)."""
    if "a" not in _C:
        g = Cartucho()
        g.arranca()
        while g.pc != 0x4049:
            g.paso()
        _C["a"] = bytes(g.vdp.vram)
    return _C["a"]


def mapa_de(ronda, pc=0x4191):
    """El mapa de 0xE880 cuando la ronda `ronda` acaba de ponerse (0x4191, antes de mover nada), forzando
    0xE044 en 0x416A; con pc = 0x41A9, despues del primer movimiento de todos."""
    g = Cartucho()
    g.arranca()
    hecho = []

    def mira(p):
        if p == 0x416A and not hecho:
            g.mem[0xE044] = ronda
            g.mem[0xE045] = int(str(ronda), 16)
        if p == pc and not hecho:
            hecho.append(bytes(g.mem[0xE880:0xEE80]))
    g.vigila = mira
    while not hecho and g.cuadro < 400:
        pulsa(g, ["espacio"] if 100 <= g.cuadro < 106 else [])
        g.un_cuadro()
    return hecho[0]


ZONAS = [(0x0F80, 0x0FD5), (0x1000, 0x1400), (0x2000, 0x2800), (0x2800, 0x2E00)]


class Graficos(unittest.TestCase):
    def test_vram_igual_que_el_cartucho(self):
        v, e = F.vram_juego(), arranque()
        for a, b in ZONAS:
            self.assertEqual(bytes(v[a:b]), e[a:b], hex(a))

    def test_el_sprite_de_0x6d38_no_se_carga(self):
        s = F.Rom().m(0x6D38, 32)
        e = arranque()
        self.assertGreater(sum(1 for x in s if x), 10)
        self.assertNotIn(s, e[0x1000:0x1800])
        cargas = [(o, o + n) for o, _, n in F.CARGAS_JUEGO] + [(o, o + 32 * n) for o, _, n in F.ESPEJOS]
        self.assertFalse(any(a < 0x6D58 and b > 0x6D38 for a, b in cargas))


class Mansion(unittest.TestCase):
    def test_las_8_rondas_iguales_que_el_cartucho(self):
        for r in range(1, 9):
            self.assertEqual(bytes(F.mansion(r)), mapa_de(r), "ronda %d" % r)


    def test_la_tecla_de_empezar_abre_la_primera_puerta(self):
        # 0x4113 sale con 0xE70D aun marcado y, sin ceder, 0x4194 mueve a Mappy: la pulsacion le vale
        # para abrir la puerta que tiene delante (0xED9B, a su izquierda) antes de que empiece la ronda
        antes, despues = mapa_de(1), mapa_de(1, 0x41A9)
        dif = [0xE880 + i for i in range(len(antes)) if antes[i] != despues[i]]
        self.assertEqual(dif, [0xED5A, 0xED5B, 0xED9A, 0xED9B, 0xEDDA, 0xEDDB])


class Datos(unittest.TestCase):
    def test_textos(self):
        t = {a: s for a, s, _, _ in F.textos()}
        self.assertEqual(t[0x431E], " GAME OVER ")
        self.assertEqual(t[0x445B], "PUSH SPACE KEY")
        self.assertEqual(t[0x4427], "HI-SCORE")
        self.assertEqual(t[0x4430], "(c) 1983 1984 NAMCO LTD.")
        self.assertEqual(t[0x73E0], "CHAMPION")

    def test_puntos(self):
        onda, objetos = F.puntos()
        self.assertEqual(onda, [0, 400, 800, 1200, 1600, 2000, 3000, 4000, 5000, 6000])
        self.assertEqual(objetos, [200, 300, 400, 500])

    def test_la_musica_de_la_prisa_salta_a_la_normal(self):
        v = {i: (a, o) for i, a, o in F.voces()}
        self.assertEqual(v[10][1], [("unidad", 3), ("salta", 0x7BC5)])
        self.assertEqual(v[11][1], [("unidad", 3), ("salta", 0x7DE8)])
        self.assertEqual(v[8][1][0], ("unidad", 4))
        self.assertEqual(v[8][0] + 2, 0x7BC5)
        self.assertEqual(v[2][0], v[3][0])           # las voces 2 y 3, el mismo puntero


if __name__ == "__main__":
    unittest.main()
