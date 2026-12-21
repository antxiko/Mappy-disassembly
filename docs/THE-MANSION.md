# The mansion

Each round's mansion is a 64 x 24 tile map at 0xE880, twice as wide as the screen. The screen shows a 28 x 22
tile window that scrolls with Mappy (`pinta_ventana`, 0x5D46): task 4 repaints it on odd frames.

The pictures are not screenshots: `formatos.mansion()` builds the map the way `ronda` (0x416A) does and paints it
with the patterns and colours of `formatos.vram_juego()`. `tests/test_formatos.py` compares the eight rounds with
the RAM of the running cartridge (0 bytes different), and the colours, with the VRAM in play (0 different).
Click each one to see it at full size.

## How it is stored

There are four mansions (0x6D98), one for every two rounds, of 252 bytes: 9 rows of 28 bytes, each byte two
tiles, one per nibble (`fila_suelo`, 0x5D06). The first 4 rows are the roof (patterns 0xF0 + the nibble) and the
next 5, the floors. Between two floors, `fila_pared` (0x5D1D) lays three rows with wall 5 on the left, wall 6 on
the right and nothing in between. The last 8 columns stay at zero.

On top of that, each round adds its own:

- the 8 stolen items (0x523F), each a 2 x 2 tile drawing (0x5258);
- the doors (0x7198), each 3 x 3 tiles (0x4E9C), and which ones are microwave doors;
- the trampolines (0x7278), 4 tiles each;
- in rounds 7-8, two trapdoors in the floor (0x61C1);
- in rounds 5-6, two bells on the roof (`pon_campanas`, 0x6000). They are sprites, not tiles: they are not on the
  map.

The roof is blue on odd rounds and red on even ones (`pon_mansion`, 0x5C5C).

| round | mansion | doors | microwave | trampolines | trapdoors |
|---|---|---|---|---|---|
| 1 | 0x6DA8 | 6 | 3 | 4 | 0 |
| 2 | 0x6DA8 | 8 | 3 | 6 | 0 |
| 3 | 0x6EA4 | 6 | 3 | 6 | 0 |
| 4 | 0x6EA4 | 6 | 3 | 6 | 0 |
| 5 | 0x6FA0 | 6 | 3 | 5 | 0 |
| 6 | 0x6FA0 | 4 | 2 | 5 | 0 |
| 7 | 0x709C | 7 | 3 | 7 | 2 |
| 8 | 0x709C | 7 | 3 | 8 | 2 |

After round 8 the mansions start over; what keeps rising is the difficulty (speeds and time limits,
`pon_dificultad`, 0x5D95), which from round 17 onwards repeats the last 8 rows of its tables.

## The eight rounds

**Round 1**

[![Round 1](imagenes/mansion1.png)](imagenes/mansion1_1x1.png)

**Round 2**

[![Round 2](imagenes/mansion2.png)](imagenes/mansion2_1x1.png)

**Round 3**

[![Round 3](imagenes/mansion3.png)](imagenes/mansion3_1x1.png)

**Round 4**

[![Round 4](imagenes/mansion4.png)](imagenes/mansion4_1x1.png)

**Round 5**

[![Round 5](imagenes/mansion5.png)](imagenes/mansion5_1x1.png)

**Round 6**

[![Round 6](imagenes/mansion6.png)](imagenes/mansion6_1x1.png)

**Round 7**

[![Round 7](imagenes/mansion7.png)](imagenes/mansion7_1x1.png)

**Round 8**

[![Round 8](imagenes/mansion8.png)](imagenes/mansion8_1x1.png)

## The bells and the trapdoors

The bells hang from the roof at X 0x10 and 0x1A0. If Mappy touches one, it drops 3 pixels per turn, and the cats
bouncing on the trampoline below stand still for 0x80 turns and then fall (`mueve_campana`, 0x6074).

The trapdoors are two grey floor tiles. When Mappy steps on one, 0x0C turns later it opens for 0x80 turns
(`mueve_trampilla`, 0x61D8): a cat that walks over it falls to the floor below and is gone; if Mappy falls, he
loses a life (`trampilla_paso`, 0x5B9B). Then it stays as ordinary floor.

Whatever is not used up in one life -items, microwave doors, bells and trapdoors- is kept for the next one
(`guarda_objetos`, 0x5400; `guarda_puertas`, 0x4EF6; `guarda_campanas`, 0x612C; `guarda_trampillas`, 0x6222).
