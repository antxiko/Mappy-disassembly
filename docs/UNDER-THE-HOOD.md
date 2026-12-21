# Under the hood

## Rebuilding the ROM

The cartridge image is not distributed. With yours in the root as `mappy.rom` (16,384 bytes, sha1
`e7d06c0a5c7f256c061e5b8173fdcc145d2fc4d6`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte-for-byte reassembly and checks
    make test         # the tests
    make imagenes     # the site's pictures (needs PIL)
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

`make verify` reassembles `src/mappy.asm` with pasmo and compares it with the ROM: it must come out identical
byte for byte. `make sanity` checks what the reassembly cannot see: that no byte declared as data is being read
as code, that no entry point falls in a data area and that not one byte is left unassigned.

## The figures

| | |
|---|---|
| bytes of code | 10,078 |
| bytes of data, named | 6,306 |
| bytes unidentified | 0 |
| instructions | 4,683 |
| instructions commented | 2,187 (46.7%) |
| routines and labels | 616 (none below 10% commented) |

They come from `make sanity` and `make densidad`, and `tests/test_web.py` checks that the front page and this
page say the same as the listing.

## The cartridge

16 KB at 0x4000-0x7FFF, no megaROM. The AB header points to `arranque` (0x4016): stack at 0xF000, the VDP
registers from 0x7797, the interrupt on H.KEYI, the RAM from 0xE000 cleared, the graphics to the VRAM, the sound
and the five tasks. It does not return to the BIOS.

The screen is SCREEN 1 (`vdp_regs`, 0x7797): names at 0x0C00, colours at 0x0F80, patterns at 0x2000, the sprite
table at 0x0F00 and their shapes at 0x1000.

## Five tasks that hand the frame to one another

The program is five tasks, each with its own stack in a 0x20-byte block from 0xEF00 (`pon_tareas`, 0x40CA;
start addresses at 0x40E4). A task yields by saving its stack (`cede`, 0x405E) and the next one carries on where
it left off. There are two lists (0x408E): on even frames tasks 0-3 run; on odd frames, 0 and 4.

| task | block | what it does |
|---|---|---|
| 0 | 0xEF00 | waits for the interrupt (`tarea0`, 0x409E) |
| 1 | 0xEF20 | the keyboard and the joystick (`tarea1`, 0x72DC) |
| 2 | 0xEF40 | the game (`tarea2`, 0x40F3) |
| 3 | 0xEF60 | the sprites (`tarea3`, 0x5BFA) |
| 4 | 0xEF80 | the mansion window (`tarea4`, 0x5D34) |

The VDP interrupt (`cuadro`, 0x40A6) does not return: it rebuilds the stack of task 0, counts the frame, uploads
the sprites, runs the sound and yields. The game runs on even frames: 30 turns per second.

The keyboard is read on even frames, together with the two previous readings (`tarea1`, 0x72DC). A new press
needs two readings in a row pressed and the one before released (`pulsacion_nueva`, 0x731F): no bounces.

## The RAM

| address | what is there |
|---|---|
| 0xE000-0xE0A7 | the game state: round (0xE044), lives (0xE043), Mappy caught (0xE03B), round cleared (0xE03C)... |
| 0xE100 | the copy of the sprite table |
| 0xE200 | the 8 stolen items, 16 bytes each |
| 0xE300 | the doors, 16 bytes each |
| 0xE400 | the trampolines, 16 bytes each (+6: the wear) |
| 0xE500, 0xE510 | the two waves |
| 0xE520, 0xE530 | the two trapdoors |
| 0xE540 | the wave's score sign |
| 0xE700-0xE85F | the 11 figures, 0x20 bytes each: Mappy, Goro, the green face, six cats and the two bells |
| 0xE880 | the mansion: 64 x 24 tiles |
| 0xEF00 | the blocks of the five tasks |
| 0xF000 | the sound |

Mappy, Goro and the cats share the same movement (`mueve`, 0x5553): it adds the speed to Y and X and jumps by
state (+3) to one of the 30 routines at 0x55AC: walk, jump to the trampoline, fall, bounce, jump off, pushed,
dazed, carried by the wave...

## The tools

- `tools/z80trace.py` traces the flow from the entry points in `src/mappy.entries`; `tools/mkasm.py` writes the
  listing with the notes in `src/mappy.notes`.
- `tools/cartucho_run.py` runs the cartridge on a Z80 written in Python, with the VDP of `tools/vdp.py`.
- `tools/formatos.py` reads from the ROM, without running it, the graphics, the mansions, the texts and the
  voices; `tests/test_formatos.py` compares it with the running cartridge.
- `tools/piloto.py` plays the GIFs with the rules of the listing; `tools/imagenes.py` and `tools/sonidos.py` make
  the pictures and the MP3s.
