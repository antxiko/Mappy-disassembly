# Los dibujos

## Los sprites

[![Los sprites, con sus colores](../imagenes/sprites.png)](../imagenes/sprites_1x1.png)

Leídos de la ROM con `formatos.vram_juego()` y pintados con el color que les pone el código. Todos son de 16 x 16
y de un solo color:

| fila | quién | formas | color |
|---|---|---|---|
| 1 | Mappy: andando (2), saltando, en el aire (2) y atrapado; y en espejo | 0x00-0x14, 0x18-0x20 | 5, azul claro (`pon_mappy`, 0x4473) |
| 2 | Goro, 7 formas, y 4 en espejo | 0x24-0x3C, 0x40-0x4C | 6, rojo oscuro (`pon_goro`, 0x464A) |
| 3 | los gatos, 6 formas, y 3 en espejo | 0x50-0x64, 0x6C-0x74 | 9, rojo claro (`pon_gato`, 0x4928) |
| 4 | la cara verde de la segunda prisa y la campana | 0x78, 0x7C | 2 y 0x0B |
| 5 | un gato tumbado que no se carga nunca (0x6D38) | - | 9 en la imagen |

La ROM guarda a cada uno mirando a la derecha. Al encender, `pon_sprites` (0x6A28) sube esas formas a la VRAM y
`sprites_espejo` (0x6A89) monta las de la izquierda: cada mitad de 16 columnas se da la vuelta bit a bit
(`espejo_16`, 0x6AC6) y cambia de lado. Mappy y los gatos solo tienen en espejo las formas de andar y de saltar;
Goro, cuatro.

El gato tumbado de la última fila está en la ROM, entre los gatos y la cara (0x6D38-0x6D57), pero ninguna de
las cargas de 0x6A28 llega a él y no hay ningún puntero a esa zona: `tests/test_formatos.py` comprueba que no
está en la VRAM.

Hasta 11 figuras van a la tabla de sprites de 0x0F00, y con más de cuatro en una línea el VDP no las pinta
todas. `sube_sprites` (0x779F) deja siempre el sprite 0 primero y empieza el resto cada cuadro por uno
distinto: las que sobran parpadean en vez de desaparecer.

## Los caracteres

[![Las dos tablas de patrones](../imagenes/caracteres.png)](../imagenes/caracteres_1x1.png)

La pantalla es SCREEN 1: 256 patrones de 8 x 8 con un color de tinta y fondo por cada grupo de 8. Hay dos tablas
(`vdp_regs`, 0x7797):

- a la izquierda, la de la presentación (0x2800, colores en 0x0FC0): las letras A-Z también en los patrones
  0x01-0x1B, HI-SCORE, las cifras y letras de 0x30-0x5A, el logotipo MAPPY en 0x60-0x9E y la marca namcot en
  0xA0-0xA7 (`pon_letras_titulo`, 0x6239);
- a la derecha, la de la partida (0x2000, colores en 0x0F80): suelos y paredes, la trampilla, las puertas
  (0x60-0x75), los cuatro objetos (0x80-0x9B), la cama en sus cuatro colores (0xA0, 0xB0, 0xC0, 0xD0), la cama
  rota (0xE0), la onda (0xE8) y el tejado (0xF0-0xFF) (`pon_patrones`, 0x62DB).

Para pasar de una a otra solo se cambian R3 y R4 (`presentacion`, 0x40FB; `empieza`, 0x4120). La cama no tiene
un patrón por color: son las mismas 12 formas copiadas cuatro veces (0x64C0), y cada copia cae en un grupo de 8
con su color. Gastar la cama es cambiar sus casillas de grupo (`cama_paso`, 0x550C).

Los colores de los objetos y del tejado no son fijos: la ronda los pone (`pon_mansion`, 0x5C5C), la onda cambia
el suyo en cada turno para parpadear y el objeto de la pareja se apaga cada 16 cuadros (`mueve_objetos`, 0x5268).
