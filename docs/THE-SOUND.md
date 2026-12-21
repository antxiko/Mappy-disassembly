# The sound

The MP3s are not recorded from an emulator: `tools/sonidos.py` runs the cartridge's sound engine
(`sonido_cuadro`, 0x784F) once per frame, as the interrupt calls it, with the piece requested at 0xF000 + voice,
and what the engine writes to the PSG is synthesised by `tools/psg_sintesis.py`.

| piece | voices | |
|---|---|---|
| the game music | 8 and 9 | <audio controls src="audio/musica.mp3"></audio> |
| the hurry music | 10 and 11 | <audio controls src="audio/musica_prisa.mp3"></audio> |
| the hurry warning | 1, 2 and 3 | <audio controls src="audio/aviso_prisa.mp3"></audio> |
| item taken | 6 | <audio controls src="audio/objeto.mp3"></audio> |
| the trampoline | 12 | <audio controls src="audio/cama.mp3"></audio> |
| the wave | 7 | <audio controls src="audio/onda.mp3"></audio> |
| round cleared | 4 | <audio controls src="audio/ronda_superada.mp3"></audio> |
| Mappy caught | 5 | <audio controls src="audio/atrapado.mp3"></audio> |
| extra life | 0 | <audio controls src="audio/vida_extra.mp3"></audio> |

Files: `musica.mp3`, `musica_prisa.mp3`, `aviso_prisa.mp3`, `objeto.mp3`, `cama.mp3`, `onda.mp3`,
`ronda_superada.mp3`, `atrapado.mp3` and `vida_extra.mp3`.

## Thirteen voices for three channels

The PSG has three tone channels, and the cartridge does not use the noise (`pon_sonido`, 0x7817, sets the mixer
to 0xB8). What plays are thirteen voices (pointers at 0x7A41). Every frame, `reparte_canales` (0x7A0A) gives the
three channels to the first three voices that are playing, in number order: the lowest voice wins. That is why
the extra life (voice 0) is heard over everything and the music (8-11) only plays where there is room.

Each voice is a list of bytes (`voz`, 0x78B8): below 0xEC, a note (bits 2-7 pick one of the 55 tones at 0x7A71;
bits 0-1, the length, 1 to 4 units); 0xEC-0xEF, a rest; 0xFE, the length unit; 0xFD, the volume envelope; 0xFC, a
jump; 0xFF, the end.

## What repeats

- **The hurry music is the same tune.** Voices 10 and 11 have only two commands: the unit set to 3 instead of 4,
  and a jump into the normal music (0x7BBE, 0x7DE1). The same score, 25% shorter per note.
- **The hurry warning is three voices, but two are the same.** Voices 2 and 3 share their pointer (0x7B62): 40
  rests that only hold channels so the siren of voice 1 plays alone.
- **The music does not loop by itself**: it ends with 0xFF and it is the game that asks for it again every turn.
  Here it plays once.
- The volume envelope at 0x7A64 (a fixed 10) is not requested by any voice.
