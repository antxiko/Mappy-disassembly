# La mansión

La mansión de cada ronda es un mapa de 64 x 24 casillas en 0xE880, el doble de ancho que la pantalla. La
pantalla enseña una ventana de 28 x 22 casillas que se corre con Mappy (`pinta_ventana`, 0x5D46): la tarea 4 la
repinta en los cuadros impares.

Las imágenes no son capturas: `formatos.mansion()` monta el mapa como lo hace `ronda` (0x416A) y lo pinta con
los patrones y colores de `formatos.vram_juego()`. `tests/test_formatos.py` compara las ocho rondas con la RAM
del cartucho en marcha (0 bytes distintos), y los colores, con la VRAM en partida (0 distintos). Pinchando en
cada una se ve a tamaño real.

## Cómo se guarda

Hay cuatro mansiones (0x6D98), una por cada dos rondas, de 252 bytes: 9 filas de 28 bytes, cada byte dos
casillas, una en cada medio byte (`fila_suelo`, 0x5D06). Las 4 primeras son el tejado (patrones 0xF0 + el
medio byte) y las 5 siguientes, los suelos. Entre dos suelos, `fila_pared` (0x5D1D) pone tres filas con la
pared 5 a la izquierda, la 6 a la derecha y nada en medio. Las 8 últimas columnas quedan a cero.

Encima de eso, cada ronda pone lo suyo:

- los 8 objetos robados (0x523F), cada uno un dibujo de 2 x 2 casillas (0x5258);
- las puertas (0x7198), cada una de 3 x 3 casillas (0x4E9C), y cuáles son de microondas;
- las camas elásticas (0x7278), de 4 casillas;
- en las rondas 7-8, dos trampillas en el suelo (0x61C1);
- en las rondas 5-6, dos campanas en el tejado (`pon_campanas`, 0x6000). Son sprites, no casillas: no salen en
  el mapa.

El tejado es azul en las rondas impares y rojo en las pares (`pon_mansion`, 0x5C5C).

| ronda | mansión | puertas | de microondas | camas | trampillas |
|---|---|---|---|---|---|
| 1 | 0x6DA8 | 6 | 3 | 4 | 0 |
| 2 | 0x6DA8 | 8 | 3 | 6 | 0 |
| 3 | 0x6EA4 | 6 | 3 | 6 | 0 |
| 4 | 0x6EA4 | 6 | 3 | 6 | 0 |
| 5 | 0x6FA0 | 6 | 3 | 5 | 0 |
| 6 | 0x6FA0 | 4 | 2 | 5 | 0 |
| 7 | 0x709C | 7 | 3 | 7 | 2 |
| 8 | 0x709C | 7 | 3 | 8 | 2 |

Después de la ronda 8 vuelven a empezar las mansiones; lo que sigue subiendo es la dificultad (velocidades
y plazos, `pon_dificultad`, 0x5D95), que de la ronda 17 en adelante repite las 8 últimas filas de sus tablas.

## Las ocho rondas

**Ronda 1**

[![La ronda 1](../imagenes/mansion1.png)](../imagenes/mansion1_1x1.png)

**Ronda 2**

[![La ronda 2](../imagenes/mansion2.png)](../imagenes/mansion2_1x1.png)

**Ronda 3**

[![La ronda 3](../imagenes/mansion3.png)](../imagenes/mansion3_1x1.png)

**Ronda 4**

[![La ronda 4](../imagenes/mansion4.png)](../imagenes/mansion4_1x1.png)

**Ronda 5**

[![La ronda 5](../imagenes/mansion5.png)](../imagenes/mansion5_1x1.png)

**Ronda 6**

[![La ronda 6](../imagenes/mansion6.png)](../imagenes/mansion6_1x1.png)

**Ronda 7**

[![La ronda 7](../imagenes/mansion7.png)](../imagenes/mansion7_1x1.png)

**Ronda 8**

[![La ronda 8](../imagenes/mansion8.png)](../imagenes/mansion8_1x1.png)

## Las campanas y las trampillas

Las campanas cuelgan del tejado en X 0x10 y 0x1A0. Si Mappy toca una, cae 3 píxeles por turno, y los gatos que
estén botando en la cama de debajo se quedan quietos 0x80 turnos y luego caen (`mueve_campana`, 0x6074).

Las trampillas son dos casillas grises del suelo. Cuando Mappy pisa una, a los 0x0C turnos se abre 0x80
turnos (`mueve_trampilla`, 0x61D8): el gato que pase por encima cae hasta el piso de abajo y se va; si cae Mappy, pierde una vida (`trampilla_paso`, 0x5B9B). Luego queda
como suelo normal.

Lo que no se gasta en una vida -objetos, puertas de microondas, campanas y trampillas- se guarda para la
siguiente (`guarda_objetos`, 0x5400; `guarda_puertas`, 0x4EF6; `guarda_campanas`, 0x612C; `guarda_trampillas`,
0x6222).
