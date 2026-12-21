# The game

[![The title, the cartridge running](imagenes/titulo.png)](imagenes/titulo_1x1.png)

The title is not a screenshot: it is the VRAM of the cartridge running on our Z80 (`tools/cartucho_run.py`) at
frame 90, painted with `tools/vdp.py`. `pon_titulo` (0x4350) builds it with the 4-row logo of patterns at 0x43B1
and the texts at 0x4427.

## The controls

The cursor keys or the joystick in either port move Mappy left and right. SPACE, Z or button A, and also X or
button B, move the door in front of Mappy (`mappy_puerta`, 0x44F6): the first one in the direction he faces, up
to the edge of the screen. STOP pauses. On the title, SPACE or a button starts the game (`espera_espacio`,
0x4113).

## A game

Mappy, a police mouse, walks into a five-storey mansion that is wider than the screen. The cats have stolen
eight items -two radio-cassettes, two televisions, two computers and two safes- and Mappy has to get them all
back to clear the round. Between floors there is only one way up or down: the trampolines.

![A game, played in our emulator](imagenes/partida.gif)

The GIF is a real game: the cartridge runs on our Z80 and `tools/piloto.py` plays it, deciding with the rules
of the listing itself (when a cat catches, up to which floor each trampoline reaches, when an exit bounces back,
when a door pushes). If Mappy is caught anyway, it goes back a few seconds and tries something else; in this
3,000-frame session it never had to.

## The cats

Three pink cats come out (four from round 6; `pon_dificultad`, 0x5D95) and Goro, the boss, in red (`pon_gatos`,
0x48FA; `pon_goro`, 0x464A). Walking along a floor they head for Mappy; on a trampoline they rise to his height
and come out towards him (`mueve_gato`, 0x49D5).

A cat only catches while walking, and only a Mappy who is walking too (`choca_mappy`, 0x4AE0: less than 4 pixels
apart vertically and 8 horizontally). On the trampoline, jumping or falling, Mappy cannot be touched.

The cats' speed comes from a per-round table (0x5E2C): the first one runs at 0x180 in round 1, slower than Mappy
(0x200); in round 9 it matches him, from round 11 it is faster, and it reaches 0x228. Each cat is 4 slower than
the one before, and Goro, 0x40 faster (0x5E00).

When Goro walks over a stolen item, he hides behind it (state 0x30) for a while. If Mappy takes that item with
him hiding there, it is worth 1,000 points more.

## The hurry

Each round has a time limit (0x5E5C): 1,350 two-frame turns in round 1 (45 seconds), and less every round, down
to 450 (15 seconds). When it runs out the warning sounds and the hurry begins (`prisa`, 0x5EAD): the music
stops, two more cats come out and all of them run 0x60 faster. If a second limit runs out, the green face comes
out (0xE740): that one always catches, even with Mappy on the trampoline.

## The trampolines

Mappy falls onto a trampoline, bounces and rises. As he passes the height of a floor he jumps off towards the
side being pressed (`rebota_paso`, 0x583F). Pressing at any moment between the floor below and that one is
enough: the input piles up and is cleared at each floor (0x58A0). Not every floor can be reached: with a ceiling
above the trampoline, the rise stops earlier (0x5855).

Each fall wears the trampoline (+6), which changes colour: green, blue, yellow and red (`cama_paso`, 0x550C). On
the fourth fall without touching a floor, it breaks and Mappy drops to the bottom: one life lost (0x5813).
Stepping on any floor makes all trampolines new again (`mueve_camas`, 0x54A4). Each fall onto the trampoline is
worth 10 points.

On the way off, at the fourth step of the jump the game looks ahead: a wall, a closed door or the edge send Mappy
back to the trampoline (`sale_der`, 0x58DA; `sale_izq`, 0x595E).

## The doors

A closed door blocks Mappy (`anda_delante`, 0x5660); not the cats, who push it. A moving door pushes everyone
walking on its floor within the 0x18 pixels of its leaf (`puerta_golpe`, 0x4D5F): a cat pushed by Mappy is worth
50 points and stays dazed for 0x40 turns.

![The doors in round 2](imagenes/puerta.gif)

The GIF starts 90 frames before the first cat pushed in the session (state 0x1C) and runs 120 more.

The microwave doors, with their own drawing (0x4E9C), release a wave when opened (`suelta_onda`, 0x4F20). The
wave crosses the floor at 0x280 and carries off every cat it meets. Each microwave door works only once.

## The score

| | points |
|---|---|
| radio-cassette, television, computer, safe | 200, 300, 400, 500 |
| the pair: the second item of the same kind, right after the first | x2, x3, x4, x5 (the streak grows pair by pair) |
| the item with Goro hiding behind it | 1,000 more |
| a cat pushed by a door | 50 |
| the wave, for 1 to 9 cats | 400, 800, 1,200, 1,600, 2,000, 3,000, 4,000, 5,000, 6,000 (double with Goro) |
| each fall onto the trampoline | 10 |
| the bell on a bouncing cat (rounds 5-6) | 300 a cat, 1,000 Goro |
| a cat falling through the trapdoor (rounds 7-8) | 300 a cat, 1,000 Goro |

The streak (0xE06F) is only reset when the round or the life starts (`pon_objetos`, 0x51A5): taking two
televisions in a row gives x2; if two computers follow in a row, x3. Meanwhile the kind of the last item taken
blinks (`mueve_objetos`, 0x5268).

There are three lives; one more at 20,000 points and then every 40,000 (`empieza_puntos`, 0x7623). The high
score starts at 20,000. With eight digits, SCORE gives way to CHAMPION (`parpadeos`, 0x7397).

## The rounds

![Round 1 cleared and on to round 2](imagenes/ronda.gif)

The round ends when the eighth item is taken. The mansion changes every two rounds, and the doors and the
trampolines, every round: see [The mansion](THE-MANSION.html).
