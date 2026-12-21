# Mappy - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Mappy** (Namcot, 1984) for the MSX: a 16 KB cartridge.

- **100 %** of the binary explained: 10,078 bytes of code and 6,306 of named data; not one byte unassigned.
- **46.7 %** of the instructions commented, 616 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python (`make imagenes`, `make musica`); the graphics, the eight round maps and the texts read from the ROM are checked against the running cartridge.
- The game is five tasks with their own stacks that hand the frame to one another; a memory viewer nobody calls, a cat sprite that is never loaded and a routine that would write 256 bytes apart are in [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).

The site: <https://antxiko.github.io/Mappy-disassembly/>
(in Spanish: <https://antxiko.github.io/Mappy-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `mappy.rom` (sha1 `e7d06c0a...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to Namco (Bandai Namco) and its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
