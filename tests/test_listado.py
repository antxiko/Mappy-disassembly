"""Lo que se afirma del cartucho, comprobado contra sus bytes y su listado.

Con la ROM delante se lee ella; sin ella (un clon del repositorio), el binario que sale de reensamblar
el listado (`make verify` lo deja en work/mappy.bin, igual que la ROM byte a byte).
"""

import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM = os.path.join(RAIZ, "mappy.rom")
BIN = os.path.join(RAIZ, "work", "mappy.bin")
ASM = os.path.join(RAIZ, "src", "mappy.asm")
_D = {}


def lee():
    if "rom" not in _D:
        with open(ROM if os.path.exists(ROM) else BIN, "rb") as f:
            _D["rom"] = f.read()
    return _D["rom"]


def m(a, n=1):
    return lee()[a - 0x4000:a - 0x4000 + n]


def w(a):
    b = m(a, 2)
    return b[0] | b[1] << 8


def lineas():
    if "asm" not in _D:
        with open(ASM, encoding="utf-8") as f:
            _D["asm"] = f.read().splitlines()
    return _D["asm"]


def instrucciones():
    out = {}
    for ln in lineas():
        g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
        if g and not g.group(1).startswith("def"):
            out[int(g.group(2), 16)] = re.sub(r"\s+", " ", g.group(1)).strip()
    return out


def etiqueta(a):
    """El nombre de la etiqueta que el listado pone en la direccion a."""
    ls = lineas()
    for i, ln in enumerate(ls):
        if re.match(r"^\t\S.*;%04x\b" % a, ln):
            for j in range(i - 1, max(0, i - 4), -1):
                g = re.match(r"^(\w+):", ls[j])
                if g:
                    return g.group(1)
            return None


class Cartucho(unittest.TestCase):
    def test_cabecera(self):
        self.assertEqual(m(0x4000, 4), bytes([0x41, 0x42, 0x16, 0x40]))   # AB, INIT 0x4016
        self.assertEqual(m(0x4011, 5), b"MAPPY")
        self.assertEqual(len(lee()), 0x4000)

    def test_registros_del_vdp(self):
        # SCREEN 1: nombres 0x0C00, colores 0x0F80, patrones 0x2000, sprites 0x0F00 y 0x1000
        self.assertEqual(m(0x7797, 8), bytes([0x00, 0xC2, 0x03, 0x3E, 0x04, 0x1E, 0x02, 0x00]))

    def test_las_5_tareas_y_sus_dos_listas(self):
        self.assertEqual([w(0x40E4 + 2 * k) for k in range(5)], [0x409E, 0x72DC, 0x40F3, 0x5BFA, 0x5D34])
        self.assertEqual([w(0x408E + 2 * k) for k in range(5)], [0xEF00, 0xEF20, 0xEF40, 0xEF60, 0xFFFF])
        self.assertEqual([w(0x4098 + 2 * k) for k in range(3)], [0xEF00, 0xEF80, 0xFFFF])

    def test_los_rellenos_a_0xff(self):
        self.assertEqual(set(m(0x5F22, 0x6000 - 0x5F22)), {0xFF})
        self.assertEqual(set(m(0x7FD1, 0x8000 - 0x7FD1)), {0xFF})


class Partida(unittest.TestCase):
    def test_record_inicial_y_vidas_extra(self):
        ins = instrucciones()
        self.assertEqual(ins[0x7610], "ld hl,02000h")     # 20000 (BCD con un cero detras)
        self.assertEqual(ins[0x7636], "ld hl,02000h")     # la primera vida extra
        self.assertEqual(ins[0x7640], "ld hl,04000h")     # y cada 40000
        self.assertEqual(ins[0x7631], "ld a,01ah")        # 26 como mucho

    def test_la_puerta_que_cierra_prueba_un_8_que_no_llega(self):
        ins = instrucciones()
        self.assertEqual(ins[0x4D21], "ld (ix+007h),005h")
        self.assertEqual(ins[0x4DEE], "cp 008h")

    def test_stop_es_la_pausa(self):
        ins = instrucciones()
        self.assertEqual(ins[0x7381], "ld a,(0e02dh)")
        self.assertEqual(ins[0x7384], "bit 4,a")


class Muerto(unittest.TestCase):
    def test_nadie_llama_a_los_trozos_muertos(self):
        ins = instrucciones()
        for a in (0x40EE, 0x73F9, 0x74D2, 0x74E3, 0x7581):
            nombre = etiqueta(a)
            self.assertTrue(nombre, hex(a))
            usos = [d for d, i in ins.items() if re.search(r"\b%s\b" % nombre, i) and not (a <= d < a + 0x20)]
            self.assertEqual(usos, [], nombre)
            self.assertNotIn(bytes([a & 0xFF, a >> 8]), lee(), hex(a))

    def test_el_relleno_muerto_cuenta_con_inc_d(self):
        self.assertEqual(instrucciones()[0x7590], "inc d")


class Listado(unittest.TestCase):
    def test_comentado_al_menos_al_45(self):
        n = c = 0
        for ln in lineas():
            g = re.match(r"^\t(\S+).*;([0-9a-f]{4})(.*)$", ln)
            if g and not g.group(1).startswith("def"):
                n += 1
                c += ";" in g.group(3)
        self.assertGreaterEqual(c / n, 0.45)


if __name__ == "__main__":
    unittest.main()
