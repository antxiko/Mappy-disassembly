# Por dentro

## Rehacer la ROM

La imagen del cartucho no se distribuye. Con la tuya en la raíz como `mappy.rom` (16.384 bytes, sha1
`e7d06c0a5c7f256c061e5b8173fdcc145d2fc4d6`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # los tests
    make imagenes     # las imágenes de la web (necesita PIL)
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

`make verify` reensambla `src/mappy.asm` con pasmo y lo compara con la ROM: tiene que salir igual byte a byte.
`make sanity` comprueba lo que el reensamblado no ve: que ningún byte declarado como datos se esté leyendo
como código, que ningún punto de entrada caiga en una zona de datos y que no quede ni un byte sin asignar.

## Las cifras

| | |
|---|---|
| bytes de código | 10.078 |
| bytes de datos, con nombre | 6.306 |
| bytes sin identificar | 0 |
| instrucciones | 4.683 |
| instrucciones comentadas | 2.187 (46,7 %) |
| rutinas y etiquetas | 616 (ninguna por debajo del 10 % comentado) |

Las da `make sanity` y `make densidad`, y `tests/test_web.py` comprueba que la portada y esta página dicen lo
mismo que el listado.

## El cartucho

16 KB en 0x4000-0x7FFF, sin megarom. La cabecera AB apunta a `arranque` (0x4016): pila en 0xF000, los
registros del VDP de 0x7797, la interrupción en H.KEYI, la RAM de 0xE000 a cero, los gráficos a la VRAM, el
sonido y las cinco tareas. No vuelve a la BIOS.

La pantalla es SCREEN 1 (`vdp_regs`, 0x7797): nombres en 0x0C00, colores en 0x0F80, patrones en 0x2000, la
tabla de sprites en 0x0F00 y sus formas en 0x1000.

## Cinco tareas que se ceden el cuadro

El programa son cinco tareas, cada una con su pila en un bloque de 0x20 bytes desde 0xEF00 (`pon_tareas`,
0x40CA; arranques en 0x40E4). Una tarea cede el turno guardando su pila (`cede`, 0x405E) y la siguiente sigue
donde se quedó. Hay dos listas (0x408E): en los cuadros pares van las tareas 0-3; en los impares, la 0 y la 4.

| tarea | bloque | qué hace |
|---|---|---|
| 0 | 0xEF00 | espera la interrupción (`tarea0`, 0x409E) |
| 1 | 0xEF20 | el teclado y el mando (`tarea1`, 0x72DC) |
| 2 | 0xEF40 | la partida (`tarea2`, 0x40F3) |
| 3 | 0xEF60 | los sprites (`tarea3`, 0x5BFA) |
| 4 | 0xEF80 | la ventana de la mansión (`tarea4`, 0x5D34) |

La interrupción del VDP (`cuadro`, 0x40A6) no vuelve: rehace la pila de la tarea 0, cuenta el cuadro, sube los
sprites, da paso al sonido y cede. La partida va en los cuadros pares: 30 turnos por segundo.

El teclado se lee en los cuadros pares, con las dos lecturas anteriores (`tarea1`, 0x72DC). Una pulsación nueva
pide dos lecturas seguidas pulsada y la de antes suelta (`pulsacion_nueva`, 0x731F): así no hay rebotes.

## La RAM

| dirección | qué hay |
|---|---|
| 0xE000-0xE0A7 | el estado de la partida: ronda (0xE044), vidas (0xE043), Mappy atrapado (0xE03B), ronda acabada (0xE03C)... |
| 0xE100 | la copia de la tabla de sprites |
| 0xE200 | los 8 objetos robados, 16 bytes cada uno |
| 0xE300 | las puertas, 16 bytes cada una |
| 0xE400 | las camas elásticas, 16 bytes cada una (+6: lo gastada) |
| 0xE500, 0xE510 | las dos ondas |
| 0xE520, 0xE530 | las dos trampillas |
| 0xE540 | el cartel de puntos de la onda |
| 0xE700-0xE85F | las 11 figuras, 0x20 bytes cada una: Mappy, Goro, la cara verde, seis gatos y las dos campanas |
| 0xE880 | la mansión: 64 x 24 casillas |
| 0xEF00 | los bloques de las cinco tareas |
| 0xF000 | el sonido |

Mappy, Goro y los gatos comparten el mismo movimiento (`mueve`, 0x5553): suma la velocidad a la Y y la X y salta
por el estado (+3) a una de las 30 rutinas de 0x55AC: andar, saltar a la cama, caer, rebotar, salir, empujado,
aturdido, arrastrado por la onda...

## Las herramientas

- `tools/z80trace.py` traza el flujo desde los puntos de entrada de `src/mappy.entries`; `tools/mkasm.py`
  escribe el listado con las notas de `src/mappy.notes`.
- `tools/cartucho_run.py` ejecuta el cartucho en un Z80 escrito en Python, con el VDP de `tools/vdp.py`.
- `tools/formatos.py` lee de la ROM, sin ejecutarla, los gráficos, las mansiones, los textos y las voces;
  `tests/test_formatos.py` lo compara con el cartucho en marcha.
- `tools/piloto.py` juega las GIF con las reglas del listado; `tools/imagenes.py` y `tools/sonidos.py` hacen las
  imágenes y los MP3.
