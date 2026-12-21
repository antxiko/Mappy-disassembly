# La partida

[![El título, el cartucho en marcha](../imagenes/titulo.png)](../imagenes/titulo_1x1.png)

El título no es una captura: es la VRAM del cartucho ejecutado en nuestro Z80 (`tools/cartucho_run.py`) en el
cuadro 90, pintada con `tools/vdp.py`. `pon_titulo` (0x4350) la monta con el logotipo de 4 filas de patrones
de 0x43B1 y los textos de 0x4427.

## Los mandos

Los cursores o la palanca de cualquiera de los dos puertos mueven a Mappy a izquierda y derecha. ESPACIO, Z o
el botón A, y también X o el botón B, mueven la puerta que Mappy tiene delante (`mappy_puerta`, 0x44F6): la
primera que haya hacia donde mira, hasta el borde de la pantalla. STOP pone la pausa. En el título, ESPACIO o
un botón empiezan la partida (`espera_espacio`, 0x4113).

## Una partida

Mappy, un ratón policía, entra en una mansión de cinco pisos que es más ancha que la pantalla. Los gatos han
robado ocho objetos -dos radiocasetes, dos televisores, dos ordenadores y dos cajas fuertes- y Mappy tiene que
recuperarlos todos para pasar de ronda. Entre piso y piso solo se sube y se baja por las camas elásticas.

![Una partida, jugada en nuestro emulador](../imagenes/partida.gif)

La GIF es una partida de verdad: el cartucho corre en nuestro Z80 y la juega `tools/piloto.py`, que decide con
las reglas del propio listado (cuándo atrapa un gato, hasta qué piso sube cada cama, cuándo rebota una salida,
cuándo empuja una puerta). Si aun así atrapan a Mappy, vuelve unos segundos atrás y prueba otra cosa; en esta
sesión de 3.000 cuadros no ha hecho falta ni una vez.

## Los gatos

Salen tres gatos rosas (cuatro desde la ronda 6; `pon_dificultad`, 0x5D95) y Goro, el jefe, en rojo (`pon_gatos`, 0x48FA; `pon_goro`, 0x464A). Andando por un
piso van hacia Mappy; en una cama suben hasta su altura y salen hacia él (`mueve_gato`, 0x49D5).

Un gato solo atrapa andando, y solo a un Mappy que también anda (`choca_mappy`, 0x4AE0: a menos de 4 píxeles
en vertical y de 8 en horizontal). En la cama, saltando o cayendo, Mappy no se toca.

La velocidad de los gatos sale de una tabla por ronda (0x5E2C): el primero va a 0x180 en la ronda 1, más
despacio que Mappy (0x200); en la ronda 9 lo iguala, desde la 11 es más rápido, y llega a 0x228. Cada gato va
4 más despacio que el anterior, y Goro, 0x40 más deprisa (0x5E00).

Goro, al pasar por encima de un objeto robado, se esconde detrás (estado 0x30) un rato. Si Mappy coge ese
objeto con él escondido, son 1.000 puntos de más.

## La prisa

Cada ronda tiene un plazo (0x5E5C): 1.350 turnos de dos cuadros en la ronda 1 (45 segundos), y menos en cada
ronda, hasta 450 (15 segundos). Al acabarse suena el aviso y llega la prisa (`prisa`, 0x5EAD): se va la música,
salen dos gatos más y todos van 0x60 más deprisa. Si se acaba un segundo plazo, sale la cara verde (0xE740):
esa atrapa siempre, aunque Mappy esté en la cama.

## Las camas elásticas

Mappy cae en una cama, rebota y sube. Al pasar por la altura de un piso sale hacia el lado que se pulse
(`rebota_paso`, 0x583F). Basta con pulsar en cualquier momento entre el piso de abajo y ese: el mando se va
juntando y se borra en cada piso (0x58A0). No se llega a todos los pisos: si encima de la cama hay techo, la
subida se corta antes (0x5855).

Cada caída gasta la cama (+6), que cambia de color: verde, azul, amarillo y rojo (`cama_paso`, 0x550C). A la
cuarta caída sin pisar un piso, la cama se rompe y Mappy cae hasta el fondo: una vida menos (0x5813). Pisar
cualquier piso deja nuevas todas las camas (`mueve_camas`, 0x54A4). Cada caída en la cama da 10 puntos.

Al salir, en el cuarto paso del salto se mira lo que hay delante: una pared, una puerta cerrada o el borde
devuelven a Mappy a la cama (`sale_der`, 0x58DA; `sale_izq`, 0x595E).

## Las puertas

Una puerta cerrada corta el paso a Mappy (`anda_delante`, 0x5660); a los gatos no, que la empujan. La puerta
que se mueve empuja a todo el que ande por su piso en los 0x18 píxeles de su hoja (`puerta_golpe`, 0x4D5F): un
gato empujado por Mappy da 50 puntos y se queda aturdido 0x40 turnos.

![Las puertas en la ronda 2](../imagenes/puerta.gif)

La GIF empieza 90 cuadros antes del primer gato empujado de la sesión (estado 0x1C) y sigue 120 más.

Las puertas de microondas, con su propio dibujo (0x4E9C), sueltan una onda al abrirlas (`suelta_onda`, 0x4F20). La onda
cruza el piso a 0x280 y se lleva a los gatos que encuentra. Cada puerta de microondas sirve una sola vez.

## Los puntos

| | puntos |
|---|---|
| radiocasete, televisor, ordenador, caja fuerte | 200, 300, 400, 500 |
| la pareja: el segundo objeto de la misma clase, justo detrás del primero | x2, x3, x4, x5 (la racha crece pareja a pareja) |
| el objeto con Goro escondido detrás | 1.000 de más |
| un gato empujado por una puerta | 50 |
| la onda, por 1 a 9 gatos | 400, 800, 1.200, 1.600, 2.000, 3.000, 4.000, 5.000, 6.000 (el doble si va Goro) |
| cada caída en la cama | 10 |
| la campana sobre un gato que bota (rondas 5-6) | 300 un gato, 1.000 Goro |
| un gato que cae por la trampilla (rondas 7-8) | 300 un gato, 1.000 Goro |

La racha (0xE06F) solo se pone a cero al empezar la ronda o la vida (`pon_objetos`, 0x51A5): coger dos
televisores seguidos da x2; si luego van dos ordenadores seguidos, x3. Mientras tanto, la clase del último
objeto cogido parpadea (`mueve_objetos`, 0x5268).

Hay tres vidas; una más a los 20.000 puntos y luego cada 40.000 (`empieza_puntos`, 0x7623). El récord empieza
en 20.000. Con ocho cifras, SCORE deja paso a CHAMPION (`parpadeos`, 0x7397).

## Las rondas

![La ronda 1 acabada y el paso a la 2](../imagenes/ronda.gif)

La ronda acaba al coger el octavo objeto. La mansión cambia cada dos rondas, y las puertas y las camas, en cada
una: está en [La mansión](LA-MANSION.html).
