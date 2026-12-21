# Secretos y fallos

Lo que está en la ROM y la partida no usa, y lo que el código hace distinto de lo que parece. Cada cosa con su
dirección; las que dicen "nadie lo llama" están comprobadas en `tests/test_listado.py` (ninguna instrucción
del listado salta ni llama ahí).

## Un visor de memoria que nadie llama

En 0x73F9 hay un visor de la memoria para depurar (`visor`, 0x73F9). Cada dos cuadros mira F1-F5 y CODE: CODE
lo enciende y lo apaga (`visor_code`, 0x745B); F3 y F4 mueven la dirección 0x10 bytes (`visor_f3`, 0x7424;
`visor_f4`, 0x741A); F1 y F2 cambian la cifra baja de la parte alta (`visor_f1`, 0x743F; `visor_f2`, 0x742E); F5
salta entre 0xE0xx y 0xF0xx (`visor_f5`, 0x7450). Encendido, pinta arriba de la pantalla la dirección, un
asterisco si el juego está en pausa y 16 bytes en hexadecimal (`visor_pinta`, 0x7463).

Nadie lo llama: de él solo queda en uso `pon_visor` (0x73F2), que pone su puntero a 0xE000 al empezar. Al lado
hay otros dos trozos muertos del mismo estilo: `columna_10` (0x74D2) llena la columna 30 de la pantalla con el
patrón 0x10, y `tarea_parpadeo` (0x74E3) cambia el color de los patrones 0x10-0x17 entre 0xF1 y 0x11.

## Un gato que nunca se carga

Entre los sprites de los gatos y la cara verde hay 32 bytes más: un gato tumbado (`spr_gato_tumbado`, 0x6D38;
última fila de [Los dibujos](LOS-DIBUJOS.html)). Las cargas de `pon_sprites` (0x6A28) acaban justo antes
(0x6C78 + 0xC0 = 0x6D38) y la siguiente empieza después (0x6D58). No hay ningún puntero a esa zona.

## Una rutina que escribiría donde no debe

`pon_relleno` (0x7581) es una copia de `pon_texto` (0x7567) que en vez de copiar letras rellena con A tantas
casillas como letras tiene el texto. Para avanzar por el búfer cuenta con `inc d` en vez de `inc e`: escribiría
en 0xE074, 0xE174, 0xE274... saltando 256 bytes cada vez. Nadie la llama, así que no hace daño.

## La tecla de empezar abre la primera puerta

`espera_espacio` (0x4113) sale con el mando aún marcado en 0xE70D y, antes de ceder, la ronda ya mueve a
Mappy una vez (0x4194): la misma pulsación de ESPACIO le sirve para abrir la puerta que tiene a su izquierda
antes de que empiece la ronda. `tests/test_formatos.py` lo comprueba: entre el mapa recién puesto y el del
primer movimiento cambian justo las seis casillas de esa puerta (0xED5A-0xEDDB).

## Una prueba que nunca acierta

`puerta_cierra` (0x4DE7) pinta la puerta medio cerrada cuando su cuenta vale 4 y cerrada a 0, y antes mira si
vale 8. La cuenta empieza en 5 (`mueve_puertas`, 0x4D05), así que el 8 no llega nunca.

## Más cosas que sobran

- `tarea_vacia` (0x40EE): una tarea que solo cede el turno; no está en la tabla de tareas (0x40E4).
- `nada` (0x4C15): un `ret` suelto.
- 222 bytes a 0xFF entre 0x5F22 y 0x5FFF, y 47 al final del cartucho (0x7FD1): el relleno hasta los 16 KB.
- La envolvente de volumen de 0x7A64 y las voces 2 y 3 del aviso de la prisa (ver [El sonido](EL-SONIDO.html)).
