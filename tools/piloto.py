#!/usr/bin/env python3
"""El jugador de las GIF, con las reglas del listado (nada de tantear):

  choca_mappy 0x4AE0   Goro y los gatos solo atrapan andando (estado 2) y con Mappy andando (2); el gato verde
                       de 0xE740, siempre; en la cama, saltando o cayendo Mappy no se toca (empujado por una
                       puerta, 0x1E, el gato rebota)
  pon_dificultad 0x5DB4  Mappy anda a 0x200 (2 pixeles por turno); los gatos de la ronda 1, a 0x180 o menos
                       (0x5E2C, 4 menos cada uno), Goro 0x40 mas (0x5E00); cada uno la lleva en +0x1E
  rebota_paso 0x5848   subiendo, un techo encima (casilla 2 o 0x90-0xCB) lo hace caer: no todos los pisos se
                       alcanzan desde cada cama
  mueve_gato 0x49D5    en el suelo, el gato va hacia la X de Mappy; en la cama sube hasta su altura y sale hacia el
  rebota_paso 0x583F   subiendo en la cama, al pasar por la altura de un piso (Y con los bits 2-4 a cero, 0x5882)
                       sale hacia el lado pulsado (0x589D): se pulsa solo entre el piso de debajo y el elegido
  sale_der 0x58DA      al salir de la cama, en el paso 4 del salto, una pared, una puerta o el borde (X 0x1A0 a
  sale_izq 0x595E      la derecha, 0x10 a la izquierda) lo devuelven a la cama
  cae_paso 0x5800      la cuarta caida en la misma cama sin pisar un piso la rompe (+6 de la cama = 3: la ultima)
  anda_delante 0x5660  las casillas 0x60-0x63 a la altura Y + 4 cortan el paso (puertas cerradas)
  mappy_puerta 0x44F6  el espacio mueve la primera puerta hacia donde mira: el piloto abre la que le corta el paso
  puerta_golpe 0x4D5F  la puerta que se mueve empuja al que ande en su piso entre la bisagra y 0x18 a la derecha:
                       con un gato ahi, espacio
  anda_sin_suelo 0x564C  andando hacia el hueco de una cama, Mappy salta solo a ella

Lo que mira en la RAM:
  Mappy          el bloque 0xE700 (+3 estado, +5 Y, +7/+8 X)
  los gatos      Goro 0xE720, el verde 0xE740 y los bloques 0xE760-0xE800 (+0 activo, +3 estado, +5 Y,
                 +7/+8 X, +0x1E/+0x1F velocidad)
  los objetos    la lista de 0xE200 (16 bytes cada uno: +0 activo, +1 clase, +2/+3 casilla del mapa)
  las camas      la lista de 0xE400 (16 bytes: +0 = 1, +2/+3 casilla de la izquierda, +6 lo gastada)
  atrapado       la forma de Mappy (+1) a 0x14 (atrapado, 0x42A2; 0xE03B se borra en el mismo cuadro), o
                 cayendo (0x0E) por debajo de 0xB0: la cama rota (mappy_al_fondo, 0x456A)

Los pisos estan en Y = 0x20, 0x40 ... 0xA0; un objeto de la fila r, en el piso 8 r. En la cama de la casilla c,
Mappy tiene X = 8 c + 8; los pisos a sus lados acaban en 8 c - 16 y 8 c + 32.

jugar() lleva la partida; si aun asi atrapan a Mappy, vuelve a una foto anterior (VUELTAS las cuenta).
"""
import copy
import random

MAPA = 0xE880
VUELTAS = [0]
PISOS = (0x20, 0x40, 0x60, 0x80, 0xA0)


def mappy(m):
    return m[0xE703], m[0xE705], m[0xE707] | m[0xE708] << 8


def gatos(m, piso=None, mx=None):
    """Los que pueden atrapar (choca_mappy 0x4AE0): Goro (0xE720) y los gatos (0xE760-0xE800) andando (estado 2);
    el de 0xE740 en cualquier estado. (Y, X, su velocidad / la de Mappy), velocidades de +0x1E (0x5DB4/0x5E00).
    Con `piso`, los que van en una cama (estados 0x0C-0x1A) cuentan como si estuvieran en ese piso: mueve_gato
    (0x49D5) los saca a la altura de Mappy; con `mx`, solo si llegan a esa altura antes que Mappy a su cama."""
    vm = m[0xE71E] | m[0xE71F] << 8 or 0x200
    out = []
    for b in [0xE720, 0xE740] + [0xE760 + 32 * k for k in range(6)]:
        if not m[b]:
            continue
        v = m[b + 0x1E] | m[b + 0x1F] << 8
        y = m[b + 5]
        if piso is not None and 0x0C <= m[b + 3] <= 0x1A and b != 0xE740:
            gx = m[b + 7] | m[b + 8] << 8                  # en una cama: sale a la altura de Mappy (0x49D5),
            if mx is not None:                             # si llega antes que Mappy a su X (los dos a
                sube = m[b + 3] in (0x10, 0x12) and y >= piso  # 1 pixel por cuadro: 0x200 y 0x180 + 0x80)
                yc = max([c[2] for c in camas(m) if abs(c[0] - gx) < 8 and c[2] >= y - 4] or [0xB0])
                eta = y - piso if sube else (yc - y) + (yc - piso)
                if eta > abs(gx - mx) + 16:
                    continue
            y = piso
        elif not (b == 0xE740 or m[b + 3] == 2):
            continue
        out.append((y, m[b + 7] | m[b + 8] << 8, v / vm))
    return out


def techo(c):
    return c == 2 or 0x90 <= c < 0xCC


def alcanza(m, mx, piso, ycama=0xA8):
    """rebota_paso 0x5848: subiendo, la casilla (Y, X + 8) con un techo lo hace caer; se llega al piso si de la
    fila del piso a la de la cama no hay techo en esa columna."""
    col = (mx + 8) // 8
    return piso < ycama and all(not techo(m[MAPA + 64 * f + col]) for f in range(piso // 8, ycama // 8))


def objetos(m):
    out = []
    for k in range(8):
        b = 0xE200 + 16 * k
        if m[b]:
            d = (m[b + 2] | m[b + 3] << 8) - MAPA
            out.append((8 * (d // 64), 8 * (d % 64)))
    return out


def camas(m):
    """(X de Mappy en ella, lo gastada, su Y) de cada cama."""
    out = []
    for k in range(8):
        b = 0xE400 + 16 * k
        if m[b] == 1:
            d = (m[b + 2] | m[b + 3] << 8) - MAPA
            out.append((8 * (d % 64) + 8, m[b + 6], 8 * (d // 64)))
    return out


def cama_de(m, mx, my):
    """La cama en la que bota Mappy: en su X, la primera por debajo de el."""
    cs = [c for c in camas(m) if abs(c[0] - mx) < 8 and c[2] >= my - 4] or camas(m)
    return min(cs, key=lambda c: (abs(c[0] - mx), c[2]))


def sale_bien(m, mx, piso, lado):
    """sale_der 0x58DA / sale_izq 0x595E: en el paso 4 del salto (tabla 0x577B: ha subido 5 y avanzado 8), si
    delante hay pared (6 a la derecha en Y + 8, X + 0x16; 5 a la izquierda en Y + 8, X - 6), una puerta (0x60-0x63)
    o el borde (X 0x1A0 / 0x10), vuelve a la cama."""
    fila = MAPA + 64 * ((piso - 5 + 8) // 8)
    if lado == "der":
        x = mx + 8
        if x >= 0x1A0:
            return False
        c = m[fila + (x + 0x16) // 8]
        return c != 6 and not 0x60 <= c <= 0x63
    x = mx - 8
    if x < 0x10:
        return False
    c = m[fila + (x - 6) // 8]
    return c != 5 and not 0x60 <= c <= 0x63


def puerta_entre(m, y, x0, x1):
    fila = (y + 4) // 8
    a, b = sorted((x0, x1))
    return any(0x60 <= m[MAPA + 64 * fila + c] <= 0x63 for c in range(a // 8, b // 8 + 2))


def puerta_delante(m, mx, my, lado):
    """anda_delante 0x5660: la casilla de delante (Y + 4; X + 0x10 a la derecha, X a la izquierda) es una puerta
    cerrada (0x60-0x63)."""
    x = mx + 0x10 if lado == "der" else mx
    return 0x60 <= m[MAPA + 64 * ((my + 4) // 8) + x // 8] <= 0x63


def puerta_vista(m, mx, my, izq):
    """mappy_puerta 0x44F6: desde la casilla (Y + 4, X + 8) hacia donde mira, hasta el borde de la pantalla
    (0xE067/0xE068), la primera casilla 0x60-0x65; su puerta en la lista de 0xE300 (o None)."""
    d = MAPA + 64 * ((my + 4) // 8) + (mx + 8) // 8
    col = (mx + 8) // 8 % 64
    cols = range(col, m[0xE068] - 1, -1) if izq else range(col, m[0xE067] + 1)
    for c in cols:
        a = d - col + c
        if 0x60 <= m[a] <= 0x65:
            for k in range(m[0xE054]):
                b = 0xE300 + 16 * k
                if m[b + 2] | m[b + 3] << 8 == a:
                    return b
            return None
    return None


def golpea(m, mx, my, izq):
    """puerta_golpe 0x4D5F: la puerta que se mueve empuja al que ande en su piso (+8) entre la bisagra (+9/+0A)
    y 0x18 a su derecha. Hay golpe si la puerta que Mappy veria esta quieta (+7 = 0), con un gato andando en esa
    franja y Mappy fuera de ella."""
    b = puerta_vista(m, mx, my, izq)
    if b is None or m[b + 7]:
        return False
    bis = m[b + 9] | m[b + 10] << 8
    if 0 <= mx - bis < 0x18:
        return False
    return any(0 <= gx - bis < 0x18 for gy, gx, r in gatos(m) if gy == m[b + 8])


def perdido(m):
    return m[0xE701] == 0x14 or m[0xE03B] != 0 or (m[0xE703] == 0x0E and m[0xE705] >= 0xB0)


class Piloto:
    """En la cama elige piso y lado: el de un objeto del tramo de piso junto a la cama (sin otra cama ni puerta en
    medio) si ningun gato andando puede cortarle el paso: ninguno en el tramo, y los de mas alla del objeto a mas
    de 0,75 veces el tramo + 16 (llegan a 1,5 por turno mientras Mappy va a 2). Sin piso seguro sigue botando;
    con la cama en la ultima (+6 = 3), sale al piso con el gato mas lejos. En el suelo: al objeto; cogido (o con
    un gato delante), a la cama mas cerca sin gato en medio, y al hueco salta solo."""

    def __init__(self, semilla=0):
        self.rnd = random.Random(semilla)
        self.piso = None
        self.lado = None
        self.toque = 0
        self.huye = None
        self.motivo = ""
        self.azar = 0.0                                    # tras volver atras, decisiones con azar

    def tramo_seguro(self, m, y, xa, xb):
        """Mappy va de xa a xb por el piso y: ningun gato andando lo corta."""
        L = abs(xb - xa)
        d = 1 if xb >= xa else -1
        for gy, gx, r in gatos(m, y, xa):
            if abs(gy - y) >= 8:
                continue
            delante = (gx - xa) * d
            if delante < -8 and r < 1:
                continue                                   # detras y mas lento: no alcanza
            if delante <= L + 8 or delante - L < r * L + 16:
                return False
        return True

    def elige(self, m, cx, my, ycama=0xA8):
        obj = objetos(m)
        cs = sorted(c[0] for c in camas(m))
        opciones = []
        for oy, ox in obj:
            if (oy >= my + 8 and my < 0xA0) or not alcanza(m, cx, oy, ycama):
                continue                                   # ya por debajo, o con un techo en medio
            d = 1 if ox > cx else -1
            otra = [x for x in cs if (x - cx) * d > 0 and (ox - x) * d > 0]
            if otra:
                continue                                   # hay otra cama en medio: desde aquella
            borde = cx + 24 * d
            if sale_bien(m, cx, oy, "der" if d > 0 else "izq") and self.tramo_seguro(m, oy, borde, ox):
                opciones.append((abs(ox - cx), oy, "der" if d > 0 else "izq"))
        if opciones and self.azar and self.rnd.random() < self.azar:
            return None                                    # otro bote
        if opciones:
            _, y, lado = self.rnd.choice(opciones) if self.azar else min(opciones)
            return y, lado
        return None

    def teclas(self, m):
        if perdido(m):
            return []
        st, my, mx = mappy(m)
        if st in (0x10, 0x12):                             # en la cama, subiendo
            cama = cama_de(m, mx, my)
            if self.piso is None or not (self.piso < my + 4):
                e = self.elige(m, cama[0], my, cama[2])
                if e is None and cama[1] >= 3:             # la ultima caida: salir como sea
                    salidas = [(y, l) for y in PISOS for l in ("izq", "der")
                               if y <= my and alcanza(m, mx, y, cama[2]) and sale_bien(m, mx, y, l)] or [(max(PISOS), "izq")]

                    def lejos(s):
                        d = 1 if s[1] == "der" else -1
                        return min([(gx - mx) * d for gy, gx, r in gatos(m, s[0])
                                    if abs(gy - s[0]) < 8 and (gx - mx) * d > 0] or [999])
                    y, lado = max(salidas, key=lejos)
                    e = (y, lado)
                self.piso, self.lado = e if e else (None, None)
            if self.piso is not None and self.piso <= my < self.piso + 0x1C:
                return [self.lado]
            return []
        self.piso = None
        if st != 2:
            self.huye = None
            return []
        obj = [(oy, ox) for oy, ox in objetos(m) if abs(oy - my) < 4]
        cs = sorted(c[0] for c in camas(m))
        meta = None
        if obj:
            oy, ox = min(obj, key=lambda o: abs(o[1] - mx))
            entre = [x for x in cs if min(ox, mx) < x < max(ox, mx)]
            if not entre and self.tramo_seguro(m, my, mx, ox):
                meta = ox
                self.motivo = "objeto"
        if meta is None and cs:
            seguras = [x for x in cs if self.tramo_seguro(m, my, mx, x)]
            if seguras:
                meta = min(seguras, key=lambda x: abs(x - mx))
                self.motivo = "cama segura"
        if meta is None:                                   # nada seguro: lejos del gato mas cerca del piso,
            cerca = [gx for gy, gx, r in gatos(m, my, mx) if abs(gy - my) < 8]  # o hacia el que tenga una puerta
            self.motivo = "sigue huyendo"
            if cerca and self.huye:                        # en medio, para darle con ella;
                return self.anda(m, mx, my, self.huye)     # elegido el lado, no se cambia
            if cerca and self.azar:
                self.huye = self.rnd.choice(["izq", "der"])
                return self.anda(m, mx, my, self.huye)
            if cerca:
                for gx in sorted(cerca, key=lambda x: abs(x - mx)):
                    b = puerta_vista(m, mx, my, gx < mx)
                    if b is not None:
                        bis = m[b + 9] | m[b + 10] << 8
                        if (mx + 8 < bis and bis + 0x18 <= gx + 8) if gx > mx else (gx < bis and bis + 0x18 < mx):
                            self.huye = "izq" if gx < mx else "der"
                            self.motivo = "a la puerta"
                            return self.anda(m, mx, my, self.huye)
                g = min(cerca, key=lambda x: abs(x - mx))
                self.huye = "izq" if g > mx else "der"
                self.motivo = "huye"
                return self.anda(m, mx, my, self.huye)
            if cs:
                meta = min(cs, key=lambda x: abs(x - mx))
                self.motivo = "cama cerca"
        if meta is None:
            return []
        self.huye = None
        lado = "der" if meta > mx + 1 else "izq" if meta < mx - 1 else None
        return self.anda(m, mx, my, lado)

    def anda(self, m, mx, my, lado):
        """Con una puerta cerrada delante, el espacio la abre (mappy_puerta 0x44F6). El teclado se lee en los
        cuadros pares (tarea1 0x72DC) y una pulsacion nueva pide dos lecturas seguidas pulsada tras una suelta
        (0x731F): seis cuadros pulsado y cuatro suelto."""
        self.toque = (self.toque + 1) % 10
        izq = m[0xE710] != 0
        if golpea(m, mx, my, izq) and self.toque < 6:
            return ([lado] if lado else []) + ["espacio"]
        if lado is None:
            return []
        if puerta_delante(m, mx, my, lado) and self.toque < 6:
            return [lado, "espacio"]
        return [lado]


def jugar(g, cuadros, cada, piloto=None, sin_perdidas=True, atras=180):
    """Juega `cuadros` cuadros llamando a cada(g) en cada uno; si atrapan a Mappy, vuelve atras y prueba otra cosa."""
    from cartucho_run import pulsa
    p = piloto or Piloto()
    fotos = []
    hecho = []
    n = 0
    intentos = 0
    while n < cuadros:
        if n % 60 == 0:
            fotos.append((n, copy.deepcopy(g), copy.deepcopy(p), len(hecho)))
            fotos = fotos[-8:]
        pulsa(g, p.teclas(g.mem))
        g.un_cuadro()
        hecho.append(cada(g))
        n += 1
        if sin_perdidas and perdido(g.mem) and intentos < 60:
            intentos += 1
            VUELTAS[0] += 1
            k = max(0, len(fotos) - 1 - atras // 60)
            n, g2, p2, h = fotos[k]
            g.__dict__.update(copy.deepcopy(g2).__dict__)
            p = copy.deepcopy(p2)
            p.rnd.seed(intentos * 7919)
            p.azar = 0.35
            del hecho[h:]
            fotos = fotos[:k + 1]
    return hecho
