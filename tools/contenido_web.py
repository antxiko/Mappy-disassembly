#!/usr/bin/env python3
"""EL CONTENIDO de la web de este cartucho: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.

Las cifras estan medidas con las herramientas de tools/: CODIGO y DATOS los imprime tools/presupuesto.py
(make sanity), sobre los 16 KB del cartucho; INSTRUCCIONES, COMENTARIOS y RUTINAS los da tools/densidad.py
(make densidad: "de N" rutinas, "N instrucciones, M comentarios").
"""

NOMBRE = "Mappy"
EDITOR = "Namcot"
ANIO = 1984
REPOSITORIO = "https://github.com/antxiko/Mappy-disassembly"
SHA1 = "e7d06c0a5c7f256c061e5b8173fdcc145d2fc4d6"          # mappy.rom

CODIGO = 10078
DATOS = 6306
RUTINAS = 616
INSTRUCCIONES = 4683
COMENTARIOS = 2187


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Mappy</em> es una recreativa de Namco de 1983; esta versi&oacute;n para MSX la public&oacute; Namcot "
          "en 1984 en un cartucho de 16 KB. Todos los derechos sobre el juego siguen siendo de sus titulares. Este "
          "trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen de la ROM no se distribuye.",
    "en": "<em>Mappy</em> is a 1983 Namco arcade game; this MSX version was published by Namcot in 1984 on a 16 KB "
          "cartridge. All rights in the game remain with their holders. This is preservation, study and "
          "documentation work, and the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Mappy - desensamblado comentado",
        claim="Un rat&oacute;n polic&iacute;a, una mansi&oacute;n de cinco pisos con camas el&aacute;sticas y una "
              "banda de gatos que ha robado ocho objetos. El cartucho entero, 16 KB, desmontado y comentado: cinco "
              "tareas que se ceden el cuadro, una mansi&oacute;n m&aacute;s ancha que la pantalla guardada a "
              "medio byte por casilla, puertas que empujan, ondas de microondas, un visor de memoria que nadie "
              "llama y un gato tumbado que nunca se carga. Todas las im&aacute;genes y los sonidos salen de leer "
              "la ROM o de ejecutarla.",
        ficha=["Namcot - <b>(c) 1984</b> (recreativa de Namco, 1983)",
               "Cartucho de <b>16 KB</b>", "<b>MSX</b>", "Volcado <b>e7d06c0a...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen sale de <b>leer la ROM</b> o de <b>ejecutarla</b> en un "
              "Z80 escrito en Python; los gr&aacute;ficos, las mansiones, los textos y las melod&iacute;as "
              "le&iacute;dos de la ROM, cotejados con el cartucho en marcha.",
    ),
    "en": dict(
        titulo="Mappy - commented disassembly",
        claim="A police mouse, a five-storey mansion with trampolines and a gang of cats that has stolen eight "
              "items. The whole cartridge, 16 KB, taken apart and commented: five tasks that hand the frame to one "
              "another, a mansion wider than the screen stored at half a byte per tile, doors that push, microwave "
              "waves, a memory viewer nobody calls and a lying cat that is never loaded. Every picture and sound "
              "comes from reading the ROM or running it.",
        ficha=["Namcot - <b>(c) 1984</b> (Namco arcade, 1983)",
               "<b>16 KB</b> cartridge", "<b>MSX</b>", "Dump <b>e7d06c0a...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture comes from <b>reading the ROM</b> or <b>running it</b> "
              "on a Z80 written in Python; the graphics, the mansions, the texts and the tunes read from the ROM, "
              "checked against the running cartridge.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida",
      "the controls, a game played in our emulator, the cats, the trampolines, the doors and the score",
      "los mandos, una partida jugada en nuestro emulador, los gatos, las camas el&aacute;sticas, las puertas y "
      "los puntos"),
     ("THE-MANSION.html", "LA-MANSION.html", "The mansion", "La mansi&oacute;n",
      "the eight rounds drawn from the ROM, how the map is stored and what changes from round to round",
      "las ocho rondas dibujadas desde la ROM, c&oacute;mo se guarda el mapa y qu&eacute; cambia de una ronda a "
      "otra"),
     ("THE-SPRITES.html", "LOS-DIBUJOS.html", "The sprites", "Los dibujos",
      "the sprites with their colours, the mirror built at start-up and the two character sets",
      "los sprites con sus colores, el espejo que se monta al encender y los dos juegos de caracteres"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "every text in the ROM, translated", "todos los textos de la ROM, traducidos"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido",
      "the nine pieces, in MP3, and the thirteen voices that play them",
      "las nueve piezas, en MP3, y las trece voces que las tocan")],
    [("SECRETS-AND-BUGS.html", "SECRETOS-Y-FALLOS.html", "Secrets and bugs", "Secretos y fallos",
      "a memory viewer nobody calls, a cat never loaded, a routine that would write in the wrong place",
      "un visor de memoria que nadie llama, un gato que nunca se carga, una rutina que escribir&iacute;a donde "
      "no debe")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the five tasks, the frame, the RAM and the tools",
      "rehacer la ROM, las cinco tareas, el cuadro, la RAM y las herramientas")],
]

# Repositorio nuevo: no hay paginas viejas que redirigir.
VIEJAS = {}

LOGOTIPO = "titulo.png"
