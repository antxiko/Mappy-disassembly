# The texts

Every text in the ROM, read with `formatos.textos()` and translated (`tools/traducciones.tsv`;
`tests/test_web.py` checks each original against the ROM). The game is in English. Each text ends in 0xFF and
`pon_texto` (0x7567) writes it.

| address | in the ROM | in English |
|---|---|---|
| 0x431E | ` GAME OVER ` | (in English in the game) |
| 0x4427 | `HI-SCORE` | (in English in the game) |
| 0x4430 | `(c) 1983 1984 NAMCO LTD.` | (in English in the game) |
| 0x4447 | `ALL RIGHTS RESERVED` | (in English in the game) |
| 0x445B | `PUSH SPACE KEY` | (in English in the game) |
| 0x73D4 | `SCORE` | (in English in the game) |
| 0x73E0 | `CHAMPION` | (in English in the game) |
| 0x75D8 | `MP=` | (in English in the game; it goes before the lives) |
| 0x75DC | `R=` | (in English in the game; it goes before the round) |

After GAME OVER comes a line of 11 spaces (0x432A) that `pon_game_over` (0x4302) puts above and below it.

Some patterns are not the letter they look like: in the ROM the copyright sign is `@` and the final full stop
`>` (`txt_titulo`, 0x4427). SCORE, during play, is the last five patterns of HI-SCORE (0x2B-0x2F).

## The score signs

They are not texts made of letters: they are tiles painted on the map, over the item or the door, and they go
away by themselves.

| where | signs |
|---|---|
| the wave (0x517D) | 400, 800, 1200, 1600, 2000, 3000, 4000, 5000, 6000; with Goro, also x2 |
| the item (0x5371) | 200, 300, 400, 500 and the streak: x2, x3, x4, x5 |
| Goro hiding behind the item (`objeto_cartel`, 0x538B) | 1000 |

In them `:` is the "00" pattern (0x3A), `<` the "x" one (0x3C), and 1000 is the "10" pattern (0x3F) followed by
"00".
