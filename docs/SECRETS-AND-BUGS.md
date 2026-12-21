# Secrets and bugs

What is in the ROM and the game does not use, and what the code does differently from how it looks. Each one
with its address; the ones that say "nobody calls it" are checked in `tests/test_listado.py` (no instruction of
the listing jumps or calls there).

## A memory viewer nobody calls

At 0x73F9 there is a memory viewer for debugging (`visor`, 0x73F9). Every two frames it looks at F1-F5 and CODE:
CODE switches it on and off (`visor_code`, 0x745B); F3 and F4 move the address by 0x10 bytes (`visor_f3`,
0x7424; `visor_f4`, 0x741A); F1 and F2 change the low digit of the high part (`visor_f1`, 0x743F; `visor_f2`,
0x742E); F5 switches between 0xE0xx and 0xF0xx (`visor_f5`, 0x7450). When it is on, it paints at the top of the
screen the address, an asterisk if the game is paused and 16 bytes in hexadecimal (`visor_pinta`, 0x7463).

Nobody calls it: all that is still in use is `pon_visor` (0x73F2), which sets its pointer to 0xE000 at the start.
Next to it are two more dead pieces in the same style: `columna_10` (0x74D2) fills screen column 30 with pattern
0x10, and `tarea_parpadeo` (0x74E3) switches the colour of patterns 0x10-0x17 between 0xF1 and 0x11.

## A cat that is never loaded

Between the cat sprites and the green face there are 32 more bytes: a lying cat (`spr_gato_tumbado`, 0x6D38; last
row of [The sprites](THE-SPRITES.html)). The uploads of `pon_sprites` (0x6A28) end just before it (0x6C78 + 0xC0
= 0x6D38) and the next one starts after it (0x6D58). There is no pointer to that area.

## A routine that would write in the wrong place

`pon_relleno` (0x7581) is a copy of `pon_texto` (0x7567) that, instead of copying letters, fills as many tiles
with A as the text has letters. To move along the buffer it counts with `inc d` instead of `inc e`: it would write
to 0xE074, 0xE174, 0xE274... jumping 256 bytes each time. Nobody calls it, so it does no harm.

## The start key opens the first door

`espera_espacio` (0x4113) returns with the input still set in 0xE70D and, before yielding, the round already
moves Mappy once (0x4194): the same SPACE press opens the door to his left before the round starts.
`tests/test_formatos.py` checks it: between the freshly laid map and the one after the first move, exactly the
six tiles of that door change (0xED5A-0xEDDB).

## A check that never hits

`puerta_cierra` (0x4DE7) draws the door half closed when its count is 4 and closed at 0, and first checks
whether it is 8. The count starts at 5 (`mueve_puertas`, 0x4D05), so the 8 never comes.

## More leftovers

- `tarea_vacia` (0x40EE): a task that only yields; it is not in the task table (0x40E4).
- `nada` (0x4C15): a stray `ret`.
- 222 bytes of 0xFF between 0x5F22 and 0x5FFF, and 47 at the end of the cartridge (0x7FD1): the padding up to
  16 KB.
- The volume envelope at 0x7A64 and voices 2 and 3 of the hurry warning (see [The sound](THE-SOUND.html)).
