# Mappy - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Mappy** (Namcot, 1984) para MSX: un cartucho de 16 KB.

- El **100 %** del binario explicado: 10.078 bytes de código y 6.306 de datos con nombre; ni un byte sin asignar.
- El **46,7 %** de las instrucciones comentadas, 616 rutinas y etiquetas.
- El listado vuelve a dar el volcado **byte a byte** (`make verify`).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un Z80 escrito en Python (`make imagenes`, `make musica`); los gráficos, los mapas de las ocho rondas y los textos leídos de la ROM están cotejados con el cartucho en marcha.
- El juego son cinco tareas con su propia pila que se ceden el cuadro; un visor de memoria que nadie llama, un sprite de gato que nunca se carga y una rutina que escribiría de 256 en 256 bytes están en [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).

La web: <https://antxiko.github.io/Mappy-disassembly/es/>
(en inglés: <https://antxiko.github.io/Mappy-disassembly/>).

## Rehacerlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `mappy.rom` (sha1 `e7d06c0a...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de Namco (Bandai Namco) y de sus titulares de derechos. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación de aquí. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
