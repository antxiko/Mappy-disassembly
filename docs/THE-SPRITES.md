# The sprites

## The sprites

[![The sprites, with their colours](imagenes/sprites.png)](imagenes/sprites_1x1.png)

Read from the ROM with `formatos.vram_juego()` and painted with the colour the code gives them. They are all
16 x 16 and single-coloured:

| row | who | shapes | colour |
|---|---|---|---|
| 1 | Mappy: walking (2), jumping, in the air (2) and caught; and mirrored | 0x00-0x14, 0x18-0x20 | 5, light blue (`pon_mappy`, 0x4473) |
| 2 | Goro, 7 shapes, and 4 mirrored | 0x24-0x3C, 0x40-0x4C | 6, dark red (`pon_goro`, 0x464A) |
| 3 | the cats, 6 shapes, and 3 mirrored | 0x50-0x64, 0x6C-0x74 | 9, light red (`pon_gato`, 0x4928) |
| 4 | the green face of the second hurry and the bell | 0x78, 0x7C | 2 and 0x0B |
| 5 | a lying cat that is never loaded (0x6D38) | - | 9 in the picture |

The ROM stores each of them facing right. At start-up, `pon_sprites` (0x6A28) uploads those shapes to the VRAM
and `sprites_espejo` (0x6A89) builds the left-facing ones: each 16-column half is flipped bit by bit
(`espejo_16`, 0x6AC6) and swaps sides. Mappy and the cats only have their walking and jumping shapes mirrored;
Goro, four.

The lying cat in the last row is in the ROM, between the cats and the face (0x6D38-0x6D57), but none of the
uploads of 0x6A28 reaches it and there is no pointer to that area: `tests/test_formatos.py` checks it is not in
the VRAM.

Up to 11 figures go to the sprite table at 0x0F00, and with more than four on a line the VDP does not draw them
all. `sube_sprites` (0x779F) always keeps sprite 0 first and starts the rest from a different one every frame:
the extra ones flicker instead of vanishing.

## The characters

[![The two pattern tables](imagenes/caracteres.png)](imagenes/caracteres_1x1.png)

The screen is SCREEN 1: 256 patterns of 8 x 8 with one ink and background colour per group of 8. There are two
tables (`vdp_regs`, 0x7797):

- on the left, the title one (0x2800, colours at 0x0FC0): the letters A-Z also in patterns 0x01-0x1B,
  HI-SCORE, the digits and letters at 0x30-0x5A, the MAPPY logo at 0x60-0x9E and the namcot brand at 0xA0-0xA7
  (`pon_letras_titulo`, 0x6239);
- on the right, the game one (0x2000, colours at 0x0F80): floors and walls, the trapdoor, the doors (0x60-0x75),
  the four items (0x80-0x9B), the trampoline in its four colours (0xA0, 0xB0, 0xC0, 0xD0), the broken trampoline
  (0xE0), the wave (0xE8) and the roof (0xF0-0xFF) (`pon_patrones`, 0x62DB).

Switching from one to the other only changes R3 and R4 (`presentacion`, 0x40FB; `empieza`, 0x4120). The
trampoline has no pattern per colour: it is the same 12 shapes copied four times (0x64C0), and each copy falls in
a group of 8 with its own colour. Wearing the trampoline means moving its tiles to another group (`cama_paso`,
0x550C).

The colours of the items and the roof are not fixed: the round sets them (`pon_mansion`, 0x5C5C), the wave
changes its own every turn to flash, and the paired item blinks off every 16 frames (`mueve_objetos`, 0x5268).
