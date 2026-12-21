# El sonido

Los MP3 no están grabados de un emulador: `tools/sonidos.py` ejecuta el motor de sonido del cartucho
(`sonido_cuadro`, 0x784F) una vez por cuadro, como lo llama la interrupción, con la pieza pedida en 0xF000 +
voz, y lo que el motor escribe en el PSG lo sintetiza `tools/psg_sintesis.py`.

| pieza | voces | |
|---|---|---|
| la música de la partida | 8 y 9 | <audio controls src="../audio/musica.mp3"></audio> |
| la música de la prisa | 10 y 11 | <audio controls src="../audio/musica_prisa.mp3"></audio> |
| el aviso de la prisa | 1, 2 y 3 | <audio controls src="../audio/aviso_prisa.mp3"></audio> |
| objeto cogido | 6 | <audio controls src="../audio/objeto.mp3"></audio> |
| la cama elástica | 12 | <audio controls src="../audio/cama.mp3"></audio> |
| la onda | 7 | <audio controls src="../audio/onda.mp3"></audio> |
| ronda superada | 4 | <audio controls src="../audio/ronda_superada.mp3"></audio> |
| Mappy atrapado | 5 | <audio controls src="../audio/atrapado.mp3"></audio> |
| vida extra | 0 | <audio controls src="../audio/vida_extra.mp3"></audio> |

Ficheros: `musica.mp3`, `musica_prisa.mp3`, `aviso_prisa.mp3`, `objeto.mp3`, `cama.mp3`, `onda.mp3`,
`ronda_superada.mp3`, `atrapado.mp3` y `vida_extra.mp3`.

## Trece voces para tres canales

El PSG tiene tres canales de tono, y el cartucho no usa el ruido (`pon_sonido`, 0x7817, deja el mezclador en
0xB8). Lo que suena son trece voces (punteros en 0x7A41). Cada cuadro, `reparte_canales` (0x7A0A) da los tres
canales a las tres primeras voces que estén sonando, por orden de número: la voz más baja manda. Por eso la
vida extra (voz 0) se oye por encima de todo y la música (8-11) solo suena donde quede sitio.

Cada voz es una lista de bytes (`voz`, 0x78B8): por debajo de 0xEC, una nota (los bits 2-7 eligen uno de los
55 tonos de 0x7A71; los bits 0-1, la duración, de 1 a 4 unidades); 0xEC-0xEF, un silencio; 0xFE, la unidad de
duración; 0xFD, la envolvente de volumen; 0xFC, un salto; 0xFF, el final.

## Lo que se repite

- **La música de la prisa es la misma melodía.** Las voces 10 y 11 solo tienen dos órdenes: la unidad a 3 en
  vez de 4, y un salto a la música normal (0x7BBE, 0x7DE1). La misma partitura, un 25 % más corta por nota.
- **El aviso de la prisa son tres voces, pero dos son la misma.** Las voces 2 y 3 tienen el mismo puntero
  (0x7B62): 40 silencios que solo ocupan canales para que la sirena de la voz 1 suene sola.
- **La música no se repite sola**: acaba con 0xFF y es la partida la que la vuelve a pedir en cada turno.
  Aquí se oye una vez.
- La envolvente de 0x7A64 (volumen 10 fijo) no la pide ninguna voz.
