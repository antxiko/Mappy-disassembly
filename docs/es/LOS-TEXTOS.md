# Los textos

Todos los textos de la ROM, leídos con `formatos.textos()` y traducidos (`tools/traducciones.tsv`;
`tests/test_web.py` comprueba cada original contra la ROM). El juego está en inglés. Cada texto acaba en 0xFF y
lo escribe `pon_texto` (0x7567).

| dirección | en la ROM | en castellano |
|---|---|---|
| 0x431E | ` GAME OVER ` | FIN DE LA PARTIDA |
| 0x4427 | `HI-SCORE` | PUNTUACIÓN MÁXIMA |
| 0x4430 | `(c) 1983 1984 NAMCO LTD.` | (c) 1983 1984 NAMCO LTD. |
| 0x4447 | `ALL RIGHTS RESERVED` | TODOS LOS DERECHOS RESERVADOS |
| 0x445B | `PUSH SPACE KEY` | PULSA LA TECLA ESPACIO |
| 0x73D4 | `SCORE` | PUNTUACIÓN |
| 0x73E0 | `CHAMPION` | CAMPEÓN |
| 0x75D8 | `MP=` | MP= (delante de las vidas) |
| 0x75DC | `R=` | R= (delante de la ronda) |

Detrás de GAME OVER va una línea de 11 espacios (0x432A) que `pon_game_over` (0x4302) pone encima y debajo.

Algunos patrones no son la letra que parecen: en la ROM el copyright es `@` y el punto final `>`
(`txt_titulo`, 0x4427). SCORE, en la partida, son los cinco últimos patrones de HI-SCORE (0x2B-0x2F).

## Los carteles de puntos

No son textos con letras: son casillas que se pintan en el mapa, encima del objeto o de la puerta, y se van
solas.

| dónde | carteles |
|---|---|
| la onda (0x517D) | 400, 800, 1200, 1600, 2000, 3000, 4000, 5000, 6000; con Goro, además, x2 |
| el objeto (0x5371) | 200, 300, 400, 500 y la racha: x2, x3, x4, x5 |
| Goro escondido detrás del objeto (`objeto_cartel`, 0x538B) | 1000 |

En ellos `:` es el patrón de "00" (0x3A), `<` el de "x" (0x3C) y el 1000 es el patrón "10" (0x3F) seguido de
"00".
