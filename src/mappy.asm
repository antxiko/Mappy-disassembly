; ==========================================================================
; Mappy - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: AB, INIT 0x4016, y el nombre "MAPPY1"
;   0x4000..0x4016  (22 bytes)
DATA_cabecera:
	defb 041h,042h,016h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............
	defb 002h,04dh,041h,050h,050h,059h	; 4010

; ======================================================================
; CODIGO 0x4016..0x408e  (120 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
arranque:		; INIT: pila en 0xF000, registros del VDP, interrupcion en H.KEYI, la RAM de 0xE000 a cero, los graficos a la VRAM, el sonido y las 5 tareas; luego entra en el turno de tareas
	ld sp,0f000h		;4016   ; la pila de arranque; las tareas tienen la suya
	call pon_vdp		;4019   ; R0-R7 de la tabla 0x7797 (SCREEN 1, nombres en 0x0C00)
	ld a,0c3h		;401c   ; H.KEYI = jp 0x40A6: la interrupcion del VDP entra en el cuadro
	ld hl,040a6h		;401e   ; el salto a la rutina del cuadro...
	ld (0fd9ah),a		;4021   ; ...en H.KEYI: el `jp`...
	ld (0fd9bh),hl		;4024   ; ...y su destino
	xor a			;4027   ; 0xE000-0xEFFF a cero (4 KB)
	ld hl,0e000h		;4028   ; desde 0xE000...
	ld (hl),a			;402b
	ld de,0e001h		;402c   ; ...copiando cada byte en el siguiente...
	ld bc,01000h		;402f   ; ...4 KB
	ldir		;4032
	call pon_patrones		;4034   ; los patrones y los colores de la pantalla
	call pon_colores		;4037   ; la tabla de colores (0x0F80)
	call pon_letras_titulo		;403a   ; la parte del marcador y las letras
	call pon_colores_titulo		;403d   ; los 21 bytes de 0x62C6 en 0x0FC0
	call pon_sprites		;4040   ; los sprites (0x1000)
	call pon_sonido		;4043   ; el sonido a cero
	call pon_visor		;4046   ; la tabla de sprites
	call pon_tareas		;4049   ; las 5 tareas, con su pila
turno:		; El turno de tareas: en los cuadros pares la lista 0x408E (las tareas 0-3), en los impares la 0x4098 (la 0 y la 4)
	ld hl,0e006h		;404c
	inc (hl)			;404f   ; 0xE006: el turno cambia de lista cada vez
	ld a,(hl)			;4050   ; par o impar
	rra			;4051
	jr c,L_4059		;4052   ; impar: la lista corta
	ld hl,0408eh		;4054   ; par: lista 0x408E
	jr cede_siguiente		;4057   ; a la primera tarea de la lista
L_4059:
	ld hl,04098h		;4059   ; impar: lista 0x4098
	jr cede_siguiente		;405c   ; a la primera tarea de la lista
cede:		; Una tarea cede el turno: guarda su pila en su bloque (0xE002) y salta a la siguiente de la lista (0xE004 + 2); al llegar al 0xFFFF vuelve a empezar el turno
	ld hl,00000h		;405e   ; la pila de quien cede...
	add hl,sp			;4061   ; HL = SP: donde se ha quedado la tarea
	ex de,hl			;4062   ; a DE
	ld hl,(0e002h)		;4063   ; ...en el primer par de su bloque
	ld (hl),e			;4066   ; guardada en su bloque: byte bajo...
	inc l			;4067
	ld (hl),d			;4068   ; ...y alto
	ld hl,(0e004h)		;4069   ; la lista, un puesto mas alla
	ld a,l			;406c   ; el siguiente puesto de la lista (2 bytes mas)
	add a,002h		;406d
	ld l,a			;406f
	jr nc,cede_siguiente		;4070
	inc h			;4072   ; acarreo a la parte alta
cede_siguiente:		; Entra la tarea de la lista en HL: su bloque en 0xE002 y su pila de vuelta; `ret` la deja donde cedio
	ld (0e004h),hl		;4073
	ld e,(hl)			;4076   ; el bloque de la tarea, de la lista
	inc hl			;4077
	ld d,(hl)			;4078
	ex de,hl			;4079   ; a HL
	ld a,l			;407a   ; 0xFFFF acaba la lista: mira el byte bajo...
	cp 0ffh		;407b   ; 0xFFFF: lista acabada, otra vuelta
	jr nz,L_4085		;407d
	ld a,h			;407f   ; ...y el alto
	cp 0ffh		;4080
	jp z,turno		;4082   ; lista acabada: el turno siguiente
L_4085:
	ld (0e002h),hl		;4085   ; el bloque de la tarea...
	ld e,(hl)			;4088   ; ...su primer par es su pila...
	inc l			;4089
	ld d,(hl)			;408a   ; el byte alto de la pila guardada
	ex de,hl			;408b   ; HL = la pila
	ld sp,hl			;408c   ; ...y `ret` sigue donde cedio
	ret			;408d   ; a donde cedio la tarea

; ----------------------------------------------------------------------
; DATOS listas_tareas: Las dos listas del turno, terminadas en 0xFFFF: 0xEF00
;   0xEF20 0xEF40 0xEF60 (cuadros pares) y 0xEF00 0xEF80 (impares)
;   0x408e..0x409e  (16 bytes)
DATA_listas_tareas:
	defb 000h,0efh,020h,0efh,040h,0efh,060h,0efh,0ffh,0ffh,000h,0efh,080h,0efh,0ffh,0ffh	; 408e  .. .@.`.........

; ======================================================================
; CODIGO 0x409e..0x40e4  (70 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== TAREA 0: LA ESPERA (bloque 0xEF00) =====
; ----------------------------------------------------------------------
tarea0:		; La primera de las dos listas: abre la interrupcion del VDP (R1 = 0xE2) y espera parada; la interrupcion le rehace la pila (0xEF20)
	ld bc,0e201h		;409e   ; R1 = 0xE2: pantalla, sprites de 16x16 y la interrupcion abierta
	call 00047h		;40a1   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
L_40A4:
	jr L_40A4		;40a4   ; aqui se queda el Z80 hasta la interrupcion

; ----------------------------------------------------------------------
; ===== EL CUADRO (interrupcion) =====
; ----------------------------------------------------------------------
cuadro:		; La interrupcion del VDP, que no vuelve: pila de la tarea 0 de nuevo, cierra la interrupcion, cuenta el cuadro, sube los sprites, lee teclado y mando, da paso al sonido y a la musica, y cede
	ld sp,0ef20h		;40a6   ; la pila de la tarea 0, desde arriba: lo que hubiera se tira
	call 0013eh		;40a9   ; BIOS RDVDP - Reads VDP status register | RDVDP: leer el estado baja la peticion de interrupcion
	ld bc,0c201h		;40ac   ; R1 = 0xC2: sin la interrupcion mientras se trabaja
	call 00047h		;40af   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	ld a,(0e001h)		;40b2   ; 0xE001: el contador de cuadros
	inc a			;40b5   ; un cuadro mas
	ld (0e001h),a		;40b6
	call sube_sprites		;40b9   ; la tabla de sprites a la VRAM, girando
	call lee_teclado		;40bc   ; el teclado y el mando
	call sonido_cuadro		;40bf   ; el sonido
	call parpadeos		;40c2   ; los sprites de la copia
	call cede		;40c5   ; las demas tareas de la lista
	jr tarea0		;40c8   ; el resto del cuadro, parado en la tarea 0
pon_tareas:		; Las 5 tareas: a cada bloque de 0x20 bytes desde 0xEF00 su pila en +0x1E, y alli la direccion de arranque de la tabla 0x40E4
	ld de,040e4h		;40ca
	ld hl,0ef00h		;40cd   ; el primer bloque
	ld b,005h		;40d0   ; 5 tareas
L_40D2:
	ld a,l			;40d2   ; la pila de la tarea: el bloque + 0x1E
	add a,01eh		;40d3   ; la pila, 0x1E mas alla del principio del bloque...
	ld (hl),a			;40d5   ; ...en los dos primeros bytes del bloque
	inc l			;40d6
	ld (hl),h			;40d7
	ld l,a			;40d8   ; alli...
	ld a,(de)			;40d9   ; y en la pila, donde arranca
	ld (hl),a			;40da   ; ...la direccion de arranque, byte bajo...
	inc de			;40db
	inc l			;40dc
	ld a,(de)			;40dd
	ld (hl),a			;40de   ; ...y alto: el primer `ret` de la tarea la saca
	inc de			;40df
	inc l			;40e0   ; el bloque siguiente (0x20 mas: L ha pasado de +0x1F)
	djnz L_40D2		;40e1   ; las 5
	ret			;40e3

; ----------------------------------------------------------------------
; DATOS tareas_arranque: Donde arranca cada tarea: 0x409E (la espera), 0x72DC,
;   0x40F3 (la partida), 0x5BFA y 0x5D34
;   0x40e4..0x40ee  (10 bytes)
DATA_tareas_arranque:
	defb 09eh,040h,0dch,072h,0f3h,040h,0fah,05bh,034h,05dh	; 40e4  .@.r.@.[4]

; ======================================================================
; CODIGO 0x40ee..0x431e  (560 bytes)
; ======================================================================


tarea_vacia:		; Una tarea que solo cede: nadie la pone en la tabla de 0x40E4
	call cede		;40ee
	jr tarea_vacia		;40f1   ; para siempre

; ----------------------------------------------------------------------
; ===== TAREA 2: LA PARTIDA (bloque 0xEF40) =====
; ----------------------------------------------------------------------
tarea2:		; La partida: suena la musica del titulo, se pone la pantalla de presentacion y se espera al espacio (o al boton); luego la partida, ronda a ronda
	ld a,001h		;40f3   ; 0xF006: la musica del titulo
	ld (0f006h),a		;40f5   ; 0xF006: la voz 6
	call pon_record		;40f8   ; la puntuacion a cero y el record a 20000
presentacion:		; La presentacion: patrones y colores en la tabla de 0x2000/0x0F80 (R4 = 5, R3 = 0x3F), la pantalla del titulo y a esperar el espacio
	call borra_sprites		;40fb
	ld b,005h		;40fe   ; R4 = 5: los patrones desde 0x2800 (el logotipo y las letras del titulo)
	ld c,004h		;4100   ; R4...
	call 00047h		;4102   ; BIOS WRTVDP - Writes data in the VDP-register | ...WRTVDP
	ld b,03fh		;4105   ; R3 = 0x3F: los colores desde 0x0FC0
	ld c,003h		;4107   ; R3...
	call 00047h		;4109   ; BIOS WRTVDP - Writes data in the VDP-register | ...WRTVDP
	xor a			;410c   ; 0xE06E = 0: en la presentacion
	ld (0e06eh),a		;410d   ; 0xE06E = 0: no se pinta SCORE ni CHAMPION
	call pon_titulo		;4110   ; la pantalla del titulo
espera_espacio:		; Turno a turno hasta que se pulse el espacio o el boton (0xE70D, bits 4-5)
	ld a,(0e70dh)		;4113
	and 030h		;4116   ; espacio, Z o boton A (bit 4), X o boton B (bit 5)
	jr nz,empieza		;4118   ; pulsado: a jugar
	call cede		;411a   ; otro turno
	jp espera_espacio		;411d
empieza:		; La partida: R4 = 4 y R3 = 0x3E (los patrones del juego), la pantalla a 0x20, 3 vidas, ronda 1, puntuacion a cero
	ld b,004h		;4120   ; R4 = 4: los patrones desde 0x2000
	ld c,004h		;4122   ; R4...
	call 00047h		;4124   ; BIOS WRTVDP - Writes data in the VDP-register | ...WRTVDP
	ld b,03eh		;4127   ; R3 = 0x3E: los colores desde 0x0F80
	ld c,003h		;4129   ; R3...
	call 00047h		;412b   ; BIOS WRTVDP - Writes data in the VDP-register | ...WRTVDP
	xor a			;412e   ; la tabla de nombres a cero
	ld hl,00c00h		;412f   ; la tabla de nombres...
	ld bc,00300h		;4132   ; ...768 casillas...
	call 00056h		;4135   ; BIOS FILVRM - Fills VRAM with value | ...FILVRM
	ld a,001h		;4138   ; 0xE06E = 1: en partida
	ld (0e06eh),a		;413a   ; 0xE06E = 1: SCORE parpadea
	ld a,003h		;413d   ; 3 vidas
	ld (0e043h),a		;413f   ; 0xE043: las vidas
	ld a,001h		;4142   ; ronda 1 (0xE044 en binario, 0xE045 en BCD)
	ld (0e044h),a		;4144   ; 0xE044: la ronda en binario
	ld (0e045h),a		;4147   ; 0xE045: en BCD, para el marcador
	ld a,00bh		;414a   ; 0xE051 = 11: los sprites que se giran
	ld (0e051h),a		;414c   ; 0xE051: los 11 objetos con sprite (Mappy, Goro, la cara, 6 gatos y las 2 campanas)
	ld a,0ffh		;414f   ; 0xE04D-0xE050 = 0xFF
	ld (0e04dh),a		;4151   ; los objetos robados que quedan: todos
	ld (0e04eh),a		;4154   ; las puertas de microondas: todas
	ld (0e04fh),a		;4157   ; las campanas: todas
	ld (0e050h),a		;415a   ; las trampillas: todas
	xor a			;415d   ; 0xE03B (Mappy atrapado), 0xE03C (ronda acabada) y 0xE042 a cero
	ld (0e03bh),a		;415e   ; Mappy sin atrapar
	ld (0e03ch),a		;4161   ; la ronda sin acabar
	ld (0e042h),a		;4164   ; sin pausa
	call empieza_puntos		;4167   ; la puntuacion a cero y la primera vida extra
ronda:		; Una ronda: la pantalla, la mansion, los objetos, Mappy, los gatos y el marcador
	call borra_sprites		;416a   ; el decorado en blanco y el marcador
	call pon_mansion		;416d   ; la mansion de la ronda
	call pon_objetos		;4170   ; los objetos robados
	call pon_dificultad		;4173   ; velocidades y tiempo
	call pon_puertas		;4176   ; las puertas
	call pon_camas		;4179   ; las camas elasticas
	call pon_mappy		;417c   ; Mappy
	call pon_goro		;417f   ; Goro
	call pon_gato_reserva		;4182   ; el de 0xE740
	call pon_gatos		;4185   ; los gatos
	call pon_campanas		;4188   ; las campanas
	call pon_trampillas		;418b   ; las trampillas
	call pon_marcador		;418e   ; vidas y ronda en el marcador
	call cuenta_tiempo		;4191   ; el tiempo, un turno
	call mueve_mappy		;4194   ; Mappy, para que tenga su forma; OJO: en la ronda 1, 0xE70D aun guarda la tecla que empezo la partida y Mappy abre la puerta que tiene delante
	call mueve_campanas		;4197   ; las campanas
	call mueve_objetos		;419a   ; los objetos
	call mueve_puertas		;419d   ; las puertas
	call mueve_ondas		;41a0   ; las ondas
	call mueve_camas		;41a3   ; las camas
	call pinta_puntos		;41a6   ; la puntuacion
	ld a,001h		;41a9   ; 0xE073 = 1
	ld (0e073h),a		;41ab   ; 0xE073 = 1: que la tarea 4 pinte la pantalla
	ld hl,00030h		;41ae   ; 0x30 turnos parado antes de empezar
	ld (0e040h),hl		;41b1   ; los turnos de espera
	call espera		;41b4   ; a esperar
	ld a,001h		;41b7   ; la musica de la partida (0xF008/0xF009)
	ld (0f008h),a		;41b9   ; las dos voces de la musica
	ld (0f009h),a		;41bc   ; (la 8 y la 9)
	xor a			;41bf   ; y sus marcas de sonando a 0: empiezan de cero
	ld (0f108h),a		;41c0
	ld (0f109h),a		;41c3
ronda_turno:		; Un turno de la ronda (la partida va en los cuadros pares: 30 turnos por segundo): si 0xE042, solo el sonido apagado; si no, la musica que toque y todos los que se mueven
	ld a,(0e042h)		;41c6
	or a			;41c9   ; 0xE042: en pausa
	jp z,L_41D3		;41ca   ; sin pausa: a jugar
	call calla_musica		;41cd   ; en pausa: la musica calla...
	jp ronda_fin		;41d0   ; ...y nada se mueve
L_41D3:
	ld a,(0e03fh)		;41d3   ; 0xE03F: la musica de la prisa (0xF00A/0xF00B) o la normal
	or a			;41d6   ; 0xE03F: ya hay prisa
	jr nz,L_41E4		;41d7   ; con prisa, la otra musica
	ld a,001h		;41d9   ; la musica normal: se vuelve a pedir cada turno...
	ld (0f008h),a		;41db   ; ...y, como la peticion sin el bit 1 no corta la que suena,...
	ld (0f009h),a		;41de   ; ...al acabar empieza otra vez: el bucle de la musica
	jp L_41EC		;41e1   ; sigue
L_41E4:
	ld a,001h		;41e4   ; con prisa: las voces 10 y 11
	ld (0f00ah),a		;41e6   ; la musica de la prisa
	ld (0f00bh),a		;41e9   ; (la misma melodia mas deprisa)
L_41EC:
	ld (0e073h),a		;41ec   ; 0xE073 = 1: repintar la pantalla
	call cuenta_tiempo		;41ef   ; y los objetos de la ronda, en orden
	call mueve_mappy		;41f2   ; Mappy
	call mueve_goro		;41f5   ; Goro
	call mueve_gato_reserva		;41f8   ; la cara verde
	call mueve_gatos		;41fb   ; los gatos
	call mueve_campanas		;41fe   ; las campanas
	call mueve_objetos		;4201   ; los objetos robados
	call mueve_puertas		;4204   ; las puertas
	call mueve_ondas		;4207   ; las ondas
	call mueve_cartel		;420a   ; el cartel de puntos de la onda
	call mueve_trampillas		;420d   ; las trampillas
	call mueve_camas		;4210   ; las camas elasticas
	call pinta_puntos		;4213   ; la puntuacion
ronda_fin:		; Acabada la ronda (0xE03C) o atrapado Mappy (0xE03B): si no, cede y otro turno
	ld a,(0e03ch)		;4216
	or a			;4219   ; ronda acabada?
	jr nz,ronda_superada		;421a   ; si: a la siguiente
	ld a,(0e03bh)		;421c   ; Mappy atrapado?
	or a			;421f
	jp nz,atrapado		;4220   ; si: una vida menos
	call cede		;4223   ; ni una cosa ni otra: otro turno
	jp ronda_turno		;4226   ; a por el
ronda_superada:		; 0xE03C: la ronda acabada
	xor a			;4229
	ld (0e03ch),a		;422a   ; las dos marcas a cero
	ld (0e03bh),a		;422d
	call deja_acabar		;4230   ; que acabe lo que se mueve
	jp siguiente_ronda		;4233   ; la ronda siguiente
deja_acabar:		; La musica fuera y, turno a turno, se dejan acabar los gatos y las ondas (0xE500, 0xE510, 0xE540) hasta que no queda ninguna
	call calla_musica		;4236
	call cede		;4239   ; un turno
L_423C:
	ld a,001h		;423c   ; repintar la pantalla
	ld (0e073h),a		;423e
	call goro_acaba		;4241   ; Goro
	call gatos_acaban		;4244   ; los gatos
	call gato_reserva_acaba		;4247   ; la cara verde
	call mueve_ondas		;424a   ; las ondas
	call mueve_cartel		;424d   ; el cartel
	call pinta_puntos		;4250   ; la puntuacion
	ld a,(0e500h)		;4253   ; se espera mientras quede alguna onda (0xE500, 0xE510 o 0xE540)
	or a			;4256   ; la primera onda
	jr nz,L_4264		;4257
	ld a,(0e510h)		;4259   ; la segunda
	or a			;425c
	jr nz,L_4264		;425d
	ld a,(0e540h)		;425f   ; el cartel de puntos
	or a			;4262
	ret z			;4263   ; ninguna: acabado
L_4264:
	call cede		;4264   ; otro turno...
	jp L_423C		;4267   ; ...y otra vuelta
siguiente_ronda:		; La ronda siguiente: +1 en binario y en BCD, la pausa y la musica de fin de ronda (0xF004)
	ld a,(0e044h)		;426a
	inc a			;426d   ; la ronda en binario, +1
	ld (0e044h),a		;426e
	ld a,(0e045h)		;4271   ; y en BCD...
	add a,001h		;4274
	daa			;4276   ; ...con su ajuste decimal
	ld (0e045h),a		;4277
	ld a,0ffh		;427a   ; todo vuelve: objetos, puertas de microondas, campanas y trampillas
	ld (0e04dh),a		;427c
	ld (0e04eh),a		;427f
	ld (0e04fh),a		;4282
	ld (0e050h),a		;4285
	ld hl,00010h		;4288   ; 0x10 turnos
	ld (0e040h),hl		;428b   ; 0x10 turnos
	call espera		;428e   ; de espera
	ld a,001h		;4291   ; 0xF004: la musica de ronda superada
	ld (0f004h),a		;4293   ; la voz 4: ronda superada
	ld hl,00030h		;4296   ; 0x30 turnos y la ronda nueva
	ld (0e040h),hl		;4299   ; 0x30 turnos
	call espera		;429c   ; de espera
	jp ronda		;429f   ; y la ronda
atrapado:		; 0xE03B: Mappy atrapado: forma 0x14, se deja acabar lo que se mueve, una vida menos, la musica de la muerte y otra vez la ronda (o fin de partida)
	xor a			;42a2
	ld (0e03bh),a		;42a3   ; la marca a cero
	ld a,014h		;42a6   ; la forma de Mappy atrapado
	ld (0e701h),a		;42a8   ; 0xE701: la forma de Mappy
	call deja_acabar		;42ab   ; que acabe lo que se mueve
	ld a,(0e043h)		;42ae   ; una vida menos
	dec a			;42b1   ; una vida...
	ld (0e043h),a		;42b2   ; ...menos
	call guarda_objetos		;42b5   ; los objetos que quedan...
	call guarda_puertas		;42b8   ; ...las puertas de microondas...
	call guarda_campanas		;42bb   ; ...las campanas...
	call guarda_trampillas		;42be   ; ...y las trampillas se guardan para la vida siguiente
	ld hl,00010h		;42c1   ; 0x10 turnos
	ld (0e040h),hl		;42c4
	call espera		;42c7   ; de espera
	ld a,001h		;42ca   ; 0xF005: la musica de la muerte
	ld (0f005h),a		;42cc   ; la voz 5: Mappy atrapado
	ld hl,00050h		;42cf   ; 0x50 turnos
	ld (0e040h),hl		;42d2
	call espera		;42d5   ; de espera
	ld a,(0e043h)		;42d8   ; sin vidas: fin de partida
	or a			;42db   ; quedan vidas?
	jr z,fin_partida		;42dc   ; no: fin de la partida
	call pon_marcador		;42de   ; si: el marcador...
	jp ronda		;42e1   ; ...y la ronda otra vez, con lo que quedaba
fin_partida:		; GAME OVER en la pantalla, 0x60 turnos y vuelta a la presentacion
	call pon_game_over		;42e4
	ld hl,00060h		;42e7   ; 0x60 turnos
	ld (0e040h),hl		;42ea
	call espera		;42ed   ; de espera
	jp z,presentacion		;42f0   ; al volver Z siempre esta puesto (HL = 0): a la presentacion
espera:		; Espera los turnos de 0xE040 (de 2 cuadros), cediendo en cada uno
	ld hl,(0e040h)		;42f3
	dec hl			;42f6   ; un turno menos
	ld (0e040h),hl		;42f7
	ld a,h			;42fa
	or l			;42fb   ; a cero?
	ret z			;42fc   ; si: vuelve con Z
	call cede		;42fd   ; no: cede
	jr espera		;4300   ; y otra vez
pon_game_over:		; GAME OVER en el centro con una linea en blanco encima y otra debajo
	ld hl,0432ah		;4302
	ld de,00d6ah		;4305   ; la fila de encima
	call pon_texto		;4308
	ld hl,0431eh		;430b   ; GAME OVER
	ld de,00d8ah		;430e   ; en la fila 12
	call pon_texto		;4311
	ld hl,0432ah		;4314   ; la fila de debajo
	ld de,00daah		;4317
	call pon_texto		;431a
	ret			;431d

; ----------------------------------------------------------------------
; DATOS txt_game_over: " GAME OVER " y una linea de 11 espacios, cada uno
;   terminado en 0xFF
;   0x431e..0x4336  (24 bytes)
DATA_txt_game_over:
	defb 020h,047h,041h,04dh,045h,020h,04fh,056h,045h,052h,020h,0ffh,020h,020h,020h,020h	; 431e   GAME OVER .    
	defb 020h,020h,020h,020h,020h,020h,020h,0ffh	; 432e         .

; ======================================================================
; CODIGO 0x4336..0x43b1  (123 bytes)
; ======================================================================


calla_musica:		; Las 4 voces de la musica de la partida apagadas (0xF008-0xF00B y sus 0xF108-0xF10B)
	xor a			;4336
	ld (0f008h),a		;4337   ; la voz 8...
	ld (0f108h),a		;433a   ; ...y su marca de sonando
	ld (0f009h),a		;433d   ; la 9
	ld (0f109h),a		;4340
	ld (0f00ah),a		;4343   ; la 10
	ld (0f10ah),a		;4346
	ld (0f00bh),a		;4349   ; la 11
	ld (0f10bh),a		;434c
	ret			;434f
pon_titulo:		; La pantalla del titulo: borrada, el record y la puntuacion, el logotipo (4 filas de 20) y los textos
	xor a			;4350
	ld hl,00c00h		;4351   ; la tabla de nombres...
	ld bc,00300h		;4354
	call 00056h		;4357   ; BIOS FILVRM - Fills VRAM with value | ...a cero (FILVRM)
	ld hl,0442ah		;435a   ; la cabecera: SCORE (0x442A, patrones 0x2B-0x2F)...
	ld de,00c26h		;435d   ; SCORE, en la fila 1
	call pon_texto		;4360
	ld hl,04427h		;4363   ; ...y HI-SCORE (0x4427, 0x28-0x2F)
	ld de,00c31h		;4366   ; HI-SCORE
	call pon_texto		;4369
	ld hl,0e060h		;436c   ; el record (0xE060)
	ld de,00c51h		;436f   ; el record, en la fila 2
	call pinta_bcd		;4372
	ld hl,0e046h		;4375   ; la puntuacion (0xE046)
	ld de,00c44h		;4378   ; la puntuacion
	call pinta_bcd		;437b
	ld hl,043b1h		;437e   ; las 4 filas del logotipo MAPPY
	ld de,00ca5h		;4381   ; la primera fila del logotipo, columna 5 de la fila 5
	ld bc,00015h		;4384   ; 21 casillas
	call 0005ch		;4387   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,043c6h		;438a   ; la segunda
	ld de,00cc5h		;438d
	ld bc,00014h		;4390
	call 0005ch		;4393   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,043dah		;4396   ; la tercera
	ld de,00ce5h		;4399
	ld bc,00014h		;439c
	call 0005ch		;439f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,043eeh		;43a2   ; la cuarta
	ld de,00d05h		;43a5
	ld bc,00014h		;43a8
	call 0005ch		;43ab   ; BIOS LDIRVM - Block transfers to VRAM from memory
	jp pon_titulo_textos		;43ae   ; y los textos

; ----------------------------------------------------------------------
; DATOS logotipo: El logotipo MAPPY: 4 filas de patrones (21, 20, 20 y 20)
;   para 0x0CA5, 0x0CC5, 0x0CE5 y 0x0D05
;   0x43b1..0x4402  (81 bytes)
DATA_logotipo:
	defb 062h,066h,060h,06ch,06fh,060h,075h,079h,060h,07eh,081h,082h,086h,081h,08ah,08eh	; 43b1  bf`lo`uy`~......
	defb 092h,081h,097h,09bh,09eh,063h,061h,069h,06dh,070h,060h,076h,07ah,07ch,07fh,061h	; 43c1  .....caimp`vz|.a
	defb 083h,087h,061h,08bh,08fh,093h,061h,098h,09ch,064h,067h,06ah,061h,071h,073h,077h	; 43d1  ..a...a..dgjaqsw
	defb 061h,07dh,07fh,061h,084h,088h,061h,08ch,090h,094h,095h,099h,09dh,065h,068h,06bh	; 43e1  a}.a..a......ehk
	defb 06eh,072h,074h,078h,07bh,061h,080h,061h,085h,089h,061h,08dh,091h,060h,096h,09ah	; 43f1  nrtx{a.a..a..`..
	defb 060h	; 4401

; ======================================================================
; CODIGO 0x4402..0x4427  (37 bytes)
; ======================================================================


pon_titulo_textos:		; PUSH SPACE KEY, la marca namcot (patrones 0xA0-0xA7), el copyright y ALL RIGHTS RESERVED
	ld hl,0445bh		;4402
	ld de,00d68h		;4405   ; PUSH SPACE KEY, fila 11
	call pon_texto		;4408
	ld hl,0446ah		;440b   ; la marca namcot...
	ld de,00debh		;440e   ; ...fila 15
	call pon_texto		;4411
	ld hl,04430h		;4414   ; el copyright...
	ld de,00e64h		;4417   ; ...fila 19
	call pon_texto		;441a
	ld hl,04447h		;441d   ; ALL RIGHTS RESERVED...
	ld de,00ea6h		;4420   ; ...fila 21
	call pon_texto		;4423
	ret			;4426

; ----------------------------------------------------------------------
; DATOS txt_titulo: Los textos del titulo, cada uno con 0xFF: HI-SCORE
;   (patrones 0x28-0x2F; SCORE son los 5 ultimos), "@ 1983 1984 NAMCO LTD>" (@
;   = el simbolo de copyright, > = el punto), "ALL RIGHTS RESERVED", PUSH
;   SPACE KEY (letras en azul claro, 0x01-0x1A) y la marca namcot (0xA0-0xA7)
;   0x4427..0x4473  (76 bytes)
DATA_txt_titulo:
	defb 028h,029h,02ah,02bh,02ch,02dh,02eh,02fh,0ffh,040h,020h,031h,039h,038h,033h,020h	; 4427  ()*+,-./.@ 1983 
	defb 031h,039h,038h,034h,020h,04eh,041h,04dh,043h,04fh,020h,04ch,054h,044h,03eh,0ffh	; 4437  1984 NAMCO LTD>.
	defb 041h,04ch,04ch,020h,052h,049h,047h,048h,054h,053h,020h,052h,045h,053h,045h,052h	; 4447  ALL RIGHTS RESER
	defb 056h,045h,044h,0ffh,010h,015h,013h,008h,020h,013h,010h,001h,003h,005h,020h,00bh	; 4457  VED..... ..... .
	defb 005h,019h,0ffh,0a0h,0a1h,0a2h,0a3h,0a4h,0a5h,0a6h,0a7h,0ffh	; 4467  ............

; ======================================================================
; CODIGO 0x4473..0x458d  (282 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MAPPY (0xE700) =====
; ----------------------------------------------------------------------
pon_mappy:		; Mappy al empezar la ronda: activo, Y = 0xA0, X = 0x188 (abajo a la derecha, en la cama elastica), color 5, estado 0, mirando a la izquierda
	ld a,001h		;4473
	ld (0e700h),a		;4475   ; activo
	ld a,0a0h		;4478   ; Y (0xE705)
	ld (0e705h),a		;447a   ; Y
	ld hl,00188h		;447d   ; X (0xE707, 16 bits: la mansion es mas ancha que la pantalla)
	ld (0e707h),hl		;4480   ; X
	xor a			;4483
	ld (0e704h),a		;4484   ; las fracciones de la Y...
	ld (0e706h),a		;4487   ; ...y de la X
	ld hl,00000h		;448a
	ld (0e709h),hl		;448d   ; velocidad vertical...
	ld (0e70bh),hl		;4490   ; ...y horizontal, a cero
	ld a,005h		;4493   ; color 5, azul claro
	ld (0e702h),a		;4495   ; el color
	ld a,000h		;4498   ; estado 0 (0xE703)
	ld (0e703h),a		;449a   ; el estado
	ld a,001h		;449d   ; 0xE710 = 1: mirando a la izquierda
	ld (0e710h),a		;449f   ; el sentido
	ret			;44a2
mueve_mappy:		; Mappy en un turno: lo mueve (0x5553); si anda por un piso (estado 2), mira si pisa un objeto; con el espacio, la puerta que tenga delante; luego su forma y el desplazamiento de la pantalla
	ld ix,0e700h		;44a3
	xor a			;44a7   ; 0xE056 = 0: el que se mueve es Mappy
	ld (0e056h),a		;44a8   ; 0xE056: quien se mueve
	call mueve		;44ab   ; mover
	ld a,(0e703h)		;44ae   ; solo andando por un piso (estado 2)
	cp 002h		;44b1   ; andando?
	jp nz,mappy_al_fondo		;44b3   ; si no, ni objetos ni puertas
	ld a,(0e705h)		;44b6   ; la casilla bajo sus pies (Y + 4, X + 8)
	add a,004h		;44b9   ; los pies: Y + 4...
	ld hl,(0e707h)		;44bb   ; ...y el centro: X + 8
	ld de,00008h		;44be
	add hl,de			;44c1
	call casilla		;44c2   ; la casilla
	cp 080h		;44c5   ; 0x80-0x9F: un objeto robado (cada uno son 2x2 casillas)
	jp c,mappy_puerta		;44c7   ; por debajo de 0x80: no es un objeto
	cp 0a0h		;44ca   ; 0xA0 o mas: tampoco
	jp nc,mappy_puerta		;44cc
	bit 1,a		;44cf   ; la mitad derecha del objeto: una casilla a la izquierda
	jr z,L_44D4		;44d1   ; la mitad izquierda: ya esta
	dec l			;44d3   ; la derecha: una casilla atras
L_44D4:
	ld iy,0e200h		;44d4   ; busca el objeto en la lista de 0xE200 por su casilla
	ld de,00010h		;44d8   ; 0x10 bytes por objeto
	ld a,(0e053h)		;44db   ; cuantos hay
	ld b,a			;44de
L_44DF:
	ld a,(iy+002h)		;44df   ; su casilla, byte bajo...
	cp l			;44e2
	jr nz,L_44EC		;44e3
	ld a,(iy+003h)		;44e5   ; ...y alto
	cp h			;44e8
	jp z,L_44F1		;44e9   ; es este
L_44EC:
	add iy,de		;44ec   ; el siguiente
	djnz L_44DF		;44ee
	ret			;44f0   ; no esta en la lista: nada
L_44F1:
	ld a,001h		;44f1   ; cogido: +4 = 1 (lo cobra 0x5268)
	ld (iy+004h),a		;44f3   ; +4 = 1: cogido
mappy_puerta:		; Con el espacio o el boton (0xE70D, bits 4-5): de la casilla de Mappy hacia donde mira, hasta el borde de la pantalla (0xE067/0xE068), la primera puerta (casillas 0x60-0x65); si esta en la lista de 0xE300, se le pide que se mueva (+0 = 3)
	ld a,(0e70dh)		;44f6
	and 030h		;44f9   ; espacio o boton
	jp z,mappy_al_fondo		;44fb   ; sin pulsar: nada
	ld a,(0e705h)		;44fe   ; la casilla de Mappy otra vez
	add a,004h		;4501
	ld hl,(0e707h)		;4503
	ld de,00008h		;4506
	add hl,de			;4509
	call casilla		;450a   ; HL = su direccion en el mapa
	ld a,(0e710h)		;450d   ; 0xE710 = 0: mirando a la derecha, se busca hacia la derecha
	or a			;4510   ; 0xE710: hacia donde mira
	jr nz,L_452C		;4511   ; a la izquierda
	ld a,l			;4513   ; las casillas que quedan hasta la columna 0xE067
	and 03fh		;4514   ; la columna de Mappy (0-63)...
	ld c,a			;4516
	ld a,(0e067h)		;4517   ; ...hasta el borde derecho de la pantalla
	sub c			;451a
	inc a			;451b
	ld b,a			;451c   ; B = cuantas casillas mirar
L_451D:
	ld a,(hl)			;451d   ; una puerta: casillas 0x60-0x65
	cp 060h		;451e   ; por debajo de 0x60, no...
	jr c,L_4526		;4520
	cp 066h		;4522   ; ...0x60-0x65: una puerta
	jr c,L_4545		;4524
L_4526:
	inc hl			;4526   ; la casilla siguiente a la derecha
	djnz L_451D		;4527
	jp mappy_al_fondo		;4529   ; sin puerta a la vista: nada
L_452C:
	ld a,(0e068h)		;452c   ; mirando a la izquierda: hasta la columna 0xE068
	ld c,a			;452f   ; C = la columna del borde izquierdo
	ld a,l			;4530
	and 03fh		;4531
	sub c			;4533   ; cuantas hasta el
	inc a			;4534
	ld b,a			;4535
L_4536:
	ld a,(hl)			;4536   ; la casilla
	cp 060h		;4537
	jr c,L_453F		;4539
	cp 066h		;453b
	jr c,L_4545		;453d
L_453F:
	dec hl			;453f   ; la siguiente a la izquierda
	djnz L_4536		;4540
	jp mappy_al_fondo		;4542   ; sin puerta: nada
L_4545:
	ld ix,0e300h		;4545   ; la puerta en la lista de 0xE300 por su casilla
	ld a,(0e054h)		;4549   ; las puertas de la lista...
	ld b,a			;454c
L_454D:
	ld a,(ix+002h)		;454d   ; ...con su casilla: byte bajo...
	cp l			;4550
	jr nz,L_4559		;4551
	ld a,(ix+003h)		;4553   ; ...y alto
	cp h			;4556
	jr z,L_4563		;4557   ; esta
L_4559:
	ld de,00010h		;4559   ; la siguiente puerta
	add ix,de		;455c
	djnz L_454D		;455e
	jp mappy_al_fondo		;4560   ; no es de la lista (la otra hoja de una puerta): nada
L_4563:
	ld (ix+000h),003h		;4563   ; +0 = 3: que se abra o se cierre
	jp mappy_al_fondo		;4567   ; y sigue
mappy_al_fondo:		; En el estado 0x0E con la Y a 0xB0 o mas, Mappy ha caido al fondo: atrapado (0xE03B)
	ld a,(0e703h)		;456a
	cp 00eh		;456d   ; estado 0x0E: cayendo
	jr nz,mappy_forma		;456f
	ld a,(0e705h)		;4571   ; por debajo de 0xB0
	cp 0b0h		;4574   ; hasta 0xB0
	jr c,mappy_forma		;4576
	ld a,001h		;4578   ; 0xE03B = 1: Mappy atrapado (ha caido al fondo sin cama)
	ld (0e03bh),a		;457a   ; atrapado
	ret			;457d
mappy_forma:		; La forma de Mappy segun su estado (tabla 0x458D)
	ld a,(0e703h)		;457e
	ld e,a			;4581   ; el estado como indice (es par)
	ld d,000h		;4582
	ld hl,0458dh		;4584   ; en la tabla de saltos
	add hl,de			;4587
	ld a,(hl)			;4588   ; el puntero...
	inc hl			;4589
	ld h,(hl)			;458a   ; ...a HL...
	ld l,a			;458b
	jp (hl)			;458c   ; ...y alla

; ----------------------------------------------------------------------
; DATOS mappy_formas_salto: Los saltos de 0x458C, uno por estado (el estado es
;   par): andando, saltando, cayendo, en la cama...
;   0x458d..0x45c9  (60 bytes)
DATA_mappy_formas_salto:
	defb 0c9h,045h,0c9h,045h,0fch,045h,0fch,045h,000h,046h,000h,046h,004h,046h,004h,046h	; 458d  .E.E.E.E.F.F.F.F
	defb 004h,046h,004h,046h,0fch,045h,0fch,045h,000h,046h,000h,046h,0c9h,045h,0c9h,045h	; 459d  .F.F.E.E.F.F.E.E
	defb 0c9h,045h,0c9h,045h,0c9h,045h,0c9h,045h,0c9h,045h,0c9h,045h,004h,046h,004h,046h	; 45ad  .E.E.E.E.E.E.F.F
	defb 0c9h,045h,0c9h,045h,004h,046h,004h,046h,0c9h,045h,0c9h,045h	; 45bd  .E.E.F.F.E.E

; ======================================================================
; CODIGO 0x45c9..0x4738  (367 bytes)
; ======================================================================


mappy_anda:		; Andando o parado: formas 0x00/0x04 (a la derecha) o 0x18/0x1C (a la izquierda), por el bit 2 de la X (dos pasos); parado, la 0x00 o la 0x18
	ld hl,(0e70bh)		;45c9
	ld a,l			;45cc   ; 0xE709-0xE70C: velocidades; si no hay ninguna, esta parado
	or h			;45cd
	ld a,(0e710h)		;45ce   ; el sentido
	jr nz,L_45DE		;45d1   ; se mueve: forma segun la X
	or a			;45d3   ; parado: mirando a la derecha...
	jr nz,L_45DA		;45d4
	ld a,000h		;45d6   ; ...la forma 0x00
	jr mappy_pon_forma		;45d8
L_45DA:
	ld a,018h		;45da   ; ...a la izquierda, la 0x18
	jr mappy_pon_forma		;45dc
L_45DE:
	or a			;45de
	ld a,(0e707h)		;45df   ; la X: el bit 2 cambia cada 4 pixeles
	jr nz,L_45F0		;45e2   ; a la izquierda
	bit 2,a		;45e4   ; a la derecha: un paso...
	jr nz,L_45EC		;45e6
	ld a,000h		;45e8   ; 0x00
	jr mappy_pon_forma		;45ea
L_45EC:
	ld a,004h		;45ec   ; 0x04
	jr mappy_pon_forma		;45ee
L_45F0:
	bit 2,a		;45f0   ; a la izquierda...
	jr nz,L_45F8		;45f2
	ld a,018h		;45f4   ; 0x18
	jr mappy_pon_forma		;45f6
L_45F8:
	ld a,01ch		;45f8   ; 0x1C
	jr mappy_pon_forma		;45fa
mappy_forma_08:		; Forma 0x08
	ld a,008h		;45fc
	jr mappy_pon_forma		;45fe
mappy_forma_20:		; Forma 0x20
	ld a,020h		;4600
	jr mappy_pon_forma		;4602
mappy_salta:		; En el aire: forma 0x0C o 0x10 por el bit 2 de la Y
	ld a,(0e705h)		;4604
	bit 2,a		;4607   ; el bit 2 de la Y
	jr nz,L_460F		;4609
	ld a,00ch		;460b   ; 0x0C
	jr mappy_pon_forma		;460d
L_460F:
	ld a,010h		;460f   ; 0x10
	jr mappy_pon_forma		;4611
mappy_pon_forma:		; La forma en 0xE701; en el estado 0x10, 10 puntos por turno; y el desplazamiento de la pantalla segun la X
	ld (0e701h),a		;4613
	ld a,(0e703h)		;4616   ; el estado
	cp 010h		;4619   ; 0x10: cae en la cama
	jr nz,L_4623		;461b
	ld hl,00001h		;461d   ; 0x0001 = 10 puntos (la puntuacion es BCD con un 0 detras)
	call suma_puntos		;4620   ; 10 puntos
L_4623:
	ld hl,(0e707h)		;4623   ; la pantalla sigue a Mappy: con la X por debajo de 0x68, 0; por encima de 0x148, 0xE0; si no, X - 0x68
	ld a,h			;4626   ; la parte alta de la X
	or a			;4627
	ld a,l			;4628   ; la baja
	jr nz,L_4631		;4629   ; X de 0x100 o mas
	cp 068h		;462b   ; por debajo de 0x68: la pantalla al principio
	jr c,L_4643		;462d
	jr L_4635		;462f
L_4631:
	cp 048h		;4631   ; a 0x148 o mas: al final
	jr nc,L_463E		;4633
L_4635:
	ld hl,(0e707h)		;4635   ; si no, la X - 0x68: Mappy en el centro
	ld de,0ff98h		;4638
	add hl,de			;463b
	jr L_4646		;463c
L_463E:
	ld hl,000e0h		;463e   ; el final: 0xE0
	jr L_4646		;4641
L_4643:
	ld hl,00000h		;4643   ; el principio: 0
L_4646:
	ld (0e065h),hl		;4646   ; 0xE065: el desplazamiento de la pantalla
	ret			;4649

; ----------------------------------------------------------------------
; ===== GORO, EL JEFE DE LOS GATOS (0xE720) =====
; ----------------------------------------------------------------------
pon_goro:		; Goro al empezar la ronda: activo, Y = 0x40, X = 0x16F, forma 0x24, color 6 (rojo oscuro), estado 0, mirando a la izquierda
	ld a,001h		;464a
	ld (0e720h),a		;464c   ; activo
	ld a,040h		;464f
	ld (0e725h),a		;4651   ; Y
	ld hl,0016fh		;4654
	ld (0e727h),hl		;4657   ; X
	xor a			;465a
	ld (0e724h),a		;465b   ; las fracciones de la Y...
	ld (0e726h),a		;465e   ; ...y de la X
	ld hl,00000h		;4661
	ld (0e729h),hl		;4664   ; velocidades a cero
	ld (0e72bh),hl		;4667
	ld a,024h		;466a
	ld (0e721h),a		;466c   ; la forma
	ld a,006h		;466f
	ld (0e722h),a		;4671   ; el color
	ld a,000h		;4674
	ld (0e723h),a		;4676   ; el estado
	xor a			;4679
	ld (0e734h),a		;467a   ; el turno de la tabla de pisos
	ld (0e732h),a		;467d   ; el piso de la cama
	ld a,001h		;4680
	ld (0e730h),a		;4682   ; 0xE730: el sentido
	ret			;4685
mueve_goro:		; Goro en un turno: si anda por un piso y pasa por encima de un objeto robado distinto del ultimo, se esconde detras (estado 0x30); decide el sentido (hacia Mappy, o hacia el piso de 0xE732 si esta en la cama), las ondas y el choque con Mappy, y lo mueve
	ld a,(0e720h)		;4686
	or a			;4689   ; activo?
	ret z			;468a
	ld ix,0e720h		;468b   ; IX = Goro
	ld a,001h		;468f   ; 0xE056 = 1: el que se mueve es Goro
	ld (0e056h),a		;4691   ; 0xE056 = 1
	ld a,(0e723h)		;4694   ; en la cama elastica (0x10/0x12)
	cp 010h		;4697   ; 0x10/0x12: en la cama
	jr z,goro_cama		;4699
	cp 012h		;469b
	jr z,goro_cama		;469d
	cp 002h		;469f   ; andando?
	jr nz,L_46D0		;46a1   ; si no, solo el sentido
	ld a,(0e725h)		;46a3   ; la casilla bajo sus pies
	add a,004h		;46a6   ; los pies
	ld hl,(0e727h)		;46a8
	ld de,00008h		;46ab
	add hl,de			;46ae
	call casilla		;46af   ; la casilla
	ld b,a			;46b2   ; guardada en B
	and 0e0h		;46b3   ; 0x80-0x9F: un objeto robado...
	cp 080h		;46b5   ; 0x80-0x9F: un objeto robado
	jr nz,L_46CC		;46b7
	ld a,(0e733h)		;46b9   ; la casilla de antes
	ld c,a			;46bc
	and 0e0h		;46bd   ; tambien un objeto?
	cp 080h		;46bf
	jr nz,L_46CC		;46c1
	ld a,c			;46c3   ; ...distinto del de la vez anterior (0xE733)
	cp b			;46c4   ; y distinta de la de ahora? (la otra mitad no cuenta)
	jr z,L_46CC		;46c5
	ld a,030h		;46c7   ; estado 0x30: escondido detras del objeto
	ld (0e723h),a		;46c9   ; a esconderse
L_46CC:
	ld a,b			;46cc
	ld (0e733h),a		;46cd   ; la casilla, para la vez siguiente
L_46D0:
	ld a,(0e730h)		;46d0   ; el sentido: 0xE730 = 0 derecha (1), si no izquierda (4)
	or a			;46d3   ; el sentido: 0...
	jr nz,L_46DA		;46d4
	ld a,001h		;46d6   ; ...derecha (bit 0 del mando)...
	jr L_46DC		;46d8
L_46DA:
	ld a,004h		;46da   ; ...o izquierda (bit 2)
L_46DC:
	ld (0e72dh),a		;46dc   ; el mando de Goro (+0x0D)
	jr L_4700		;46df
goro_cama:		; En la cama: sigue subiendo hasta el piso de 0xE732; alli sale hacia donde mira
	ld a,(0e732h)		;46e1
	add a,008h		;46e4   ; el piso de la tabla + 8...
	ld hl,0e725h		;46e6
	cp (hl)			;46e9   ; ...contra la Y
	jp c,L_46FB		;46ea   ; aun por debajo: sigue en la cama
	ld a,(0e730h)		;46ed   ; alcanzado: sale hacia donde mira
	or a			;46f0
	jr nz,L_46F7		;46f1
	ld a,001h		;46f3
	jr L_46FD		;46f5
L_46F7:
	ld a,004h		;46f7
	jr L_46FD		;46f9
L_46FB:
	ld a,000h		;46fb   ; 0: sin mando (sigue en la cama)
L_46FD:
	ld (0e72dh),a		;46fd   ; el mando
L_4700:
	call ondas_gato		;4700   ; las ondas y el choque con Mappy
	call choca_mappy		;4703   ; y el choque con Mappy
	ld a,(0e03bh)		;4706   ; atrapado: no se mueve mas
	or a			;4709
	ret nz			;470a
	xor a			;470b
	ld (0e058h),a		;470c   ; 0xE058: cambio de piso
	ld ix,0e720h		;470f
	call mueve		;4713   ; lo mueve; si cambia de piso (0xE058), el piso siguiente de la tabla 0x4738
	ld a,(0e058h)		;4716   ; cambio de piso?
	or a			;4719   ; no: su forma
	jr z,$+38		;471a
	xor a			;471c
	ld (0e058h),a		;471d   ; la marca a cero
	ld a,(0e734h)		;4720   ; el turno siguiente de la tabla...
	inc a			;4723
	and 007h		;4724   ; ...de 8
	ld (0e734h),a		;4726
	ld hl,04738h		;4729   ; en la tabla de pisos
	add a,l			;472c
	ld l,a			;472d
	jr nc,L_4731		;472e
	inc h			;4730
L_4731:
	ld a,(hl)			;4731
	ld (0e732h),a		;4732   ; 0xE732: el piso al que subira
	jp goro_forma		;4735   ; su forma

; ----------------------------------------------------------------------
; DATOS goro_pisos: Los pisos a los que sube Goro en la cama, por turno: 0x40,
;   0x60, 0x80, 0xA0, 0xA0, 0x80, 0x60, 0x40
;   0x4738..0x4740  (8 bytes)
DATA_goro_pisos:
	defb 040h,060h,080h,0a0h,0a0h,080h,060h,040h	; 4738  @`....`@

; ======================================================================
; CODIGO 0x4740..0x474f  (15 bytes)
; ======================================================================


goro_forma:		; La forma de Goro segun su estado (tabla 0x474F)
	ld a,(0e723h)		;4740
	ld e,a			;4743   ; el estado como indice
	ld d,000h		;4744
	ld hl,0474fh		;4746   ; en la tabla de saltos
	add hl,de			;4749
	ld a,(hl)			;474a
	inc hl			;474b
	ld h,(hl)			;474c
	ld l,a			;474d
	jp (hl)			;474e   ; y alla

; ----------------------------------------------------------------------
; DATOS goro_formas_salto: Los saltos de 0x474E, uno por estado
;   0x474f..0x478b  (60 bytes)
DATA_goro_formas_salto:
	defb 08bh,047h,08bh,047h,0cch,047h,0cch,047h,0d0h,047h,0d0h,047h,0d4h,047h,0d4h,047h	; 474f  .G.G.G.G.G.G.G.G
	defb 0d4h,047h,0d4h,047h,0cch,047h,0cch,047h,0d0h,047h,0d0h,047h,0e3h,047h,0e3h,047h	; 475f  .G.G.G.G.G.G.G.G
	defb 0e3h,047h,0e3h,047h,0e7h,047h,0e7h,047h,0e7h,047h,0e7h,047h,0d4h,047h,0d4h,047h	; 476f  .G.G.G.G.G.G.G.G
	defb 08bh,047h,08bh,047h,0d4h,047h,0d4h,047h,08bh,047h,08bh,047h	; 477f  .G.G.G.G.G.G

; ======================================================================
; CODIGO 0x478b..0x496f  (484 bytes)
; ======================================================================


goro_anda:		; Andando: formas 0x24/0x28/0x2C/0x28 a la derecha y 0x40/0x44/0x48/0x44 a la izquierda (bits 2-3 de la X)
	ld a,(0e730h)		;478b
	or a			;478e
	ld a,(0e727h)		;478f   ; el bit 3 y el bit 2 de la X: 4 pasos
	jr nz,L_47B0		;4792   ; a la izquierda
	bit 3,a		;4794
	jr nz,L_47A4		;4796
	bit 2,a		;4798
	jr nz,L_47A0		;479a
	ld a,024h		;479c   ; 0x24
	jr goro_pon_forma		;479e
L_47A0:
	ld a,028h		;47a0   ; 0x28
	jr goro_pon_forma		;47a2
L_47A4:
	bit 2,a		;47a4
	jr nz,L_47AC		;47a6
	ld a,02ch		;47a8   ; 0x2C
	jr goro_pon_forma		;47aa
L_47AC:
	ld a,028h		;47ac   ; 0x28
	jr goro_pon_forma		;47ae
L_47B0:
	bit 3,a		;47b0
	jr nz,L_47C0		;47b2
	bit 2,a		;47b4
	jr nz,L_47BC		;47b6
	ld a,040h		;47b8   ; 0x40
	jr goro_pon_forma		;47ba
L_47BC:
	ld a,044h		;47bc   ; 0x44
	jr goro_pon_forma		;47be
L_47C0:
	bit 2,a		;47c0
	jr nz,L_47C8		;47c2
	ld a,048h		;47c4   ; 0x48
	jr goro_pon_forma		;47c6
L_47C8:
	ld a,044h		;47c8   ; 0x44
	jr goro_pon_forma		;47ca
goro_forma_30:		; Forma 0x30
	ld a,030h		;47cc
	jr goro_pon_forma		;47ce
goro_forma_4c:		; Forma 0x4C
	ld a,04ch		;47d0
	jr goro_pon_forma		;47d2
goro_salta:		; En el aire: 0x34 o 0x38 por el bit 2 de la Y
	ld a,(0e725h)		;47d4
	bit 2,a		;47d7
	jr nz,L_47DF		;47d9
	ld a,034h		;47db   ; 0x34
	jr goro_pon_forma		;47dd
L_47DF:
	ld a,038h		;47df   ; 0x38
	jr goro_pon_forma		;47e1
goro_forma_3c:		; Forma 0x3C
	ld a,03ch		;47e3
	jr goro_pon_forma		;47e5
goro_forma_nada:		; Sin cambio de forma
	ret			;47e7
goro_pon_forma:		; La forma en 0xE721
	ld (0e721h),a		;47e8
	ret			;47eb
goro_acaba:		; Goro mientras acaba la ronda: si lo arrastra una onda (0x24-0x28), se mueve; si no, solo las ondas
	ld a,(0e720h)		;47ec
	or a			;47ef   ; activo?
	ret z			;47f0
	ld ix,0e720h		;47f1   ; IX = Goro
	ld a,001h		;47f5
	ld (0e056h),a		;47f7   ; 0xE056 = 1
	ld a,(0e723h)		;47fa   ; el estado
	cp 024h		;47fd   ; 0x24, 0x26 y 0x28: arrastrado o saliendo
	jr z,L_480D		;47ff
	cp 026h		;4801
	jr z,L_480D		;4803
	cp 028h		;4805
	jr z,L_480D		;4807
	call ondas_gato		;4809   ; si no, solo las ondas
	ret			;480c
L_480D:
	call mueve		;480d   ; arrastrado: se mueve
	ret			;4810

; ----------------------------------------------------------------------
; ===== EL GATO DE RESERVA (0xE740) =====
; ----------------------------------------------------------------------
pon_gato_reserva:		; El gato de 0xE740, apagado: Y = 0xBF, X = 0x200, forma 0x78, color 2 (verde), estado 0x2C
	xor a			;4811
	ld (0e740h),a		;4812   ; apagado
	ld hl,000bfh		;4815
	ld (0e744h),hl		;4818   ; Y = 0xBF (y la fraccion)
	ld hl,00000h		;481b
	ld a,002h		;481e
	ld (0e746h),hl		;4820   ; X = 0x200
	ld (0e748h),a		;4823
	ld (0e749h),hl		;4826   ; velocidades a cero
	ld (0e74bh),hl		;4829
	ld a,078h		;482c
	ld (0e741h),a		;482e   ; la forma: la cara
	ld a,002h		;4831
	ld (0e742h),a		;4833   ; el color: verde
	ld a,02ch		;4836
	ld (0e743h),a		;4838   ; el estado: fuera, esperando
	xor a			;483b
	ld (0e750h),a		;483c   ; 0xE750: el sentido
	ret			;483f
mueve_gato_reserva:		; El gato de 0xE740 en un turno, si esta activo: como Goro pero hacia Mappy por la X; al cambiar de piso, el siguiente 0x20 mas arriba o abajo
	ld a,(0e740h)		;4840
	or a			;4843   ; activo?
	ret z			;4844
	ld ix,0e740h		;4845   ; IX = 0xE740
	ld a,003h		;4849   ; 0xE056 = 3
	ld (0e056h),a		;484b   ; 0xE056 = 3
	ld a,(0e743h)		;484e   ; en la cama?
	cp 010h		;4851
	jr z,L_4862		;4853
	cp 012h		;4855
	jr z,L_4862		;4857
	ld a,(0e750h)		;4859   ; en el suelo: el sentido de 0xE750
	or a			;485c
	jr nz,L_4897		;485d
	jp L_4893		;485f
L_4862:
	ld a,(0e752h)		;4862   ; en la cama con piso de destino (0xE752)?
	or a			;4865
	jr z,L_4878		;4866
	ld a,(0e745h)		;4868   ; hasta pasar ese piso...
	ld c,a			;486b
	ld a,(0e752h)		;486c
	add a,008h		;486f
	cp c			;4871
	jp c,L_489B		;4872
	jp L_4885		;4875   ; ...y entonces hacia Mappy
L_4878:
	ld a,(0e705h)		;4878   ; sin destino: hasta la altura de Mappy
	add a,008h		;487b
	ld b,a			;487d
	ld a,(0e745h)		;487e
	cp b			;4881
	jp nc,L_489B		;4882
L_4885:
	ld hl,(0e747h)		;4885   ; hacia Mappy por la X
	ex de,hl			;4888
	ld hl,(0e707h)		;4889
	and a			;488c
	sbc hl,de		;488d
	jr nc,L_4893		;488f   ; Mappy a la derecha
	jr L_4897		;4891
L_4893:
	ld a,001h		;4893   ; derecha
	jr L_489D		;4895
L_4897:
	ld a,004h		;4897   ; izquierda
	jr L_489D		;4899
L_489B:
	ld a,000h		;489b   ; nada: sigue en la cama
L_489D:
	ld (0e74dh),a		;489d   ; el mando
	call ondas_gato		;48a0   ; las ondas
	call choca_mappy		;48a3   ; el choque con Mappy
	ld a,(0e03bh)		;48a6   ; atrapado: nada mas
	or a			;48a9
	ret nz			;48aa
	xor a			;48ab
	ld (0e058h),a		;48ac   ; 0xE058 a cero
	ld ix,0e740h		;48af
	call mueve		;48b3   ; mover
	ld a,(0e058h)		;48b6   ; cambio de piso?
	or a			;48b9
	ret z			;48ba
	xor a			;48bb
	ld (0e058h),a		;48bc
	ld a,(0e745h)		;48bf   ; el piso de destino: el siguiente...
	add a,010h		;48c2
	and 0e0h		;48c4
	cp 070h		;48c6   ; ...por debajo de la mitad, el de abajo (0x20 mas)...
	jr nc,L_48CF		;48c8
	add a,020h		;48ca
	jp L_48D1		;48cc
L_48CF:
	sub 020h		;48cf   ; ...si no, el de arriba
L_48D1:
	ld (0e752h),a		;48d1   ; en 0xE752
	ret			;48d4
gato_reserva_acaba:		; Mientras acaba la ronda, como 0x47EC
	ld a,(0e740h)		;48d5
	or a			;48d8   ; activo?
	ret z			;48d9
	ld ix,0e740h		;48da
	ld a,001h		;48de   ; OJO: 0xE056 = 1, como si fuera Goro; arrastrado por una onda a la vez que acaba la ronda, contaria como Goro
	ld (0e056h),a		;48e0
	ld a,(0e743h)		;48e3   ; arrastrado o saliendo?
	cp 024h		;48e6
	jr z,L_48F6		;48e8
	cp 026h		;48ea
	jr z,L_48F6		;48ec
	cp 028h		;48ee
	jr z,L_48F6		;48f0
	call ondas_gato		;48f2   ; no: solo las ondas
	ret			;48f5
L_48F6:
	call mueve		;48f6   ; si: se mueve
	ret			;48f9

; ----------------------------------------------------------------------
; ===== LOS GATOS (0xE760) =====
; ----------------------------------------------------------------------
pon_gatos:		; Los gatos de 0xE760, de 0x20 bytes: los 0xE052 - 2 primeros en las posiciones de 0x496F, los 2 ultimos apagados
	ld ix,0e760h		;48fa
	ld iy,0496fh		;48fe   ; las posiciones de salida
	ld a,(0e052h)		;4902   ; los gatos menos los 2 de reserva
	sub 002h		;4905
	ld b,a			;4907
L_4908:
	push bc			;4908
	call pon_gato		;4909   ; uno en su sitio
	ld de,00020h		;490c   ; el siguiente gato
	add ix,de		;490f
	ld de,00003h		;4911   ; la siguiente posicion (3 bytes)
	add iy,de		;4914
	pop bc			;4916
	djnz L_4908		;4917   ; todos
	ld b,002h		;4919   ; los 2 de reserva...
L_491B:
	push bc			;491b
	call pon_gato_apagado		;491c   ; ...apagados
	ld de,00020h		;491f
	add ix,de		;4922
	pop bc			;4924
	djnz L_491B		;4925   ; los dos
	ret			;4927
pon_gato:		; Un gato en su sitio: Y y X de la tabla (IY), forma 0x50, color 9 (rojo claro), estado 0
	ld (ix+000h),001h		;4928
	ld a,(iy+000h)		;492c   ; Y
	ld (ix+005h),a		;492f
	ld l,(iy+001h)		;4932   ; X
	ld h,(iy+002h)		;4935
	ld (ix+007h),l		;4938
	ld (ix+008h),h		;493b
	ld (ix+004h),000h		;493e   ; fracciones...
	ld (ix+006h),000h		;4942
	ld (ix+009h),000h		;4946   ; ...y velocidades a cero
	ld (ix+00ah),000h		;494a
	ld (ix+00bh),000h		;494e
	ld (ix+00ch),000h		;4952
	ld (ix+001h),050h		;4956   ; la forma
	ld (ix+002h),009h		;495a   ; el color
	ld (ix+011h),000h		;495e
	ld (ix+003h),000h		;4962   ; el estado
	ld (ix+010h),000h		;4966   ; el sentido
	ld (ix+012h),000h		;496a   ; sin piso de destino
	ret			;496e

; ----------------------------------------------------------------------
; DATOS gatos_sitios: Donde salen los gatos: (Y, X de 16 bits) = (0x40,
;   0x170), (0x80, 0xC0), (0xA0, 0x148), (0x40, 0x40), (0xA0, 0x100)
;   0x496f..0x497e  (15 bytes)
DATA_gatos_sitios:
	defb 040h,070h,001h,080h,0c0h,000h,0a0h,048h,001h,040h,040h,000h,0a0h,000h,001h	; 496f  @p.....H.@@....

; ======================================================================
; CODIGO 0x497e..0x4b97  (537 bytes)
; ======================================================================


pon_gato_apagado:		; Un gato apagado: Y = 0xBF, X = 0x200, estado 0x2C
	ld (ix+000h),000h		;497e
	ld (ix+004h),000h		;4982
	ld (ix+005h),0bfh		;4986   ; Y = 0xBF
	ld (ix+006h),000h		;498a
	ld (ix+007h),000h		;498e
	ld (ix+008h),002h		;4992   ; X = 0x200
	ld (ix+009h),000h		;4996
	ld (ix+00ah),000h		;499a
	ld (ix+00bh),000h		;499e
	ld (ix+00ch),000h		;49a2
	ld (ix+001h),050h		;49a6   ; la forma
	ld (ix+002h),009h		;49aa   ; el color
	ld (ix+011h),000h		;49ae
	ld (ix+003h),02ch		;49b2   ; fuera, esperando
	ld (ix+010h),000h		;49b6
	ret			;49ba
mueve_gatos:		; Los 0xE052 gatos en un turno
	ld ix,0e760h		;49bb
	ld a,002h		;49bf
	ld (0e056h),a		;49c1   ; 0xE056 = 2: gatos
	ld a,(0e052h)		;49c4   ; cuantos
	ld b,a			;49c7
L_49C8:
	push bc			;49c8
	call mueve_gato		;49c9   ; uno
	ld de,00020h		;49cc   ; el siguiente
	add ix,de		;49cf
	pop bc			;49d1
	djnz L_49C8		;49d2
	ret			;49d4
mueve_gato:		; Un gato: en el suelo, hacia Mappy (si 0xE0A7 se lo pide, recalcula hacia donde); en la cama, sube hasta el piso de +0x12 o hasta el de Mappy y sale hacia el
	ld a,(ix+000h)		;49d5
	or a			;49d8   ; activo?
	ret z			;49d9
	ld a,(ix+003h)		;49da   ; en la cama?
	cp 010h		;49dd
	jr z,gato_cama		;49df
	cp 012h		;49e1
	jr z,gato_cama		;49e3
	ld a,(0e0a7h)		;49e5   ; 0xE0A7: que los gatos miren otra vez hacia Mappy
	or a			;49e8   ; 0xE0A7: recalcular el sentido
	jr z,L_4A05		;49e9
	xor a			;49eb
	ld (0e0a7h),a		;49ec   ; la marca a cero
	ld hl,(0e707h)		;49ef   ; hacia Mappy por la X
	ld e,(ix+007h)		;49f2
	ld d,(ix+008h)		;49f5
	and a			;49f8
	sbc hl,de		;49f9
	jr c,L_4A00		;49fb   ; Mappy a la izquierda
	xor a			;49fd   ; a la derecha: 0
	jr L_4A02		;49fe
L_4A00:
	ld a,001h		;4a00   ; a la izquierda: 1
L_4A02:
	ld (ix+010h),a		;4a02   ; el sentido
L_4A05:
	ld a,(ix+010h)		;4a05   ; +0x10: 0 derecha, 1 izquierda
	or a			;4a08   ; el sentido...
	jr nz,L_4A0F		;4a09
	ld a,001h		;4a0b   ; ...derecha...
	jr L_4A11		;4a0d
L_4A0F:
	ld a,004h		;4a0f   ; ...izquierda
L_4A11:
	ld (ix+00dh),a		;4a11   ; el mando
	jr L_4A5F		;4a14
gato_cama:		; En la cama elastica: con un piso de destino (+0x12), hasta pasarlo; si no, hasta la altura de Mappy
	ld a,(ix+012h)		;4a16
	or a			;4a19   ; piso de destino?
	jr z,L_4A31		;4a1a
	ld a,(ix+012h)		;4a1c   ; hasta pasarlo
	add a,008h		;4a1f
	cp (ix+005h)		;4a21
	jp c,L_4A5B		;4a24
	ld a,(0e707h)		;4a27   ; pasado: hacia Mappy (solo la parte baja de la X)
	cp (ix+007h)		;4a2a
	jr nc,L_4A4F		;4a2d
	jr L_4A55		;4a2f
L_4A31:
	ld a,(0e705h)		;4a31   ; sin destino: hasta la altura de Mappy
	add a,008h		;4a34
	ld b,(ix+005h)		;4a36
	cp b			;4a39
	jp c,L_4A5B		;4a3a
	ld hl,(0e707h)		;4a3d   ; hacia Mappy por la X
	ld e,(ix+007h)		;4a40
	ld d,(ix+008h)		;4a43
	and a			;4a46
	sbc hl,de		;4a47
	jr z,L_4A5B		;4a49   ; en la misma X: nada
	jr nc,L_4A4F		;4a4b
	jr L_4A55		;4a4d
L_4A4F:
	ld (ix+00dh),001h		;4a4f   ; derecha
	jr L_4A5F		;4a53
L_4A55:
	ld (ix+00dh),004h		;4a55   ; izquierda
	jr L_4A5F		;4a59
L_4A5B:
	ld (ix+00dh),000h		;4a5b   ; nada: sigue en la cama
L_4A5F:
	call ondas_gato		;4a5f   ; las ondas
	jp gato_choca_mappy		;4a62   ; el choque con Mappy y moverse
ondas_gato:		; Si el gato no esta ya en una onda (0x24/0x26), lo prueba con las dos ondas (0xE500 y 0xE510)
	ld a,(ix+003h)		;4a65
	cp 024h		;4a68   ; ya arrastrado (0x24/0x26): nada
	ret z			;4a6a
	cp 026h		;4a6b
	ret z			;4a6d
	ld iy,0e500h		;4a6e   ; la primera onda
	call onda_choca		;4a72
	ld a,(ix+003h)		;4a75   ; si ya lo ha cogido, no mira la otra
	cp 024h		;4a78
	ret z			;4a7a
	ld iy,0e510h		;4a7b   ; la segunda onda
	call onda_choca		;4a7f
	ret			;4a82
onda_choca:		; Una onda y un gato: a menos de 0x10 en Y y en X, el gato pasa al estado 0x24 (arrastrado) con la velocidad de la onda; la onda cuenta un gato mas y, si es Goro, lo apunta
	ld a,(iy+000h)		;4a83
	or a			;4a86   ; activa?
	ret z			;4a87
	ld a,(iy+002h)		;4a88   ; la Y de la onda - 8...
	sub 008h		;4a8b
	ld c,a			;4a8d
	ld a,(ix+005h)		;4a8e   ; ...contra la del gato
	sub c			;4a91
	jr nc,L_4A96		;4a92
	neg		;4a94
L_4A96:
	cp 010h		;4a96   ; a 0x10 o mas: lejos
	ret nc			;4a98
	ld e,(iy+004h)		;4a99   ; la X de la onda...
	ld d,(iy+005h)		;4a9c
	ld l,(ix+007h)		;4a9f   ; ...contra la del gato, + 8
	ld h,(ix+008h)		;4aa2
	and a			;4aa5
	sbc hl,de		;4aa6
	ld de,00008h		;4aa8
	add hl,de			;4aab
	ld a,h			;4aac   ; mas de 0x100: lejos
	or a			;4aad
	ret nz			;4aae
	ld a,l			;4aaf   ; 0x10 o mas: lejos
	cp 010h		;4ab0
	ret nc			;4ab2
	ld (ix+003h),024h		;4ab3   ; 0x24: arrastrado por la onda
	ld l,(iy+006h)		;4ab7   ; la velocidad de la onda, para el gato
	ld h,(iy+007h)		;4aba   ; la velocidad de la onda...
	ld (ix+015h),l		;4abd   ; ...para el gato
	ld (ix+016h),h		;4ac0
	inc (iy+00eh)		;4ac3   ; un gato mas en la onda
	ld a,(0e056h)		;4ac6   ; Goro?
	cp 001h		;4ac9
	ret nz			;4acb
	ld (iy+00fh),001h		;4acc   ; Goro en la onda: puntos dobles
	ret			;4ad0
gato_choca_mappy:		; El choque con Mappy y el movimiento
	ld iy,0e700h		;4ad1
	call choca_mappy		;4ad5   ; el choque
	ld a,(0e03bh)		;4ad8   ; atrapado: nada mas
	or a			;4adb
	ret nz			;4adc
	jp gato_mueve		;4add   ; moverse
choca_mappy:		; Un gato y Mappy a menos de 4 en Y y de 8 en X: si Mappy esta en el aire (estado 0x1E), el gato rebota (estado 0x1C, se da la vuelta); si no, Mappy atrapado (0xE03B)
	ld a,(0e056h)		;4ae0
	cp 003h		;4ae3   ; el de 0xE740 atrapa siempre
	jr z,L_4AFA		;4ae5
	ld a,(ix+003h)		;4ae7   ; Goro y los gatos solo atrapan andando (estado 2)
	cp 002h		;4aea   ; el gato andando?
	ret nz			;4aec
	ld a,(0e703h)		;4aed   ; y Mappy andando...
	cp 002h		;4af0
	jr z,L_4AFA		;4af2
	cp 01eh		;4af4   ; 0x1E: Mappy rebotando en la cama
	ret nz			;4af6   ; ...o rebotando (0x1E)
	jp L_4AFA		;4af7
L_4AFA:
	ld a,(0e705h)		;4afa   ; la distancia en Y...
	sub (ix+005h)		;4afd
	jr nc,L_4B04		;4b00
	neg		;4b02
L_4B04:
	cp 004h		;4b04   ; menos de 4
	ret nc			;4b06
	ld hl,(0e707h)		;4b07   ; y en X...
	ld e,(ix+007h)		;4b0a
	ld d,(ix+008h)		;4b0d
	and a			;4b10
	sbc hl,de		;4b11
	ld de,00004h		;4b13   ; + 4: menos de 8
	add hl,de			;4b16
	ld a,h			;4b17
	or a			;4b18
	ret nz			;4b19
	ld a,l			;4b1a
	cp 008h		;4b1b
	ret nc			;4b1d
	ld a,(0e056h)		;4b1e   ; el de 0xE740: atrapa
	cp 003h		;4b21
	jr z,L_4B39		;4b23
	ld a,(0e703h)		;4b25   ; Mappy empujado por una puerta (0x1E)?
	cp 01eh		;4b28
	jr nz,L_4B39		;4b2a
	ld (ix+003h),01ch		;4b2c   ; el gato rebota y se da la vuelta
	ld a,(ix+010h)		;4b30   ; el gato se da la vuelta
	xor 001h		;4b33
	ld (ix+010h),a		;4b35
	ret			;4b38
L_4B39:
	ld a,001h		;4b39   ; atrapado
	ld (0e03bh),a		;4b3b   ; atrapado
	ret			;4b3e
gato_mueve:		; Lo mueve (0x5553); al cambiar de piso se fija el siguiente (0x20 mas arriba o abajo)
	xor a			;4b3f
	ld (0e058h),a		;4b40   ; 0xE058 a cero
	call mueve		;4b43   ; mover
	ld a,(0e058h)		;4b46   ; cambio de piso?
	or a			;4b49
	jr z,L_4B68		;4b4a
	xor a			;4b4c
	ld (0e058h),a		;4b4d
	ld a,(ix+005h)		;4b50   ; el piso de destino: el siguiente...
	add a,010h		;4b53
	and 0e0h		;4b55
	cp 070h		;4b57   ; ...por debajo de la mitad, el de abajo...
	jr nc,L_4B60		;4b59
	add a,020h		;4b5b
	jp L_4B62		;4b5d
L_4B60:
	sub 020h		;4b60   ; ...si no, el de arriba
L_4B62:
	ld (ix+012h),a		;4b62   ; en +0x12
	jp L_4B88		;4b65
L_4B68:
	ld a,(0e0a7h)		;4b68   ; 0xE0A7: recalcular el sentido
	or a			;4b6b
	jr z,L_4B88		;4b6c
	xor a			;4b6e
	ld (0e0a7h),a		;4b6f
	ld hl,(0e707h)		;4b72   ; hacia Mappy
	ld e,(ix+007h)		;4b75
	ld d,(ix+008h)		;4b78
	and a			;4b7b
	sbc hl,de		;4b7c
	jr c,L_4B83		;4b7e
	xor a			;4b80
	jr L_4B85		;4b81
L_4B83:
	ld a,001h		;4b83
L_4B85:
	ld (ix+010h),a		;4b85   ; el sentido
L_4B88:
	ld a,(ix+003h)		;4b88   ; el estado como indice
	ld e,a			;4b8b
	ld d,000h		;4b8c
	ld hl,04b97h		;4b8e   ; en la tabla
	add hl,de			;4b91
	ld a,(hl)			;4b92
	inc hl			;4b93
	ld h,(hl)			;4b94
	ld l,a			;4b95
	jp (hl)			;4b96   ; y alla

; ----------------------------------------------------------------------
; DATOS gato_formas_salto: Los saltos de 0x4B96 por estado
;   0x4b97..0x4bd3  (60 bytes)
DATA_gato_formas_salto:
	defb 0d3h,04bh,0d3h,04bh,0f4h,04bh,0f4h,04bh,0f8h,04bh,0f8h,04bh,0fch,04bh,0fch,04bh	; 4b97  .K.K.K.K.K.K.K.K
	defb 0fch,04bh,0fch,04bh,0f4h,04bh,0f4h,04bh,0f8h,04bh,0f8h,04bh,00bh,04ch,00bh,04ch	; 4ba7  .K.K.K.K.K.K.L.L
	defb 00bh,04ch,00bh,04ch,015h,04ch,015h,04ch,015h,04ch,015h,04ch,0fch,04bh,0fch,04bh	; 4bb7  .L.L.L.L.L.L.K.K
	defb 0d3h,04bh,0d3h,04bh,0fch,04bh,0fch,04bh,0d3h,04bh,0d3h,04bh	; 4bc7  .K.K.K.K.K.K

; ======================================================================
; CODIGO 0x4bd3..0x4e9c  (713 bytes)
; ======================================================================


gato_anda:		; Andando: formas 0x50/0x54 a la derecha y 0x6C/0x70 a la izquierda (bit 2 de la X)
	ld a,(ix+010h)		;4bd3
	or a			;4bd6
	ld a,(ix+007h)		;4bd7   ; el bit 2 de la X
	jr nz,L_4BE8		;4bda   ; a la izquierda
	bit 2,a		;4bdc
	jr nz,L_4BE4		;4bde
	ld a,050h		;4be0   ; 0x50
	jr gato_pon_forma		;4be2
L_4BE4:
	ld a,054h		;4be4   ; 0x54
	jr gato_pon_forma		;4be6
L_4BE8:
	bit 2,a		;4be8
	jr nz,L_4BF0		;4bea
	ld a,06ch		;4bec   ; 0x6C
	jr gato_pon_forma		;4bee
L_4BF0:
	ld a,070h		;4bf0   ; 0x70
	jr gato_pon_forma		;4bf2
gato_forma_58:		; Forma 0x58
	ld a,058h		;4bf4
	jr gato_pon_forma		;4bf6
gato_forma_74:		; Forma 0x74
	ld a,074h		;4bf8
	jr gato_pon_forma		;4bfa
gato_salta:		; En el aire: 0x5C o 0x60 por el bit 2 de la Y
	ld a,(ix+005h)		;4bfc
	bit 2,a		;4bff
	jr nz,L_4C07		;4c01
	ld a,05ch		;4c03   ; 0x5C
	jr gato_pon_forma		;4c05
L_4C07:
	ld a,060h		;4c07   ; 0x60
	jr gato_pon_forma		;4c09
gato_forma_64:		; Forma 0x64
	ld a,064h		;4c0b
gato_pon_forma:		; La forma en +1 y el color 9
	ld (ix+001h),a		;4c0d
	ld (ix+002h),009h		;4c10   ; el color de los gatos
	ret			;4c14
nada:		; Un `ret` suelto
	ret			;4c15
gatos_acaban:		; Los gatos mientras acaba la ronda: solo los que estan en una onda se mueven
	ld ix,0e760h		;4c16
	ld a,002h		;4c1a
	ld (0e056h),a		;4c1c   ; 0xE056 = 2
	ld a,(0e052h)		;4c1f   ; cuantos
	ld b,a			;4c22
L_4C23:
	push bc			;4c23
	call gato_acaba		;4c24   ; uno
	ld de,00020h		;4c27   ; el siguiente
	add ix,de		;4c2a
	pop bc			;4c2c
	djnz L_4C23		;4c2d
	ret			;4c2f
gato_acaba:		; Uno: en una onda (0x24-0x28) se mueve; si no, solo las ondas
	ld a,(ix+000h)		;4c30
	or a			;4c33   ; activo?
	ret z			;4c34
	ld a,(ix+003h)		;4c35   ; el estado
	cp 024h		;4c38   ; arrastrado o saliendo?
	jr z,L_4C48		;4c3a
	cp 026h		;4c3c
	jr z,L_4C48		;4c3e
	cp 028h		;4c40
	jr z,L_4C48		;4c42
	call ondas_gato		;4c44   ; no: solo las ondas
	ret			;4c47
L_4C48:
	call mueve		;4c48   ; si: se mueve
	ret			;4c4b

; ----------------------------------------------------------------------
; ===== LAS PUERTAS (0xE300) =====
; ----------------------------------------------------------------------
pon_puertas:		; Las puertas de la ronda, de la tabla 0x7198 (una lista por ronda, en bucle cada 8), a 0xE300 (0x10 bytes cada una): si es de microondas (y no se ha gastado: 0xE04E), su sentido, su casilla y su posicion; luego las pinta
	ld a,(0e044h)		;4c4c
	dec a			;4c4f   ; ronda - 1...
	and 007h		;4c50   ; ...en bucle cada 8
	add a,a			;4c52   ; x 2: el puntero
	ld hl,07198h		;4c53   ; en la tabla de rondas
	add a,l			;4c56
	ld l,a			;4c57
	jr nc,L_4C5B		;4c58
	inc h			;4c5a
L_4C5B:
	ld e,(hl)			;4c5b   ; la lista de puertas de la ronda
	inc hl			;4c5c
	ld d,(hl)			;4c5d
	push de			;4c5e   ; a IX
	pop ix		;4c5f
	ld iy,0e300h		;4c61   ; 0xE04E: las puertas de microondas que quedan, un bit cada una
	ld a,(0e04eh)		;4c65   ; los bits de las puertas de microondas que quedan
	ld c,a			;4c68
	ld b,000h		;4c69   ; B: cuantas puertas
L_4C6B:
	ld a,(ix+000h)		;4c6b   ; cada puerta, 4 bytes: microondas, sentido, casilla (2); 0xFF acaba
	cp 0ffh		;4c6e   ; 0xFF: fin de la lista
	jr z,L_4CC6		;4c70
	rr c		;4c72   ; sin su bit, ya no es de microondas
	jr c,L_4C77		;4c74   ; bit a 1: sigue siendo de microondas (A = la marca de la tabla)
	xor a			;4c76   ; bit a 0: normal
L_4C77:
	ld (iy+004h),a		;4c77   ; +4: de microondas
	ld a,(ix+001h)		;4c7a   ; el sentido...
	ld (iy+005h),a		;4c7d   ; ...a +5
	ld l,(ix+002h)		;4c80   ; la casilla del mapa...
	ld h,(ix+003h)		;4c83
	ld (iy+002h),l		;4c86   ; ...a +2/+3
	ld (iy+003h),h		;4c89
	push bc			;4c8c
	ld c,a			;4c8d   ; Y de la casilla en +8, y la X de la bisagra en +9/+0A (8 o 0x18 a la izquierda, segun el sentido)
	call casilla_pos		;4c8e   ; Y y X de la casilla
	rr c		;4c91   ; el sentido...
	jr c,L_4C9A		;4c93
	ld de,0fff8h		;4c95   ; ...a la derecha: X - 8
	jr L_4C9D		;4c98
L_4C9A:
	ld de,0ffe8h		;4c9a   ; ...a la izquierda: X - 0x18
L_4C9D:
	add hl,de			;4c9d
	ld (iy+008h),a		;4c9e   ; Y de la puerta
	ld (iy+009h),l		;4ca1   ; X de la bisagra
	ld (iy+00ah),h		;4ca4
	pop bc			;4ca7
	ld (iy+000h),000h		;4ca8   ; cerrada, quieta
	ld (iy+001h),000h		;4cac   ; sin moverse
	ld (iy+006h),000h		;4cb0   ; cerrada
	ld (iy+007h),000h		;4cb4   ; sin cuenta
	ld de,00004h		;4cb8   ; la siguiente de la tabla (4 bytes)...
	add ix,de		;4cbb
	ld de,00010h		;4cbd   ; ...y de la lista (0x10)
	add iy,de		;4cc0
	inc b			;4cc2   ; una mas
	jp L_4C6B		;4cc3
L_4CC6:
	ld a,b			;4cc6   ; cuantas: 0xE054
	ld (0e054h),a		;4cc7   ; 0xE054: cuantas
pinta_puertas:		; Cada puerta con su dibujo de 3 x 3 casillas: normal o de microondas, a la izquierda o a la derecha
	ld ix,0e300h		;4cca
L_4CCE:
	ld l,(ix+002h)		;4cce   ; la casilla
	ld h,(ix+003h)		;4cd1
	push bc			;4cd4
	ld a,(ix+004h)		;4cd5   ; de microondas?
	or a			;4cd8
	ld a,(ix+005h)		;4cd9   ; y el sentido
	jr z,L_4CEB		;4cdc   ; normal
	or a			;4cde
	jr nz,L_4CE6		;4cdf   ; de microondas, a la izquierda
	call dibujo_microondas_der		;4ce1   ; de microondas, a la derecha
	jr L_4CF6		;4ce4
L_4CE6:
	call dibujo_microondas_izq		;4ce6
	jr L_4CF6		;4ce9
L_4CEB:
	or a			;4ceb
	jr nz,L_4CF3		;4cec   ; normal, a la izquierda
	call dibujo_cerrada_der		;4cee   ; normal, a la derecha
	jr L_4CF6		;4cf1
L_4CF3:
	call dibujo_cerrada_izq		;4cf3
L_4CF6:
	pop bc			;4cf6
	ld de,00010h		;4cf7   ; la siguiente
	add ix,de		;4cfa
	djnz L_4CCE		;4cfc
	ld hl,00200h		;4cfe   ; la onda 0xE500 fuera de la pantalla (X 0x200)
	ld (0e504h),hl		;4d01   ; X de la primera onda
	ret			;4d04
mueve_puertas:		; Las puertas en un turno: a la que se le pide (+0, Mappy 3, un gato 1) y no se mueve, empieza a moverse (5 pasos, +7); si es de microondas, suelta la onda y deja de serlo; las que se mueven, un paso y el golpe
	ld ix,0e300h		;4d05
	ld a,(0e054h)		;4d09   ; cuantas puertas
	ld b,a			;4d0c
L_4D0D:
	ld a,(ix+000h)		;4d0d   ; se le pide moverse?
	or a			;4d10
	jr z,L_4D32		;4d11
	ld c,a			;4d13   ; quien: 3 Mappy, 1 un gato
	ld (ix+000h),000h		;4d14   ; la peticion se borra
	ld a,(ix+001h)		;4d18   ; ya se esta moviendo?
	or a			;4d1b
	jr nz,L_4D32		;4d1c
	ld (ix+001h),c		;4d1e   ; se mueve, y +1 dice quien la movio
	ld (ix+007h),005h		;4d21   ; 5 pasos
	ld a,(ix+004h)		;4d25   ; de microondas?
	or a			;4d28
	jr z,L_4D32		;4d29
	ld (ix+004h),000h		;4d2b   ; la de microondas: la onda (0x4F20)
	call suelta_onda		;4d2f   ; ...y suelta la onda
L_4D32:
	ld a,(ix+001h)		;4d32   ; moviendose?
	or a			;4d35
	jr z,L_4D3D		;4d36
	push bc			;4d38
	call puerta_paso		;4d39   ; un paso
	pop bc			;4d3c
L_4D3D:
	ld de,00010h		;4d3d   ; la siguiente
	add ix,de		;4d40
	djnz L_4D0D		;4d42
	ld ix,0e300h		;4d44   ; otra pasada: los golpes
	ld a,(0e054h)		;4d48
	ld b,a			;4d4b
L_4D4C:
	ld a,(ix+001h)		;4d4c   ; moviendose?
	or a			;4d4f
	jr z,L_4D57		;4d50
	push bc			;4d52
	call puerta_golpe		;4d53   ; golpea
	pop bc			;4d56
L_4D57:
	ld de,00010h		;4d57
	add ix,de		;4d5a
	djnz L_4D4C		;4d5c
	ret			;4d5e
puerta_golpe:		; Una puerta que se mueve contra los 11 objetos: el que ande en su piso a menos de 0x18 de la bisagra sale empujado (estado 0x1C) hacia donde abre; si lo pidio Mappy (+1 = 3) y es un gato, 50 puntos
	ld c,(ix+008h)		;4d5f
	ld e,(ix+009h)		;4d62   ; X de la bisagra
	ld d,(ix+00ah)		;4d65
	ld iy,0e700h		;4d68   ; los objetos desde Mappy
	ld a,(0e051h)		;4d6c   ; los 11
	ld b,a			;4d6f
L_4D70:
	ld a,(iy+003h)		;4d70   ; andando?
	cp 002h		;4d73
	jr nz,L_4DAF		;4d75
	ld a,(iy+005h)		;4d77   ; en el piso de la puerta?
	cp c			;4d7a
	jr nz,L_4DAF		;4d7b
	ld l,(iy+007h)		;4d7d   ; su X...
	ld h,(iy+008h)		;4d80
	and a			;4d83
	sbc hl,de		;4d84   ; ...menos la de la bisagra
	rr h		;4d86   ; el bit 0 de la parte alta: por la izquierda (0xFF) o por la derecha (0x01), fuera
	jr c,L_4DAF		;4d88
	ld a,l			;4d8a   ; dentro de los 0x18 de la hoja?
	cp 018h		;4d8b
	jr nc,L_4DAF		;4d8d
	ld (iy+003h),01ch		;4d8f   ; empujado (0x1C), hacia donde abre la puerta
	ld a,(ix+005h)		;4d93   ; hacia donde abre: sentido xor estado
	xor (ix+006h)		;4d96
	ld (iy+010h),a		;4d99   ; el sentido del empujado
	ld a,(ix+001h)		;4d9c   ; quien la movio
	bit 1,a		;4d9f   ; bit 1: Mappy (3)
	jr z,L_4DAF		;4da1   ; la movio un gato: sin puntos
	ld a,(0e051h)		;4da3   ; el primero (Mappy) no da puntos
	cp b			;4da6   ; el primero de la lista (B = 0xE051) es Mappy: sin puntos
	jr z,L_4DAF		;4da7
	ld hl,00005h		;4da9   ; 50 puntos
	call suma_puntos		;4dac   ; un gato empujado por Mappy: 50
L_4DAF:
	push de			;4daf
	ld de,00020h		;4db0   ; el objeto siguiente
	add iy,de		;4db3
	pop de			;4db5
	djnz L_4D70		;4db6
	ret			;4db8
puerta_paso:		; Un paso del giro (+7 cuenta de 5 a 0): cerrada que abre, a 4 medio abierta, a 2 casi y a 0 abierta; al acabar cambia de estado (+6)
	ld a,(ix+007h)		;4db9
	dec a			;4dbc   ; un paso menos
	ld (ix+007h),a		;4dbd
	ld b,a			;4dc0   ; B = la cuenta
	ld a,(ix+006h)		;4dc1   ; abierta o cerrada?
	or a			;4dc4
	jr nz,puerta_cierra		;4dc5   ; abierta: se cierra
	ld l,(ix+002h)		;4dc7   ; la casilla
	ld h,(ix+003h)		;4dca
	ld a,b			;4dcd
	cp 004h		;4dce   ; a 4
	jr z,puerta_medio		;4dd0
	cp 002h		;4dd2   ; a 2
	jr z,puerta_casi		;4dd4
	cp 000h		;4dd6   ; a 0: acabada
	ret nz			;4dd8
	ld (ix+001h),000h		;4dd9   ; quieta
	ld a,(ix+006h)		;4ddd   ; abierta ahora
	xor 001h		;4de0
	ld (ix+006h),a		;4de2
	jr puerta_fin		;4de5   ; el dibujo de abierta
puerta_cierra:		; Abierta que se cierra: a 4 medio, a 0 cerrada (la prueba del 8 nunca acierta: la cuenta empieza en 5)
	ld l,(ix+002h)		;4de7
	ld h,(ix+003h)		;4dea   ; la casilla
	ld a,b			;4ded
	cp 008h		;4dee   ; nunca: la cuenta empieza en 5
	jr z,puerta_casi		;4df0
	cp 004h		;4df2   ; a 4
	jr z,puerta_medio		;4df4
	cp 000h		;4df6   ; a 0: acabada
	ret nz			;4df8
	ld (ix+001h),000h		;4df9   ; quieta
	ld a,(ix+006h)		;4dfd   ; cerrada ahora
	xor 001h		;4e00
	ld (ix+006h),a		;4e02
	jr puerta_abierta		;4e05   ; el dibujo de cerrada
puerta_abierta:		; Acabada: el dibujo de abierta o de cerrada
	ld a,(ix+005h)		;4e07
	or a			;4e0a   ; el sentido
	jr nz,L_4E11		;4e0b
	call dibujo_cerrada_der		;4e0d   ; cerrada, derecha
	ret			;4e10
L_4E11:
	call dibujo_cerrada_izq		;4e11   ; cerrada, izquierda
	ret			;4e14
puerta_medio:		; El dibujo de medio abrir
	ld a,(ix+005h)		;4e15
	or a			;4e18
	jr nz,L_4E1F		;4e19
	call dibujo_medio_der		;4e1b   ; medio, derecha
	ret			;4e1e
L_4E1F:
	call dibujo_medio_izq		;4e1f   ; medio, izquierda
	ret			;4e22
puerta_casi:		; El de casi abierta (o casi cerrada)
	ld a,(ix+005h)		;4e23
	or a			;4e26
	jr nz,L_4E2D		;4e27
	call dibujo_casi_der		;4e29   ; casi, derecha
	ret			;4e2c
L_4E2D:
	call dibujo_casi_izq		;4e2d   ; casi, izquierda
	ret			;4e30
puerta_fin:		; El de cerrada o abierta del todo
	ld a,(ix+005h)		;4e31
	or a			;4e34
	jr nz,L_4E3B		;4e35
	call dibujo_abierta_der		;4e37   ; abierta, derecha
	ret			;4e3a
L_4E3B:
	call dibujo_abierta_izq		;4e3b   ; abierta, izquierda
	ret			;4e3e
dibujo_microondas_der:		; El dibujo de la puerta de microondas que abre a la derecha (0x4E9C)
	ld hl,04e9ch		;4e3f
	jr dibujo_der		;4e42
dibujo_cerrada_der:		; Cerrada, a la derecha (0x4EAE)
	ld hl,04eaeh		;4e44
	jr dibujo_der		;4e47
dibujo_medio_der:		; Medio abierta (0x4EB7)
	ld hl,04eb7h		;4e49
	jr dibujo_der		;4e4c
dibujo_casi_der:		; Casi abierta (0x4EC0)
	ld hl,04ec0h		;4e4e
	jr dibujo_der		;4e51
dibujo_abierta_der:		; Abierta (0x4EC9)
	ld hl,04ec9h		;4e53
dibujo_der:		; Desde la fila de encima de la casilla de la puerta (- 0x40), hacia la derecha
	ld a,(ix+002h)		;4e56
	ld d,(ix+003h)		;4e59   ; la casilla...
	add a,0c0h		;4e5c   ; ...una fila arriba (- 0x40)
	ld e,a			;4e5e
	jr c,L_4E62		;4e5f
	dec d			;4e61
L_4E62:
	jr pinta_dibujo		;4e62   ; a pintar
dibujo_microondas_izq:		; La de microondas que abre a la izquierda (0x4EA5)
	ld hl,04ea5h		;4e64
	jr dibujo_izq		;4e67
dibujo_cerrada_izq:		; Cerrada, a la izquierda (0x4ED2)
	ld hl,04ed2h		;4e69
	jr dibujo_izq		;4e6c
dibujo_medio_izq:		; Medio abierta (0x4EDB)
	ld hl,04edbh		;4e6e
	jr dibujo_izq		;4e71
dibujo_casi_izq:		; Casi abierta (0x4EE4)
	ld hl,04ee4h		;4e73
	jr dibujo_izq		;4e76
dibujo_abierta_izq:		; Abierta (0x4EED)
	ld hl,04eedh		;4e78
dibujo_izq:		; Desde la fila de encima y dos casillas a la izquierda (- 0x42)
	ld a,(ix+002h)		;4e7b
	ld d,(ix+003h)		;4e7e   ; la casilla...
	add a,0beh		;4e81   ; ...una fila arriba y dos a la izquierda (- 0x42)
	ld e,a			;4e83
	jr c,pinta_dibujo		;4e84
	dec d			;4e86
pinta_dibujo:		; 3 filas de 3 casillas de HL al mapa en DE
	ld b,003h		;4e87
L_4E89:
	ld c,003h		;4e89   ; 3 casillas
L_4E8B:
	ld a,(hl)			;4e8b   ; del dibujo...
	ld (de),a			;4e8c   ; ...al mapa
	inc hl			;4e8d
	inc e			;4e8e
	dec c			;4e8f
	jr nz,L_4E8B		;4e90
	ld a,e			;4e92   ; la fila siguiente: +0x40 - 3
	add a,03dh		;4e93
	ld e,a			;4e95
	jr nc,L_4E99		;4e96
	inc d			;4e98
L_4E99:
	djnz L_4E89		;4e99   ; 3 filas
	ret			;4e9b

; ----------------------------------------------------------------------
; DATOS puertas_dibujos: 10 dibujos de puerta de 3 x 3 casillas: las dos de
;   microondas (derecha, izquierda), y las normales a la derecha (cerrada,
;   medio, casi, abierta) y a la izquierda
;   0x4e9c..0x4ef6  (90 bytes)
DATA_puertas_dibujos:
	defb 067h,000h,000h,062h,000h,000h,067h,000h,000h,000h,000h,067h,000h,000h,063h,000h	; 4e9c  g..b..g....g..c.
	defb 000h,067h,066h,000h,000h,060h,000h,000h,066h,000h,000h,06ch,06dh,000h,06ch,06dh	; 4eac  .gf..`..f..lm.lm
	defb 000h,06ch,06dh,000h,070h,071h,072h,070h,071h,072h,070h,071h,072h,064h,068h,069h	; 4ebc  .lm.pqrpqrpqrdhi
	defb 064h,068h,069h,064h,068h,069h,000h,000h,066h,000h,000h,061h,000h,000h,066h,000h	; 4ecc  dhidhi..f..a..f.
	defb 06eh,06fh,000h,06eh,06fh,000h,06eh,06fh,073h,074h,075h,073h,074h,075h,073h,074h	; 4edc  no.no.nostustust
	defb 075h,06ah,06bh,065h,06ah,06bh,065h,06ah,06bh,065h	; 4eec  ujkejkejke

; ======================================================================
; CODIGO 0x4ef6..0x50a5  (431 bytes)
; ======================================================================


guarda_puertas:		; Las puertas que siguen siendo de microondas, en 0xE04E (para la vida siguiente)
	ld ix,0e300h		;4ef6
	ld de,00010h		;4efa   ; 0x10 por puerta
	ld c,000h		;4efd   ; C: los bits
	ld a,(0e054h)		;4eff   ; cuantas
	ld b,a			;4f02
L_4F03:
	ld a,(ix+004h)		;4f03   ; +4 (microondas)...
	rra			;4f06
	rr c		;4f07   ; ...entra por arriba en C
	add ix,de		;4f09   ; la siguiente
	djnz L_4F03		;4f0b
	ld a,(0e054h)		;4f0d   ; 8 - cuantas...
	ld b,a			;4f10
	ld a,008h		;4f11
	sub b			;4f13
	jr z,L_4F1B		;4f14   ; todas 8: ya esta
	ld b,a			;4f16
L_4F17:
	rr c		;4f17   ; ...corrimientos mas: la primera puerta, en el bit 0
	djnz L_4F17		;4f19
L_4F1B:
	ld a,c			;4f1b
	ld (0e04eh),a		;4f1c   ; 0xE04E
	ret			;4f1f

; ----------------------------------------------------------------------
; ===== LA ONDA (0xE500, 0xE510) =====
; ----------------------------------------------------------------------
suelta_onda:		; La puerta de microondas suelta su onda en la primera libre (0xE500 o 0xE510): su casilla y lo que habia debajo, su posicion, y la velocidad 0x280 hacia donde abre la puerta
	ld a,(0e500h)		;4f20
	or a			;4f23   ; la primera onda, libre?
	jr nz,L_4F2C		;4f24
	ld iy,0e500h		;4f26   ; la primera
	jr L_4F30		;4f2a
L_4F2C:
	ld iy,0e510h		;4f2c   ; la segunda
L_4F30:
	ld l,(ix+002h)		;4f30   ; la casilla de la puerta
	ld h,(ix+003h)		;4f33
	ld (iy+009h),l		;4f36   ; la de la onda
	ld (iy+00ah),h		;4f39
	ld a,(hl)			;4f3c   ; lo que habia, arriba...
	ld (iy+00bh),a		;4f3d
	ld de,00040h		;4f40   ; ...y abajo (una fila mas)
	add hl,de			;4f43
	ld a,(hl)			;4f44
	ld (iy+00ch),a		;4f45
	ld l,(iy+009h)		;4f48
	ld h,(iy+00ah)		;4f4b
	call casilla_pos		;4f4e   ; Y y X
	ld (iy+002h),a		;4f51   ; Y
	ld (iy+004h),l		;4f54   ; X
	ld (iy+005h),h		;4f57
	xor a			;4f5a
	ld (iy+001h),a		;4f5b   ; fracciones a cero
	ld (iy+003h),a		;4f5e
	ld (iy+00dh),a		;4f61   ; el color de partida
	ld a,(ix+005h)		;4f64   ; el sentido de la puerta...
	ld (iy+008h),a		;4f67   ; ...el de la onda
	or a			;4f6a
	ld hl,00280h		;4f6b   ; 2,5 pixeles por turno
	jr z,L_4F73		;4f6e   ; a la derecha: positiva
	call niega_hl		;4f70   ; a la izquierda: negativa
L_4F73:
	ld (iy+006h),l		;4f73   ; la velocidad
	ld (iy+007h),h		;4f76
	ld (iy+000h),001h		;4f79   ; activa
	xor a			;4f7d
	ld (iy+00eh),a		;4f7e   ; ningun gato...
	ld (iy+00fh),a		;4f81   ; ...ni Goro
	ret			;4f84
mueve_ondas:		; Las dos ondas en un turno
	ld a,(0e500h)		;4f85
	or a			;4f88   ; la primera, activa?
	jr z,L_4F92		;4f89
	ld ix,0e500h		;4f8b
	call mueve_onda		;4f8f   ; se mueve
L_4F92:
	ld a,(0e510h)		;4f92   ; la segunda, activa?
	or a			;4f95
	ret z			;4f96
	ld ix,0e510h		;4f97
	call mueve_onda		;4f9b   ; se mueve
	ret			;4f9e
mueve_onda:		; La onda avanza: suena (0xF007), devuelve las casillas que tapaba, se mueve, cambia el color de su patron (0x0F9D) y se pinta (casillas 0xE8/0xE9 a la derecha, 0xEA/0xEB a la izquierda); al salir de la pantalla se apaga
	ld a,001h		;4f9f
	ld (0f007h),a		;4fa1   ; la voz 7
	ld l,(ix+009h)		;4fa4   ; la casilla donde esta pintada
	ld h,(ix+00ah)		;4fa7
	ld a,(hl)			;4faa
	cp 0e8h		;4fab   ; si sigue pintada (0xE8 o mas), lo de debajo vuelve
	jr c,L_4FBB		;4fad   ; no es la onda (algo la ha tapado): no se toca
	ld a,(ix+00bh)		;4faf   ; lo de arriba...
	ld (hl),a			;4fb2
	ld de,00040h		;4fb3
	add hl,de			;4fb6
	ld a,(ix+00ch)		;4fb7   ; ...y lo de abajo, de vuelta
	ld (hl),a			;4fba
L_4FBB:
	ld a,(ix+003h)		;4fbb   ; X += velocidad
	add a,(ix+006h)		;4fbe   ; la fraccion...
	ld (ix+003h),a		;4fc1
	ld a,(ix+007h)		;4fc4   ; la parte entera (con su signo en B)...
	ld b,a			;4fc7
	adc a,(ix+004h)		;4fc8
	ld (ix+004h),a		;4fcb
	ld a,(ix+005h)		;4fce   ; ...y la alta
	adc a,000h		;4fd1
	rl b		;4fd3   ; negativa: menos 1
	jr nc,L_4FD8		;4fd5
	dec a			;4fd7
L_4FD8:
	ld (ix+005h),a		;4fd8
	ld a,(ix+00dh)		;4fdb   ; el color cambia 0x10 cada turno (sin el 0): el parpadeo de la onda
	add a,010h		;4fde   ; el color, 0x10 mas
	or a			;4fe0
	jr nz,L_4FE5		;4fe1   ; el 0 no: 0x10
	ld a,010h		;4fe3
L_4FE5:
	ld (ix+00dh),a		;4fe5   ; guardado
	ld hl,00f9dh		;4fe8   ; el color de los patrones 0xE8-0xEF...
	call 0004dh		;4feb   ; BIOS WRTVRM - Writes data in VRAM | ...WRTVRM
	ld a,(ix+002h)		;4fee   ; la casilla nueva y lo que hay debajo
	ld l,(ix+004h)		;4ff1   ; la X
	ld h,(ix+005h)		;4ff4
	call casilla		;4ff7   ; la casilla nueva
	ld (ix+009h),l		;4ffa   ; su direccion
	ld (ix+00ah),h		;4ffd
	ld a,(hl)			;5000   ; lo de arriba...
	ld (ix+00bh),a		;5001
	ld de,00040h		;5004   ; ...y lo de abajo, guardado
	add hl,de			;5007
	ld a,(hl)			;5008
	ld (ix+00ch),a		;5009
	ld l,(ix+009h)		;500c
	ld h,(ix+00ah)		;500f
	ld a,l			;5012   ; la columna
	and 03fh		;5013
	ld b,a			;5015
	ld a,(ix+008h)		;5016   ; hacia donde va
	or a			;5019
	jr nz,L_5028		;501a
	ld a,(0e067h)		;501c   ; a la derecha: hasta el borde derecho + 1
	inc a			;501f
	cp b			;5020
	jr c,onda_fuera		;5021   ; pasado: fuera
	ld c,0e8h		;5023   ; los patrones 0xE8/0xE9
	jp L_5037		;5025
L_5028:
	ld a,b			;5028   ; a la izquierda: la columna 0x3C es el final del mapa
	cp 03ch		;5029
	jr nc,onda_fuera		;502b
	inc a			;502d
	ld b,a			;502e
	ld a,(0e068h)		;502f   ; el borde izquierdo
	cp b			;5032
	jr nc,onda_fuera		;5033   ; pasado: fuera
	ld c,0eah		;5035   ; los patrones 0xEA/0xEB
L_5037:
	ld (hl),c			;5037   ; arriba...
	inc c			;5038   ; ...y el siguiente...
	ld de,00040h		;5039
	add hl,de			;503c
	ld (hl),c			;503d   ; ...abajo
	ret			;503e
onda_fuera:		; La onda sale por el borde: sin sonido, apagada, X 0x200; la espera de los gatos a 0xA0 y los puntos
	xor a			;503f
	ld (0f007h),a		;5040   ; la voz 7, sin pedir...
	ld (0f107h),a		;5043   ; ...y callada
	xor a			;5046
	ld (ix+000h),a		;5047   ; apagada
	ld hl,00200h		;504a
	ld (ix+004h),l		;504d   ; X = 0x200
	ld (ix+005h),h		;5050
	ld a,0a0h		;5053
	ld (0e057h),a		;5055   ; 0xE057: la espera de los gatos que se llevo, desde 0xA0
	call onda_puntos		;5058   ; los puntos
	ret			;505b
onda_puntos:		; Borra la cuenta de puntos anterior si queda, y suma los de esta onda
	ld a,(0e540h)		;505c
	or a			;505f   ; hay un cartel de antes?
	jr z,L_5081		;5060
	xor a			;5062
	ld (0e540h),a		;5063   ; se apaga
	ld bc,0e548h		;5066   ; lo que tapaba...
	ld hl,0e543h		;5069   ; ...el cartel...
	ld de,(0e541h)		;506c   ; ...y donde esta
	ld a,(0e54eh)		;5070   ; cuantas casillas
L_5073:
	push af			;5073
	ld a,(de)			;5074   ; la casilla del mapa
	cp (hl)			;5075   ; si sigue siendo del cartel...
	jr nz,L_507A		;5076
	ld a,(bc)			;5078   ; ...vuelve lo de debajo
	ld (de),a			;5079
L_507A:
	inc l			;507a
	inc e			;507b
	inc c			;507c
	pop af			;507d   ; una menos
	dec a			;507e
	jr nz,L_5073		;507f
L_5081:
	call onda_suma		;5081   ; los puntos
	jp onda_cartel		;5084   ; y el cartel
onda_suma:		; Los puntos por los gatos que se llevo (tabla 0x50A5); con Goro dentro, otra vez (el doble)
	ld a,(ix+00eh)		;5087
	add a,a			;508a   ; los gatos x 2
	ld hl,050a5h		;508b   ; en la tabla de puntos
	add a,l			;508e
	ld l,a			;508f
	jr nc,L_5093		;5090
	inc h			;5092
L_5093:
	ld a,(hl)			;5093   ; los puntos
	inc hl			;5094
	ld h,(hl)			;5095
	ld l,a			;5096
	push hl			;5097
	call suma_puntos		;5098   ; sumados
	pop hl			;509b
	ld a,(ix+00fh)		;509c   ; con Goro dentro...
	or a			;509f
	ret z			;50a0
	call suma_puntos		;50a1   ; ...otra vez
	ret			;50a4

; ----------------------------------------------------------------------
; DATOS onda_puntos_tabla: Los puntos de la onda por gatos (en decenas): 0,
;   400, 800, 1200, 1600, 2000, 3000, 4000, 5000, 6000
;   0x50a5..0x50b9  (20 bytes)
DATA_onda_puntos_tabla:
	defb 000h,000h,040h,000h,080h,000h,020h,001h,060h,001h,000h,002h,000h,003h,000h,004h	; 50a5  ..@... .`.......
	defb 000h,005h,000h,006h	; 50b5

; ======================================================================
; CODIGO 0x50b9..0x517d  (196 bytes)
; ======================================================================


onda_cartel:		; Si se llevo alguno: el cartel con los puntos (tabla 0x517D, 3 casillas) y con Goro "x2" (5 casillas), sobre la casilla de la puerta; el objeto 0xE540 lo mueve
	ld a,(ix+00eh)		;50b9
	or a			;50bc   ; ningun gato: sin cartel
	ret z			;50bd
	add a,a			;50be   ; x 4
	add a,a			;50bf
	ld e,a			;50c0
	ld d,000h		;50c1
	ld hl,0517dh		;50c3   ; en la tabla de carteles
	add hl,de			;50c6
	ld de,0e543h		;50c7   ; al cartel
	ld bc,00003h		;50ca   ; 3 casillas
	ldir		;50cd
	ld a,(ix+00fh)		;50cf   ; con Goro?
	or a			;50d2
	jr nz,L_50DA		;50d3
	ld a,003h		;50d5   ; sin Goro: 3 casillas
	jp L_50E2		;50d7
L_50DA:
	ld hl,0323ch		;50da   ; "<2": x2 detras
	ld (0e546h),hl		;50dd
	ld a,005h		;50e0   ; 5 casillas
L_50E2:
	ld (0e54eh),a		;50e2   ; 0xE54E: cuantas
	ld l,(ix+009h)		;50e5   ; la casilla de la onda...
	ld h,(ix+00ah)		;50e8
	ld de,0ffc0h		;50eb   ; ...una fila arriba
	add hl,de			;50ee
	ld (0e541h),hl		;50ef   ; 0xE541: donde va el cartel
	ld a,(ix+008h)		;50f2   ; hacia donde iba la onda, al reves
	xor 001h		;50f5
	ld (0e54dh),a		;50f7   ; 0xE54D: hacia donde se corre
	ld a,001h		;50fa
	ld (0e540h),a		;50fc   ; activo
	jp pinta_cartel		;50ff   ; y pintado
mueve_cartel:		; El cartel de puntos: cada 4 cuadros se corre una casilla hacia donde iba la onda, devolviendo lo que tapaba; al borde de la pantalla, fuera
	ld a,(0e540h)		;5102
	or a			;5105   ; activo?
	ret z			;5106
	ld bc,0e548h		;5107   ; lo de debajo, de vuelta
	ld hl,0e543h		;510a
	ld de,(0e541h)		;510d
	ld a,(0e54eh)		;5111
L_5114:
	push af			;5114   ; la casilla del mapa
	ld a,(de)			;5115
	cp (hl)			;5116   ; sigue siendo del cartel?
	jr nz,L_511B		;5117
	ld a,(bc)			;5119   ; si: lo de debajo
	ld (de),a			;511a
L_511B:
	inc l			;511b
	inc e			;511c
	inc c			;511d
	pop af			;511e   ; una menos
	dec a			;511f
	jr nz,L_5114		;5120
	ld a,(0e001h)		;5122   ; el contador de cuadros
	rra			;5125   ; el bit 1...
	rra			;5126
	jr c,pinta_cartel		;5127   ; ...a 1: se pinta donde estaba
	ld a,(0e54dh)		;5129   ; hacia donde
	or a			;512c
	ld a,(0e541h)		;512d   ; la columna
	jr nz,L_5149		;5130
	ld b,a			;5132   ; a la derecha: +1 dentro de la fila (0-63)
	inc a			;5133
	and 03fh		;5134
	ld c,a			;5136
	ld a,b			;5137
	and 0c0h		;5138
	or c			;513a
	ld (0e541h),a		;513b   ; guardado
	and 03fh		;513e
	ld b,a			;5140
	ld a,(0e067h)		;5141   ; pasado el borde derecho: fuera
	cp b			;5144
	jr c,cartel_fuera		;5145
	jr pinta_cartel		;5147   ; si no, pintado
L_5149:
	ld b,a			;5149
	dec a			;514a   ; a la izquierda: -1 dentro de la fila
	and 03fh		;514b
	ld c,a			;514d
	ld a,b			;514e
	and 0c0h		;514f
	or c			;5151
	ld (0e541h),a		;5152   ; guardado
	and 03fh		;5155
	ld b,a			;5157
	ld a,(0e068h)		;5158   ; pasado el borde izquierdo: fuera
	cp b			;515b
	jr nc,cartel_fuera		;515c
pinta_cartel:		; Guarda lo que hay en el mapa (0xE548) y pone el cartel (0xE543)
	ld hl,0e543h		;515e
	ld de,0e548h		;5161   ; donde se guarda lo de debajo
	ld bc,(0e541h)		;5164   ; la casilla del cartel
	ld a,(0e54eh)		;5168   ; cuantas
L_516B:
	push af			;516b
	ld a,(bc)			;516c   ; lo del mapa...
	ld (de),a			;516d   ; ...guardado
	ld a,(hl)			;516e   ; el cartel...
	ld (bc),a			;516f   ; ...al mapa
	inc l			;5170
	inc e			;5171
	inc c			;5172
	pop af			;5173
	dec a			;5174   ; una menos
	jr nz,L_516B		;5175
	ret			;5177
cartel_fuera:		; Apagado
	xor a			;5178
	ld (0e540h),a		;5179   ; apagado
	ret			;517c

; ----------------------------------------------------------------------
; DATOS onda_carteles: Los carteles, 4 bytes por cuenta de gatos: " 0: ", " 4:
;   ", " 8: ", "12: ", "16: ", "20: ", "30: ", "40: ", "50: ", "60: " (":" es
;   el patron de "00")
;   0x517d..0x51a5  (40 bytes)
DATA_onda_carteles:
	defb 020h,030h,03ah,020h,020h,034h,03ah,020h,020h,038h,03ah,020h,031h,032h,03ah,020h	; 517d   0:  4:  8: 12: 
	defb 031h,036h,03ah,020h,032h,030h,03ah,020h,033h,030h,03ah,020h,034h,030h,03ah,020h	; 518d  16: 20: 30: 40: 
	defb 035h,030h,03ah,020h,036h,030h,03ah,020h	; 519d  50: 60: 

; ======================================================================
; CODIGO 0x51a5..0x523f  (154 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS OBJETOS ROBADOS (0xE200) =====
; ----------------------------------------------------------------------
pon_objetos:		; Los 8 objetos robados de la tabla 0x523F (los que queden: 0xE04D) a 0xE200, y su dibujo de 2 x 2 en el mapa
	xor a			;51a5   ; 0xE06F: la racha de parejas; 0xE070: el ultimo cogido (4 = ninguno)
	ld (0e06fh),a		;51a6   ; sin racha
	ld a,004h		;51a9   ; 4: ningun objeto cogido aun
	ld (0e070h),a		;51ab
	ld ix,0523fh		;51ae   ; la lista de objetos
	ld iy,0e200h		;51b2   ; a 0xE200
	ld b,000h		;51b6   ; B: cuantos
	ld a,(0e04dh)		;51b8   ; los que quedan, un bit cada uno
	ld c,a			;51bb
L_51BC:
	ld a,(ix+000h)		;51bc   ; la clase
	cp 0ffh		;51bf   ; 0xFF: fin
	jr z,L_51FE		;51c1
	rr c		;51c3   ; sin su bit, ya cogido
	jr nc,L_51E8		;51c5   ; bit a 0: ya cogido
	ld (iy+000h),001h		;51c7   ; activo
	ld (iy+001h),a		;51cb   ; la clase
	ld l,(ix+001h)		;51ce   ; la casilla
	ld h,(ix+002h)		;51d1
	ld (iy+002h),l		;51d4
	ld (iy+003h),h		;51d7
	call casilla_pos		;51da   ; Y y X de la casilla
	ld (iy+008h),a		;51dd   ; Y
	ld (iy+009h),l		;51e0   ; X
	ld (iy+00ah),h		;51e3
	jr L_51EC		;51e6
L_51E8:
	ld (iy+000h),000h		;51e8   ; cogido: apagado
L_51EC:
	ld (iy+005h),000h		;51ec   ; sin cartel
	ld de,00003h		;51f0   ; el siguiente de la tabla (3 bytes)...
	add ix,de		;51f3
	ld de,00010h		;51f5   ; ...y de la lista
	add iy,de		;51f8
	inc b			;51fa   ; uno mas
	jp L_51BC		;51fb
L_51FE:
	ld a,b			;51fe
	ld (0e053h),a		;51ff   ; 0xE053: cuantos
pinta_objetos:		; Cada objeto que quede: sus 4 casillas de la tabla 0x5258
	ld ix,0e200h		;5202
	ld a,(0e053h)		;5206   ; cuantos
	ld b,a			;5209
L_520A:
	ld a,(ix+000h)		;520a   ; activo?
	or a			;520d
	jr z,L_5237		;520e
	ld a,(ix+001h)		;5210   ; la clase x 4
	add a,a			;5213
	add a,a			;5214
	ld hl,05258h		;5215   ; en la tabla de dibujos
	add a,l			;5218
	ld l,a			;5219
	jr nc,L_521D		;521a
	inc h			;521c
L_521D:
	ld e,(ix+002h)		;521d   ; la casilla del mapa
	ld d,(ix+003h)		;5220
	ld a,(hl)			;5223   ; arriba a la izquierda
	ld (de),a			;5224
	inc hl			;5225
	inc e			;5226
	ld a,(hl)			;5227   ; arriba a la derecha
	ld (de),a			;5228
	inc hl			;5229
	ld a,e			;522a   ; la fila siguiente: +0x3F
	add a,03fh		;522b
	ld e,a			;522d
	jr nc,L_5231		;522e
	inc d			;5230
L_5231:
	ld a,(hl)			;5231   ; abajo a la izquierda
	ld (de),a			;5232
	inc hl			;5233
	inc e			;5234
	ld a,(hl)			;5235   ; abajo a la derecha
	ld (de),a			;5236
L_5237:
	ld de,00010h		;5237   ; el siguiente
	add ix,de		;523a
	djnz L_520A		;523c
	ret			;523e

; ----------------------------------------------------------------------
; DATOS objetos_sitios: Los 8 objetos (clase y casilla del mapa): dos de cada
;   clase 0-3, y 0xFF
;   0x523f..0x5258  (25 bytes)
DATA_objetos_sitios:
	defb 002h,088h,0eah,000h,0aeh,0eah,003h,086h,0ebh,003h,0b0h,0ebh,000h,098h,0ech,001h	; 523f  ................
	defb 086h,0edh,002h,0a0h,0edh,001h,0a9h,0edh,0ffh	; 524f  .........

; ----------------------------------------------------------------------
; DATOS objetos_dibujos: Las 4 casillas de cada clase: 0x80-0x83, 0x88-0x8B,
;   0x90-0x93, 0x98-0x9B
;   0x5258..0x5268  (16 bytes)
DATA_objetos_dibujos:
	defb 080h,082h,081h,083h,088h,08ah,089h,08bh,090h,092h,091h,093h,098h,09ah,099h,09bh	; 5258  ................

; ======================================================================
; CODIGO 0x5268..0x5371  (265 bytes)
; ======================================================================


mueve_objetos:		; Cada 8 cuadros, la clase del ultimo objeto cogido parpadea (color 0x11 o 0xE1: la pareja que da el doble); cobra los que pise Mappy; si no queda ninguno, ronda acabada (0xE03C)
	ld a,(0e001h)		;5268
	ld c,a			;526b   ; el contador de cuadros
	and 007h		;526c   ; solo uno de cada 8
	jr nz,L_5293		;526e
	bit 3,c		;5270   ; un cuadro de cada 16, los 4 colores normales
	ld hl,00f90h		;5272   ; los colores de los patrones 0x80-0x9F
	jr nz,L_5282		;5275   ; bit 3 a 1: el parpadeo
	ld a,0e1h		;5277   ; los 4 en gris
	ld bc,00004h		;5279
	call 00056h		;527c   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	jp L_5293		;527f
L_5282:
	ld a,(0e070h)		;5282   ; el otro, el del ultimo cogido a 0x11
	cp 004h		;5285   ; ninguno cogido aun: sin parpadeo
	jr z,L_5293		;5287
	add a,l			;5289   ; el color de la clase del ultimo...
	ld l,a			;528a
	jr nc,L_528E		;528b
	inc h			;528d
L_528E:
	ld a,011h		;528e   ; ...a 0x11 (negro sobre negro: desaparece)
	call 0004dh		;5290   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
L_5293:
	ld ix,0e200h		;5293   ; los objetos
	ld a,(0e053h)		;5297   ; cuantos
	ld b,a			;529a
L_529B:
	push bc			;529b
	ld a,(ix+004h)		;529c   ; cogido?
	or a			;529f
	jp z,L_533B		;52a0   ; no: solo su cartel
	ld (ix+004h),000h		;52a3   ; cogido: fuera de la lista, y su cartel 0x40 turnos
	ld (ix+000h),000h		;52a7   ; fuera de la lista
	ld (ix+005h),001h		;52ab   ; con cartel...
	ld (ix+006h),040h		;52af   ; ...0x40 turnos
	ld a,001h		;52b3   ; el sonido (0xF006)
	ld (0f006h),a		;52b5   ; la voz 6
	ld a,(0e723h)		;52b8   ; Goro escondido detras de este objeto (estado 0x32, en su casilla): 1000 de mas
	cp 032h		;52bb   ; Goro escondido (0x32)...
	jr nz,L_52E6		;52bd
	ld a,(0e725h)		;52bf   ; ...en el piso del objeto...
	cp (ix+008h)		;52c2
	jr nz,L_52E6		;52c5
	ld hl,(0e727h)		;52c7   ; ...y a menos de 8 de su X?
	ex de,hl			;52ca
	ld l,(ix+009h)		;52cb
	ld h,(ix+00ah)		;52ce
	and a			;52d1
	sbc hl,de		;52d2
	ld de,00008h		;52d4
	add hl,de			;52d7
	ld a,h			;52d8
	or a			;52d9
	jr nz,L_52E6		;52da
	ld a,l			;52dc
	cp 010h		;52dd
	jr nc,L_52E6		;52df
	ld a,001h		;52e1   ; si: 0xE071 = 1
	jp L_52E7		;52e3
L_52E6:
	xor a			;52e6   ; no
L_52E7:
	ld (0e071h),a		;52e7   ; 0xE071: Goro estaba detras
	ld a,(0e070h)		;52ea   ; de la misma clase que el anterior: la racha +1 (el bit 7 dice que acaba de crecer)
	ld c,a			;52ed   ; la clase del anterior
	cp (ix+001h)		;52ee   ; la misma que esta?
	jr nz,L_52FC		;52f1
	ld a,(0e06fh)		;52f3   ; la racha, +1...
	inc a			;52f6
	set 7,a		;52f7   ; ...con el bit 7: acaba de crecer
	ld (0e06fh),a		;52f9
L_52FC:
	ld a,(ix+001h)		;52fc   ; la clase de este...
	ld (0e070h),a		;52ff   ; ...es ahora la ultima
	call objeto_cartel		;5302   ; el cartel con los puntos
	ld a,(ix+001h)		;5305   ; los puntos de la clase (tabla 0x5371) tantas veces como diga la racha + 1
	add a,a			;5308   ; la clase x 2
	ld hl,05371h		;5309   ; en la tabla de puntos
	add a,l			;530c
	ld l,a			;530d
	jr nc,L_5311		;530e
	inc h			;5310
L_5311:
	ld a,(hl)			;5311   ; los puntos de la clase
	inc hl			;5312
	ld h,(hl)			;5313
	ld l,a			;5314
	ld a,(0e06fh)		;5315   ; la racha
	bit 7,a		;5318   ; acaba de crecer?
	jr z,L_5323		;531a
	res 7,a		;531c   ; si: se quita la marca...
	ld (0e06fh),a		;531e
	jr L_5324		;5321   ; ...y cuenta la racha
L_5323:
	xor a			;5323   ; no: la racha no cuenta (0)
L_5324:
	inc a			;5324   ; las veces: racha + 1
	ld b,a			;5325
L_5326:
	push bc			;5326
	push hl			;5327
	call suma_puntos		;5328   ; suma los puntos...
	pop hl			;532b
	pop bc			;532c
	djnz L_5326		;532d   ; ...tantas veces
	ld a,(0e071h)		;532f   ; Goro detras?
	or a			;5332
	jr z,L_533B		;5333
	ld hl,00100h		;5335   ; Goro: 1000
	call suma_puntos		;5338   ; los 1000
L_533B:
	ld a,(ix+005h)		;533b   ; el cartel se borra a los 0x40 turnos
	or a			;533e   ; con cartel?
	jr z,L_5351		;533f
	dec (ix+006h)		;5341   ; un turno menos
	ld a,(ix+006h)		;5344
	or a			;5347
	jr nz,L_5351		;5348   ; aun no
	ld (ix+005h),000h		;534a   ; sin cartel...
	call objeto_borra_cartel		;534e   ; ...y borrado
L_5351:
	pop bc			;5351
	ld de,00010h		;5352   ; el siguiente
	add ix,de		;5355
	dec b			;5357
	jp nz,L_529B		;5358
	ld hl,0e200h		;535b   ; si no queda ninguno, ronda superada
	ld de,00010h		;535e   ; 0x10 por objeto
	ld a,(0e053h)		;5361   ; cuantos
	ld b,a			;5364
L_5365:
	ld a,(hl)			;5365   ; queda alguno activo?
	or a			;5366
	ret nz			;5367   ; si: la ronda sigue
	add hl,de			;5368   ; el siguiente
	djnz L_5365		;5369
	ld a,001h		;536b   ; ninguno: ronda acabada
	ld (0e03ch),a		;536d
	ret			;5370

; ----------------------------------------------------------------------
; DATOS objetos_puntos: Los puntos de cada clase (en decenas: 200, 300, 400,
;   500), sus carteles ("2:", "3:", "4:", "5:") y los de la racha ("  ", "x2",
;   "x3", "x4", "x5"; "<" es el patron de "x")
;   0x5371..0x538b  (26 bytes)
DATA_objetos_puntos:
	defb 020h,000h,030h,000h,040h,000h,050h,000h,032h,03ah,033h,03ah,034h,03ah,035h,03ah	; 5371   .0.@.P.2:3:4:5:
	defb 020h,020h,03ch,032h,03ch,033h,03ch,034h,03ch,035h	; 5381    <2<3<4<5

; ======================================================================
; CODIGO 0x538b..0x55ac  (545 bytes)
; ======================================================================


objeto_cartel:		; El cartel del objeto en su sitio: si estaba Goro, "1000" (patrones 0x3F y 0x3A) encima; los puntos de la clase y la racha (x2...x5) de la tabla 0x5381
	ld e,(ix+002h)		;538b
	ld d,(ix+003h)		;538e   ; la casilla del objeto
	ld a,(0e071h)		;5391   ; Goro detras?
	or a			;5394
	jr z,L_53AC		;5395
	ld a,e			;5397   ; una fila arriba
	add a,0c0h		;5398
	ld e,a			;539a
	jr c,L_539E		;539b
	dec d			;539d
L_539E:
	ld a,03fh		;539e   ; "10"...
	ld (de),a			;53a0
	inc e			;53a1
	ld a,03ah		;53a2   ; ..."00": 1000
	ld (de),a			;53a4
	ld a,e			;53a5   ; y la fila del objeto
	add a,03fh		;53a6
	ld e,a			;53a8
	jr nc,L_53AC		;53a9
	inc d			;53ab
L_53AC:
	ld a,(ix+001h)		;53ac   ; la clase x 2
	add a,a			;53af
	ld hl,05379h		;53b0   ; en la tabla de carteles
	add a,l			;53b3
	ld l,a			;53b4
	jr nc,L_53B8		;53b5
	inc h			;53b7
L_53B8:
	ld a,(hl)			;53b8   ; los puntos, 2 casillas
	ld (de),a			;53b9
	inc hl			;53ba
	inc e			;53bb
	ld a,(hl)			;53bc
	ld (de),a			;53bd
	ld hl,05381h		;53be   ; la racha
	ld a,(0e06fh)		;53c1   ; sin la marca de que crecio...
	bit 7,a		;53c4
	jr z,L_53D0		;53c6   ; ...sin racha: "  "
	res 7,a		;53c8
	add a,a			;53ca   ; x 2
	add a,l			;53cb
	ld l,a			;53cc
	jr nc,L_53D0		;53cd
	inc h			;53cf
L_53D0:
	ld a,03fh		;53d0   ; la fila de debajo
	add a,e			;53d2
	ld e,a			;53d3
	jr nc,L_53D7		;53d4
	inc d			;53d6
L_53D7:
	ld a,(hl)			;53d7   ; la racha, 2 casillas
	ld (de),a			;53d8
	inc hl			;53d9
	inc e			;53da
	ld a,(hl)			;53db
	ld (de),a			;53dc
	ret			;53dd
objeto_borra_cartel:		; Las 6 casillas del cartel a 0
	ld l,(ix+002h)		;53de
	ld h,(ix+003h)		;53e1   ; la casilla...
	ld a,l			;53e4   ; ...una fila arriba
	add a,0c0h		;53e5
	ld l,a			;53e7
	jr c,L_53EB		;53e8
	dec h			;53ea
L_53EB:
	ld (hl),000h		;53eb   ; las tres filas de 2, a 0
	inc l			;53ed
	ld (hl),000h		;53ee
	ld de,0003fh		;53f0   ; la fila siguiente: +0x3F
	add hl,de			;53f3
	ld (hl),000h		;53f4
	inc l			;53f6
	ld (hl),000h		;53f7
	add hl,de			;53f9
	ld (hl),000h		;53fa
	inc l			;53fc
	ld (hl),000h		;53fd
	ret			;53ff
guarda_objetos:		; Los objetos que quedan, en 0xE04D (para la vida siguiente)
	ld ix,0e200h		;5400
	ld de,00010h		;5404   ; 0x10 por objeto
	ld a,(0e053h)		;5407   ; cuantos
	ld b,a			;540a
	ld c,000h		;540b   ; C: los bits
L_540D:
	ld a,(ix+000h)		;540d   ; activo (le queda por coger)...
	rra			;5410
	rr c		;5411   ; ...entra por arriba en C
	add ix,de		;5413   ; el siguiente
	djnz L_540D		;5415
	ld a,(0e053h)		;5417   ; 8 - cuantos...
	ld b,a			;541a
	ld a,008h		;541b
	sub b			;541d
	jr z,L_5425		;541e   ; todos 8: ya esta
	ld b,a			;5420
L_5421:
	rr c		;5421   ; ...corrimientos mas
	djnz L_5421		;5423
L_5425:
	ld a,c			;5425
	ld (0e04dh),a		;5426   ; 0xE04D
	ret			;5429

; ----------------------------------------------------------------------
; ===== LAS CAMAS ELASTICAS (0xE400) =====
; ----------------------------------------------------------------------
pon_camas:		; Las camas de la ronda, de la tabla 0x7278 (casillas, hasta 0xFFFF), a 0xE400, y su dibujo (4 casillas 0xA0-0xA3)
	ld a,(0e044h)		;542a
	dec a			;542d   ; ronda - 1, en bucle cada 8
	and 007h		;542e
	add a,a			;5430   ; x 2
	ld hl,07278h		;5431   ; en la tabla de rondas
	add a,l			;5434
	ld l,a			;5435
	jr nc,L_5439		;5436
	inc h			;5438
L_5439:
	ld e,(hl)			;5439   ; la lista de camas
	inc hl			;543a
	ld d,(hl)			;543b
	push de			;543c   ; a IX
	pop ix		;543d
	ld iy,0e400h		;543f   ; a 0xE400
	ld b,000h		;5443   ; B: cuantas
L_5445:
	ld a,(ix+000h)		;5445   ; 0xFFFF: fin
	and (ix+001h)		;5448
	inc a			;544b
	jr z,L_5484		;544c
	ld (iy+000h),001h		;544e   ; activa
	ld (iy+004h),000h		;5452   ; quieta...
	ld (iy+005h),000h		;5456
	ld (iy+006h),000h		;545a   ; ...y nueva
	ld l,(ix+000h)		;545e   ; la casilla
	ld h,(ix+001h)		;5461
	ld (iy+002h),l		;5464
	ld (iy+003h),h		;5467
	call casilla_pos		;546a   ; Y y X
	ld (iy+008h),a		;546d
	ld (iy+009h),l		;5470
	ld (iy+00ah),h		;5473
	ld de,00002h		;5476   ; la siguiente de la tabla (2 bytes)...
	add ix,de		;5479
	ld de,00010h		;547b   ; ...y de la lista
	add iy,de		;547e
	inc b			;5480   ; una mas
	jp L_5445		;5481
L_5484:
	ld a,b			;5484
	ld (0e055h),a		;5485   ; 0xE055: cuantas
	ld ix,0e400h		;5488
	ld de,00010h		;548c   ; 0x10 por cama
L_548F:
	ld l,(ix+002h)		;548f   ; la casilla
	ld h,(ix+003h)		;5492
	ld a,0a0h		;5495   ; 0xA0-0xA3: la cama tensa
	ld c,004h		;5497   ; 4 casillas
L_5499:
	ld (hl),a			;5499
	inc a			;549a
	inc l			;549b
	dec c			;549c
	jr nz,L_5499		;549d
	add ix,de		;549f   ; la siguiente
	djnz L_548F		;54a1
	ret			;54a3
mueve_camas:		; Si Mappy ha pisado un piso (0xE0A6), las camas gastadas (1-3) vuelven a nuevas; luego cada cama que se mueva, un paso
	ld a,(0e0a6h)		;54a4
	or a			;54a7   ; Mappy ha pisado un piso?
	jr z,L_54CF		;54a8
	xor a			;54aa
	ld (0e0a6h),a		;54ab   ; la marca a cero
	ld ix,0e400h		;54ae
	ld de,00010h		;54b2   ; 0x10 por cama
	ld a,(0e055h)		;54b5   ; cuantas
	ld b,a			;54b8
L_54B9:
	ld a,(ix+006h)		;54b9   ; gastada?
	or a			;54bc
	jr z,L_54CB		;54bd
	cp 004h		;54bf   ; rota (4): no vuelve
	jr z,L_54CB		;54c1
	ld (ix+004h),002h		;54c3   ; se mueven una vez (+4 = 2) para recuperar el color
	ld (ix+006h),000h		;54c7   ; nueva otra vez
L_54CB:
	add ix,de		;54cb   ; la siguiente
	djnz L_54B9		;54cd
L_54CF:
	ld ix,0e400h		;54cf   ; cada cama:
	ld a,(0e055h)		;54d3
	ld b,a			;54d6
L_54D7:
	ld a,(ix+004h)		;54d7   ; que se mueve?
	rra			;54da   ; bit 0: alguien ha caido
	jr c,L_54E2		;54db
	rra			;54dd   ; bit 1: vuelve al color
	jr c,L_54ED		;54de
	jr L_54F9		;54e0   ; nada
L_54E2:
	ld (ix+007h),00dh		;54e2   ; alguien cae en ella: 0x0D pasos y el sonido (0xF00C, con el bit 1 para que vuelva a empezar)
	ld a,003h		;54e6   ; la voz 12, aunque ya este sonando (bit 1)
	ld (0f00ch),a		;54e8
	jr L_54F1		;54eb
L_54ED:
	ld (ix+007h),001h		;54ed   ; vuelta al color: 1 paso
L_54F1:
	ld (ix+004h),000h		;54f1   ; pedido atendido
	ld (ix+005h),001h		;54f5   ; moviendose
L_54F9:
	ld a,(ix+005h)		;54f9   ; moviendose?
	or a			;54fc
	jr z,L_5504		;54fd
	push bc			;54ff
	call cama_paso		;5500   ; un paso
	pop bc			;5503
L_5504:
	ld de,00010h		;5504   ; la siguiente
	add ix,de		;5507
	djnz L_54D7		;5509
	ret			;550b
cama_paso:		; Cada 4 turnos, un dibujo: hundida (0xA4), estirada (0xA8) y normal (0xA0); el color segun lo gastada (+6: 0xA0, 0xB0, 0xC0, 0xD0); rota (4), 0xE0
	dec (ix+007h)		;550c
	ld a,(ix+007h)		;550f   ; la cuenta...
	rra			;5512   ; ...solo cuando los dos bits bajos son 0: cada 4 turnos
	ret c			;5513
	rra			;5514
	ret c			;5515
	or a			;5516   ; 0: acabada
	jr z,L_552D		;5517
	cp 002h		;5519   ; 2 (x4): estirada
	jr z,L_5529		;551b
	jr nc,L_5521		;551d   ; mas: hundida
	jr L_5525		;551f   ; 1 (x4): tensa
L_5521:
	ld c,0a4h		;5521   ; 0xA4: hundida
	jr L_5533		;5523
L_5525:
	ld c,0a0h		;5525   ; 0xA0: tensa
	jr L_5533		;5527
L_5529:
	ld c,0a8h		;5529   ; 0xA8: estirada
	jr L_5533		;552b
L_552D:
	ld (ix+005h),000h		;552d   ; acabada: quieta y tensa
	ld c,0a0h		;5531
L_5533:
	ld a,(ix+006h)		;5533   ; lo gastada
	cp 004h		;5536   ; 4: rota
	jr z,L_5543		;5538
	rla			;553a   ; x 0x10: 0xA0, 0xB0, 0xC0 o 0xD0 (cada grupo, su color)
	rla			;553b
	rla			;553c
	rla			;553d
	and 0f0h		;553e
	add a,c			;5540   ; mas el dibujo
	jr L_5545		;5541
L_5543:
	ld a,0e0h		;5543   ; rota: 0xE0
L_5545:
	ld l,(ix+002h)		;5545   ; la casilla
	ld h,(ix+003h)		;5548
	ld b,004h		;554b   ; 4 casillas seguidas
L_554D:
	ld (hl),a			;554d
	inc a			;554e
	inc l			;554f
	djnz L_554D		;5550
	ret			;5552

; ----------------------------------------------------------------------
; ===== EL MOVIMIENTO (Mappy y gatos) =====
; ----------------------------------------------------------------------
mueve:		; Mueve el objeto IX: suma la velocidad a la Y (+9/+0A) y a la X (+0B/+0C), las pone a cero y salta a su estado (+3, tabla 0x55AC); lo comparten Mappy (0xE056 = 0), Goro (1), los gatos (2) y el de 0xE740 (3)
	call suma_vy		;5553
	call suma_vx		;5556   ; X
	ld (ix+009h),000h		;5559   ; las velocidades, gastadas
	ld (ix+00ah),000h		;555d
	ld (ix+00bh),000h		;5561
	ld (ix+00ch),000h		;5565
	jr mueve_estado		;5569   ; y el estado
suma_vy:		; Y (+4/+5, 8.8) += velocidad vertical (+9/+0A)
	ld a,(ix+004h)		;556b
	add a,(ix+009h)		;556e   ; + la fraccion de la velocidad
	ld (ix+004h),a		;5571
	ld a,(ix+005h)		;5574   ; la parte entera, con el acarreo
	adc a,(ix+00ah)		;5577
	ld (ix+005h),a		;557a
	ret			;557d
suma_vx:		; X (+6/+7/+8: fraccion y 16 bits) += velocidad horizontal (+0B/+0C, con signo)
	ld a,(ix+006h)		;557e
	add a,(ix+00bh)		;5581   ; + la fraccion
	ld (ix+006h),a		;5584
	ld a,(ix+00ch)		;5587   ; la parte entera de la velocidad (con signo)
	ld b,a			;558a
	adc a,(ix+007h)		;558b   ; + X baja, con acarreo
	ld (ix+007h),a		;558e
	ld a,(ix+008h)		;5591   ; la parte alta
	adc a,000h		;5594   ; el acarreo hacia la parte alta...
	rl b		;5596   ; ...menos 1 si la velocidad era negativa
	sbc a,000h		;5598   ; negativa: -1
	ld (ix+008h),a		;559a
	ret			;559d
mueve_estado:		; El salto por el estado (+3, par)
	ld e,(ix+003h)		;559e
	ld d,000h		;55a1   ; el estado x 1 (ya es par)
	ld hl,055ach		;55a3   ; en la tabla de saltos
	add hl,de			;55a6
	ld a,(hl)			;55a7
	inc hl			;55a8
	ld h,(hl)			;55a9
	ld l,a			;55aa
	jp (hl)			;55ab   ; y alla

; ----------------------------------------------------------------------
; DATOS estados_salto: Los 30 saltos de 0x55AB, por estado: 0 aterriza, 2
;   anda, 4/6 salta a la derecha, 8/0x0A a la izquierda, 0x0C/0x0E cae,
;   0x10/0x12 rebota en la cama, 0x14/0x16 sale a la derecha, 0x18/0x1A a la
;   izquierda, 0x1C/0x1E empujado, 0x20/0x22 aturdido, 0x24-0x28 arrastrado y
;   fuera, 0x2A-0x2E vuelve por arriba, 0x30/0x32 esperando, 0x34/0x36 parado
;   y cae, 0x38/0x3A cae por la trampilla
;   0x55ac..0x55e8  (60 bytes)
DATA_estados_salto:
	defb 0e8h,055h,006h,056h,01dh,057h,048h,057h,01dh,057h,048h,057h,091h,057h,097h,057h	; 55ac  .U.V.WHW.WHW.W.W
	defb 031h,058h,03fh,058h,0c3h,058h,0dah,058h,0c3h,058h,05eh,059h,0f5h,059h,00ah,05ah	; 55bc  1X?X.X.X.X^Y.Y.Z
	defb 06fh,05ah,07fh,05ah,0a1h,05ah,0a7h,05ah,0c6h,05ah,0e3h,05ah,0f1h,05ah,00bh,05bh	; 55cc  oZ.Z.Z.Z.Z.Z.Z.[
	defb 05ch,05bh,06eh,05bh,07ch,05bh,086h,05bh,095h,05bh,09bh,05bh	; 55dc  \[n[|[.[.[.[

; ======================================================================
; CODIGO 0x55e8..0x577b  (403 bytes)
; ======================================================================


aterriza:		; Estado 0: la Y a un piso (multiplo de 0x20, redondeando) y a andar (estado 2); si es Mappy, 0xE0A6 = 1 (las camas vuelven a su color)
	ld a,(0e056h)		;55e8
	or a			;55eb   ; Mappy?
	jr nz,L_55F3		;55ec
	ld a,001h		;55ee   ; 0xE0A6 = 1
	ld (0e0a6h),a		;55f0
L_55F3:
	ld (ix+004h),000h		;55f3   ; sin fraccion
	ld a,(ix+005h)		;55f7   ; la Y + 0x10...
	add a,010h		;55fa
	and 0e0h		;55fc   ; ...al multiplo de 0x20: el piso mas cercano
	ld (ix+005h),a		;55fe
	ld (ix+003h),002h		;5601   ; andando
	ret			;5605
anda:		; Estado 2, andando: mira la casilla bajo los pies (Y + 0x14); sin suelo, salta hacia la cama; 5-8 y 9 son los botones de la campana (0xE521/0xE531, solo Mappy); 0x0A, la trampilla
	ld a,(ix+005h)		;5606
	add a,014h		;5609   ; Y + 0x14: bajo los pies
	ld l,(ix+007h)		;560b   ; X + 8: el centro
	ld h,(ix+008h)		;560e
	ld de,00008h		;5611
	add hl,de			;5614
	call casilla		;5615   ; la casilla
	or a			;5618   ; 0: sin suelo, a saltar
	jr z,anda_sin_suelo		;5619   ; 0: vacia
	cp 005h		;561b   ; 1-4: suelo normal
	jr c,anda_delante		;561d   ; 1-4: suelo
	cp 00bh		;561f   ; 0x0B o mas: como vacia
	jr nc,anda_sin_suelo		;5621
	cp 009h		;5623   ; 5-8: C = 0
	jr c,L_562D		;5625
	jr nz,L_5645		;5627   ; 0x0A: la trampilla abierta
	ld c,001h		;5629   ; 9: C = 1
	jr L_562F		;562b
L_562D:
	ld c,000h		;562d   ; 5-8: 0xE521; 9: 0xE531 (solo si pisa Mappy)
L_562F:
	ld a,(0e056h)		;562f   ; solo Mappy pisa trampillas
	or a			;5632
	jr nz,anda_delante		;5633
	ld a,001h		;5635
	rr c		;5637   ; cual
	jr c,L_5640		;5639
	ld (0e521h),a		;563b   ; la primera (0xE521 = 1)
	jr anda_delante		;563e
L_5640:
	ld (0e531h),a		;5640   ; la segunda (0xE531 = 1)
	jr anda_delante		;5643
L_5645:
	ld (ix+003h),038h		;5645   ; 0x0A: la trampilla (estado 0x38)
	jp trampilla		;5649   ; a caer por ella
anda_sin_suelo:		; Sin suelo bajo los pies: a saltar, a la derecha (estado 4) o a la izquierda (8)
	ld a,(ix+010h)		;564c
	or a			;564f   ; el sentido
	jr nz,L_5659		;5650
	ld (ix+003h),004h		;5652   ; a la derecha: estado 4
	jp salta		;5656
L_5659:
	ld (ix+003h),008h		;5659   ; a la izquierda: estado 8
	jp salta		;565d
anda_delante:		; La casilla de delante (X + 0x10 a la derecha, X a la izquierda): libre, sigue; 1-6, pared; 0x60-0x63, puerta
	ld a,(ix+010h)		;5660
	or a			;5663   ; el sentido
	jr nz,L_566B		;5664
	ld de,00010h		;5666   ; a la derecha: la casilla de X + 0x10
	jr L_566E		;5669
L_566B:
	ld de,00000h		;566b   ; a la izquierda: la de X
L_566E:
	ld a,(ix+005h)		;566e   ; Y + 4: el cuerpo
	add a,004h		;5671
	ld l,(ix+007h)		;5673
	ld h,(ix+008h)		;5676
	add hl,de			;5679
	call casilla		;567a   ; la casilla de delante
	or a			;567d
	jp z,anda_paso		;567e   ; vacia: adelante
	cp 007h		;5681   ; 1-6: pared
	jr c,anda_pared		;5683   ; 1-6: pared
	cp 060h		;5685   ; por debajo de 0x60: libre
	jp c,anda_paso		;5687
	cp 064h		;568a   ; 0x64 o mas: libre
	jp nc,anda_paso		;568c
	ld b,a			;568f   ; con el bit 1, una puerta que cierra el paso como una pared
	bit 1,a		;5690   ; 0x60-0x63...
	jr z,L_5696		;5692
	jr anda_pared		;5694   ; ...con el bit 1: pared
L_5696:
	ld a,(0e056h)		;5696   ; sin el bit 1: Mappy se para; un gato la busca en 0xE300 y la empuja (+0 = 1)
	or a			;5699   ; Mappy?
	jr z,anda_quieto		;569a   ; Mappy: quieto
	ld iy,0e300h		;569c   ; un gato: la puerta de la lista...
	ld de,00010h		;56a0
	ld a,(0e054h)		;56a3
	ld b,a			;56a6
L_56A7:
	ld a,(iy+002h)		;56a7   ; ...por su casilla
	cp l			;56aa
	jr nz,L_56B3		;56ab
	ld a,(iy+003h)		;56ad
	cp h			;56b0
	jr z,L_56B8		;56b1
L_56B3:
	add iy,de		;56b3   ; la siguiente
	djnz L_56A7		;56b5
	ret			;56b7   ; no esta
L_56B8:
	ld (iy+000h),001h		;56b8   ; que se abra (+0 = 1)
	jp anda_paso		;56bc   ; y sigue andando
anda_pared:		; Pared: un gato se da la vuelta (+0x0D xor 5) y avisa (0xE058 = 1); Mappy se queda parado en ese sentido
	ld a,(0e056h)		;56bf
	or a			;56c2   ; Mappy?
	jr z,anda_quieto		;56c3
	ld a,(ix+00dh)		;56c5   ; un gato: el mando al reves (derecha <-> izquierda)
	xor 005h		;56c8
	ld (ix+00dh),a		;56ca
	ld a,001h		;56cd   ; 0xE058 = 1: se ha dado la vuelta
	ld (0e058h),a		;56cf
	jp anda_paso		;56d2   ; y anda
anda_quieto:		; Mappy contra la pared: se le quita el mando hacia ella
	ld a,(ix+010h)		;56d5
	or a			;56d8   ; el sentido
	ld a,(ix+00dh)		;56d9
	jr nz,L_56E2		;56dc
	and 0feh		;56de   ; a la derecha: sin el bit 0
	jr L_56E4		;56e0
L_56E2:
	and 0fbh		;56e2   ; a la izquierda: sin el bit 2
L_56E4:
	ld (ix+00dh),a		;56e4   ; el mando
	jp anda_paso		;56e7
anda_paso:		; El paso: +0x0D bit 0 derecha, bit 2 izquierda; la velocidad de +0x1E con su signo en +0x0B/+0x0C y el sentido en +0x10
	ld a,(ix+00dh)		;56ea
	rra			;56ed   ; bit 0: derecha
	jr c,L_56FD		;56ee
	rra			;56f0   ; bit 2: izquierda
	rra			;56f1
	jr c,L_5709		;56f2
	ld (ix+00ch),000h		;56f4   ; ni uno ni otro: parado
	ld (ix+00bh),000h		;56f8
	ret			;56fc
L_56FD:
	ld (ix+010h),000h		;56fd   ; derecha: sentido 0...
	ld l,(ix+01eh)		;5701   ; ...y la velocidad tal cual
	ld h,(ix+01fh)		;5704
	jr L_5716		;5707
L_5709:
	ld (ix+010h),001h		;5709   ; izquierda: sentido 1...
	ld l,(ix+01eh)		;570d   ; ...y la velocidad...
	ld h,(ix+01fh)		;5710
	call niega_hl		;5713   ; ...en negativo
L_5716:
	ld (ix+00bh),l		;5716   ; la velocidad horizontal
	ld (ix+00ch),h		;5719
	ret			;571c
salta:		; Estados 4/8: el salto desde el borde del piso hacia el hueco de la cama; el piso de salida queda en +0x12 (Goro); estado 6 o 0x0A
	ld (ix+00fh),000h		;571d
	ld a,(ix+012h)		;5721   ; piso de destino?
	or a			;5724
	jr nz,L_5734		;5725
	ld a,(0e056h)		;5727   ; Goro...
	cp 001h		;572a
	jr nz,L_5734		;572c
	ld a,(ix+005h)		;572e   ; ...apunta el piso del que sale
	ld (ix+012h),a		;5731
L_5734:
	ld a,(ix+010h)		;5734   ; el sentido
	or a			;5737
	jr nz,L_5741		;5738
	ld (ix+003h),006h		;573a   ; a la derecha: 6
	jp salta_paso		;573e
L_5741:
	ld (ix+003h),00ah		;5741   ; a la izquierda: 0x0A
	jp salta_paso		;5745
salta_paso:		; 8 pasos de la tabla 0x577B (dY, dX); luego a caer (estado 0x0C)
	ld a,(ix+00fh)		;5748
	cp 008h		;574b   ; el paso 8: se acabo
	jr z,L_5765		;574d
	call salto_paso		;574f   ; dY y dX
	ld (ix+00ah),e		;5752   ; la velocidad vertical
	ld a,(ix+010h)		;5755   ; el sentido
	or a			;5758
	ld a,d			;5759   ; dX...
	jr z,L_575E		;575a
	neg		;575c   ; ...en negativo a la izquierda
L_575E:
	ld (ix+00ch),a		;575e   ; la velocidad horizontal
	inc (ix+00fh)		;5761   ; un paso mas
	ret			;5764
L_5765:
	ld (ix+003h),00ch		;5765   ; a caer
	jp cae		;5769
salto_paso:		; El paso +0x0F de la tabla 0x577B: E = dY, D = dX
	ld a,(ix+00fh)		;576c
	add a,a			;576f   ; el paso x 2
	ld e,a			;5770
	ld d,000h		;5771
	ld hl,0577bh		;5773   ; en la tabla
	add hl,de			;5776
	ld e,(hl)			;5777   ; dY...
	inc hl			;5778
	ld d,(hl)			;5779   ; ...y dX
	ret			;577a

; ----------------------------------------------------------------------
; DATOS salto_tabla: Los 11 pasos del arco de salto (dY, dX): sube 2, 1, 1, 1,
;   baja 0, 0, 1, 1, 1, 2, 2; dX siempre 2
;   0x577b..0x5791  (22 bytes)
DATA_salto_tabla:
	defb 0feh,002h,0ffh,002h,0ffh,002h,0ffh,002h,000h,002h,000h,002h,001h,002h,001h,002h	; 577b  ................
	defb 001h,002h,002h,002h,002h,002h	; 578b

; ======================================================================
; CODIGO 0x5791..0x5a54  (707 bytes)
; ======================================================================


cae:		; Estado 0x0C: a caer (0x0E)
	ld (ix+003h),00eh		;5791
	jr cae_paso		;5795
cae_paso:		; Cayendo: la casilla bajo los pies (Y + 0x0A): un piso (1-3) mata a Mappy y deja de pie a un gato; una cama elastica (0xA0-0xDF) lo hace rebotar; si no, sigue cayendo con la velocidad de +0x1C
	ld a,(ix+005h)		;5797
	add a,00ah		;579a   ; Y + 0x0A
	ld h,(ix+008h)		;579c   ; X + 8
	ld l,(ix+007h)		;579f
	ld de,00008h		;57a2
	add hl,de			;57a5
	call casilla		;57a6   ; la casilla
	cp 001h		;57a9   ; 1-3: suelo
	jr z,cae_al_piso		;57ab
	cp 002h		;57ad
	jr z,cae_al_piso		;57af
	cp 003h		;57b1
	jr z,cae_al_piso		;57b3
	cp 0a0h		;57b5   ; 0xA0-0xDF: una cama elastica (4 casillas)
	jr c,L_57BD		;57b7   ; por debajo de 0xA0: nada
	cp 0e0h		;57b9   ; 0xA0-0xDF: una cama
	jr c,L_57CA		;57bb
L_57BD:
	ld l,(ix+01ch)		;57bd   ; sigue cayendo: la velocidad vertical
	ld h,(ix+01dh)		;57c0
	ld (ix+009h),l		;57c3
	ld (ix+00ah),h		;57c6
	ret			;57c9
L_57CA:
	and 003h		;57ca   ; la casilla de la izquierda de la cama...
	neg		;57cc   ; el bit 0-1 de la casilla es la columna dentro de la cama: la primera
	add a,l			;57ce
	ld l,a			;57cf
	ld iy,0e400h		;57d0   ; ...en la lista de 0xE400
	ld de,00010h		;57d4   ; 0x10 por cama
	ld a,(0e055h)		;57d7   ; cuantas
	ld b,a			;57da
L_57DB:
	ld a,(iy+002h)		;57db   ; su casilla
	cp l			;57de
	jr nz,L_57E7		;57df
	ld a,(iy+003h)		;57e1
	cp h			;57e4
	jr z,L_57EC		;57e5
L_57E7:
	add iy,de		;57e7   ; la siguiente
	djnz L_57DB		;57e9
	ret			;57eb   ; no esta
L_57EC:
	ld (iy+004h),001h		;57ec   ; la cama se mueve (+4 = 1) y el que cae queda en su centro
	ld l,(iy+009h)		;57f0   ; la X de la cama + 8...
	ld h,(iy+00ah)		;57f3
	ld de,00008h		;57f6
	add hl,de			;57f9
	ld (ix+007h),l		;57fa   ; ...a la del que cae: centrado
	ld (ix+008h),h		;57fd
	ld a,(0e056h)		;5800   ; Mappy: 10 puntos y la cama se gasta un poco (+6); a la cuarta se rompe y Mappy sigue cayendo
	or a			;5803   ; Mappy?
	jr nz,L_5817		;5804
	ld hl,00001h		;5806   ; 10 puntos
	call suma_puntos		;5809
	ld a,(iy+006h)		;580c   ; la cama, un poco mas gastada
	inc a			;580f
	ld (iy+006h),a		;5810
	cp 004h		;5813   ; a la cuarta...
	jr z,L_57BD		;5815   ; ...se rompe: sigue cayendo
L_5817:
	ld (ix+003h),010h		;5817   ; a rebotar
	jp rebota		;581b
cae_al_piso:		; Contra un piso: Mappy atrapado (0xE03B); un gato aterriza
	ld a,(0e056h)		;581e
	or a			;5821   ; Mappy?
	jr nz,L_582A		;5822
	ld a,001h		;5824   ; contra el suelo: atrapado
	ld (0e03bh),a		;5826
	ret			;5829
L_582A:
	ld (ix+003h),000h		;582a   ; un gato: aterriza
	jp aterriza		;582e
rebota:		; Estado 0x10: a subir rebotando (0x12), sin mando guardado
	ld (ix+00dh),000h		;5831
	ld (ix+00eh),000h		;5835   ; sin mando guardado
	ld (ix+003h),012h		;5839   ; estado 0x12
	jr rebota_paso		;583d
rebota_paso:		; Subiendo: guarda el mando (+0x0E); con un techo (casilla 2 o 0x90-0xCB) o por encima de 0x18, vuelve a caer; en la altura de cada piso, sale hacia donde se le haya pedido
	ld a,(ix+00eh)		;583f
	or (ix+00dh)		;5842   ; el mando se va juntando
	ld (ix+00eh),a		;5845
	ld a,(ix+005h)		;5848   ; la casilla del cuerpo
	ld l,(ix+007h)		;584b
	ld h,(ix+008h)		;584e
	ld de,00008h		;5851
	add hl,de			;5854
	call casilla		;5855
	cp 002h		;5858   ; 2: un suelo encima
	jr z,L_586B		;585a
	cp 090h		;585c   ; 0x90-0xCB...
	jr c,L_5864		;585e
	cp 0cch		;5860
	jr c,L_586B		;5862
L_5864:
	ld a,(ix+005h)		;5864   ; por encima de 0x18: el tejado
	cp 018h		;5867
	jr nc,L_5882		;5869   ; si no, sigue subiendo
L_586B:
	ld a,(0e056h)		;586b   ; Mappy?
	or a			;586e
	jr z,L_587B		;586f
	ld a,(ix+005h)		;5871   ; los gatos apuntan el piso al que llegan
	add a,010h		;5874
	and 0f0h		;5876
	ld (ix+012h),a		;5878
L_587B:
	ld (ix+003h),00ch		;587b   ; a caer
	jp cae		;587f
L_5882:
	ld a,(ix+005h)		;5882   ; a la altura de un piso (Y con los bits 2-4 a cero) se mira el mando
	and 01ch		;5885   ; a la altura de un piso?
	cp 000h		;5887
	jr z,rebota_sale		;5889
L_588B:
	ld a,(ix+01ch)		;588b   ; si no, sube: la velocidad de +0x1C en negativo
	cpl			;588e   ; subiendo: la velocidad vertical en negativo
	ld l,a			;588f
	ld a,(ix+01dh)		;5890
	cpl			;5893
	ld h,a			;5894
	inc hl			;5895
	ld (ix+009h),l		;5896   ; a la Y
	ld (ix+00ah),h		;5899
	ret			;589c
rebota_sale:		; En un piso: a la derecha (estado 0x14) o a la izquierda (0x18); sin mando, sigue subiendo
	ld a,(ix+00eh)		;589d
	ld (ix+00eh),000h		;58a0   ; el mando guardado, a cero
	rra			;58a4   ; bit 0: derecha
	jr c,L_58AD		;58a5
	rra			;58a7   ; bit 2: izquierda
	rra			;58a8
	jr c,L_58B8		;58a9
	jr L_588B		;58ab   ; nada: sigue subiendo
L_58AD:
	ld (ix+010h),000h		;58ad   ; derecha
	ld (ix+003h),014h		;58b1
	jp sale		;58b5
L_58B8:
	ld (ix+010h),001h		;58b8   ; izquierda
	ld (ix+003h),018h		;58bc
	jp sale		;58c0
sale:		; Estados 0x14/0x18: el salto de la cama al piso (0x16 a la derecha, 0x1A a la izquierda)
	ld (ix+00fh),000h		;58c3
	ld a,(ix+010h)		;58c7   ; el sentido
	or a			;58ca
	jr nz,L_58D3		;58cb
	ld (ix+003h),016h		;58cd   ; 0x16: sale a la derecha
	jr sale_der		;58d1
L_58D3:
	ld (ix+003h),01ah		;58d3   ; 0x1A: sale a la izquierda
	jp sale_izq		;58d7
sale_der:		; Hacia la derecha, 9 pasos de la tabla 0x577B; al cuarto, si delante hay pared (6), puerta o el borde (X 0x1A0), rebota y vuelve a la cama
	ld a,(ix+00fh)		;58da
	cp 004h		;58dd   ; el paso 4: mirar delante
	jr z,sale_der_choca		;58df
	cp 009h		;58e1   ; el paso 9: en el piso
	jr z,L_58F2		;58e3
L_58E5:
	call salto_paso		;58e5   ; dY y dX
	ld (ix+00ah),e		;58e8
	ld (ix+00ch),d		;58eb
	inc (ix+00fh)		;58ee   ; un paso mas
	ret			;58f1
L_58F2:
	ld (ix+003h),000h		;58f2   ; a los 9 pasos, en el piso (estado 0)
	ld (ix+010h),000h		;58f6   ; mirando a la derecha
	ld (ix+012h),000h		;58fa   ; sin piso de destino
	jp sale_llega		;58fe
sale_der_choca:		; El paso 4: mira delante
	ld a,(ix+005h)		;5901
	add a,008h		;5904   ; Y + 8, X + 0x16: delante
	ld h,(ix+008h)		;5906
	ld l,(ix+007h)		;5909
	ld de,00016h		;590c
	add hl,de			;590f
	call casilla		;5910   ; la casilla
	cp 006h		;5913   ; 6: la pared derecha
	jr z,L_592E		;5915
	cp 060h		;5917   ; 0x60-0x63: una puerta
	jr c,L_5921		;5919
	cp 064h		;591b
	jr nc,L_5921		;591d
	jr sale_vuelve		;591f
L_5921:
	ld a,(ix+008h)		;5921   ; la X: por debajo de 0x1A0, sigue
	or a			;5924
	jr z,L_58E5		;5925
	ld a,(ix+007h)		;5927
	cp 0a0h		;592a
	jr c,L_58E5		;592c
L_592E:
	ld a,(0e056h)		;592e   ; Goro?
	cp 001h		;5931
	jr nz,sale_vuelve		;5933
	ld a,001h		;5935   ; Goro se da la vuelta y avisa
	ld (0e058h),a		;5937
	ld a,(ix+010h)		;593a
	xor 001h		;593d
	ld (ix+010h),a		;593f
	jp L_5953		;5942
sale_vuelve:		; Choca: vuelve a la cama, cayendo hacia la izquierda (estado 0x0A)
	ld a,(0e056h)		;5945   ; los gatos olvidan el piso de destino
	cp 002h		;5948
	jr nc,L_594F		;594a
	jp L_5953		;594c
L_594F:
	ld (ix+012h),000h		;594f
L_5953:
	ld (ix+003h),00ah		;5953   ; de vuelta a la cama, hacia la izquierda
	ld (ix+010h),001h		;5957
	jp salta_paso		;595b
sale_izq:		; Hacia la izquierda, igual; con la pared 5 o el borde (X < 0x10)
	ld a,(ix+00fh)		;595e
	cp 004h		;5961   ; el paso 4
	jr z,sale_izq_choca		;5963
	cp 009h		;5965   ; el paso 9
	jr z,L_5979		;5967
L_5969:
	call salto_paso		;5969   ; dY y dX
	ld (ix+00ah),e		;596c
	ld a,d			;596f   ; dX a la izquierda
	neg		;5970
	ld (ix+00ch),a		;5972
	inc (ix+00fh)		;5975   ; un paso mas
	ret			;5978
L_5979:
	ld (ix+003h),000h		;5979   ; en el piso
	ld (ix+010h),001h		;597d   ; mirando a la izquierda
	ld (ix+012h),000h		;5981   ; sin piso de destino
sale_llega:		; En el piso; si es el primer gato (0xE760), 0xE0A7 = 1: los gatos vuelven a mirar a Mappy
	push ix		;5985
	pop hl			;5987   ; el objeto
	ld de,0e760h		;5988   ; el primer gato?
	ld a,l			;598b
	cp e			;598c
	jr nz,L_5998		;598d
	ld a,h			;598f
	cp d			;5990
	jr nz,L_5998		;5991
	ld a,001h		;5993   ; si: los gatos vuelven a mirar a Mappy
	ld (0e0a7h),a		;5995
L_5998:
	jp aterriza		;5998   ; aterriza
sale_izq_choca:		; El paso 4 hacia la izquierda
	ld a,(ix+005h)		;599b
	add a,008h		;599e   ; Y + 8, X - 6: delante
	ld h,(ix+008h)		;59a0
	ld l,(ix+007h)		;59a3
	ld de,0fffah		;59a6
	add hl,de			;59a9
	call casilla		;59aa   ; la casilla
	cp 005h		;59ad   ; 5: la pared izquierda
	jr z,L_59C8		;59af
	cp 060h		;59b1   ; una puerta
	jr c,L_59BB		;59b3
	cp 064h		;59b5
	jr nc,L_59BB		;59b7
	jr L_59DC		;59b9
L_59BB:
	ld a,(ix+008h)		;59bb   ; la X: de 0x10 en adelante, sigue
	or a			;59be
	jr nz,L_5969		;59bf
	ld a,(ix+007h)		;59c1
	cp 010h		;59c4
	jr nc,L_5969		;59c6
L_59C8:
	ld a,(0e056h)		;59c8   ; Goro?
	cp 001h		;59cb
	jr nz,L_59DC		;59cd
	ld a,(ix+010h)		;59cf   ; se da la vuelta...
	xor 001h		;59d2
	ld (ix+010h),a		;59d4
	ld a,001h		;59d7   ; ...y avisa
	ld (0e058h),a		;59d9
L_59DC:
	ld a,(0e056h)		;59dc   ; los gatos...
	cp 002h		;59df
	jr nc,L_59E6		;59e1
	jp L_59EA		;59e3
L_59E6:
	ld (ix+012h),000h		;59e6   ; ...olvidan el destino
L_59EA:
	ld (ix+003h),006h		;59ea   ; de vuelta a la cama, hacia la derecha
	ld (ix+010h),000h		;59ee
	jp salta_paso		;59f2
empujado:		; Estado 0x1C: una puerta lo empuja (0x1E), 4 pasos de 6 pixeles hacia +0x10
	ld (ix+003h),01eh		;59f5
	ld (ix+00fh),000h		;59f9   ; el paso 0
	ld a,(0e056h)		;59fd   ; Mappy?
	or a			;5a00
	jr z,empujado_paso		;5a01
	ld a,001h		;5a03   ; un gato avisa
	ld (0e058h),a		;5a05
	jr empujado_paso		;5a08
empujado_paso:		; Un paso de la tabla 0x5A54; si se queda sin suelo, a saltar; tras el cuarto, a 0x5A58: Mappy aterriza y un gato se queda aturdido
	ld a,(ix+00fh)		;5a0a
	cp 004h		;5a0d   ; a los 4 pasos, acabado
	jr z,$+73		;5a0f
	inc (ix+00fh)		;5a11   ; un paso mas
	ld e,a			;5a14
	ld d,000h		;5a15
	ld hl,05a54h		;5a17   ; en la tabla
	add hl,de			;5a1a
	ld b,(hl)			;5a1b   ; el desplazamiento
	ld a,(ix+010h)		;5a1c   ; el sentido
	or a			;5a1f
	ld a,b			;5a20
	jr z,L_5A25		;5a21
	neg		;5a23   ; a la izquierda, en negativo
L_5A25:
	ld (ix+00ch),a		;5a25   ; la velocidad horizontal
	ld a,(ix+005h)		;5a28   ; la casilla bajo los pies
	add a,014h		;5a2b
	ld l,(ix+007h)		;5a2d
	ld h,(ix+008h)		;5a30
	ld de,00008h		;5a33
	add hl,de			;5a36
	call casilla		;5a37
	or a			;5a3a
	jr z,L_5A40		;5a3b   ; vacia: a saltar
	cp 010h		;5a3d   ; por debajo de 0x10: suelo, sigue
	ret c			;5a3f
L_5A40:
	ld a,(ix+010h)		;5a40   ; sin suelo...
	or a			;5a43
	jr nz,L_5A4D		;5a44
	ld (ix+003h),004h		;5a46   ; ...a la derecha
	jp salta		;5a4a
L_5A4D:
	ld (ix+003h),008h		;5a4d   ; ...a la izquierda
	jp salta		;5a51

; ----------------------------------------------------------------------
; DATOS empujado_tabla: Los 4 pasos del empujon: 6 pixeles cada uno
;   0x5a54..0x5a58  (4 bytes)
DATA_empujado_tabla:
	defb 006h,006h,006h,006h	; 5a54

; ======================================================================
; CODIGO 0x5a58..0x5e2c  (980 bytes)
; ======================================================================


aturdido:		; Estado 0x20, y al acabar el empujon: Mappy y el de 0xE740 aterrizan; un gato se queda aturdido 0x40 turnos (0x22)
	ld a,(0e056h)		;5a58
	or a			;5a5b   ; Mappy?
	jr z,L_5A62		;5a5c
	cp 003h		;5a5e   ; o el de 0xE740?
	jr nz,L_5A69		;5a60
L_5A62:
	ld (ix+003h),000h		;5a62   ; aterrizan
	jp aterriza		;5a66
L_5A69:
	ld (ix+003h),020h		;5a69   ; un gato: aturdido
	jr aturdido_pon		;5a6d
aturdido_pon:		; 0x40 turnos, guardando su color en +0x13
	ld (ix+003h),022h		;5a6f
	ld (ix+00fh),040h		;5a73   ; 0x40 turnos
	ld a,(ix+002h)		;5a77   ; su color, guardado
	ld (ix+013h),a		;5a7a
	jr aturdido_paso		;5a7d
aturdido_paso:		; Los ultimos 0x20 turnos parpadea (color 0 a ratos de 4); luego al estado 0
	ld a,(ix+00fh)		;5a7f
	or a			;5a82   ; acabado?
	jr z,L_5A9C		;5a83
	cp 020h		;5a85   ; los primeros 0x20 turnos, quieto
	jr nc,L_5A98		;5a87
	bit 2,a		;5a89   ; los ultimos, parpadea: bit 2 de la cuenta
	jr z,L_5A92		;5a8b
	ld a,000h		;5a8d   ; invisible (color 0)
	jp L_5A95		;5a8f
L_5A92:
	ld a,(ix+013h)		;5a92   ; su color
L_5A95:
	ld (ix+002h),a		;5a95   ; el color del sprite
L_5A98:
	dec (ix+00fh)		;5a98   ; un turno menos
	ret nz			;5a9b
L_5A9C:
	ld (ix+003h),000h		;5a9c   ; al estado 0
	ret			;5aa0
arrastrado:		; Estado 0x24: arrastrado por una onda (0x26) mientras haya alguna; luego fuera
	ld (ix+003h),026h		;5aa1
	jr arrastrado_paso		;5aa5
arrastrado_paso:		; Con la velocidad de la onda (+0x15/+0x16)
	ld a,(0e500h)		;5aa7
	or a			;5aaa   ; queda alguna onda?
	jr nz,L_5AB9		;5aab
	ld a,(0e510h)		;5aad
	or a			;5ab0
	jr nz,L_5AB9		;5ab1
	ld (ix+003h),028h		;5ab3   ; ninguna: fuera
	jr fuera		;5ab7
L_5AB9:
	ld l,(ix+015h)		;5ab9   ; con la onda: su velocidad
	ld h,(ix+016h)		;5abc
	ld (ix+00bh),l		;5abf
	ld (ix+00ch),h		;5ac2
	ret			;5ac5
fuera:		; Fuera de la pantalla (Y 0xBF, X 0x200) con una espera de 0xE057 turnos (cada uno 0x18 menos que el anterior): estado 0x2A
	ld (ix+005h),0bfh		;5ac6
	ld (ix+007h),000h		;5aca   ; X = 0x200
	ld (ix+008h),002h		;5ace
	ld a,(0e057h)		;5ad2   ; la espera, de 0xE057...
	ld (ix+00fh),a		;5ad5
	sub 018h		;5ad8   ; ...y el siguiente 0x18 menos
	ld (0e057h),a		;5ada
	ld (ix+003h),02ah		;5add   ; a esperar
	jr fuera_espera		;5ae1
fuera_espera:		; Esperando
	dec (ix+00fh)		;5ae3
	ld a,(ix+00fh)		;5ae6   ; acabada?
	or a			;5ae9
	ret nz			;5aea
	ld (ix+003h),02ch		;5aeb   ; a volver
	jr vuelve		;5aef
vuelve:		; Vuelve por el tejado: Y = 0x20, X = 0xD8, cayendo (estado 0x2E)
	ld (ix+004h),000h		;5af1
	ld (ix+005h),020h		;5af5   ; Y = 0x20, en el tejado
	ld (ix+006h),000h		;5af9
	ld (ix+007h),0d8h		;5afd   ; X = 0xD8: la puerta del desvan
	ld (ix+008h),000h		;5b01
	ld (ix+003h),02eh		;5b05   ; a caer
	jr vuelve_cae		;5b09
vuelve_cae:		; Cae hasta una cama (estado 0x0E) o un piso
	ld a,(ix+005h)		;5b0b
	add a,010h		;5b0e   ; la casilla bajo los pies
	ld l,(ix+007h)		;5b10
	ld h,(ix+008h)		;5b13
	ld de,00008h		;5b16
	add hl,de			;5b19
	call casilla		;5b1a
	or a			;5b1d
	jr z,L_5B33		;5b1e   ; vacia: sigue cayendo
	cp 004h		;5b20   ; 1-3: un piso
	jr c,vuelve_piso		;5b22
	cp 0a0h		;5b24   ; una cama...
	jr c,L_5B33		;5b26
	cp 0e0h		;5b28
	jr nc,L_5B33		;5b2a
	ld (ix+003h),00eh		;5b2c   ; ...a rebotar
	jp cae_paso		;5b30
L_5B33:
	ld l,(ix+01ch)		;5b33   ; sigue cayendo
	ld h,(ix+01dh)		;5b36
	ld (ix+009h),l		;5b39
	ld (ix+00ah),h		;5b3c
	ret			;5b3f
vuelve_piso:		; En el piso, sentido al azar; Goro espera (0x30)
	call azar		;5b40
	and 001h		;5b43   ; sentido al azar
	ld (ix+010h),a		;5b45
	ld a,(0e056h)		;5b48   ; Goro?
	cp 001h		;5b4b
	jr nz,L_5B55		;5b4d
	ld (ix+003h),030h		;5b4f   ; Goro espera
	jr goro_espera		;5b53
L_5B55:
	ld (ix+003h),000h		;5b55   ; los demas, a andar
	jp aterriza		;5b59
goro_espera:		; Estado 0x30: Goro quieto 0x80 turnos (0x32), escondido detras del objeto
	ld a,(ix+005h)		;5b5c
	and 0e0h		;5b5f   ; la Y al piso
	ld (ix+005h),a		;5b61
	ld (ix+00fh),080h		;5b64   ; 0x80 turnos
	ld (ix+003h),032h		;5b68
	jr goro_espera_paso		;5b6c
goro_espera_paso:		; Cuenta atras
	dec (ix+00fh)		;5b6e
	ld a,(ix+00fh)		;5b71   ; acabado?
	ret nz			;5b74
	ld (ix+003h),000h		;5b75   ; a andar
	jp aterriza		;5b79
parado:		; Estado 0x34: quieto 0x80 turnos (0x36) y luego a caer
	ld (ix+00fh),080h		;5b7c
	ld (ix+003h),036h		;5b80   ; 0x80 turnos, estado 0x36
	jr parado_paso		;5b84
parado_paso:		; Cuenta atras
	dec (ix+00fh)		;5b86
	ld a,(ix+00fh)		;5b89   ; acabado?
	or a			;5b8c
	ret nz			;5b8d
	ld (ix+003h),00ch		;5b8e   ; a caer
	jp cae		;5b92
trampilla:		; Estado 0x38: cae por la trampilla (0x3A)
	ld (ix+003h),03ah		;5b95
	jr trampilla_paso		;5b99
trampilla_paso:		; Cae hasta un piso: Mappy atrapado; Goro da 1000 puntos y un gato 300; y fuera (0x28)
	ld a,(ix+005h)		;5b9b
	add a,010h		;5b9e   ; la casilla bajo los pies
	ld l,(ix+007h)		;5ba0
	ld h,(ix+008h)		;5ba3
	ld de,00008h		;5ba6
	add hl,de			;5ba9
	call casilla		;5baa
	or a			;5bad   ; vacia: sigue cayendo
	jr z,L_5BD6		;5bae
	cp 004h		;5bb0   ; 1-3: el piso de abajo
	jr nc,L_5BD6		;5bb2
	ld a,(0e056h)		;5bb4   ; quien?
	cp 001h		;5bb7
	jr z,L_5BC3		;5bb9   ; Goro
	jr nc,L_5BC9		;5bbb   ; un gato (o el de 0xE740)
	ld a,001h		;5bbd   ; Mappy: atrapado
	ld (0e03bh),a		;5bbf
	ret			;5bc2
L_5BC3:
	ld hl,00100h		;5bc3   ; Goro: 1000
	jp L_5BCC		;5bc6
L_5BC9:
	ld hl,00030h		;5bc9   ; un gato: 300
L_5BCC:
	call suma_puntos		;5bcc   ; los puntos
	ld (ix+003h),028h		;5bcf   ; fuera
	jp fuera		;5bd3
L_5BD6:
	ld (ix+00ah),002h		;5bd6   ; cayendo: 2 pixeles por turno
	ret			;5bda
borra_sprites:		; La copia de los sprites (0xE100, 32) fuera de la pantalla (Y 0xBF) y el +0 de los 11 objetos de 0xE700 con A
	ld hl,0e100h		;5bdb
	ld b,020h		;5bde   ; 32 sprites
	ld de,0bf00h		;5be0   ; Y = 0xBF, lo demas a 0
L_5BE3:
	ld (hl),d			;5be3
	inc l			;5be4
	ld (hl),e			;5be5
	inc l			;5be6
	ld (hl),e			;5be7
	inc l			;5be8
	ld (hl),e			;5be9
	inc l			;5bea
	djnz L_5BE3		;5beb
	ld hl,0e700h		;5bed   ; los objetos
	ld de,00020h		;5bf0
	ld b,00bh		;5bf3   ; los 11
L_5BF5:
	ld (hl),a			;5bf5   ; +0 = A
	add hl,de			;5bf6
	djnz L_5BF5		;5bf7
	ret			;5bf9

; ----------------------------------------------------------------------
; ===== TAREA 3: LOS SPRITES (bloque 0xEF60) =====
; ----------------------------------------------------------------------
tarea3:		; En los cuadros pares: los 11 objetos a la copia de los sprites, y cede
	call objetos_a_sprites		;5bfa
	call cede		;5bfd   ; cede
	jr tarea3		;5c00
objetos_a_sprites:		; Cada objeto de 0xE700 (0xE051 = 11) a su sprite en 0xE100: la X en la pantalla es la X - el desplazamiento (0xE065) + 16; fuera de la ventana, o apagado, Y = 0xBF
	ld ix,0e700h		;5c02
	ld iy,0e100h		;5c06   ; la copia de los sprites
	ld a,(0e051h)		;5c0a   ; cuantos objetos
	or a			;5c0d
	ret z			;5c0e
	ld b,a			;5c0f
L_5C10:
	ld a,(ix+000h)		;5c10   ; activo?
	or a			;5c13
	jr z,objeto_fuera		;5c14
	ld hl,(0e065h)		;5c16   ; el borde izquierdo de la ventana: el desplazamiento - 8
	ld de,0fff8h		;5c19   ; el desplazamiento - 8
	add hl,de			;5c1c
	ex de,hl			;5c1d
	ld l,(ix+007h)		;5c1e   ; la X del objeto...
	ld h,(ix+008h)		;5c21
	and a			;5c24
	sbc hl,de		;5c25   ; ...menos eso
	ld a,h			;5c27
	or a			;5c28
	jr nz,objeto_fuera		;5c29   ; negativa o de 0x100 o mas: fuera
	ld a,l			;5c2b   ; a 0xE0 o mas, fuera de la ventana
	cp 0e0h		;5c2c
	jr nc,objeto_fuera		;5c2e
	add a,008h		;5c30   ; X del sprite
	ld (iy+001h),a		;5c32
	ld a,(ix+005h)		;5c35   ; la Y del sprite es una linea menos
	dec a			;5c38   ; Y del sprite
	ld (iy+000h),a		;5c39
	ld a,(ix+001h)		;5c3c   ; la forma
	ld (iy+002h),a		;5c3f
	ld a,(ix+002h)		;5c42   ; el color
	ld (iy+003h),a		;5c45
	jr L_5C4F		;5c48
objeto_fuera:		; Apagado o fuera: Y = 0xBF
	ld a,0bfh		;5c4a
	ld (iy+000h),a		;5c4c   ; Y = 0xBF: fuera
L_5C4F:
	ld de,00020h		;5c4f   ; el objeto siguiente
	add ix,de		;5c52
	ld de,00004h		;5c54   ; el sprite siguiente
	add iy,de		;5c57
	djnz L_5C10		;5c59
	ret			;5c5b
pon_mansion:		; La mansion de la ronda en 0xE880 (64 x 24 casillas): el color del tejado (0x40, azul, en las rondas impares; 0x80, rojo, en las pares), los objetos robados en blanco, y las filas de la tabla 0x6D98
	ld a,(0e044h)		;5c5c   ; el color del tejado en 0x0F9E-0x0F9F: azul oscuro (rondas impares) o rojo (pares)
	rra			;5c5f   ; ronda impar?
	jr nc,L_5C66		;5c60
	ld a,040h		;5c62   ; impar: azul oscuro
	jr L_5C68		;5c64
L_5C66:
	ld a,080h		;5c66   ; par: rojo
L_5C68:
	ld hl,00f9eh		;5c68   ; los colores de 0xF0-0xFF
	ld bc,00002h		;5c6b
	call 00056h		;5c6e   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,00f90h		;5c71   ; los 4 colores de los objetos robados (0x0F90): 0xE1
	ld a,0e1h		;5c74   ; gris sobre negro
	ld bc,00004h		;5c76
	call 00056h		;5c79   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld a,(0e044h)		;5c7c   ; la mansion de la ronda (una por cada dos rondas)
	dec a			;5c7f   ; ronda - 1, en bucle cada 8
	and 007h		;5c80
	add a,a			;5c82   ; x 2
	ld hl,06d98h		;5c83   ; en la tabla de mansiones
	add a,l			;5c86
	ld l,a			;5c87
	jr nc,L_5C8B		;5c88
	inc h			;5c8a
L_5C8B:
	ld e,(hl)			;5c8b   ; el puntero
	inc hl			;5c8c
	ld d,(hl)			;5c8d
	ex de,hl			;5c8e
	ld de,0e880h		;5c8f   ; el mapa, en 0xE880
	call fila_vacia		;5c92   ; 2 filas vacias, 4 de tejado, y 4 pisos de 4 filas (la del suelo y 3 con las paredes de los lados), y el suelo de abajo dos veces
	call fila_vacia		;5c95   ; la segunda fila vacia
	call fila_tejado		;5c98   ; las 4 del tejado
	call fila_tejado		;5c9b
	call fila_tejado		;5c9e
	call fila_tejado		;5ca1
	call fila_suelo		;5ca4   ; el suelo del piso de arriba...
	call fila_pared		;5ca7   ; ...y sus 3 filas
	call fila_pared		;5caa
	call fila_pared		;5cad
	call fila_suelo		;5cb0   ; el segundo piso
	call fila_pared		;5cb3
	call fila_pared		;5cb6
	call fila_pared		;5cb9
	call fila_suelo		;5cbc   ; el tercero
	call fila_pared		;5cbf
	call fila_pared		;5cc2
	call fila_pared		;5cc5
	call fila_suelo		;5cc8   ; el cuarto
	call fila_pared		;5ccb
	call fila_pared		;5cce
	call fila_pared		;5cd1
	push hl			;5cd4   ; la fila del suelo de abajo...
	call fila_suelo		;5cd5   ; ...dos veces la misma
	pop hl			;5cd8
	call fila_suelo		;5cd9
	ret			;5cdc
fila_vacia:		; 64 casillas a 0
	ld a,000h		;5cdd
	ld b,040h		;5cdf   ; 64 casillas
L_5CE1:
	ld (de),a			;5ce1
	inc de			;5ce2
	djnz L_5CE1		;5ce3
	ret			;5ce5
fila_tejado:		; Una fila del tejado: 28 bytes, cada uno 2 casillas (0xF0 + su nibble) y 8 a 0
	ld b,01ch		;5ce6
L_5CE8:
	ld a,(hl)			;5ce8   ; un byte...
	ld c,a			;5ce9
	rrca			;5cea   ; ...la mitad alta...
	rrca			;5ceb
	rrca			;5cec
	rrca			;5ced
	and 00fh		;5cee
	add a,0f0h		;5cf0   ; ...+ 0xF0: casilla del tejado
	ld (de),a			;5cf2
	inc de			;5cf3
	ld a,c			;5cf4   ; la mitad baja
	and 00fh		;5cf5
	add a,0f0h		;5cf7
	ld (de),a			;5cf9
	inc de			;5cfa
	inc hl			;5cfb   ; el siguiente
	djnz L_5CE8		;5cfc   ; 28 bytes, 56 casillas
L_5CFE:
	xor a			;5cfe   ; las 8 de detras, a 0
	ld b,008h		;5cff
L_5D01:
	ld (de),a			;5d01
	inc de			;5d02
	djnz L_5D01		;5d03
	ret			;5d05
fila_suelo:		; Una fila de suelo: 28 bytes, cada uno 2 casillas (su nibble) y 8 a 0
	ld b,01ch		;5d06
L_5D08:
	ld a,(hl)			;5d08   ; un byte...
	ld c,a			;5d09
	rrca			;5d0a   ; ...la mitad alta: casilla
	rrca			;5d0b
	rrca			;5d0c
	rrca			;5d0d
	and 00fh		;5d0e
	ld (de),a			;5d10
	inc de			;5d11
	ld a,c			;5d12   ; la mitad baja
	and 00fh		;5d13
	ld (de),a			;5d15
	inc de			;5d16
	inc hl			;5d17   ; el siguiente
	djnz L_5D08		;5d18
	jp L_5CFE		;5d1a   ; las 8 de detras
fila_pared:		; Una fila entre dos suelos: la pared 5, 54 vacias, la pared 6 y 8 a 0
	ld a,005h		;5d1d
	ld (de),a			;5d1f   ; la pared izquierda (5)
	inc de			;5d20
	xor a			;5d21
	ld b,036h		;5d22   ; 54 vacias
L_5D24:
	ld (de),a			;5d24
	inc de			;5d25
	djnz L_5D24		;5d26
	ld a,006h		;5d28   ; la pared derecha (6)
	ld (de),a			;5d2a
	inc de			;5d2b
	xor a			;5d2c
	ld b,008h		;5d2d   ; las 8 de detras
L_5D2F:
	ld (de),a			;5d2f
	inc de			;5d30
	djnz L_5D2F		;5d31
	ret			;5d33

; ----------------------------------------------------------------------
; ===== TAREA 4: LA PANTALLA (bloque 0xEF80) =====
; ----------------------------------------------------------------------
tarea4:		; En los cuadros impares: si se pide (0xE073), repinta la ventana de la mansion; y cede
	ld a,(0e073h)		;5d34
	or a			;5d37   ; se pide?
	jr z,L_5D41		;5d38
	xor a			;5d3a
	ld (0e073h),a		;5d3b   ; la peticion se borra
	call pinta_ventana		;5d3e   ; y se pinta
L_5D41:
	call cede		;5d41   ; cede
	jr tarea4		;5d44
pinta_ventana:		; La ventana de 28 x 22 casillas de la mansion (desde la fila 2) en 0x0C42, por el desplazamiento (0xE065); la primera y la ultima columna visibles en 0xE068 y 0xE067
	ld hl,(0e065h)		;5d46
	ld de,00004h		;5d49   ; + 4: redondeo
	add hl,de			;5d4c
	srl h		;5d4d   ; / 8: la columna
	rr l		;5d4f
	srl h		;5d51
	rr l		;5d53
	srl h		;5d55
	rr l		;5d57
	ld a,l			;5d59   ; 0xE068: la columna del borde izquierdo
	ld (0e068h),a		;5d5a   ; el borde izquierdo
	add a,01bh		;5d5d   ; 0xE067: la del derecho (27 mas)
	ld (0e067h),a		;5d5f   ; el derecho
	ld hl,(0e065h)		;5d62   ; la columna otra vez
	add hl,de			;5d65
	srl h		;5d66
	rr l		;5d68
	srl l		;5d6a
	srl l		;5d6c
	ld d,000h		;5d6e   ; desde la columna...
	ld e,l			;5d70
	ld hl,0e900h		;5d71   ; desde 0xE900 (la fila 2 de la mansion)
	add hl,de			;5d74   ; ...de la fila 2 del mapa
	ld de,00c42h		;5d75   ; en la pantalla desde la fila 2, columna 2
	ld b,016h		;5d78   ; 22 filas
L_5D7A:
	push hl			;5d7a
	push de			;5d7b
	push bc			;5d7c
	ld bc,0001ch		;5d7d   ; 28 casillas
	call 0005ch		;5d80   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;5d83
	pop de			;5d84
	ld hl,00020h		;5d85   ; la fila siguiente de la pantalla (32)
	add hl,de			;5d88
	ex de,hl			;5d89
	pop hl			;5d8a
	ld a,l			;5d8b   ; y del mapa (64)
	add a,040h		;5d8c
	ld l,a			;5d8e
	jr nc,L_5D92		;5d8f
	inc h			;5d91
L_5D92:
	djnz L_5D7A		;5d92
	ret			;5d94
pon_dificultad:		; La dificultad de la ronda (0xE0A4 = ronda - 1, de la 17 en adelante 0x10-0x17 en bucle): 5 gatos hasta la ronda 5, luego 6; las velocidades de los gatos, de Goro y de Mappy, y el tiempo hasta la prisa
	ld a,(0e044h)		;5d95
	dec a			;5d98   ; ronda - 1
	cp 010h		;5d99   ; hasta la 16...
	jr c,L_5DA1		;5d9b
	and 007h		;5d9d   ; ...y luego 16-23 en bucle
	add a,010h		;5d9f
L_5DA1:
	ld (0e0a4h),a		;5da1   ; 0xE0A4: la dificultad
	ld a,(0e0a4h)		;5da4
	cp 005h		;5da7   ; hasta la ronda 5...
	jr nc,L_5DAF		;5da9
	ld a,005h		;5dab   ; ...5 gatos (3 en juego)
	jr L_5DB1		;5dad
L_5DAF:
	ld a,006h		;5daf   ; luego 6 (4 en juego)
L_5DB1:
	ld (0e052h),a		;5db1   ; 0xE052
	ld hl,00200h		;5db4   ; Mappy: 0x200 andando, 0x280 en vertical
	ld (0e71eh),hl		;5db7   ; Mappy, en horizontal
	ld hl,00280h		;5dba
	ld (0e71ch),hl		;5dbd   ; en vertical
	ld a,(0e0a4h)		;5dc0   ; la velocidad de los gatos, de la tabla 0x5E2C; en vertical, 0x80 mas
	add a,a			;5dc3   ; x 2
	ld hl,05e2ch		;5dc4   ; en la tabla de velocidades
	add a,l			;5dc7
	ld l,a			;5dc8
	jr nc,L_5DCC		;5dc9
	inc h			;5dcb
L_5DCC:
	ld e,(hl)			;5dcc   ; la de los gatos
	inc hl			;5dcd
	ld d,(hl)			;5dce
	ld hl,00080h		;5dcf   ; en vertical, 0x80 mas
	add hl,de			;5dd2
	push de			;5dd3
	ld ix,0e760h		;5dd4   ; los gatos
	ld a,(0e052h)		;5dd8
	ld b,a			;5ddb
L_5DDC:
	push bc			;5ddc
	ld (ix+01eh),e		;5ddd   ; horizontal
	ld (ix+01fh),d		;5de0
	ld (ix+01ch),l		;5de3   ; vertical
	ld (ix+01dh),h		;5de6
	ld bc,00020h		;5de9   ; el siguiente
	add ix,bc		;5dec
	ld a,0fch		;5dee   ; cada gato, 4 menos que el anterior
	add a,e			;5df0   ; 4 menos en horizontal...
	ld e,a			;5df1
	jr c,L_5DF5		;5df2
	dec d			;5df4
L_5DF5:
	ld a,0fch		;5df5
	add a,l			;5df7   ; ...y en vertical
	ld l,a			;5df8
	jr c,L_5DFC		;5df9
	dec h			;5dfb
L_5DFC:
	pop bc			;5dfc
	djnz L_5DDC		;5dfd
	pop de			;5dff
	ld hl,00040h		;5e00   ; Goro y el de 0xE740: 0x40 mas, y 0xC0 mas en vertical
	add hl,de			;5e03   ; 0x40 mas
	ld (0e73eh),hl		;5e04   ; Goro...
	ld (0e75eh),hl		;5e07   ; ...y la cara, en horizontal
	ld hl,000c0h		;5e0a
	add hl,de			;5e0d   ; 0xC0 mas
	ld (0e73ch),hl		;5e0e   ; en vertical
	ld (0e75ch),hl		;5e11
	xor a			;5e14   ; 0xE03F = 0: sin prisa
	ld (0e03fh),a		;5e15   ; sin prisa
pon_tiempo:		; El tiempo hasta la prisa (0xE03D), de la tabla 0x5E5C
	ld a,(0e0a4h)		;5e18
	add a,a			;5e1b   ; x 2
	ld hl,05e5ch		;5e1c   ; en la tabla de tiempos
	add a,l			;5e1f
	ld l,a			;5e20
	jr nc,L_5E24		;5e21
	inc h			;5e23
L_5E24:
	ld a,(hl)			;5e24
	inc hl			;5e25
	ld h,(hl)			;5e26
	ld l,a			;5e27
	ld (0e03dh),hl		;5e28   ; 0xE03D
	ret			;5e2b

; ----------------------------------------------------------------------
; DATOS gatos_velocidad: La velocidad de los gatos por ronda (8.8): de 0x180
;   en la ronda 1 a 0x228
;   0x5e2c..0x5e5c  (48 bytes)
DATA_gatos_velocidad:
	defb 080h,001h,090h,001h,0a0h,001h,0b0h,001h,0c0h,001h,0d0h,001h,0e0h,001h,0f0h,001h	; 5e2c  ................
	defb 000h,002h,008h,002h,010h,002h,018h,002h,000h,002h,008h,002h,010h,002h,018h,002h	; 5e3c  ................
	defb 010h,002h,018h,002h,020h,002h,028h,002h,010h,002h,018h,002h,020h,002h,028h,002h	; 5e4c  .... .(..... .(.

; ----------------------------------------------------------------------
; DATOS prisa_tiempo: El tiempo de cada ronda hasta la prisa, en turnos de la
;   partida (2 cuadros): de 0x546 (45 s) en la 1 a 0x1C2
;   0x5e5c..0x5e8c  (48 bytes)
DATA_prisa_tiempo:
	defb 046h,005h,0b0h,004h,074h,004h,01ah,004h,0deh,003h,084h,003h,048h,003h,0eeh,002h	; 5e5c  F...t.......H...
	defb 0d0h,002h,0b2h,002h,094h,002h,076h,002h,058h,002h,03ah,002h,01ch,002h,0feh,001h	; 5e6c  ......v.X.:.....
	defb 01ch,002h,0feh,001h,0e0h,001h,0c2h,001h,01ch,002h,0feh,001h,0e0h,001h,0c2h,001h	; 5e7c  ................

; ======================================================================
; CODIGO 0x5e8c..0x5f22  (150 bytes)
; ======================================================================


cuenta_tiempo:		; El tiempo de la ronda: a 0x30 del final, el aviso (0xF001-0xF003); a cero, la prisa
	ld hl,(0e03dh)		;5e8c
	ld a,h			;5e8f   ; se acabo ya (0)?
	or l			;5e90
	ret z			;5e91
	dec hl			;5e92   ; un turno menos
	ld (0e03dh),hl		;5e93
	ld a,h			;5e96
	or l			;5e97
	jr z,prisa		;5e98   ; a cero: la prisa
	ld de,00030h		;5e9a   ; a 0x30 del final...
	and a			;5e9d
	sbc hl,de		;5e9e
	ret nz			;5ea0
	ld a,001h		;5ea1   ; ...el aviso: las voces 1, 2 y 3
	ld (0f001h),a		;5ea3
	ld (0f002h),a		;5ea6
	ld (0f003h),a		;5ea9
	ret			;5eac
prisa:		; Se acaba el tiempo: la primera vez, fuera la musica, salen los 2 gatos de reserva y todos van 0x60 mas deprisa, y otro plazo; la segunda, sale el gato verde (0xE740)
	ld a,(0e03fh)		;5ead
	or a			;5eb0   ; ya hubo prisa: la cara
	jp nz,gato_verde		;5eb1
	xor a			;5eb4   ; la musica normal...
	ld (0f008h),a		;5eb5
	ld (0f108h),a		;5eb8   ; ...callada
	ld (0f009h),a		;5ebb
	ld (0f109h),a		;5ebe
	ld hl,0e03fh		;5ec1   ; 0xE03F: prisa
	inc (hl)			;5ec4
	ld hl,0e760h		;5ec5   ; los 2 ultimos gatos de 0xE760, activos
	ld de,00020h		;5ec8   ; los gatos...
	ld a,(0e052h)		;5ecb   ; ...menos los 2 de reserva...
	sub 002h		;5ece
	ld b,a			;5ed0
L_5ED1:
	add hl,de			;5ed1   ; ...saltados
	djnz L_5ED1		;5ed2
	ld a,001h		;5ed4   ; el primero de reserva, activo
	ld (hl),a			;5ed6
	add hl,de			;5ed7   ; el segundo
	ld (hl),a			;5ed8
	ld hl,(0e73eh)		;5ed9   ; Goro y el de 0xE740, mas deprisa
	ld de,00060h		;5edc   ; Goro y la cara: +0x60...
	add hl,de			;5edf
	ld (0e73eh),hl		;5ee0
	ld (0e75eh),hl		;5ee3
	ld hl,(0e73ch)		;5ee6   ; ...y en vertical
	add hl,de			;5ee9
	ld (0e73ch),hl		;5eea
	ld (0e75ch),hl		;5eed
	ld ix,0e760h		;5ef0   ; y los gatos
	ld a,(0e052h)		;5ef4   ; todos los gatos
	ld b,a			;5ef7
L_5EF8:
	ld e,(ix+01eh)		;5ef8   ; su velocidad +0x60
	ld d,(ix+01fh)		;5efb
	ld hl,00060h		;5efe
	add hl,de			;5f01
	ld (ix+01eh),l		;5f02
	ld (ix+01fh),h		;5f05
	ld hl,000e0h		;5f08   ; en vertical, la horizontal + 0xE0
	add hl,de			;5f0b
	ld (ix+01ch),l		;5f0c
	ld (ix+01dh),h		;5f0f
	ld de,00020h		;5f12   ; el siguiente
	add ix,de		;5f15
	djnz L_5EF8		;5f17
	jp pon_tiempo		;5f19   ; y un plazo nuevo
gato_verde:		; La segunda prisa: 0xE740 activo
	ld a,001h		;5f1c
	ld (0e740h),a		;5f1e   ; la cara, activa
	ret			;5f21

; ----------------------------------------------------------------------
; DATOS relleno: 222 bytes a 0xFF que no usa nadie
;   0x5f22..0x6000  (222 bytes)
DATA_relleno:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f32  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f42  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f52  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f62  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5f92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fa2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fb2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fc2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fd2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5fe2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5ff2  ..............

; ======================================================================
; CODIGO 0x6000..0x61c1  (449 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS CAMPANAS (0xE820, 0xE840) =====
; ----------------------------------------------------------------------
pon_campanas:		; En las rondas 5-6 (y cada 8 mas), dos campanas en el tejado (X 0x10 y 0x1A0), las que no se hayan usado (0xE04F); en las demas, ninguna
	ld a,(0e044h)		;6000
	dec a			;6003   ; ronda - 1: bits 1-2
	and 006h		;6004
	cp 004h		;6006   ; 4: rondas 5-6, 13-14...
	jr nz,sin_campanas		;6008
	ld a,(0e04fh)		;600a   ; las que quedan
	ld c,a			;600d
	ld ix,0e820h		;600e   ; la primera
	rr c		;6012   ; bit 0
	jr c,L_601C		;6014
	ld (ix+000h),000h		;6016   ; gastada: apagada
	jr L_6027		;601a
L_601C:
	call pon_campana		;601c   ; en el tejado...
	ld (ix+007h),010h		;601f   ; ...a la izquierda (X 0x10)
	ld (ix+008h),000h		;6023
L_6027:
	ld ix,0e840h		;6027   ; la segunda
	rr c		;602b   ; bit 1
	jr c,L_6034		;602d
	ld (ix+000h),000h		;602f   ; gastada: apagada
	ret			;6033
L_6034:
	call pon_campana		;6034   ; en el tejado...
	ld (ix+007h),0a0h		;6037   ; ...a la derecha (X 0x1A0)
	ld (ix+008h),001h		;603b
	ret			;603f
sin_campanas:		; Las dos apagadas
	xor a			;6040
	ld (0e820h),a		;6041   ; apagadas
	ld (0e840h),a		;6044
	ld a,0c0h		;6047   ; y fuera de la pantalla (Y 0xC0)
	ld (0e825h),a		;6049
	ld (0e845h),a		;604c
	ret			;604f
pon_campana:		; Una campana: forma 0x7C, color 0x0B (amarillo), Y = 0x20, quieta
	ld (ix+000h),001h		;6050
	ld (ix+001h),07ch		;6054   ; la forma
	ld (ix+002h),00bh		;6058   ; el color: amarillo
	ld (ix+003h),000h		;605c   ; quieta
	ld (ix+005h),020h		;6060   ; Y = 0x20: en el tejado
	ret			;6064
mueve_campanas:		; Las dos campanas en un turno
	ld ix,0e820h		;6065
	call mueve_campana		;6069   ; la primera
	ld ix,0e840h		;606c
	call mueve_campana		;6070   ; la segunda
	ret			;6073
mueve_campana:		; Si Mappy la toca, cae 3 pixeles por turno; los gatos que esten en una cama (0x0E/0x12) debajo se quedan aturdidos (estado 0x34): Goro da 1000 puntos y un gato 300; abajo, desaparece
	ld a,(ix+000h)		;6074
	or a			;6077   ; activa?
	ret z			;6078
	ld a,(ix+003h)		;6079   ; cayendo ya?
	or a			;607c
	jr nz,L_60A7		;607d
	ld a,(0e705h)		;607f   ; Mappy a menos de 9 en Y...
	sub (ix+005h)		;6082
	jr nc,L_6089		;6085
	neg		;6087
L_6089:
	cp 009h		;6089
	ret nc			;608b
	ld hl,(0e707h)		;608c   ; ...y en X?
	ld e,(ix+007h)		;608f
	ld d,(ix+008h)		;6092
	and a			;6095
	sbc hl,de		;6096
	ld de,00004h		;6098
	add hl,de			;609b
	ld a,h			;609c
	or a			;609d
	ret nz			;609e
	ld a,l			;609f
	cp 009h		;60a0
	ret nc			;60a2
	ld (ix+003h),001h		;60a3   ; tocada: a caer
L_60A7:
	ld a,(ix+005h)		;60a7   ; cae 3 pixeles
	add a,003h		;60aa
	ld (ix+005h),a		;60ac
	cp 0c0h		;60af   ; al suelo (0xC0): fuera
	jr nc,campana_fuera		;60b1
	ld iy,0e720h		;60b3   ; los objetos desde Goro...
	ld a,(0e051h)		;60b7   ; ...los 8: Goro, la cara y los 6 gatos
	sub 003h		;60ba
	ld b,a			;60bc
L_60BD:
	ld a,(iy+003h)		;60bd   ; subiendo en una cama...
	cp 012h		;60c0
	jr z,L_60C8		;60c2
	cp 00eh		;60c4   ; ...o cayendo?
	jr nz,L_6117		;60c6
L_60C8:
	ld a,(iy+005h)		;60c8   ; a menos de 9 en Y...
	sub (ix+005h)		;60cb
	jr nc,L_60D2		;60ce
	neg		;60d0
L_60D2:
	cp 009h		;60d2
	jr nc,L_6117		;60d4
	ld l,(iy+007h)		;60d6   ; ...y a menos de 0x0F en X (+8: 0x17)
	ld h,(iy+008h)		;60d9
	ld e,(ix+007h)		;60dc
	ld d,(ix+008h)		;60df
	and a			;60e2
	sbc hl,de		;60e3
	ld de,00008h		;60e5
	add hl,de			;60e8
	ld a,h			;60e9
	jr nz,L_6117		;60ea
	ld a,l			;60ec
	cp 017h		;60ed
	jr nc,L_6117		;60ef
	ld a,(iy+003h)		;60f1   ; el estado, guardado
	ld (iy+013h),a		;60f4
	ld (iy+003h),034h		;60f7   ; el gato, al estado 0x34 (aturdido y luego cae)
	push bc			;60fb   ; a 0x34: quieto y luego cae
	push iy		;60fc   ; el objeto...
	pop hl			;60fe
	ld de,0e720h		;60ff   ; ...es Goro?
	ld a,l			;6102
	cp e			;6103
	jr nz,L_6110		;6104
	ld a,h			;6106
	cp d			;6107
	jr nz,L_6110		;6108
	ld hl,00100h		;610a   ; Goro: 1000
	jp L_6113		;610d   ; 1000
L_6110:
	ld hl,00030h		;6110   ; un gato: 300
L_6113:
	call suma_puntos		;6113   ; los puntos
	pop hl			;6116
L_6117:
	ld de,00020h		;6117   ; el siguiente
	add iy,de		;611a
	djnz L_60BD		;611c
	ret			;611e
campana_fuera:		; En el suelo: apagada
	ld (ix+005h),0bfh		;611f
	ld (ix+003h),000h		;6123   ; quieta...
	ld (ix+000h),000h		;6127   ; ...y apagada
	ret			;612b
guarda_campanas:		; Las campanas que quedan, en 0xE04F (para la vida siguiente)
	ld c,000h		;612c
	ld a,(0e820h)		;612e   ; la primera sigue activa: bit 0
	rr a		;6131
	jr nc,L_6137		;6133
	set 0,c		;6135
L_6137:
	ld a,(0e840h)		;6137   ; la segunda: bit 1
	rr a		;613a
	jr nc,L_6140		;613c
	set 1,c		;613e
L_6140:
	ld a,c			;6140
	ld (0e04fh),a		;6141   ; 0xE04F
	ret			;6144

; ----------------------------------------------------------------------
; ===== LAS TRAMPILLAS (0xE520, 0xE530) =====
; ----------------------------------------------------------------------
pon_trampillas:		; En las rondas 7-8 (y cada 8 mas), las dos trampillas que queden (0xE050): casillas 8 (la primera) y 9 (la segunda) en el suelo, en los sitios de 0x61C1 (segun la ronda sea par o impar)
	ld a,(0e044h)		;6145
	dec a			;6148   ; ronda - 1: bits 1-2
	and 006h		;6149
	cp 006h		;614b   ; 6: rondas 7-8, 15-16...
	jr z,L_6157		;614d
	xor a			;614f   ; en las demas, ninguna
	ld (0e520h),a		;6150
	ld (0e530h),a		;6153
	ret			;6156
L_6157:
	ld a,(0e050h)		;6157   ; las que quedan
	ld c,a			;615a
	ld ix,0e520h		;615b   ; la primera
	ld iy,061c1h		;615f
	rr c		;6163   ; bit 0
	jr c,L_616E		;6165
	ld (ix+000h),000h		;6167   ; gastada
	jp L_6177		;616b
L_616E:
	push bc			;616e
	xor a			;616f   ; 0xE074 = 0: la casilla 8
	ld (0e074h),a		;6170
	call pon_trampilla		;6173
	pop bc			;6176
L_6177:
	ld ix,0e530h		;6177   ; la segunda
	ld iy,061c5h		;617b
	rr c		;617f   ; bit 1
	jr c,L_6188		;6181
	ld (ix+000h),000h		;6183   ; gastada
	ret			;6187
L_6188:
	ld a,001h		;6188   ; 0xE074 = 1: la casilla 9
	ld (0e074h),a		;618a
	call pon_trampilla		;618d
	ret			;6190
pon_trampilla:		; Una: activa y sus dos casillas en el mapa
	ld (ix+000h),001h		;6191
	ld (ix+001h),000h		;6195   ; sin pisar
	ld (ix+002h),000h		;6199   ; cerrada
	ld a,(0e044h)		;619d   ; ronda par o impar
	rra			;61a0
	jr c,L_61A8		;61a1
	ld de,00002h		;61a3   ; par: la segunda casilla de la tabla
	add iy,de		;61a6
L_61A8:
	ld l,(iy+000h)		;61a8   ; la casilla
	ld h,(iy+001h)		;61ab
	ld (ix+003h),l		;61ae   ; guardada en +3/+4
	ld (ix+004h),h		;61b1
	ld c,008h		;61b4   ; la casilla 8...
	ld a,(0e074h)		;61b6
	or a			;61b9
	jr z,L_61BD		;61ba
	inc c			;61bc   ; ...o la 9
L_61BD:
	ld (hl),c			;61bd   ; las dos casillas de la trampilla
	inc l			;61be
	ld (hl),c			;61bf
	ret			;61c0

; ----------------------------------------------------------------------
; DATOS trampillas_sitios: Las casillas de las trampillas en el mapa: la
;   primera en 0xED06 (rondas impares) o 0xEC10 (pares); la segunda en 0xEB26
;   o 0xEC2E
;   0x61c1..0x61c9  (8 bytes)
DATA_trampillas_sitios:
	defb 006h,0edh,010h,0ech,026h,0ebh,02eh,0ech	; 61c1  ....&...

; ======================================================================
; CODIGO 0x61c9..0x62a9  (224 bytes)
; ======================================================================


mueve_trampillas:		; Las dos trampillas
	ld ix,0e520h		;61c9
	call mueve_trampilla		;61cd   ; la primera
	ld ix,0e530h		;61d0
	call mueve_trampilla		;61d4   ; la segunda
	ret			;61d7
mueve_trampilla:		; Pisada por Mappy (+1), cuenta 0x0C turnos y se abre (casillas 0x0A) 0x80 turnos; luego queda suelo normal (2) y se apaga
	ld a,(ix+000h)		;61d8
	or a			;61db   ; activa?
	ret z			;61dc
	ld a,(ix+002h)		;61dd   ; contando ya?
	or a			;61e0
	jr nz,L_61F4		;61e1
	ld a,(ix+001h)		;61e3   ; pisada?
	or a			;61e6
	ret z			;61e7
	ld (ix+001h),000h		;61e8   ; la marca a cero
	ld (ix+002h),001h		;61ec   ; a contar...
	ld (ix+005h),08ch		;61f0   ; ...desde 0x8C
L_61F4:
	dec (ix+005h)		;61f4   ; un turno menos
	ld a,(ix+005h)		;61f7
	or a			;61fa
	jr z,L_620E		;61fb   ; a 0: se cierra
	cp 080h		;61fd   ; a 0x80: se abre
	jr z,L_6202		;61ff
	ret			;6201
L_6202:
	ld l,(ix+003h)		;6202   ; a 0x80: abierta
	ld h,(ix+004h)		;6205   ; la casilla
	ld a,00ah		;6208   ; 0x0A: abierta
	ld (hl),a			;620a
	inc l			;620b
	ld (hl),a			;620c
	ret			;620d
L_620E:
	ld l,(ix+003h)		;620e   ; a 0: suelo
	ld h,(ix+004h)		;6211   ; la casilla
	ld a,002h		;6214   ; 2: suelo normal
	ld (hl),a			;6216
	inc l			;6217
	ld (hl),a			;6218
	ld (ix+000h),000h		;6219   ; apagada
	ld (ix+002h),000h		;621d
	ret			;6221
guarda_trampillas:		; Las trampillas que quedan, en 0xE050
	ld c,000h		;6222
	ld a,(0e520h)		;6224   ; la primera: bit 0
	or a			;6227
	jr z,L_622C		;6228
	set 0,c		;622a
L_622C:
	ld a,(0e530h)		;622c   ; la segunda: bit 1
	or a			;622f
	jr z,L_6234		;6230
	set 1,c		;6232
L_6234:
	ld a,c			;6234
	ld (0e050h),a		;6235   ; 0xE050
	ret			;6238

; ----------------------------------------------------------------------
; ===== LOS GRAFICOS =====
; ----------------------------------------------------------------------
pon_letras_titulo:		; Las letras de la presentacion (tabla de patrones 0x2800): el blanco, A-Z y "!" en 0x2808 (patrones 0x01-0x1B), otro blanco, HI-SCORE (0x28-0x2F) montado con las letras, las cifras y letras (0x30-0x5A), el logotipo (0x60-0x9E) y la marca namcot (0xA0-0xA7)
	ld hl,06690h		;6239   ; el patron 0x00, en blanco
	ld de,02800h		;623c   ; el patron 0x00 de la presentacion
	ld bc,00008h		;623f   ; 8 bytes
	call 0005ch		;6242   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,06760h		;6245   ; las letras (desde la A)...
	ld de,02808h		;6248   ; ...en el patron 0x01...
	ld bc,000d8h		;624b   ; ...27 letras
	call 0005ch		;624e   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06690h		;6251   ; el 0x20 (el espacio)
	ld de,02900h		;6254   ; el patron 0x20
	ld bc,00008h		;6257
	call 0005ch		;625a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld ix,062a9h		;625d   ; las 8 letras de HI-SCORE
	ld de,02940h		;6261   ; desde el patron 0x28
	ld b,008h		;6264   ; 8
hiscore_titulo:		; Los 8 patrones de HI-SCORE, letra a letra desde la tabla de punteros 0x62A9
	ld l,(ix+000h)		;6266
	ld h,(ix+001h)		;6269   ; el puntero a la letra
	push bc			;626c
	push de			;626d
	ld bc,00008h		;626e   ; 8 bytes
	call 0005ch		;6271   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,00002h		;6274   ; el puntero siguiente
	add ix,de		;6277
	pop de			;6279
	ld a,e			;627a   ; el patron siguiente (8 bytes mas)
	add a,008h		;627b
	ld e,a			;627d
	jr nc,L_6281		;627e
	inc d			;6280
L_6281:
	pop bc			;6281
	djnz hiscore_titulo		;6282   ; las 8
	ld hl,066d8h		;6284   ; cifras y letras...
	ld de,02980h		;6287   ; ...desde el patron 0x30...
	ld bc,00158h		;628a   ; ...43 patrones
	call 0005ch		;628d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06830h		;6290   ; el logotipo...
	ld de,02b00h		;6293   ; ...desde el 0x60...
	ld bc,001f8h		;6296   ; ...63 patrones
	call 0005ch		;6299   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06698h		;629c   ; la marca namcot...
	ld de,02d00h		;629f   ; ...desde el 0xA0...
	ld bc,00040h		;62a2   ; ...8 patrones
	call 0005ch		;62a5   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;62a8

; ----------------------------------------------------------------------
; DATOS hiscore_letras: Los 8 punteros a las letras de HI-SCORE dentro de las
;   de 0x66D8: H, I, -, S, C, O, R, E
;   0x62a9..0x62b9  (16 bytes)
DATA_hiscore_letras:
	defb 098h,067h,0a0h,067h,030h,067h,0f0h,067h,070h,067h,0d0h,067h,0e8h,067h,080h,067h	; 62a9  .g.g0g.gpg.g.g.g

; ======================================================================
; CODIGO 0x62b9..0x62c6  (13 bytes)
; ======================================================================


pon_colores_titulo:		; Los colores de la presentacion (0x0FC0)
	ld hl,062c6h		;62b9
	ld de,00fc0h		;62bc   ; a 0x0FC0
	ld bc,00015h		;62bf   ; 21 bytes
	call 0005ch		;62c2   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;62c5

; ----------------------------------------------------------------------
; DATOS colores_titulo: 21 colores de la presentacion, uno por cada 8
;   patrones: las letras de 0x01-0x1F en azul celeste (0x71), HI-SCORE en rojo
;   (0x91), cifras y letras en gris (0xE1), el logotipo en azul (0x51) y la
;   marca namcot en rojo (0x91)
;   0x62c6..0x62db  (21 bytes)
DATA_colores_titulo:
	defb 071h,071h,071h,071h,0e1h,091h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,051h,051h,051h,051h	; 62c6  qqqq........QQQQ
	defb 051h,051h,051h,051h,091h	; 62d6

; ======================================================================
; CODIGO 0x62db..0x63d0  (245 bytes)
; ======================================================================


pon_patrones:		; Los patrones del juego (0x2000): suelos y paredes, las trampillas, los muebles de las puertas, los objetos robados, las camas en sus cuatro colores, la cama rota, la onda, el tejado, el espacio, HI-SCORE y las letras
	ld hl,063f0h		;62db   ; 0x00-0x06: el vacio, el suelo de abajo, el suelo, la escuadra, un blanco y las paredes
	ld de,02000h		;62de   ; a 0x2000...
	ld bc,00038h		;62e1   ; ...7 patrones
	call 0005ch		;62e4   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,06428h		;62e7   ; 0x08-0x0A: la trampilla (cerrada y abierta)
	ld de,02040h		;62ea   ; a 0x2040 (el 0x08)...
	ld bc,00018h		;62ed   ; ...3 patrones
	call 0005ch		;62f0   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06540h		;62f3   ; 0x60-0x75: las puertas
	ld de,02300h		;62f6   ; a 0x2300 (el 0x60)...
	ld bc,000b0h		;62f9   ; ...22 patrones
	call 0005ch		;62fc   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,065f0h		;62ff   ; 0x80-0x83: la primera clase de objeto
	ld de,02400h		;6302   ; a 0x2400 (el 0x80), 4 patrones
	ld bc,00020h		;6305
	call 0005ch		;6308   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06610h		;630b   ; 0x88-0x8B: la segunda
	ld de,02440h		;630e   ; a 0x2440 (el 0x88)
	ld bc,00020h		;6311
	call 0005ch		;6314   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06630h		;6317   ; 0x90-0x93: la tercera
	ld de,02480h		;631a   ; a 0x2480 (el 0x90)
	ld bc,00020h		;631d
	call 0005ch		;6320   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06650h		;6323   ; 0x98-0x9B: la cuarta
	ld de,024c0h		;6326   ; a 0x24C0 (el 0x98)
	ld bc,00020h		;6329
	call 0005ch		;632c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,064c0h		;632f   ; la cama elastica (12 patrones) cuatro veces: 0xA0, 0xB0, 0xC0 y 0xD0, que se pintan de un color cada una
	ld de,02500h		;6332   ; a 0x2500 (el 0xA0), 12 patrones
	ld bc,00060h		;6335
	call 0005ch		;6338   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,064c0h		;633b   ; la misma cama...
	ld de,02580h		;633e   ; ...en el 0xB0
	ld bc,00060h		;6341
	call 0005ch		;6344   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,064c0h		;6347   ; ...en el 0xC0
	ld de,02600h		;634a
	ld bc,00060h		;634d
	call 0005ch		;6350   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,064c0h		;6353   ; ...y en el 0xD0
	ld de,02680h		;6356
	ld bc,00060h		;6359
	call 0005ch		;635c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06520h		;635f   ; 0xE0-0xE3: la cama rota
	ld de,02700h		;6362   ; a 0x2700 (el 0xE0), 4 patrones
	ld bc,00020h		;6365
	call 0005ch		;6368   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06670h		;636b   ; 0xE8-0xEB: la onda
	ld de,02740h		;636e   ; a 0x2740 (el 0xE8), 4 patrones
	ld bc,00020h		;6371
	call 0005ch		;6374   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06440h		;6377   ; 0xF0-0xFF: el tejado
	ld de,02780h		;637a   ; a 0x2780 (el 0xF0), 16 patrones
	ld bc,00080h		;637d
	call 0005ch		;6380   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06690h		;6383   ; 0x20: el espacio
	ld de,02100h		;6386   ; el patron 0x20
	ld bc,00008h		;6389
	call 0005ch		;638c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld ix,062a9h		;638f   ; 0x28-0x2F: HI-SCORE, letra a letra
	ld de,02140h		;6393   ; HI-SCORE desde el 0x28
	ld b,008h		;6396   ; 8 letras
hiscore_juego:		; Los 8 patrones de HI-SCORE en la tabla del juego
	ld l,(ix+000h)		;6398
	ld h,(ix+001h)		;639b   ; el puntero a la letra
	push bc			;639e
	push de			;639f
	ld bc,00008h		;63a0   ; 8 bytes
	call 0005ch		;63a3   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,00002h		;63a6   ; el siguiente puntero
	add ix,de		;63a9
	pop de			;63ab
	ld a,e			;63ac   ; el patron siguiente
	add a,008h		;63ad
	ld e,a			;63af
	jr nc,L_63B3		;63b0
	inc d			;63b2
L_63B3:
	pop bc			;63b3
	djnz hiscore_juego		;63b4   ; las 8
	ld hl,066d8h		;63b6   ; 0x30-0x5A: cifras, signos y letras
	ld de,02180h		;63b9   ; desde el 0x30...
	ld bc,00158h		;63bc   ; ...43 patrones
	call 0005ch		;63bf   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;63c2
pon_colores:		; Los colores del juego (0x0F80)
	ld hl,063d0h		;63c3
	ld de,00f80h		;63c6   ; a 0x0F80
	ld bc,00020h		;63c9   ; 32 colores
	call 0005ch		;63cc   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;63cf

; ----------------------------------------------------------------------
; DATOS colores_juego: 32 colores del juego, uno por cada 8 patrones (los de
;   los objetos y el tejado los cambia la partida)
;   0x63d0..0x63f0  (32 bytes)
DATA_colores_juego:
	defb 0a1h,0e1h,051h,051h,0e1h,091h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 63d0  ..QQ............
	defb 071h,071h,071h,071h,021h,021h,051h,051h,0b1h,0b1h,091h,091h,091h,091h,021h,021h	; 63e0  qqqq!!QQ......!!

; ----------------------------------------------------------------------
; DATOS pat_suelos: Patrones 0x00-0x06: el vacio, el suelo de abajo (con
;   agujeros), el suelo, la escuadra de debajo del suelo, el 0x04 en blanco y
;   las dos paredes
;   0x63f0..0x6428  (56 bytes)
DATA_pat_suelos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0e7h,0c3h,0c3h,0e7h,0ffh,0ffh	; 63f0  ................
	defb 0ffh,0ffh,000h,0ffh,000h,000h,000h,000h,0ffh,0ffh,000h,081h,0c3h,042h,066h,03ch	; 6400  .............Bf<
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; 6410  ........????????
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 6420  ........

; ----------------------------------------------------------------------
; DATOS pat_trampilla: Patrones 0x08-0x0A: la trampilla (dos casillas, en
;   gris) y la trampilla abierta (vacia)
;   0x6428..0x6440  (24 bytes)
DATA_pat_trampilla:
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 6428  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 6438  ........

; ----------------------------------------------------------------------
; DATOS pat_tejado: Patrones 0xF0-0xFF: el tejado, sus ventanas y la puerta
;   del desvan
;   0x6440..0x64c0  (128 bytes)
DATA_pat_tejado:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,018h,018h,03ch,03ch,07eh,07eh,0ffh,0ffh	; 6440  ..........<<~~..
	defb 001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh,0ffh	; 6450  .....?..........
	defb 01fh,01fh,03fh,03fh,07fh,07fh,0ffh,0ffh,0f8h,0f8h,0fch,0fch,0feh,0feh,0ffh,0ffh	; 6460  ..??............
	defb 001h,001h,003h,003h,007h,007h,00fh,00fh,080h,080h,0c0h,0c0h,0e0h,0e0h,0f0h,0f0h	; 6470  ................
	defb 0fdh,0f1h,0e1h,0c1h,081h,081h,0ffh,0ffh,0bfh,08fh,087h,083h,081h,081h,0ffh,0ffh	; 6480  ................
	defb 001h,001h,001h,001h,001h,001h,0ffh,0ffh,080h,080h,080h,080h,080h,080h,0ffh,0ffh	; 6490  ................
	defb 0f8h,0e0h,0c0h,080h,000h,000h,000h,000h,01fh,007h,003h,001h,000h,000h,000h,000h	; 64a0  ................
	defb 018h,0ffh,0ffh,099h,099h,099h,099h,099h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 64b0  ................

; ----------------------------------------------------------------------
; DATOS pat_cama: Patrones de la cama elastica: tensa (0xA0-0xA3), hundida
;   (0xA4-0xA7) y estirada (0xA8-0xAB)
;   0x64c0..0x6520  (96 bytes)
DATA_pat_cama:
	defb 000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h	; 64c0  ................
	defb 000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h	; 64d0  ................
	defb 000h,000h,0c0h,0f0h,03eh,00fh,001h,000h,000h,000h,000h,000h,000h,0e0h,0ffh,01fh	; 64e0  ....>...........
	defb 000h,000h,000h,000h,000h,007h,0ffh,0f8h,000h,000h,007h,01fh,07ch,0f0h,080h,000h	; 64f0  ............|...
	defb 000h,01fh,0ffh,0e0h,000h,000h,000h,000h,07fh,0ffh,080h,000h,000h,000h,000h,000h	; 6500  ................
	defb 0feh,0ffh,001h,000h,000h,000h,000h,000h,000h,0f8h,0ffh,007h,000h,000h,000h,000h	; 6510  ................

; ----------------------------------------------------------------------
; DATOS pat_cama_rota: Patrones 0xE0-0xE3: la cama rota
;   0x6520..0x6540  (32 bytes)
DATA_pat_cama_rota:
	defb 000h,000h,080h,0c0h,060h,030h,018h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6520  ....`0..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,006h,00ch,018h,000h	; 6530  ................

; ----------------------------------------------------------------------
; DATOS pat_puertas: Patrones 0x60-0x75: las puertas, de canto y abiertas, y
;   las de microondas
;   0x6540..0x65f0  (176 bytes)
DATA_pat_puertas:
	defb 018h,018h,018h,01ah,01eh,01eh,01ah,018h,018h,018h,018h,058h,078h,078h,058h,018h	; 6540  ...........XxxX.
	defb 03ch,03ch,03ch,03ch,03dh,03fh,03fh,03dh,03ch,03ch,03ch,03ch,0bch,0fch,0fch,0bch	; 6550  <<<<=??=<<<<....
	defb 007h,004h,005h,005h,005h,005h,004h,007h,0e0h,020h,0a0h,0a0h,0a0h,0a0h,020h,0e0h	; 6560  ......... .... .
	defb 018h,018h,018h,018h,018h,018h,018h,018h,03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 6570  ........<<<<<<<<
	defb 0ffh,000h,0ffh,0ffh,0ffh,0ffh,000h,0ffh,0ffh,001h,0fdh,0fdh,0fdh,0fdh,001h,0ffh	; 6580  ................
	defb 0ffh,080h,0bfh,0bfh,0bfh,0bfh,080h,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,000h,0ffh	; 6590  ................
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 65a0  ................
	defb 005h,005h,005h,005h,005h,005h,005h,005h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 65b0  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 65c0  ................
	defb 040h,040h,040h,040h,040h,040h,040h,040h,002h,002h,002h,002h,002h,002h,002h,002h	; 65d0  @@@@@@@@........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 65e0  ................

; ----------------------------------------------------------------------
; DATOS pat_objeto_0: Patrones 0x80-0x83: el radiocasete
;   0x65f0..0x6610  (32 bytes)
DATA_pat_objeto_0:
	defb 000h,07fh,0ffh,0c0h,0c0h,0c0h,0d5h,0ffh,0dbh,0ffh,081h,081h,0a5h,081h,081h,0ffh	; 65f0  ................
	defb 000h,0feh,0ffh,003h,003h,003h,003h,06bh,0ffh,055h,0abh,055h,0abh,055h,0abh,0ffh	; 6600  .......k.U.U.U..

; ----------------------------------------------------------------------
; DATOS pat_objeto_1: Patrones 0x88-0x8B: el televisor
;   0x6610..0x6630  (32 bytes)
DATA_pat_objeto_1:
	defb 000h,000h,0ffh,080h,080h,083h,081h,080h,080h,080h,080h,0ffh,0ffh,099h,0ffh,040h	; 6610  ...............@
	defb 000h,000h,0ffh,02bh,035h,02bh,035h,02bh,035h,02bh,035h,0ffh,0ffh,09dh,0ffh,002h	; 6620  ...+5+5+5+5.....

; ----------------------------------------------------------------------
; DATOS pat_objeto_2: Patrones 0x90-0x93: el ordenador
;   0x6630..0x6650  (32 bytes)
DATA_pat_objeto_2:
	defb 000h,000h,07fh,040h,057h,048h,05bh,044h,040h,07fh,03fh,060h,040h,0c0h,0ffh,0ffh	; 6630  ...@WH[D@.?`@...
	defb 000h,000h,0feh,03eh,022h,02ah,0a2h,0aah,022h,0feh,0fch,066h,032h,033h,0ffh,0ffh	; 6640  ...>"*.."..f23..

; ----------------------------------------------------------------------
; DATOS pat_objeto_3: Patrones 0x98-0x9B: la caja fuerte
;   0x6650..0x6670  (32 bytes)
DATA_pat_objeto_3:
	defb 07fh,040h,040h,040h,040h,048h,05ch,048h,040h,048h,04ch,04ch,04ch,040h,040h,07fh	; 6650  .@@@@H\H@HLLL@@.
	defb 0feh,002h,002h,006h,006h,006h,002h,002h,002h,002h,002h,006h,006h,006h,002h,0feh	; 6660  ................

; ----------------------------------------------------------------------
; DATOS pat_onda: Patrones 0xE8-0xEB: la onda del microondas
;   0x6670..0x6690  (32 bytes)
DATA_pat_onda:
	defb 004h,012h,04ah,02ah,0aah,0a5h,055h,055h,055h,055h,0a5h,0aah,02ah,04ah,012h,004h	; 6670  ..J*..UUUU..*J..
	defb 020h,048h,052h,054h,055h,0a5h,0aah,0aah,0aah,0aah,0a5h,055h,054h,052h,048h,020h	; 6680   HRTU......UTRH 

; ----------------------------------------------------------------------
; DATOS pat_blanco: Un patron en blanco (el 0x00 y el 0x20 de las dos tablas)
;   0x6690..0x6698  (8 bytes)
DATA_pat_blanco:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 6690  ........

; ----------------------------------------------------------------------
; DATOS pat_namcot: Patrones 0xA0-0xA7 de la presentacion: la marca namcot
;   0x6698..0x66d8  (64 bytes)
DATA_pat_namcot:
	defb 07fh,07fh,060h,060h,060h,060h,060h,060h,087h,0c7h,0c0h,0cfh,0cfh,0cch,0cfh,0cfh	; 6698  ..``````........
	defb 0f1h,0f9h,039h,0f9h,0f9h,039h,0f9h,0f9h,0ffh,0ffh,099h,099h,099h,099h,099h,099h	; 66a8  ..9..9..........
	defb 00fh,09fh,098h,098h,098h,098h,09fh,08fh,0e3h,0e7h,006h,006h,006h,006h,0e7h,0e3h	; 66b8  ................
	defb 0f8h,0fch,00ch,00ch,00ch,00ch,0fch,0f8h,0ffh,0ffh,018h,018h,018h,018h,018h,018h	; 66c8  ................

; ----------------------------------------------------------------------
; DATOS pat_letras: Patrones 0x30-0x5A: las cifras, "00" (0x3A), "-", "x"
;   (0x3C), "=", ".", "10" (0x3F), el copyright, las letras y "!"; la
;   presentacion copia las letras tambien a 0x01-0x1B
;   0x66d8..0x6830  (344 bytes)
DATA_pat_letras:
	defb 000h,038h,04ch,0c6h,0c6h,0c6h,066h,038h,000h,018h,038h,018h,018h,018h,018h,07eh	; 66d8  .8L...f8..8....~
	defb 000h,07ch,0c6h,00eh,03ch,078h,0e0h,0feh,000h,0feh,00ch,018h,03ch,006h,0c6h,07ch	; 66e8  .|..<x......<..|
	defb 000h,01ch,03ch,06ch,0cch,0feh,00ch,00ch,000h,0fch,0c0h,0fch,006h,006h,0c6h,07ch	; 66f8  ..<l...........|
	defb 000h,03ch,060h,0c0h,0fch,0c6h,0c6h,07ch,000h,0feh,0c6h,00ch,018h,030h,030h,030h	; 6708  .<`....|.....000
	defb 000h,078h,0c4h,0e4h,078h,09eh,086h,07ch,000h,07ch,0c6h,0c6h,07eh,006h,00ch,078h	; 6718  .x..x..|.|..~..x
	defb 000h,044h,0aah,0aah,0aah,0aah,0aah,044h,000h,000h,000h,000h,07eh,000h,000h,000h	; 6728  .D.....D....~...
	defb 000h,000h,044h,028h,010h,028h,044h,000h,000h,000h,07eh,000h,000h,07eh,000h,000h	; 6738  ..D(.(D...~..~..
	defb 000h,000h,000h,000h,000h,000h,018h,018h,000h,064h,0eah,06ah,06ah,06ah,06ah,064h	; 6748  .........d.jjjjd
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch,000h,038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h	; 6758  <B....B<.8l.....
	defb 000h,0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h,03ch,066h,0c0h,0c0h,0c0h,066h,03ch	; 6768  .........<f...f<
	defb 000h,0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h,07eh,060h,060h,07ch,060h,060h,07eh	; 6778  .........~``|``~
	defb 000h,0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h,03eh,060h,0c0h,0ceh,0c6h,066h,03eh	; 6788  .........>`...f>
	defb 000h,0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h,07eh,018h,018h,018h,018h,018h,07eh	; 6798  .........~.....~
	defb 000h,018h,038h,018h,018h,018h,018h,07eh,000h,0c6h,0cch,0d8h,0f0h,0d8h,0cch,0c6h	; 67a8  ..8....~........
	defb 000h,060h,060h,060h,060h,060h,060h,07eh,000h,0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h	; 67b8  .``````~........
	defb 000h,0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h,07ch,0c6h,0c6h,0c6h,0c6h,0c4h,07ch	; 67c8  .........|.....|
	defb 000h,0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h,07ch,0c6h,00eh,03ch,078h,0e0h,0feh	; 67d8  .........|..<x..
	defb 000h,0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h,078h,0cch,0c0h,07ch,006h,0c6h,07ch	; 67e8  .........x..|..|
	defb 000h,07eh,018h,018h,018h,018h,018h,018h,000h,0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch	; 67f8  .~.............|
	defb 000h,0c6h,0c6h,0c6h,0eeh,07ch,038h,010h,000h,0c6h,0c6h,0d6h,0feh,0feh,0eeh,0c6h	; 6808  .....|8.........
	defb 000h,0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h,066h,066h,066h,03ch,018h,018h,018h	; 6818  ...|8|...fff<...
	defb 000h,01ch,01ch,038h,030h,020h,000h,040h	; 6828  ...80 .@

; ----------------------------------------------------------------------
; DATOS pat_logotipo: Patrones 0x60-0x9E de la presentacion: el logotipo MAPPY
;   0x6830..0x6a28  (504 bytes)
DATA_pat_logotipo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6830  ................
	defb 000h,000h,000h,000h,000h,000h,001h,001h,001h,003h,003h,003h,003h,007h,007h,007h	; 6840  ................
	defb 00fh,00fh,00fh,00fh,01fh,01fh,01fh,03fh,03fh,03fh,03fh,07fh,07fh,07fh,0feh,0feh	; 6850  .......????.....
	defb 040h,060h,0f0h,0f8h,0f8h,0fch,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0dfh,0dfh,08fh	; 6860  @`..............
	defb 08fh,087h,087h,003h,003h,001h,001h,000h,000h,080h,080h,0c1h,0e3h,0e3h,0f7h,0ffh	; 6870  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0fdh,0fdh,0f8h,0f8h,0f0h,0f0h,0e0h,0e0h,0c0h,0c0h,080h	; 6880  ................
	defb 001h,003h,007h,00fh,00fh,01fh,03fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6890  ......??........
	defb 0ffh,0ffh,0ffh,07fh,07fh,07fh,07fh,03fh,000h,000h,080h,080h,080h,080h,0c0h,0c0h	; 68a0  .......?........
	defb 0c0h,0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,0f8h,0f8h,0f8h,0f8h,0fch,0fch,0fch,0feh	; 68b0  ................
	defb 0feh,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,003h,007h,007h,00fh,00fh,01fh	; 68c0  ................
	defb 03fh,03fh,07fh,07fh,0ffh,0feh,0feh,0fch,000h,000h,000h,000h,001h,001h,003h,007h	; 68d0  ??..............
	defb 007h,00fh,01fh,01fh,03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0f7h,0f7h,0e3h,0ffh	; 68e0  ....?...........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,040h,060h,0f0h,0f0h,0f8h,0fch,0fch	; 68f0  .........@`.....
	defb 0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,03fh,01fh,01fh,00fh	; 6900  ............?...
	defb 000h,000h,000h,080h,080h,0c0h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h,0fch,0feh,0feh,0ffh	; 6910  ................
	defb 000h,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; 6920  .???????????????
	defb 03fh,0bfh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6930  ?...............
	defb 000h,0feh,0ffh,0ffh,0ffh,0ffh,08fh,083h,080h,080h,080h,080h,080h,080h,080h,080h	; 6940  ................
	defb 080h,080h,080h,083h,08fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,000h,000h,000h,000h	; 6950  ................
	defb 000h,001h,081h,0e1h,0f1h,0f9h,0fdh,0fdh,0ffh,07fh,07fh,03fh,03fh,03fh,03fh,03fh	; 6960  ...........?????
	defb 07fh,07fh,0ffh,0ffh,0ffh,0fdh,0fdh,0f9h,0f1h,0e1h,081h,001h,001h,001h,001h,001h	; 6970  ................
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 6980  ................
	defb 0fch,0fch,0fch,0fch,0fch,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0fch,0fch,0fch,0fch	; 6990  ................
	defb 000h,0f3h,0f9h,0feh,0ffh,0ffh,07fh,01fh,007h,003h,003h,001h,001h,001h,001h,001h	; 69a0  ................
	defb 003h,003h,007h,01fh,07fh,0ffh,0ffh,0ffh,0ffh,0fch,0f0h,000h,000h,000h,000h,000h	; 69b0  ................
	defb 000h,0ffh,0ffh,0ffh,07fh,0bfh,0dfh,0dfh,0efh,0e7h,0f7h,0f3h,0f3h,0f1h,0f0h,0f0h	; 69c0  ................
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,080h,080h,07fh,03fh,03fh,01fh,00fh,00fh,007h,003h	; 69d0  .........??.....
	defb 007h,00fh,00fh,01fh,03fh,07fh,07fh,0ffh,000h,080h,0c0h,0e0h,0e0h,0f0h,0f8h,0fch	; 69e0  ....?...........
	defb 0fch,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0f8h	; 69f0  ................
	defb 0f0h,0e0h,0e0h,0c0h,080h,080h,000h,000h,000h,003h,007h,00fh,00fh,01fh,03fh,07fh	; 6a00  ..............?.
	defb 07fh,0ffh,0feh,0fch,0fch,0f8h,0f0h,0e0h,0c0h,0c0h,080h,000h,000h,000h,000h,000h	; 6a10  ................
	defb 000h,0f8h,0f8h,0f0h,0e0h,0e0h,0c0h,080h	; 6a20  ........

; ======================================================================
; CODIGO 0x6a28..0x6ad8  (176 bytes)
; ======================================================================


pon_sprites:		; Los patrones de los sprites (0x1000): Mappy, Goro y los gatos tal cual (mirando a la derecha) y en espejo (a la izquierda), la cara verde y la campana
	ld hl,06ad8h		;6a28   ; Mappy: 6 sprites (0x00-0x14)
	ld de,01000h		;6a2b   ; al patron de sprite 0
	ld bc,000c0h		;6a2e   ; 6 sprites
	call 0005ch		;6a31   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,06ad8h		;6a34   ; y los 3 primeros en espejo (0x18-0x20): hacia la izquierda
	ld de,010c0h		;6a37   ; al 0x18
	ld bc,00060h		;6a3a   ; 3 sprites
	call sprites_espejo		;6a3d
	ld hl,06b98h		;6a40   ; Goro: 7 (0x24-0x3C)
	ld de,01120h		;6a43   ; al 0x24
	ld bc,000e0h		;6a46   ; 7 sprites
	call 0005ch		;6a49   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06b98h		;6a4c   ; y 4 en espejo (0x40-0x4C)
	ld de,01200h		;6a4f   ; al 0x40
	ld bc,00080h		;6a52   ; 4 sprites
	call sprites_espejo		;6a55
	ld hl,06c78h		;6a58   ; los gatos: 6 (0x50-0x64)
	ld de,01280h		;6a5b   ; al 0x50
	ld bc,000c0h		;6a5e   ; 6 sprites
	call 0005ch		;6a61   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06c78h		;6a64   ; y 3 en espejo (0x6C-0x74)
	ld de,01360h		;6a67   ; al 0x6C
	ld bc,00060h		;6a6a   ; 3 sprites
	call sprites_espejo		;6a6d
	ld hl,06d58h		;6a70   ; la cara verde (0x78)
	ld de,013c0h		;6a73   ; al 0x78
	ld bc,00020h		;6a76   ; 1 sprite
	call 0005ch		;6a79   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,06d78h		;6a7c   ; la campana (0x7C)
	ld de,013e0h		;6a7f   ; al 0x7C
	ld bc,00020h		;6a82   ; 1 sprite
	call 0005ch		;6a85   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;6a88
sprites_espejo:		; BC / 32 sprites de HL en espejo a la VRAM en DE: cada mitad de 16 columnas da la vuelta y cambia de lado
	sla c		;6a89   ; BC x 8: B = cuantos sprites de 32 bytes
	rl b		;6a8b   ; (BC x 8 en total)
	sla c		;6a8d
	rl b		;6a8f
	sla c		;6a91
	rl b		;6a93
L_6A95:
	push bc			;6a95   ; cada sprite:
	push de			;6a96
	ld de,00010h		;6a97   ; la mitad derecha da la vuelta y va a la izquierda (0xE074)...
	add hl,de			;6a9a   ; la mitad derecha (+0x10)...
	ld de,0e074h		;6a9b   ; ...al reves, al principio del bufer
	call espejo_16		;6a9e
	ld de,0ffe0h		;6aa1   ; ...y la izquierda a la derecha (0xE084)
	add hl,de			;6aa4   ; la izquierda (-0x20 + 0x10 = la de este sprite)...
	ld de,0e084h		;6aa5   ; ...al reves, a la segunda mitad del bufer
	call espejo_16		;6aa8
	ld de,00010h		;6aab   ; el sprite siguiente
	add hl,de			;6aae
	pop de			;6aaf
	push hl			;6ab0
	push de			;6ab1
	ld hl,0e074h		;6ab2   ; el bufer...
	ld bc,00020h		;6ab5   ; ...32 bytes...
	call 0005ch		;6ab8   ; BIOS LDIRVM - Block transfers to VRAM from memory | ...a la VRAM
	pop hl			;6abb
	ld de,00020h		;6abc   ; la VRAM, 32 bytes mas alla
	add hl,de			;6abf
	ex de,hl			;6ac0
	pop hl			;6ac1
	pop bc			;6ac2
	djnz L_6A95		;6ac3   ; los B sprites
	ret			;6ac5
espejo_16:		; 16 bytes con los bits al reves (de HL a DE)
	ld b,010h		;6ac6
L_6AC8:
	push bc			;6ac8   ; 16 bytes
	ld b,008h		;6ac9   ; 8 bits
	ld c,(hl)			;6acb   ; el byte...
L_6ACC:
	sla c		;6acc   ; ...sale por la izquierda...
	rra			;6ace   ; ...y entra por la izquierda en A: al reves
	djnz L_6ACC		;6acf
	ld (de),a			;6ad1   ; guardado
	pop bc			;6ad2
	inc hl			;6ad3   ; el siguiente
	inc e			;6ad4
	djnz L_6AC8		;6ad5
	ret			;6ad7

; ----------------------------------------------------------------------
; DATOS spr_mappy: Mappy, 6 sprites de 16x16: andando (2), saltando, en el
;   aire (2) y atrapado
;   0x6ad8..0x6b98  (192 bytes)
DATA_spr_mappy:
	defb 030h,07bh,0ffh,0ffh,0ffh,0fch,07dh,03fh,01fh,01fh,03fh,066h,06fh,007h,007h,007h	; 6ad8  0{....}?..?fo...
	defb 030h,078h,0fch,0fch,0fch,098h,0b2h,0e2h,0f6h,0feh,0feh,0c0h,0e0h,0c0h,080h,0c0h	; 6ae8  0x..............
	defb 030h,07bh,0ffh,0ffh,0ffh,0fch,07dh,03fh,0ffh,0ffh,00fh,036h,07fh,07fh,078h,038h	; 6af8  0{....}?...6..x8
	defb 030h,078h,0fch,0fch,0fch,098h,0b0h,0e1h,0f2h,0fch,0f8h,0dch,0fch,0fch,018h,000h	; 6b08  0x..............
	defb 030h,07bh,0ffh,0ffh,0ffh,0fch,07dh,0ffh,0ffh,07fh,00fh,016h,07fh,0f8h,0e0h,0c0h	; 6b18  0{....}.........
	defb 030h,078h,0fch,0fch,0fdh,09ah,0b4h,0fch,0fch,0f8h,0fch,0dch,0fch,078h,018h,000h	; 6b28  0x...........x..
	defb 018h,03dh,07fh,07fh,07fh,039h,01bh,00fh,07fh,07fh,00fh,006h,01fh,01eh,01ch,00ch	; 6b38  .=...9..........
	defb 018h,0bch,0feh,0feh,0feh,03ch,0b8h,0f8h,0feh,0feh,0f0h,0d0h,0f8h,078h,038h,030h	; 6b48  .....<.......x80
	defb 018h,03dh,07fh,07fh,07fh,039h,01bh,00fh,00fh,00fh,03fh,076h,05fh,01eh,01ch,00ch	; 6b58  .=...9....?v_...
	defb 018h,0bch,0feh,0feh,0feh,03ch,0b8h,0f8h,0f0h,0f0h,0fch,0deh,0fah,078h,038h,030h	; 6b68  .....<.......x80
	defb 000h,001h,03bh,07bh,07fh,03fh,03fh,02fh,03fh,07fh,07fh,03fh,00fh,000h,000h,000h	; 6b78  ..;{.??/?..?....
	defb 010h,0e0h,0fch,0feh,0ffh,09fh,0deh,0fch,0deh,09eh,0fch,0feh,0ffh,0ffh,03eh,01ch	; 6b88  ..............>.

; ----------------------------------------------------------------------
; DATOS spr_goro: Goro, 7 sprites
;   0x6b98..0x6c78  (224 bytes)
DATA_spr_goro:
	defb 002h,007h,00fh,00fh,01eh,01fh,03fh,01fh,00fh,01eh,03eh,06fh,00fh,01fh,01fh,00eh	; 6b98  ......?...>o....
	defb 020h,070h,0f8h,0f8h,04ch,0fch,0feh,0fch,0f8h,00fh,00eh,018h,0b8h,0f8h,0f0h,070h	; 6ba8   p..L..........p
	defb 002h,007h,00fh,00fh,01eh,01fh,03fh,01fh,00fh,07eh,03eh,00fh,00fh,00fh,007h,007h	; 6bb8  ......?..~>.....
	defb 020h,070h,0f8h,0f8h,04ch,0fch,0feh,0fch,0f8h,00fh,00eh,018h,0b8h,0f8h,0f0h,070h	; 6bc8   p..L..........p
	defb 002h,007h,00fh,00fh,01eh,01fh,03fh,01fh,07fh,03eh,01eh,00fh,00fh,00bh,00fh,000h	; 6bd8  ......?..>......
	defb 020h,070h,0f8h,0f8h,04ch,0fch,0feh,0fch,0f8h,00ch,00eh,01bh,0b8h,0f8h,0f0h,0e0h	; 6be8   p..L...........
	defb 002h,007h,00fh,00fh,01eh,09fh,0ffh,0ffh,07eh,03eh,03fh,03fh,07fh,07fh,077h,000h	; 6bf8  ........~>??..w.
	defb 020h,070h,0f0h,0f8h,04ch,0fdh,0ffh,0ffh,00eh,00ch,018h,0bch,0feh,0feh,0dch,000h	; 6c08   p..L...........
	defb 004h,00eh,01fh,01fh,033h,03fh,0bfh,0ffh,0ffh,038h,018h,01ch,03eh,07fh,06bh,038h	; 6c18  ....3?...8..>.k8
	defb 040h,0e0h,0f0h,0f0h,038h,0f8h,0f9h,0ffh,0ffh,03ch,038h,078h,0f8h,0f8h,0f8h,078h	; 6c28  @...8....<8x...x
	defb 002h,007h,00fh,00fh,019h,01fh,09fh,0ffh,0ffh,03ch,01ch,01eh,01fh,01fh,01fh,01eh	; 6c38  .........<......
	defb 020h,070h,0f8h,0f8h,09ch,0fch,0fdh,0ffh,0ffh,01ch,018h,038h,07ch,0feh,0f6h,01ch	; 6c48   p.........8|...
	defb 004h,00eh,01fh,01fh,03fh,03fh,03fh,09fh,0ffh,0ffh,01fh,01fh,0bfh,0ffh,0ffh,001h	; 6c58  ....???.........
	defb 040h,0e0h,0f0h,0f0h,0f8h,0f8h,0f8h,0f2h,0feh,0feh,0f0h,0f0h,0fah,0feh,0feh,000h	; 6c68  @...............

; ----------------------------------------------------------------------
; DATOS spr_gatos: Los gatos, 6 sprites
;   0x6c78..0x6d38  (192 bytes)
DATA_spr_gatos:
	defb 000h,000h,002h,007h,007h,00fh,00fh,00fh,007h,003h,023h,023h,023h,01fh,001h,001h	; 6c78  ..........###...
	defb 000h,000h,040h,060h,0f0h,0f8h,0f8h,0a8h,0fch,0f8h,0e0h,078h,020h,0e0h,0c0h,0e0h	; 6c88  ..@`.......x ...
	defb 000h,000h,002h,007h,007h,00fh,00fh,00fh,007h,003h,013h,023h,023h,01fh,006h,006h	; 6c98  ...........##...
	defb 000h,000h,040h,060h,0f0h,0f8h,0f8h,0a8h,0fch,0f8h,0e0h,078h,020h,0e0h,038h,038h	; 6ca8  ..@`.......x .88
	defb 000h,000h,002h,007h,007h,00fh,00fh,00fh,007h,003h,023h,013h,00fh,007h,00eh,008h	; 6cb8  ..........#.....
	defb 000h,000h,040h,060h,0f0h,0f8h,0f8h,0a8h,0fch,0f8h,0e0h,078h,020h,0f8h,030h,020h	; 6cc8  ..@`.......x .0 
	defb 000h,000h,004h,006h,00fh,01dh,01fh,01fh,00eh,03fh,01fh,007h,00fh,00ch,01ch,000h	; 6cd8  .........?......
	defb 000h,000h,040h,0c0h,0e0h,070h,0f0h,0f0h,0e0h,0f8h,0f0h,0c0h,0e0h,060h,070h,000h	; 6ce8  ..@..p.......`p.
	defb 000h,000h,004h,006h,00fh,01dh,01fh,01fh,00eh,007h,01fh,037h,007h,006h,006h,00eh	; 6cf8  ...........7....
	defb 000h,000h,040h,0c0h,0e0h,070h,0f0h,0f0h,0e0h,0c0h,0f0h,0d8h,0c0h,0c0h,0c0h,0e0h	; 6d08  ..@..p..........
	defb 000h,000h,004h,006h,00fh,01fh,01fh,01fh,00fh,027h,07fh,027h,00fh,00dh,01dh,001h	; 6d18  .........'.'....
	defb 000h,000h,040h,0c0h,0e0h,0f0h,0f0h,0f0h,0e0h,0c8h,0fch,0c8h,0e0h,060h,070h,000h	; 6d28  ..@..........`p.

; ----------------------------------------------------------------------
; DATOS spr_gato_tumbado: SIN USO: un gato tumbado. Ninguna de las cargas de
;   0x6A28 llega aqui (0x6C78 + 0xC0 = 0x6D38 y la siguiente empieza en
;   0x6D58) y no hay ningun puntero a esta zona
;   0x6d38..0x6d58  (32 bytes)
DATA_spr_gato_tumbado:
	defb 000h,000h,000h,000h,000h,000h,001h,06bh,04bh,07fh,07fh,07fh,07fh,03fh,021h,018h	; 6d38  .......kK....?!.
	defb 000h,000h,000h,000h,000h,000h,000h,0a0h,070h,0f8h,07ch,0f0h,0f8h,0fch,0f8h,070h	; 6d48  ........p.|....p

; ----------------------------------------------------------------------
; DATOS spr_cara: La cara verde que sale con la segunda prisa (0xE740)
;   0x6d58..0x6d78  (32 bytes)
DATA_spr_cara:
	defb 007h,01fh,03fh,07bh,071h,0e0h,0e0h,0ceh,0c0h,080h,0c0h,070h,07fh,03fh,01fh,007h	; 6d58  ..?{q......p.?..
	defb 0e0h,0f8h,0fch,0deh,08eh,007h,007h,073h,003h,001h,003h,00eh,0feh,0fch,0f8h,0e0h	; 6d68  .......s........

; ----------------------------------------------------------------------
; DATOS spr_campana: La campana
;   0x6d78..0x6d98  (32 bytes)
DATA_spr_campana:
	defb 000h,000h,000h,003h,003h,006h,005h,00fh,00dh,01fh,01fh,038h,031h,019h,00eh,003h	; 6d78  ...........81...
	defb 000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,08ch,0c6h,0c6h,00ch,0f8h	; 6d88  ................

; ----------------------------------------------------------------------
; DATOS mansiones: Los punteros a las mansiones de las rondas 1-8 (dos rondas
;   seguidas comparten mansion): 0x6DA8, 0x6EA4, 0x6FA0 y 0x709C
;   0x6d98..0x6da8  (16 bytes)
DATA_mansiones:
	defb 0a8h,06dh,0a8h,06dh,0a4h,06eh,0a4h,06eh,0a0h,06fh,0a0h,06fh,09ch,070h,09ch,070h	; 6d98  .m.m.n.n.o.o.p.p

; ----------------------------------------------------------------------
; DATOS mansion_1: La mansion de las rondas 1-2: 9 filas de 28 bytes (4 de
;   tejado y 5 de suelo), cada byte dos casillas
;   0x6da8..0x6ea4  (252 bytes)
DATA_mansion_1:
	defb 000h,002h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6da8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,030h,000h,000h,02fh,0ffh,0ffh	; 6db8  ..........0../..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fch,0dfh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6dc8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0f3h,000h,002h,0ffh,0ffh,0ffh,0f8h,09fh,0fch,0dfh	; 6dd8  ................
	defb 0f8h,09fh,0ffh,0ffh,0ffh,0f0h,00fh,0ffh,0ffh,0ffh,0f8h,09fh,0fch,0dfh,0f8h,09fh	; 6de8  ................
	defb 0ffh,0ffh,0ffh,030h,02fh,0ffh,0ffh,0ffh,0fah,0bfh,0f0h,00fh,0fah,0bfh,0ffh,0ffh	; 6df8  ...0/...........
	defb 0ffh,0f0h,00fh,0ffh,0ffh,0ffh,0fah,0bfh,0f0h,00fh,0fah,0bfh,0ffh,0ffh,0ffh,0f3h	; 6e08  ................
	defb 052h,022h,023h,022h,022h,032h,022h,022h,032h,022h,023h,022h,023h,000h,000h,032h	; 6e18  R"#""2""2"#"#..2
	defb 022h,032h,022h,023h,022h,022h,032h,022h,022h,032h,022h,026h,050h,000h,003h,022h	; 6e28  "2"#""2""2"&P.."
	defb 022h,032h,022h,022h,030h,000h,003h,022h,022h,023h,022h,022h,022h,030h,000h,003h	; 6e38  "2""0..""#"""0..
	defb 022h,022h,032h,022h,022h,030h,000h,006h,050h,000h,003h,022h,022h,032h,022h,022h	; 6e48  ""2""0..P..""2""
	defb 030h,000h,003h,022h,022h,023h,022h,022h,022h,030h,000h,003h,022h,022h,032h,022h	; 6e58  0..""#"""0..""2"
	defb 022h,030h,000h,006h,050h,000h,003h,022h,022h,032h,022h,022h,030h,000h,003h,022h	; 6e68  "0..P..""2""0.."
	defb 022h,023h,022h,022h,022h,030h,000h,003h,022h,022h,023h,022h,022h,030h,000h,006h	; 6e78  "#"""0..""#""0..
	defb 050h,000h,001h,011h,011h,011h,011h,011h,010h,000h,001h,011h,011h,011h,011h,011h	; 6e88  P...............
	defb 011h,010h,000h,001h,011h,011h,011h,011h,011h,010h,000h,006h	; 6e98  ............

; ----------------------------------------------------------------------
; DATOS mansion_2: La de las rondas 3-4
;   0x6ea4..0x6fa0  (252 bytes)
DATA_mansion_2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,04fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6ea4  .........O......
	defb 0ffh,0ffh,0f5h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,0ffh,0ffh,0ffh	; 6eb4  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,089h,0f8h,09fh,0fch,0dfh,0f8h,09fh,089h,0ffh,0ffh	; 6ec4  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,050h,06fh,089h,0ffh,089h,0ffh,089h,0ffh,089h	; 6ed4  .......Po.......
	defb 0ffh,0ffh,0abh,0fah,0bfh,0f0h,00fh,0fah,0bfh,0abh,0ffh,0ffh,089h,0ffh,089h,0ffh	; 6ee4  ................
	defb 089h,0ffh,089h,0f7h,04fh,0abh,0ffh,0abh,0ffh,0abh,0ffh,0abh,0ffh,0ffh,0abh,0fah	; 6ef4  ....O...........
	defb 0bfh,0f0h,00fh,0fah,0bfh,0abh,0ffh,0ffh,0abh,0ffh,0abh,0ffh,0abh,0ffh,0abh,0f5h	; 6f04  ................
	defb 050h,000h,003h,022h,022h,032h,022h,023h,022h,022h,032h,022h,023h,000h,000h,032h	; 6f14  P..""2"#""2"#..2
	defb 022h,023h,022h,022h,032h,022h,023h,022h,022h,030h,000h,006h,050h,000h,003h,022h	; 6f24  "#""2"#""0..P.."
	defb 023h,022h,023h,022h,022h,032h,022h,022h,023h,000h,000h,032h,022h,022h,023h,022h	; 6f34  #"#""2""#..2""#"
	defb 022h,032h,022h,032h,022h,030h,000h,006h,050h,000h,003h,022h,023h,022h,023h,000h	; 6f44  "2"2"0..P.."#"#.
	defb 000h,032h,022h,022h,023h,000h,000h,032h,022h,022h,023h,000h,000h,032h,022h,032h	; 6f54  .2""#..2""#..2"2
	defb 022h,030h,000h,006h,050h,000h,003h,022h,023h,022h,023h,000h,000h,032h,022h,022h	; 6f64  "0..P.."#"#..2""
	defb 023h,000h,000h,032h,022h,022h,023h,000h,000h,032h,022h,032h,022h,030h,000h,006h	; 6f74  #..2""#..2"2"0..
	defb 050h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,000h,000h,011h	; 6f84  P...............
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,010h,000h,006h	; 6f94  ............

; ----------------------------------------------------------------------
; DATOS mansion_3: La de las rondas 5-6
;   0x6fa0..0x709c  (252 bytes)
DATA_mansion_3:
	defb 000h,000h,000h,000h,000h,000h,006h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6fa0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,070h,000h,000h,000h,000h,000h,000h,000h,023h,000h,000h	; 6fb0  .....p.......#..
	defb 000h,000h,004h,0f8h,09fh,0f8h,09fh,0f8h,09fh,0f8h,09fh,0f8h,09fh,0f8h,09fh,0f8h	; 6fc0  ................
	defb 09fh,050h,000h,000h,000h,000h,023h,000h,002h,0cdh,030h,000h,000h,000h,06fh,0fah	; 6fd0  .P....#...0...o.
	defb 0bfh,0fah,0bfh,0fah,0bfh,0fah,0bfh,0fah,0bfh,0fah,0bfh,0fah,0bfh,0f7h,000h,000h	; 6fe0  ................
	defb 000h,002h,0cdh,030h,02fh,000h,0f3h,0eeh,0eeh,0eeh,04fh,0fah,0bfh,0ffh,0ffh,0ffh	; 6ff0  ...0/.....O.....
	defb 0ffh,0fah,0bfh,0ffh,0ffh,0ffh,0ffh,0fah,0bfh,0f5h,0eeh,0eeh,0eeh,02fh,000h,0f3h	; 7000  ............./..
	defb 050h,000h,003h,022h,023h,022h,023h,000h,000h,032h,022h,022h,022h,044h,044h,022h	; 7010  P.."#"#..2"""DD"
	defb 022h,022h,030h,000h,003h,022h,023h,022h,022h,030h,000h,006h,050h,000h,003h,022h	; 7020  ""0.."#""0..P.."
	defb 023h,022h,023h,000h,000h,032h,022h,022h,022h,022h,022h,022h,022h,022h,030h,000h	; 7030  #"#..2""""""""0.
	defb 003h,022h,022h,032h,022h,030h,000h,006h,050h,000h,003h,022h,023h,022h,023h,000h	; 7040  .""2"0..P.."#"#.
	defb 000h,032h,022h,032h,023h,000h,000h,032h,022h,022h,030h,000h,003h,022h,022h,032h	; 7050  .2"2#..2""0..""2
	defb 022h,030h,000h,006h,050h,000h,003h,022h,023h,022h,023h,000h,000h,032h,022h,022h	; 7060  "0..P.."#"#..2""
	defb 022h,023h,022h,022h,022h,022h,030h,000h,003h,022h,022h,032h,022h,030h,000h,006h	; 7070  "#""""0..""2"0..
	defb 050h,000h,001h,011h,011h,011h,011h,000h,000h,011h,011h,011h,011h,011h,011h,011h	; 7080  P...............
	defb 011h,011h,010h,000h,001h,011h,011h,011h,011h,010h,000h,006h	; 7090  ............

; ----------------------------------------------------------------------
; DATOS mansion_4: La de las rondas 7-8
;   0x709c..0x7198  (252 bytes)
DATA_mansion_4:
	defb 000h,023h,000h,000h,023h,000h,000h,023h,000h,000h,023h,000h,002h,0ffh,0ffh,030h	; 709c  .#..#..#..#....0
	defb 000h,023h,000h,000h,023h,000h,000h,023h,000h,000h,023h,000h,002h,0ffh,030h,002h	; 70ac  .#..#..#..#...0.
	defb 0ffh,030h,002h,0ffh,030h,002h,0ffh,030h,02fh,0fch,0dfh,0f3h,002h,0ffh,030h,002h	; 70bc  .0..0..0/.....0.
	defb 0ffh,030h,002h,0ffh,030h,002h,0ffh,030h,02fh,089h,0ffh,0ffh,089h,0ffh,0ffh,089h	; 70cc  .0..0..0/.......
	defb 0ffh,0ffh,089h,0ffh,0ffh,0c0h,00dh,0ffh,0ffh,089h,0ffh,0ffh,089h,0ffh,0ffh,089h	; 70dc  ................
	defb 0ffh,0ffh,089h,0f3h,0ffh,0abh,0ffh,0ffh,0abh,0ffh,0ffh,0abh,0ffh,0ffh,0abh,0ffh	; 70ec  ................
	defb 0ffh,000h,000h,0ffh,0ffh,0abh,0ffh,0ffh,0abh,0ffh,0ffh,0abh,0ffh,0ffh,0abh,0ffh	; 70fc  ................
	defb 050h,000h,003h,022h,022h,032h,022h,023h,022h,022h,032h,022h,023h,000h,000h,032h	; 710c  P..""2"#""2"#..2
	defb 022h,023h,022h,022h,032h,022h,023h,022h,022h,030h,000h,006h,050h,000h,003h,022h	; 711c  "#""2"#""0..P.."
	defb 022h,032h,022h,023h,022h,022h,032h,022h,023h,000h,000h,032h,022h,023h,022h,022h	; 712c  "2"#""2"#..2"#""
	defb 032h,022h,023h,022h,022h,030h,000h,006h,052h,022h,023h,022h,022h,030h,000h,003h	; 713c  2"#""0..R"#""0..
	defb 022h,022h,032h,022h,023h,000h,000h,032h,022h,023h,022h,022h,030h,000h,003h,022h	; 714c  ""2"#..2"#""0.."
	defb 022h,032h,022h,026h,050h,000h,003h,022h,022h,030h,000h,003h,022h,022h,032h,022h	; 715c  "2"&P..""0..""2"
	defb 023h,000h,000h,032h,022h,023h,022h,022h,030h,000h,003h,022h,022h,030h,000h,006h	; 716c  #..2"#""0..""0..
	defb 050h,000h,001h,011h,011h,011h,011h,011h,011h,011h,011h,011h,011h,000h,000h,011h	; 717c  P...............
	defb 011h,011h,011h,011h,011h,011h,011h,011h,011h,010h,000h,006h	; 718c  ............

; ----------------------------------------------------------------------
; DATOS puertas_rondas: Los punteros a las puertas de cada ronda (1-8)
;   0x7198..0x71a8  (16 bytes)
DATA_puertas_rondas:
	defb 0a8h,071h,0c1h,071h,0e2h,071h,0fbh,071h,014h,072h,02dh,072h,03eh,072h,05bh,072h	; 7198  .q.q.q.q.r-r>r[r

; ----------------------------------------------------------------------
; DATOS puertas_listas: Las puertas de cada ronda, 4 bytes por puerta
;   (microondas, sentido, casilla) y 0xFF: 6, 8, 6, 6, 6, 4, 7 y 7 puertas
;   0x71a8..0x7278  (208 bytes)
DATA_puertas_listas:
	defb 000h,000h,08ah,0eah,001h,000h,08ah,0ebh,001h,000h,08ah,0edh,000h,001h,09bh,0edh	; 71a8  ................
	defb 001h,001h,0ach,0eah,000h,001h,0ach,0ebh,0ffh,000h,000h,085h,0eah,001h,001h,0ach	; 71b8  ................
	defb 0eah,000h,000h,08ah,0ebh,000h,001h,09bh,0ebh,000h,000h,0ach,0ech,001h,000h,08ah	; 71c8  ................
	defb 0edh,000h,000h,09bh,0edh,001h,001h,0adh,0edh,0ffh,000h,000h,0a8h,0eah,001h,000h	; 71d8  ................
	defb 089h,0ebh,000h,000h,085h,0ech,000h,001h,0b2h,0ech,001h,000h,089h,0edh,001h,001h	; 71e8  ................
	defb 0aeh,0edh,0ffh,001h,000h,08ah,0eah,001h,001h,0adh,0eah,000h,001h,0aeh,0ebh,000h	; 71f8  ................
	defb 000h,085h,0ech,001h,000h,089h,0edh,000h,000h,0a5h,0edh,0ffh,001h,001h,0adh,0eah	; 7208  ................
	defb 000h,000h,089h,0ebh,001h,001h,096h,0ech,000h,000h,0aeh,0ech,001h,000h,089h,0edh	; 7218  ................
	defb 000h,001h,09bh,0edh,0ffh,001h,001h,0aeh,0ebh,000h,000h,085h,0ech,000h,000h,0aeh	; 7228  ................
	defb 0ech,001h,001h,09bh,0edh,0ffh,001h,000h,08ah,0eah,000h,001h,0a3h,0eah,000h,000h	; 7238  ................
	defb 0a8h,0eah,001h,001h,094h,0ebh,000h,001h,0a3h,0ech,001h,000h,094h,0edh,000h,000h	; 7248  ................
	defb 0a3h,0edh,0ffh,001h,000h,08fh,0eah,001h,001h,0adh,0eah,000h,000h,08fh,0ebh,000h	; 7258  ................
	defb 001h,0a3h,0ebh,000h,000h,085h,0ech,001h,001h,094h,0edh,000h,000h,0a3h,0edh,0ffh	; 7268  ................

; ----------------------------------------------------------------------
; DATOS camas_rondas: Los punteros a las camas elasticas de cada ronda (las
;   3-4 y las 5-6 comparten lista)
;   0x7278..0x7288  (16 bytes)
DATA_camas_rondas:
	defb 088h,072h,092h,072h,0a0h,072h,0a0h,072h,0aeh,072h,0aeh,072h,0bah,072h,0cah,072h	; 7278  .r.r.r.r.r.r.r.r

; ----------------------------------------------------------------------
; DATOS camas_listas: Las camas de cada ronda (casillas) y 0xFFFF: 4, 6, 6, 5,
;   7 y 8 camas
;   0x7288..0x72dc  (84 bytes)
DATA_camas_listas:
	defb 001h,0eeh,011h,0eeh,023h,0eeh,033h,0eeh,0ffh,0ffh,001h,0edh,001h,0eeh,011h,0eeh	; 7288  ....#.3.........
	defb 023h,0eeh,033h,0ech,033h,0eeh,0ffh,0ffh,001h,0eeh,00eh,0edh,01ah,0ech,01ah,0eeh	; 7298  #.3.3...........
	defb 026h,0edh,033h,0eeh,0ffh,0ffh,001h,0eeh,00eh,0eeh,01ah,0ech,025h,0eeh,033h,0eeh	; 72a8  &.3.........%.3.
	defb 0ffh,0ffh,001h,0ebh,001h,0eeh,00bh,0edh,01ah,0eeh,029h,0edh,033h,0ebh,033h,0eeh	; 72b8  ..........).3.3.
	defb 0ffh,0ffh,001h,0ebh,001h,0eeh,00bh,0edh,01ah,0ech,01ah,0eeh,029h,0edh,033h,0ebh	; 72c8  ............).3.
	defb 033h,0eeh,0ffh,0ffh	; 72d8

; ======================================================================
; CODIGO 0x72dc..0x73d4  (248 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== TAREA 1: EL MANDO (bloque 0xEF20) =====
; ----------------------------------------------------------------------
tarea1:		; En los cuadros pares: las 9 filas del teclado y el mando, con las dos lecturas anteriores, y de ahi las pulsaciones nuevas y el mando del juego (0xE70D); STOP para y sigue (0xE042)
	ld de,0e007h		;72dc   ; desde las filas leidas en la interrupcion (0xE007-0xE010)
	ld hl,0e011h		;72df   ; los grupos de 4 bytes
	ld b,00ah		;72e2   ; 10 grupos de 4 bytes desde 0xE011: el resultado, la lectura de ahora (a nivel alto), la anterior y la de antes
L_72E4:
	inc l			;72e4   ; la lectura de ahora
	ld a,(de)			;72e5   ; la fila leida
	inc e			;72e6
	cpl			;72e7   ; a nivel alto: 1 = pulsada
	ld c,(hl)			;72e8   ; la de antes...
	ld (hl),a			;72e9   ; ...deja sitio a la nueva
	inc l			;72ea
	ld a,(hl)			;72eb   ; la de antes de antes...
	ld (hl),c			;72ec   ; ...deja sitio a la de antes
	inc l			;72ed
	ld (hl),a			;72ee   ; ...y se tira (queda en el 4o byte)
	inc l			;72ef
	djnz L_72E4		;72f0   ; las 10 filas
	ld hl,0e011h		;72f2   ; pulsacion nueva en las filas 0, 1, 5, 6, 7, 8 y en el mando
	call pulsacion_nueva		;72f5   ; fila 0
	ld hl,0e015h		;72f8   ; fila 1
	call pulsacion_nueva		;72fb
	ld hl,0e025h		;72fe   ; fila 5
	call pulsacion_nueva		;7301
	ld hl,0e029h		;7304   ; fila 6
	call pulsacion_nueva		;7307
	ld hl,0e02dh		;730a   ; fila 7
	call pulsacion_nueva		;730d
	ld hl,0e031h		;7310   ; fila 8
	call pulsacion_nueva		;7313
	ld hl,0e035h		;7316   ; el mando
	call pulsacion_nueva		;7319
	jp mando_juego		;731c
pulsacion_nueva:		; Pulsada en esta lectura y en la anterior, y no en la de antes (dos lecturas seguidas: sin rebotes)
	ld a,l			;731f
	add a,003h		;7320   ; la de antes de antes...
	ld l,a			;7322
	ld a,(hl)			;7323
	cpl			;7324   ; ...sin pulsar...
	dec l			;7325
	and (hl)			;7326   ; ...y la de antes...
	dec l			;7327
	and (hl)			;7328   ; ...y la de ahora pulsadas
	dec l			;7329
	ld (hl),a			;732a   ; el resultado
	ret			;732b
mando_juego:		; 0xE70D: bit 0 derecha, 1 arriba, 2 izquierda, 3 abajo (cursores o palanca, mientras esten pulsados), 4 espacio, Z o el boton A, 5 X o el boton B (solo al pulsar)
	ld c,000h		;732c
	ld a,(0e032h)		;732e   ; los cursores (fila 8): derecha...
	rla			;7331   ; bit 7: derecha
	jr nc,L_7336		;7332
	set 0,c		;7334   ; bit 0
L_7336:
	rla			;7336   ; ...abajo...
	jr nc,L_733B		;7337   ; bit 6: abajo
	set 3,c		;7339   ; bit 3
L_733B:
	rla			;733b   ; ...arriba...
	jr nc,L_7340		;733c   ; bit 5: arriba
	set 1,c		;733e   ; bit 1
L_7340:
	rla			;7340   ; ...e izquierda
	jr nc,L_7345		;7341   ; bit 4: izquierda
	set 2,c		;7343   ; bit 2
L_7345:
	ld a,(0e031h)		;7345   ; el espacio, al pulsarlo
	rra			;7348   ; bit 0 de la fila 8: el espacio
	jr nc,L_734D		;7349
	set 4,c		;734b   ; bit 4
L_734D:
	ld a,(0e025h)		;734d   ; Z (fila 5, bit 7), al pulsarlo
	rla			;7350   ; bit 7 de la fila 5: Z
	jr nc,L_7355		;7351
	set 4,c		;7353   ; bit 4
L_7355:
	rla			;7355   ; X (fila 5, bit 5)
	rla			;7356   ; bit 5: X
	jr nc,L_735B		;7357
	set 5,c		;7359   ; bit 5
L_735B:
	ld a,(0e035h)		;735b   ; los botones del mando, al pulsarlos
	and 030h		;735e   ; los botones A y B (bits 4 y 5)
	ld b,a			;7360
	ld a,(0e036h)		;7361   ; y la palanca
	bit 3,a		;7364   ; bit 3 del mando: derecha
	jr z,L_736A		;7366
	set 0,b		;7368   ; bit 0
L_736A:
	bit 0,a		;736a   ; bit 0: arriba
	jr z,L_7370		;736c
	set 1,b		;736e   ; bit 1
L_7370:
	bit 1,a		;7370   ; bit 1: abajo
	jr z,L_7376		;7372
	set 3,b		;7374   ; bit 3
L_7376:
	bit 2,a		;7376   ; bit 2: izquierda
	jr z,L_737C		;7378
	set 2,b		;737a   ; bit 2
L_737C:
	ld a,c			;737c   ; teclado y mando juntos
	or b			;737d
	ld (0e70dh),a		;737e   ; 0xE70D
	ld a,(0e02dh)		;7381   ; STOP (fila 7, bit 4): la pausa
	bit 4,a		;7384   ; STOP al pulsarlo?
	jp z,tarea1_cede		;7386
	ld a,(0e042h)		;7389   ; la pausa cambia
	xor 001h		;738c
	ld (0e042h),a		;738e
tarea1_cede:		; Cede y otra vez
	call cede		;7391
	jp tarea1		;7394   ; y otra vez
parpadeos:		; En partida, cada 16 cuadros: SCORE se enciende y se apaga; con la puntuacion de 8 cifras (0xE0A5), CHAMPION en su lugar, tambien parpadeando
	ld a,(0e06eh)		;7397
	or a			;739a   ; en partida?
	ret z			;739b
	ld a,(0e001h)		;739c   ; el contador de cuadros
	ld b,a			;739f
	and 00fh		;73a0   ; solo cada 16
	ret nz			;73a2
	bit 4,b		;73a3   ; el bit 4: encendido o apagado
	jr nz,L_73AC		;73a5
	ld hl,073d4h		;73a7   ; SCORE
	jr L_73AF		;73aa
L_73AC:
	ld hl,073dah		;73ac   ; espacios
L_73AF:
	ld de,00c05h		;73af   ; en la fila 0, columna 5
	call pon_texto		;73b2
	ld a,(0e0a5h)		;73b5   ; CHAMPION?
	or a			;73b8
	ret z			;73b9
	ld a,(0e001h)		;73ba
	ld b,a			;73bd
	and 00fh		;73be
	ret nz			;73c0
	bit 4,b		;73c1
	jr nz,L_73CA		;73c3
	ld hl,073e0h		;73c5   ; CHAMPION
	jr L_73CD		;73c8
L_73CA:
	ld hl,073e9h		;73ca   ; espacios
L_73CD:
	ld de,00c23h		;73cd   ; donde va la puntuacion
	call pon_texto		;73d0
	ret			;73d3

; ----------------------------------------------------------------------
; DATOS txt_parpadeos: SCORE (patrones 0x2B-0x2F) y 5 espacios; CHAMPION y 8
;   espacios
;   0x73d4..0x73f2  (30 bytes)
DATA_txt_parpadeos:
	defb 02bh,02ch,02dh,02eh,02fh,0ffh,020h,020h,020h,020h,020h,0ffh,043h,048h,041h,04dh	; 73d4  +,-./.     .CHAM
	defb 050h,049h,04fh,04eh,0ffh,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 73e4  PION.        .

; ======================================================================
; CODIGO 0x73f2..0x75d8  (486 bytes)
; ======================================================================


pon_visor:		; El puntero del visor de memoria a 0xE000: lo unico que queda en uso del visor de 0x73F9
	ld hl,0e000h		;73f2
	ld (0e06bh),hl		;73f5   ; 0xE06B/0xE06C: el puntero del visor
	ret			;73f8

; ----------------------------------------------------------------------
; ===== EL VISOR DE MEMORIA (muerto) =====
; ----------------------------------------------------------------------
visor:		; MUERTO (nadie lo llama): un visor de la memoria para depurar. Cada dos cuadros mira F1-F5 y CODE, y si esta encendido (0xE06D) pinta la direccion y 16 bytes en hexadecimal arriba de la pantalla
	ld a,(0e001h)		;73f9
	rra			;73fc   ; solo en los cuadros pares
	jr c,visor_pinta		;73fd
	ld a,(0e029h)		;73ff   ; fila 6, al pulsar: F3, F2, F1 y CODE
	rla			;7402   ; F3
	jr c,visor_f3		;7403
	rla			;7405   ; F2
	jr c,visor_f2		;7406
	rla			;7408   ; F1
	jr c,visor_f1		;7409
	rla			;740b   ; CODE
	jr c,visor_code		;740c
	ld a,(0e02dh)		;740e   ; fila 7: F4 y F5
	rra			;7411   ; F4
	jr c,visor_f4		;7412
	rra			;7414   ; F5
	jr c,visor_f5		;7415
	jp visor_pinta		;7417
visor_f4:		; F4: la direccion 0x10 mas alla
	ld a,(0e06bh)		;741a
	add a,010h		;741d   ; +0x10
	ld (0e06bh),a		;741f
	jr visor_pinta		;7422
visor_f3:		; F3: 0x10 mas aca
	ld a,(0e06bh)		;7424
	sub 010h		;7427   ; -0x10
	ld (0e06bh),a		;7429
	jr visor_pinta		;742c
visor_f2:		; F2: la cifra baja de la parte alta de la direccion, +1
	ld a,(0e06ch)		;742e
	ld b,a			;7431   ; la cifra baja de la parte alta + 1...
	inc a			;7432
	and 00fh		;7433
	ld c,a			;7435
	ld a,b			;7436
	and 0f0h		;7437   ; ...sin tocar la alta
	add a,c			;7439
	ld (0e06ch),a		;743a
	jr visor_pinta		;743d
visor_f1:		; F1: la misma, -1
	ld a,(0e06ch)		;743f
	ld b,a			;7442   ; -1...
	dec a			;7443
	and 00fh		;7444
	ld c,a			;7446
	ld a,b			;7447
	and 0f0h		;7448   ; ...sin tocar la alta
	add a,c			;744a
	ld (0e06ch),a		;744b
	jr visor_pinta		;744e
visor_f5:		; F5: la parte alta salta entre 0xE0 y 0xF0
	ld a,(0e06ch)		;7450
	xor 010h		;7453   ; 0xE0 <-> 0xF0
	ld (0e06ch),a		;7455
	jp visor_pinta		;7458
visor_code:		; CODE: el visor se enciende o se apaga
	ld a,(0e06dh)		;745b
	xor 001h		;745e   ; encendido <-> apagado
	ld (0e06dh),a		;7460
visor_pinta:		; Encendido: la direccion (4 cifras) y un asterisco si esta en pausa, en 0x0C41; los 16 bytes en dos filas, 0x0C46 y 0x0C66
	ld a,(0e06dh)		;7463
	or a			;7466   ; encendido?
	ret z			;7467
	ld a,(0e06ch)		;7468   ; la parte alta de la direccion...
	call bcd_a_texto		;746b   ; ...en dos cifras
	ld a,b			;746e
	ld (0e074h),a		;746f
	ld a,c			;7472
	ld (0e075h),a		;7473
	ld a,(0e06bh)		;7476   ; la baja
	call bcd_a_texto		;7479
	ld a,b			;747c
	ld (0e076h),a		;747d
	ld a,c			;7480
	ld (0e077h),a		;7481
	ld a,(0e042h)		;7484   ; en pausa?
	or a			;7487
	jr nz,L_748E		;7488
	ld a,020h		;748a   ; no: un espacio
	jr L_7490		;748c
L_748E:
	ld a,02ah		;748e   ; si: un asterisco
L_7490:
	ld (0e078h),a		;7490
	ld hl,0e074h		;7493   ; las 5 letras...
	ld de,00c41h		;7496   ; ...arriba a la izquierda
	ld bc,00005h		;7499
	call 0005ch		;749c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,(0e06bh)		;749f   ; la direccion
	ld de,0e074h		;74a2
	ld b,010h		;74a5   ; 16 bytes
L_74A7:
	push bc			;74a7
	ld a,(hl)			;74a8   ; uno...
	call bcd_a_texto		;74a9   ; ...en dos cifras...
	ld a,b			;74ac
	ld (de),a			;74ad
	inc e			;74ae
	ld a,c			;74af
	ld (de),a			;74b0
	inc e			;74b1
	xor a			;74b2   ; ...y un blanco
	ld (de),a			;74b3
	inc e			;74b4
	inc hl			;74b5   ; el siguiente
	pop bc			;74b6
	djnz L_74A7		;74b7
	ld hl,0e074h		;74b9   ; los 8 primeros (24 letras)...
	ld de,00c46h		;74bc   ; ...en la fila 2
	ld bc,00018h		;74bf
	call 0005ch		;74c2   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e08ch		;74c5   ; los 8 siguientes...
	ld de,00c66h		;74c8   ; ...en la fila 3
	ld bc,00018h		;74cb
	call 0005ch		;74ce   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;74d1
columna_10:		; MUERTO: la columna 30 de la pantalla (0x0C1E, 24 filas) con el patron 0x10
	ld a,010h		;74d2
	ld hl,00c1eh		;74d4   ; la columna 30, desde arriba
	ld b,018h		;74d7   ; 24 filas
L_74D9:
	call 0004dh		;74d9   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld de,00020h		;74dc   ; la fila siguiente
	add hl,de			;74df
	djnz L_74D9		;74e0
	ret			;74e2
tarea_parpadeo:		; MUERTO: una tarea que cada vez que le toca pone el color 0xF1 y luego 0x11 en 0x0F82
	call parpadeo		;74e3
	call cede		;74e6   ; cede
	jr tarea_parpadeo		;74e9
parpadeo:		; 0xF1 y 0x11 en 0x0F82 (los patrones 0x10-0x17), con una pausa entre los dos
	ld hl,00f82h		;74eb
	ld a,0f1h		;74ee   ; el color de los patrones 0x10-0x17: 0xF1...
	call 0004dh		;74f0   ; BIOS WRTVRM - Writes data in VRAM | ...WRTVRM
	push hl			;74f3   ; una pausa
	pop hl			;74f4
	push hl			;74f5
	pop hl			;74f6
	push hl			;74f7
	pop hl			;74f8
	ld a,011h		;74f9   ; ...y 0x11
	call 0004dh		;74fb   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ret			;74fe

; ----------------------------------------------------------------------
; ===== UTILIDADES =====
; ----------------------------------------------------------------------
azar:		; Un numero al azar: dos generadores, 0xE069 = 5 x + 1 y 0xE06A con realimentacion por los bits 5 y 7, sumados
	ld a,(0e069h)		;74ff
	ld b,a			;7502   ; x...
	sla a		;7503   ; ...x 4...
	sla a		;7505
	add a,b			;7507   ; ...+ x...
	inc a			;7508   ; ...+ 1
	ld b,a			;7509
	ld (0e069h),a		;750a   ; el primer generador
	ld a,(0e06ah)		;750d   ; el segundo, un bit a la izquierda
	add a,a			;7510
	bit 5,a		;7511   ; el bit que sale y el bit 5...
	jr nz,L_7519		;7513
	jr nc,L_751B		;7515
	jr L_751C		;7517
L_7519:
	jr nc,L_751C		;7519
L_751B:
	inc a			;751b   ; ...distintos: entra un 1
L_751C:
	ld (0e06ah),a		;751c   ; guardado
	add a,b			;751f   ; sumados
	ret			;7520
niega_hl:		; HL = -HL
	ld a,h			;7521
	cpl			;7522   ; complemento...
	ld h,a			;7523
	ld a,l			;7524
	cpl			;7525
	ld l,a			;7526
	inc hl			;7527   ; ...+ 1
	ret			;7528
casilla:		; La casilla del mapa (0xE880) en la Y de A y la X de HL: HL = 0xE880 + (Y / 8) x 64 + X / 8, y A su contenido
	push de			;7529
	rra			;752a   ; Y / 8: la fila
	rra			;752b
	rra			;752c
	and 01fh		;752d
	srl h		;752f   ; X / 2...
	rr l		;7531
	srl a		;7533   ; ...y la fila entra por arriba: X / 8 + fila x 64
	rr l		;7535
	srl a		;7537
	rr l		;7539
	ld h,a			;753b   ; la parte alta de la fila
	ld de,0e880h		;753c   ; + el mapa
	add hl,de			;753f
	ld a,(hl)			;7540   ; la casilla
	pop de			;7541
	ret			;7542
casilla_pos:		; Al reves: de la direccion de una casilla en HL, A = su Y y HL = su X en pixeles
	push de			;7543
	ld de,0e880h		;7544   ; - el mapa
	and a			;7547
	sbc hl,de		;7548
	ld e,l			;754a   ; el desplazamiento, guardado
	ld d,h			;754b
	ld a,h			;754c   ; los 3 bits de arriba de la columna...
	sla l		;754d
	rla			;754f
	sla l		;7550
	rla			;7552
	sla l		;7553
	rla			;7555
	and 001h		;7556   ; ...y la parte alta de X (la columna de 32 a 63)
	ld h,a			;7558
	ld a,e			;7559   ; X = la columna x 8
	srl d		;755a   ; fila: el desplazamiento / 64...
	rra			;755c
	srl d		;755d
	rra			;755f
	srl d		;7560
	rra			;7562
	and 0f8h		;7563   ; ...x 8: la Y
	pop de			;7565
	ret			;7566
pon_texto:		; Un texto de HL (hasta 0xFF) a la VRAM en DE, por el bufer 0xE074
	push de			;7567
	ld de,0e074h		;7568   ; el bufer
	ld bc,00000h		;756b   ; BC: cuantas letras
L_756E:
	ld a,(hl)			;756e   ; hasta 0xFF
	cp 0ffh		;756f
	jr z,L_7579		;7571
	ld (de),a			;7573   ; al bufer
	inc hl			;7574
	inc e			;7575
	inc c			;7576   ; una mas
	jr L_756E		;7577
L_7579:
	ld hl,0e074h		;7579   ; el bufer...
	pop de			;757c
	call 0005ch		;757d   ; BIOS LDIRVM - Block transfers to VRAM from memory | ...LDIRVM
	ret			;7580
pon_relleno:		; MUERTO: como 0x7567 pero rellena con A tantas casillas como letras tenga el texto; cuenta con `inc d` en vez de `inc e`, asi que copiaria a 0xE074, 0xE174, 0xE274...
	push af			;7581
	push de			;7582
	ld de,0e074h		;7583   ; el bufer
	ld bc,00000h		;7586   ; cuantas
L_7589:
	ld a,(hl)			;7589   ; hasta 0xFF
	cp 0ffh		;758a
	jr z,L_7594		;758c
	ld (de),a			;758e
	inc hl			;758f
	inc d			;7590   ; OJO: `inc d` en vez de `inc e`
	inc c			;7591
	jr L_7589		;7592
L_7594:
	pop hl			;7594   ; HL = la direccion de la VRAM
	pop af			;7595
	call 00056h		;7596   ; BIOS FILVRM - Fills VRAM with value | FILVRM: A, BC veces
	ret			;7599
pon_marcador:		; MP= y las vidas (0xE043, en el patron 0x2F + vidas) en 0x0C18; R= y la ronda en BCD sin el cero de delante en 0x0C38
	ld hl,075d8h		;759a
	ld de,00c18h		;759d   ; MP=
	call pon_texto		;75a0
	ld a,(0e043h)		;75a3   ; las vidas...
	add a,02fh		;75a6   ; ...+ 0x2F: las que quedan de reserva
	ld hl,00c1bh		;75a8
	call 0004dh		;75ab   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld hl,075dch		;75ae   ; R=
	ld de,00c38h		;75b1
	call pon_texto		;75b4
	ld a,(0e045h)		;75b7   ; la ronda en BCD
	call bcd_a_texto		;75ba   ; en dos letras
	ld a,b			;75bd   ; la de las decenas: un cero...
	cp 030h		;75be
	jr nz,L_75C4		;75c0
	ld a,020h		;75c2   ; ...en blanco
L_75C4:
	ld (0e074h),a		;75c4
	ld a,c			;75c7
	ld (0e075h),a		;75c8
	ld hl,0e074h		;75cb   ; 2 letras
	ld de,00c3ah		;75ce   ; en la fila 1, columna 26
	ld bc,00002h		;75d1
	call 0005ch		;75d4   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;75d7

; ----------------------------------------------------------------------
; DATOS txt_marcador: MP= y R=
;   0x75d8..0x75df  (7 bytes)
DATA_txt_marcador:
	defb 04dh,050h,03dh,0ffh,052h,03dh,0ffh	; 75d8

; ======================================================================
; CODIGO 0x75df..0x7600  (33 bytes)
; ======================================================================


bcd_a_texto:		; Un byte BCD a dos letras: B la cifra alta y C la baja, por la tabla 0x7600
	push af			;75df
	rrca			;75e0   ; la cifra alta
	rrca			;75e1
	rrca			;75e2
	rrca			;75e3
	and 00fh		;75e4
	ld bc,07600h		;75e6   ; en la tabla de cifras
	add a,c			;75e9
	ld c,a			;75ea
	jr nc,L_75EE		;75eb
	inc b			;75ed
L_75EE:
	ld a,(bc)			;75ee   ; la letra
	pop bc			;75ef
	push af			;75f0
	ld a,b			;75f1   ; la cifra baja
	and 00fh		;75f2
	ld bc,07600h		;75f4   ; en la tabla
	add a,c			;75f7
	ld c,a			;75f8
	jr nc,L_75FC		;75f9
	inc b			;75fb
L_75FC:
	ld a,(bc)			;75fc   ; la letra
	pop bc			;75fd
	ld c,a			;75fe   ; C = la baja, B = la alta
	ret			;75ff

; ----------------------------------------------------------------------
; DATOS cifras: "0123456789ABCDEF"
;   0x7600..0x7610  (16 bytes)
DATA_cifras:
	defb 030h,031h,032h,033h,034h,035h,036h,037h,038h,039h,041h,042h,043h,044h,045h,046h	; 7600  0123456789ABCDEF

; ======================================================================
; CODIGO 0x7610..0x7797  (391 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PUNTUACION =====
; ----------------------------------------------------------------------
pon_record:		; El record a 20000 (0xE060 = 0x002000, en BCD con un cero detras) y la puntuacion a cero
	ld hl,02000h		;7610
	ld (0e060h),hl		;7613   ; el record: 0x2000 (BCD: 20000)
	xor a			;7616
	ld (0e062h),a		;7617   ; y la cifra de arriba
	ld h,000h		;761a   ; HL = 0
	ld (0e046h),hl		;761c   ; la puntuacion a cero
	ld (0e048h),a		;761f
	ret			;7622
empieza_puntos:		; La puntuacion a cero; vidas extra: hasta 0x1A (0xE059), la primera a 20000 (0xE05A) y luego cada 40000 (0xE05D); SCORE, el record y la puntuacion
	xor a			;7623
	ld (0e0a5h),a		;7624   ; sin CHAMPION
	ld hl,00000h		;7627
	xor a			;762a
	ld (0e046h),hl		;762b
	ld (0e048h),a		;762e
	ld a,01ah		;7631   ; 26 vidas extra como mucho
	ld (0e059h),a		;7633
	ld hl,02000h		;7636   ; la primera, a 20000
	xor a			;7639
	ld (0e05ah),hl		;763a
	ld (0e05ch),a		;763d
	ld hl,04000h		;7640   ; las siguientes, cada 40000
	xor a			;7643
	ld (0e05dh),hl		;7644
	ld (0e05fh),a		;7647
	xor a			;764a   ; ninguna dada
	ld (0e049h),a		;764b
	ld hl,(0e05ah)		;764e   ; la siguiente: la primera
	ld a,(0e05ch)		;7651
	ld (0e04ah),hl		;7654
	ld (0e04ch),a		;7657
	ld hl,04427h		;765a   ; HI-SCORE...
	ld de,00c0dh		;765d   ; ...en la fila 0, columna 13
	call pon_texto		;7660
	ld hl,0e060h		;7663   ; el record...
	ld de,00c2dh		;7666   ; ...en la fila 1
	call pinta_bcd		;7669
	ld hl,0e046h		;766c   ; la puntuacion...
	ld de,00c23h		;766f   ; ...en la fila 1
	call pinta_bcd		;7672
	ret			;7675
suma_puntos:		; Suma HL a la puntuacion (BCD, en decenas: 0x0001 = 10 puntos); 0xE063 = 1 para repintarla; si llega a 8 cifras, 0xE0A5 = 1 (CHAMPION)
	ld a,001h		;7676
	ld (0e063h),a		;7678   ; que se repinte
	ld a,h			;767b   ; solo la cifra baja de H
	and 00fh		;767c
	ld h,a			;767e
	ld a,(0e046h)		;767f   ; decenas y centenas...
	add a,l			;7682
	daa			;7683   ; ...en BCD
	ld (0e046h),a		;7684
	ld a,(0e047h)		;7687   ; millares
	adc a,h			;768a
	daa			;768b
	ld (0e047h),a		;768c
	ld a,(0e048h)		;768f   ; y lo de arriba
	adc a,000h		;7692
	daa			;7694
	ld (0e048h),a		;7695
	and 0f0h		;7698   ; la cifra de arriba del todo, ocupada: 8 cifras
	ret z			;769a
	ld a,001h		;769b   ; CHAMPION
	ld (0e0a5h),a		;769d
	ret			;76a0
pinta_puntos:		; Si cambio: la puntuacion en 0x0C23 (salvo con CHAMPION); si supera el record, tambien el record; y si pasa de la vida extra siguiente, una vida mas y la siguiente 40000 mas alla (hasta 0xE059)
	ld a,(0e063h)		;76a1
	or a			;76a4   ; ha cambiado?
	ret z			;76a5
	xor a			;76a6
	ld (0e063h),a		;76a7   ; la marca a cero
	ld a,(0e0a5h)		;76aa   ; CHAMPION?
	or a			;76ad
	jr nz,L_76B9		;76ae   ; si: la puntuacion no se pinta
	ld hl,0e046h		;76b0   ; la puntuacion...
	ld de,00c23h		;76b3   ; ...en la fila 1
	call pinta_bcd		;76b6
L_76B9:
	ld hl,(0e047h)		;76b9   ; contra el record (0xE060-0xE062)
	ld de,(0e061h)		;76bc   ; contra el record
	and a			;76c0
	sbc hl,de		;76c1
	jr c,L_76E6		;76c3   ; menos: nada
	jr nz,L_76D1		;76c5   ; mas: record nuevo
	ld a,(0e060h)		;76c7   ; igual: la cifra de abajo
	ld b,a			;76ca
	ld a,(0e046h)		;76cb
	sub b			;76ce
	jr c,L_76E6		;76cf
L_76D1:
	ld hl,(0e047h)		;76d1   ; record nuevo
	ld a,(0e046h)		;76d4
	ld (0e061h),hl		;76d7
	ld (0e060h),a		;76da
	ld hl,0e060h		;76dd   ; pintado
	ld de,00c2dh		;76e0
	call pinta_bcd		;76e3
L_76E6:
	ld a,(0e059h)		;76e6   ; vidas extra dadas: hasta 0xE059
	ld b,a			;76e9   ; las dadas
	ld a,(0e049h)		;76ea
	cp b			;76ed   ; todas: nada mas
	ret z			;76ee
	ld a,(0e04ah)		;76ef   ; la siguiente, contra la puntuacion
	ld b,a			;76f2
	ld a,(0e046h)		;76f3
	cp b			;76f6
	ret c			;76f7   ; menos: nada
	ld hl,(0e04bh)		;76f8   ; la parte alta
	ex de,hl			;76fb
	ld hl,(0e047h)		;76fc
	and a			;76ff
	sbc hl,de		;7700
	ret c			;7702   ; menos: nada
	ld a,(0e049h)		;7703   ; la primera: la cuenta empieza en 0
	or a			;7706   ; la primera?
	jr nz,L_7713		;7707
	ld hl,00000h		;7709   ; si: la cuenta desde 0
	xor a			;770c
	ld (0e04ah),hl		;770d
	ld (0e04ch),a		;7710
L_7713:
	ld a,(0e049h)		;7713   ; una mas (sin pasar de 0xFF)
	inc a			;7716   ; una mas...
	jr nc,L_771A		;7717
	dec a			;7719   ; ...sin pasar de 0xFF
L_771A:
	ld (0e049h),a		;771a   ; guardado
	ld hl,(0e05dh)		;771d   ; la siguiente, 0xE05D mas
	ld a,(0e05fh)		;7720   ; + cada cuanto
	ld c,a			;7723
	ld a,(0e04ah)		;7724   ; en BCD
	add a,l			;7727
	daa			;7728
	ld (0e04ah),a		;7729
	ld a,(0e04bh)		;772c
	adc a,h			;772f
	daa			;7730
	ld (0e04bh),a		;7731
	ld a,(0e04ch)		;7734
	adc a,c			;7737
	daa			;7738
	ld (0e04ch),a		;7739
	ld a,(0e043h)		;773c   ; una vida mas, el marcador y el sonido (0xF000)
	inc a			;773f   ; una vida mas...
	jr nc,L_7743		;7740
	dec a			;7742   ; ...sin pasar de 0xFF
L_7743:
	ld (0e043h),a		;7743
	call pon_marcador		;7746   ; el marcador
	ld a,001h		;7749
	ld (0f000h),a		;774b   ; la voz 0: vida extra
	ret			;774e
pinta_bcd:		; 3 bytes BCD de HL a 6 letras, con los ceros de delante en blanco y un 0 detras (7 cifras), en la VRAM de DE
	inc l			;774f
	inc l			;7750   ; al byte de arriba
	push de			;7751
	ld de,0e074h		;7752   ; el bufer
	ld b,003h		;7755   ; 3 bytes
L_7757:
	push bc			;7757
	ld a,(hl)			;7758   ; uno...
	call bcd_a_texto		;7759   ; ...en dos letras
	ld a,b			;775c
	ld (de),a			;775d
	inc e			;775e
	ld a,c			;775f
	ld (de),a			;7760
	inc e			;7761
	dec l			;7762   ; el de abajo
	pop bc			;7763
	djnz L_7757		;7764   ; los 3
	ld hl,0e074h		;7766   ; las 5 primeras letras...
	ld b,005h		;7769
L_776B:
	ld a,(hl)			;776b   ; ...los ceros...
	cp 030h		;776c
	jr nz,L_7776		;776e
	ld a,020h		;7770   ; ...en blanco
	ld (hl),a			;7772
	inc l			;7773
	djnz L_776B		;7774   ; hasta la primera cifra
L_7776:
	ld a,030h		;7776   ; un 0 detras: decenas
	ld (0e07ah),a		;7778
	ld hl,0e074h		;777b
	pop de			;777e
	ld bc,00007h		;777f   ; 7 letras
	call 0005ch		;7782   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;7785

; ----------------------------------------------------------------------
; ===== VDP, SPRITES Y TECLADO =====
; ----------------------------------------------------------------------
pon_vdp:		; R0-R7 con la tabla 0x7797
	ld hl,07797h		;7786
	ld bc,00800h		;7789   ; 8 registros desde R0
L_778C:
	push bc			;778c
	ld b,(hl)			;778d   ; el valor
	call 00047h		;778e   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;7791
	inc hl			;7792   ; el siguiente
	inc c			;7793
	djnz L_778C		;7794   ; los 8
	ret			;7796

; ----------------------------------------------------------------------
; DATOS vdp_regs: R0-R7: 0x00, 0xC2, 0x03, 0x3E, 0x04, 0x1E, 0x02, 0x00
;   (SCREEN 1: nombres 0x0C00, colores 0x0F80, patrones 0x2000, sprites 0x0F00
;   y 0x1000, borde negro)
;   0x7797..0x779f  (8 bytes)
DATA_vdp_regs:
	defb 000h,0c2h,003h,03eh,004h,01eh,002h,000h	; 7797  ...>....

; ======================================================================
; CODIGO 0x779f..0x7a41  (674 bytes)
; ======================================================================


sube_sprites:		; La tabla de sprites de 0xE100 a la VRAM 0x0F00, girando: el sprite 0 siempre primero y los demas empezando cada cuadro en otro (0xE064, de 1 a 0xE051 - 1), para que con mas de 4 en una linea parpadeen en vez de desaparecer
	ld a,00bh		;779f
	ld (0e051h),a		;77a1   ; 0xE051 = 11, cada cuadro
	ld hl,0e064h		;77a4   ; el giro, +1
	inc (hl)			;77a7
	ld a,(0e051h)		;77a8   ; al llegar a 11...
	cp (hl)			;77ab
	jr nz,L_77B1		;77ac
	ld a,001h		;77ae   ; ...vuelve a 1
	ld (hl),a			;77b0
L_77B1:
	ld hl,0e100h		;77b1   ; el sprite 0 (Mappy), siempre el primero
	ld de,00f00h		;77b4   ; a 0x0F00
	ld bc,00004h		;77b7   ; 4 bytes
	call 0005ch		;77ba   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0e064h)		;77bd   ; desde el sprite 0xE064 hasta el final...
	add a,a			;77c0   ; x 4
	add a,a			;77c1
	ld de,0e100h		;77c2   ; en la copia
	add a,e			;77c5
	ld e,a			;77c6
	jr nc,L_77CA		;77c7
	inc d			;77c9
L_77CA:
	ld hl,0e180h		;77ca   ; hasta el final de la copia (32 sprites)
	and a			;77cd
	sbc hl,de		;77ce
	ld c,l			;77d0
	ld b,h			;77d1
	ld hl,00f04h		;77d2   ; en la VRAM, despues de los que vienen antes
	add hl,bc			;77d5
	push hl			;77d6
	ex de,hl			;77d7
	push hl			;77d8
	ld de,00f04h		;77d9   ; detras del sprite 0
	call 0005ch		;77dc   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,(0e064h)		;77df
	cp 001h		;77e2   ; el giro en 1: ya esta
	jr nz,L_77E9		;77e4
	pop hl			;77e6
	pop hl			;77e7
	ret			;77e8
L_77E9:
	pop hl			;77e9   ; ...y luego del 1 hasta el 0xE064
	ld de,0e104h		;77ea   ; los sprites del 1 al giro...
	and a			;77ed
	sbc hl,de		;77ee
	ld c,l			;77f0
	ld b,h			;77f1
	ex de,hl			;77f2
	pop de			;77f3
	call 0005ch		;77f4   ; BIOS LDIRVM - Block transfers to VRAM from memory | ...LDIRVM
	ret			;77f7
lee_teclado:		; Las filas 0-8 del teclado (SNSMAT) a 0xE007 y el puerto de mandos 1 (R15 = 0x8F, RDPSG 14) a 0xE010
	ld bc,00900h		;77f8
	ld hl,0e007h		;77fb   ; 9 filas
L_77FE:
	ld a,c			;77fe   ; la fila
	call 00141h		;77ff   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	ld (hl),a			;7802   ; a 0xE007 + fila
	inc c			;7803   ; la fila siguiente
	inc l			;7804
	djnz L_77FE		;7805   ; las 9
	ld e,08fh		;7807   ; R15 = 0x8F: el puerto de mandos 1
	ld a,00fh		;7809
	call 00093h		;780b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;780e   ; R14...
	call 00096h		;7810   ; BIOS RDPSG - Reads value from PSG-register | ...RDPSG: la palanca y los botones (a nivel bajo)
	ld (0e010h),a		;7813   ; 0xE010
	ret			;7816

; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
pon_sonido:		; El sonido a cero (0xF000-0xF1AF), el mezclador del PSG a 0xB8 (tres tonos, sin ruido) y el ruido a 0; cuenta las voces de la tabla 0x7A41 (hasta 0xFFFF) en 0xF1AC: 13
	ld hl,0f000h		;7817
	ld de,0f001h		;781a   ; copiando cada byte en el siguiente...
	ld bc,001afh		;781d   ; ...0x1B0 bytes
	xor a			;7820
	ld (hl),a			;7821
	ldir		;7822
	ld a,0b8h		;7824   ; R7 = 0xB8: tonos en A, B y C; sin ruido
	ld (0f1abh),a		;7826   ; guardado en 0xF1AB
	ld e,a			;7829   ; R7...
	ld a,007h		;782a
	call 00093h		;782c   ; BIOS WRTPSG - Writes data to PSG-register | ...WRTPSG
	ld e,000h		;782f   ; R6 = 0: el ruido
	ld a,006h		;7831
	call 00093h		;7833   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,07a41h		;7836   ; la tabla de voces
	ld b,000h		;7839   ; B: cuantas
L_783B:
	ld a,(hl)			;783b   ; el byte bajo...
	inc hl			;783c
	cp 0ffh		;783d
	jr nz,L_7846		;783f
	ld a,(hl)			;7841   ; ...y el alto: 0xFFFF acaba
	cp 0ffh		;7842
	jr z,L_784A		;7844
L_7846:
	inc hl			;7846   ; el siguiente puntero
	inc b			;7847   ; una voz mas
	jr L_783B		;7848
L_784A:
	ld a,b			;784a
	ld (0f1ach),a		;784b   ; 0xF1AC
	ret			;784e
sonido_cuadro:		; Cada cuadro: la copia de los tres canales al PSG, la copia a cero de volumen, un paso de cada voz y el reparto de los canales
	call sonido_al_psg		;784f
	call sonido_calla		;7852   ; los volumenes a cero
	ld hl,0f000h		;7855   ; desde la voz 0
L_7858:
	push hl			;7858
	call voz		;7859   ; un paso de la voz
	pop hl			;785c
	inc l			;785d   ; la siguiente
	ld a,(0f1ach)		;785e   ; hasta 0xF1AC
	cp l			;7861
	jr nz,L_7858		;7862
	call reparte_canales		;7864   ; las tres que suenan, a los canales
	ret			;7867
sonido_al_psg:		; Los tres canales de 0xF1A0 (tono bajo, tono alto, volumen) a R0/R1/R8, R2/R3/R9 y R4/R5/R10
	ld hl,0f1a0h		;7868
	ld e,(hl)			;786b   ; el tono bajo del canal A...
	xor a			;786c
	call 00093h		;786d   ; BIOS WRTPSG - Writes data to PSG-register | ...a R0 (WRTPSG)
	inc l			;7870
	ld e,(hl)			;7871   ; el alto, a R1
	ld a,001h		;7872
	call 00093h		;7874   ; BIOS WRTPSG - Writes data to PSG-register
	inc l			;7877
	ld e,(hl)			;7878   ; el volumen, a R8
	ld a,008h		;7879
	call 00093h		;787b   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,0f1a3h		;787e   ; el canal B
	ld e,(hl)			;7881
	ld a,002h		;7882   ; R2
	call 00093h		;7884   ; BIOS WRTPSG - Writes data to PSG-register
	inc l			;7887
	ld e,(hl)			;7888
	ld a,003h		;7889   ; R3
	call 00093h		;788b   ; BIOS WRTPSG - Writes data to PSG-register
	inc l			;788e
	ld e,(hl)			;788f
	ld a,009h		;7890   ; R9
	call 00093h		;7892   ; BIOS WRTPSG - Writes data to PSG-register
	ld hl,0f1a6h		;7895   ; el canal C
	ld e,(hl)			;7898
	ld a,004h		;7899   ; R4
	call 00093h		;789b   ; BIOS WRTPSG - Writes data to PSG-register
	inc l			;789e
	ld e,(hl)			;789f
	ld a,005h		;78a0   ; R5
	call 00093h		;78a2   ; BIOS WRTPSG - Writes data to PSG-register
	inc l			;78a5
	ld e,(hl)			;78a6
	ld a,00ah		;78a7   ; R10
	call 00093h		;78a9   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;78ac
sonido_calla:		; Los tres volumenes de la copia a cero: un canal que nadie use queda callado
	xor a			;78ad
	ld (0f1a2h),a		;78ae   ; A a cero
	ld (0f1a5h),a		;78b1   ; B
	ld (0f1a8h),a		;78b4   ; C
	ret			;78b7
voz:		; Una voz (L = su numero): si se pide (0xF000 + voz, bit 0) y no suena ya (0xF100), o se pide con el bit 1 (desde el principio aunque suene), arranca con su puntero de 0x7A41; si suena, gasta la nota o lee la siguiente
	ld a,(hl)			;78b8
	rra			;78b9   ; bit 0: pedida
	jp nc,L_78F3		;78ba   ; no: a lo que suene
	rra			;78bd   ; bit 1: arranca aunque ya este sonando
	jr c,L_78CB		;78be   ; bit 1: sin mirar si suena
	inc h			;78c0   ; ya suena: la peticion se borra sin mas
	ld a,(hl)			;78c1   ; 0xF100 + voz: sonando?
	dec h			;78c2
	or a			;78c3
	jr z,L_78CB		;78c4   ; no: arranca
	ld (hl),000h		;78c6   ; si: la peticion se borra...
	jp L_78F3		;78c8   ; ...y sigue la que sonaba
L_78CB:
	ld (hl),000h		;78cb   ; suena (0xF100 + voz = 1)...
	inc h			;78cd   ; 0xF100 + voz...
	ld (hl),001h		;78ce   ; ...= 1
	ex de,hl			;78d0   ; ...desde el puntero de la tabla 0x7A41, en 0xF080/0xF0A0 + voz
	ld a,e			;78d1   ; la voz x 2
	add a,a			;78d2
	ld hl,07a41h		;78d3   ; en la tabla de voces
	add a,l			;78d6
	ld l,a			;78d7
	jr nc,L_78DB		;78d8
	inc h			;78da
L_78DB:
	dec d			;78db   ; D = 0xF0
	ld a,e			;78dc   ; 0xF080 + voz...
	add a,080h		;78dd
	ld e,a			;78df
	ld a,(hl)			;78e0   ; ...el byte bajo del puntero
	ld (de),a			;78e1
	inc hl			;78e2
	ld a,e			;78e3   ; 0xF0A0 + voz...
	add a,020h		;78e4
	ld e,a			;78e6
	ld a,(hl)			;78e7   ; ...el alto
	ld (de),a			;78e8
	ex de,hl			;78e9
	ld a,l			;78ea   ; 0xF0A0 - 0x80 = 0xF020 + voz
	sub 080h		;78eb   ; y la duracion (0xF020) a 0: lee ya
	ld l,a			;78ed
	ld (hl),000h		;78ee   ; la duracion a 0
	sub 020h		;78f0   ; HL = 0xF000 + voz
	ld l,a			;78f2
L_78F3:
	inc h			;78f3   ; sin sonar, nada
	ld a,(hl)			;78f4   ; 0xF100 + voz: suena?
	or a			;78f5
	ret z			;78f6   ; no: nada
	dec h			;78f7
	ld a,l			;78f8   ; 0xF020 + voz...
	add a,020h		;78f9
	ld l,a			;78fb
	ld a,(hl)			;78fc   ; la nota sigue: un cuadro menos y un paso de la envolvente
	or a			;78fd   ; ...la duracion: acabada?
	jr z,voz_lee		;78fe
	dec a			;7900   ; no: un cuadro menos
	ld (hl),a			;7901
	ld a,l			;7902   ; 0xF040 + voz: la envolvente
	add a,020h		;7903
	ld l,a			;7905
	jp voz_envolvente_paso		;7906
voz_lee:		; Lee la orden siguiente de la voz
	ld a,l			;7909
	add a,060h		;790a   ; 0xF080 + voz: el puntero
	ld l,a			;790c
	call voz_byte		;790d   ; el byte...
	jr voz_orden		;7910   ; ...y que es
voz_byte:		; El byte siguiente de la voz (puntero en 0xF080/0xF0A0 + voz) y el puntero un paso mas alla
	push de			;7912
	ld e,(hl)			;7913   ; el byte bajo del puntero
	ld a,l			;7914
	add a,020h		;7915   ; 0xF0A0 + voz...
	ld l,a			;7917
	ld d,(hl)			;7918   ; ...el alto
	ld a,(de)			;7919   ; el byte de la voz
	push af			;791a
	inc de			;791b   ; el puntero, un paso mas...
	ld (hl),d			;791c   ; ...guardado: alto...
	ld a,l			;791d   ; ...y bajo (0xF080)
	sub 020h		;791e
	ld l,a			;7920
	ld (hl),e			;7921
	pop af			;7922
	pop de			;7923
	ret			;7924
voz_orden:		; 0xF0-0xFF: ordenes; por debajo, una nota
	cp 0f0h		;7925
	jr c,voz_nota		;7927   ; por debajo de 0xF0: una nota
	cp 0ffh		;7929   ; 0xFF: fin
	jr z,voz_fin		;792b   ; 0xFF
	cp 0feh		;792d   ; 0xFE n: la unidad de duracion
	jr z,voz_tempo		;792f   ; 0xFE
	cp 0fdh		;7931   ; 0xFD dd: la envolvente
	jr z,voz_envolvente		;7933   ; 0xFD
	cp 0fch		;7935   ; 0xFC dd: salta
	jr z,voz_salta		;7937   ; 0xFC
	ret			;7939   ; 0xF0-0xFB: nada
voz_tempo:		; 0xFE n: la unidad de duracion de las notas (0xF120 + voz)
	call voz_byte		;793a
	ld b,a			;793d   ; la unidad
	inc h			;793e   ; 0xF180...
	ld a,l			;793f
	sub 060h		;7940   ; ...- 0x60 = 0xF120 + voz
	ld l,a			;7942
	ld (hl),b			;7943   ; guardada
	dec h			;7944
	jp voz_lee		;7945   ; y la orden siguiente
voz_envolvente:		; 0xFD dd: la envolvente de volumen (0xF140/0xF160 + voz)
	call voz_byte		;7948
	ld e,a			;794b   ; el byte bajo de la envolvente
	call voz_byte		;794c
	ld d,a			;794f   ; el alto
	inc h			;7950   ; 0xF180 - 0x40 = 0xF140 + voz...
	ld a,l			;7951
	sub 040h		;7952
	ld l,a			;7954
	ld (hl),e			;7955   ; ...bajo...
	ld a,l			;7956
	add a,020h		;7957
	ld l,a			;7959
	ld (hl),d			;795a   ; ...y 0xF160 alto
	dec h			;795b
	ld a,l			;795c   ; de vuelta a 0xF080
	sub 040h		;795d
	ld l,a			;795f
	jp voz_lee		;7960   ; y la orden siguiente
voz_fin:		; 0xFF: la voz deja de sonar
	inc h			;7963
	ld a,l			;7964   ; 0xF180 - 0x80 = 0xF100 + voz
	sub 080h		;7965
	ld l,a			;7967
	ld (hl),000h		;7968   ; ya no suena
	ret			;796a
voz_salta:		; 0xFC dd: sigue en dd
	call voz_byte		;796b
	ld e,a			;796e   ; el byte bajo del destino
	call voz_byte		;796f
	ld d,a			;7972   ; el alto
	ld (hl),e			;7973   ; al puntero: bajo (0xF080)...
	ld a,l			;7974
	add a,020h		;7975
	ld l,a			;7977
	ld (hl),d			;7978   ; ...y alto (0xF0A0)
	sub 080h		;7979
	ld l,a			;797b
	jp voz_lee		;797c   ; y la orden siguiente, alli
voz_nota:		; Una nota: los bits 0-1 son la duracion (1-4 unidades de 0xF120); los bits 2-7, la nota de la tabla 0x7A71 (el doble de su valor); 0xEC-0xEF es un silencio (envolvente 0x7A6F)
	push af			;797f
	and 003h		;7980   ; la duracion: (bits 0-1 + 1) x la unidad, menos 1
	inc a			;7982   ; 1-4
	ld b,a			;7983
	inc h			;7984   ; 0xF180...
	ld a,l			;7985
	sub 060h		;7986   ; ...- 0x60: 0xF120, la unidad
	ld l,a			;7988
	ld c,(hl)			;7989
	xor a			;798a
L_798B:
	add a,c			;798b   ; la unidad x (1-4)
	djnz L_798B		;798c
	dec h			;798e
	dec a			;798f   ; menos 1 (este cuadro ya cuenta)
	ld (hl),a			;7990   ; la duracion (0xF020 + voz)
	pop af			;7991
	and 0fch		;7992   ; 0xEC: silencio
	cp 0ech		;7994   ; 0xEC: silencio
	jp z,voz_silencio		;7996
	rrca			;7999   ; el tono de la tabla 0x7A71, el doble (una octava mas grave)
	ex de,hl			;799a   ; DE = 0xF020 + voz
	ld hl,07a71h		;799b   ; la tabla de tonos
	add a,l			;799e
	ld l,a			;799f
	jr nc,L_79A3		;79a0
	inc h			;79a2
L_79A3:
	ld c,(hl)			;79a3   ; el tono...
	inc hl			;79a4
	ld b,(hl)			;79a5
	sla c		;79a6   ; ...x 2
	rl b		;79a8
	ld a,e			;79aa   ; 0xF020 + 0xA0 = 0xF0C0 + voz...
	add a,0a0h		;79ab
	ld e,a			;79ad
	ld a,c			;79ae
	ld (de),a			;79af   ; ...el tono bajo
	ld a,e			;79b0   ; 0xF0E0 + voz...
	add a,020h		;79b1
	ld e,a			;79b3
	ld a,b			;79b4
	ld (de),a			;79b5   ; ...el alto
	ex de,hl			;79b6   ; la envolvente, desde su principio
	inc h			;79b7   ; 0xF1E0...
	ld a,l			;79b8
	sub 0a0h		;79b9   ; ...- 0xA0 = 0xF140 + voz: el principio de la envolvente...
	ld l,a			;79bb
	ld e,(hl)			;79bc
	ld a,l			;79bd
	add a,020h		;79be
	ld l,a			;79c0
	ld d,(hl)			;79c1   ; ...y 0xF160
	dec h			;79c2
	ld (hl),d			;79c3   ; a la envolvente actual: 0xF060...
	ld a,l			;79c4
	sub 020h		;79c5
	ld l,a			;79c7
	ld (hl),e			;79c8   ; ...y 0xF040
	jp voz_envolvente_paso		;79c9
voz_silencio:		; El silencio: la envolvente 0x7A6F (volumen 0)
	ld a,l			;79cc
	add a,020h		;79cd   ; 0xF040 + voz
	ld l,a			;79cf
	ld de,07a6fh		;79d0   ; la envolvente del silencio
	ld (hl),e			;79d3   ; en 0xF040...
	ld a,l			;79d4
	add a,020h		;79d5
	ld l,a			;79d7
	ld (hl),d			;79d8   ; ...y 0xF060
	ld a,l			;79d9
	sub 020h		;79da
	ld l,a			;79dc
voz_envolvente_paso:		; Un paso de la envolvente: 0x10 se queda en el ultimo volumen; 0x11 vuelve al principio; si no, es el volumen (0xF180 + voz)
	ld e,(hl)			;79dd
	ld a,l			;79de   ; el puntero de la envolvente...
	add a,020h		;79df
	ld l,a			;79e1
	ld d,(hl)			;79e2
	ld a,(de)			;79e3   ; ...su valor
	cp 010h		;79e4   ; 0x10: se queda
	jr z,L_79FA		;79e6
	cp 011h		;79e8   ; 0x11: al principio
	jr z,envolvente_vuelve		;79ea
	ld b,a			;79ec   ; el volumen
	inc de			;79ed   ; la envolvente un paso mas...
	ld (hl),d			;79ee
	ld a,l			;79ef
	sub 020h		;79f0
	ld l,a			;79f2
	ld (hl),e			;79f3   ; ...guardada
	inc h			;79f4   ; 0xF040 + 0x140 = 0xF180 + voz...
	ld a,l			;79f5
	add a,040h		;79f6
	ld l,a			;79f8
	ld (hl),b			;79f9   ; ...el volumen
L_79FA:
	ret			;79fa
envolvente_vuelve:		; 0x11: al principio de la envolvente
	inc h			;79fb
	ld a,l			;79fc   ; 0xF160 + voz
	ld c,a			;79fd
	sub 020h		;79fe   ; 0xF140 + voz
	ld l,a			;7a00
	ld e,(hl)			;7a01   ; el principio, bajo...
	ld l,c			;7a02
	ld d,(hl)			;7a03   ; ...y alto
	dec h			;7a04
	ld (hl),d			;7a05   ; a la envolvente actual (0xF060)...
	ld l,a			;7a06
	ld (hl),e			;7a07   ; ...(0xF040)
	jr voz_envolvente_paso		;7a08   ; y su primer valor
reparte_canales:		; Los tres canales del PSG para las tres primeras voces que suenen, por orden de numero: la voz mas baja manda
	ld hl,0f100h		;7a0a
	ld de,0f1a0h		;7a0d   ; la copia de los canales
	ld a,(0f1ach)		;7a10   ; cuantas voces
	ld b,a			;7a13
	ld c,003h		;7a14   ; 3 canales
L_7A16:
	ld a,(hl)			;7a16   ; suena?
	or a			;7a17
	jr z,L_7A23		;7a18
	push bc			;7a1a
	push hl			;7a1b
	call voz_a_canal		;7a1c   ; a su canal
	pop hl			;7a1f
	pop bc			;7a20
	dec c			;7a21   ; un canal menos: los tres ocupados, acabado
	ret z			;7a22
L_7A23:
	inc l			;7a23   ; la voz siguiente
	djnz L_7A16		;7a24
	ret			;7a26
voz_a_canal:		; Tono y volumen de una voz a la copia del canal (DE)
	dec h			;7a27
	ld a,l			;7a28   ; 0xF0C0 + voz...
	add a,0c0h		;7a29
	ld l,a			;7a2b
	ld a,(hl)			;7a2c   ; ...el tono bajo
	ld (de),a			;7a2d
	inc e			;7a2e
	ld a,l			;7a2f   ; 0xF0E0 + voz...
	add a,020h		;7a30
	ld l,a			;7a32
	ld a,(hl)			;7a33   ; ...el alto
	ld (de),a			;7a34
	inc e			;7a35
	inc h			;7a36   ; 0xF1E0 - 0x60 = 0xF180 + voz...
	ld a,l			;7a37
	sub 060h		;7a38
	ld l,a			;7a3a
	ld a,(hl)			;7a3b   ; ...el volumen (0-15)
	and 00fh		;7a3c
	ld (de),a			;7a3e
	inc e			;7a3f
	ret			;7a40

; ----------------------------------------------------------------------
; DATOS voces: Las 13 voces (punteros) y 0xFFFF: 0 vida extra, 1-3 el aviso de
;   la prisa (la 2 y la 3 son la misma), 4 ronda superada, 5 Mappy atrapado, 6
;   objeto cogido, 7 la onda, 8-9 la musica de la partida, 10-11 la de la
;   prisa, 12 la cama elastica
;   0x7a41..0x7a5d  (28 bytes)
DATA_voces:
	defb 0dfh,07ah,034h,07bh,062h,07bh,062h,07bh,0f2h,07ah,006h,07bh,01eh,07bh,090h,07bh	; 7a41  .z4{b{b{.z.{.{.{
	defb 0c3h,07bh,0e6h,07dh,0beh,07bh,0e1h,07dh,0c6h,07fh,0ffh,0ffh	; 7a51  .{.}.{.}....

; ----------------------------------------------------------------------
; DATOS envolventes: Envolventes de volumen: 0x7A5D 10 fijo; 0x7A5F 10, 10, 4,
;   4 en bucle; 0x7A64 10 fijo (no la pide ninguna voz); 0x7A66 9 fijo; 0x7A68
;   9, 9, 4, 4 en bucle; 0x7A6D 9 fijo; 0x7A6F 0 (el silencio)
;   0x7a5d..0x7a71  (20 bytes)
DATA_envolventes:
	defb 00ah,010h,00ah,00ah,004h,004h,011h,00ah,010h,009h,010h,009h,009h,004h,004h,011h	; 7a5d  ................
	defb 009h,010h,000h,010h	; 7a6d

; ----------------------------------------------------------------------
; DATOS tonos: 55 tonos del PSG, de 0x3F8 a la mitad: se usan al doble
;   0x7a71..0x7adf  (110 bytes)
DATA_tonos:
	defb 0f8h,003h,0bfh,003h,089h,003h,056h,003h,026h,003h,0fah,002h,0ceh,002h,0a6h,002h	; 7a71  ......V.&.......
	defb 080h,002h,05ch,002h,03ah,002h,01ah,002h,0fch,001h,0dfh,001h,0c4h,001h,0abh,001h	; 7a81  ..\.:...........
	defb 093h,001h,07dh,001h,067h,001h,053h,001h,040h,001h,02eh,001h,01dh,001h,00dh,001h	; 7a91  ..}.g.S.@.......
	defb 0feh,000h,0f0h,000h,0e2h,000h,0d6h,000h,0cah,000h,0beh,000h,0b4h,000h,0aah,000h	; 7aa1  ................
	defb 0a0h,000h,097h,000h,08fh,000h,087h,000h,07fh,000h,078h,000h,071h,000h,06bh,000h	; 7ab1  ..........x.q.k.
	defb 065h,000h,05fh,000h,05ah,000h,055h,000h,050h,000h,04bh,000h,047h,000h,043h,000h	; 7ac1  e._.Z.U.P.K.G.C.
	defb 03fh,000h,03ch,000h,039h,000h,035h,000h,032h,000h,02fh,000h,02dh,000h	; 7ad1  ?.<.9.5.2./.-.

; ----------------------------------------------------------------------
; DATOS voz_0: Vida extra: 10 notas
;   0x7adf..0x7af2  (19 bytes)
DATA_voz_0:
	defb 0feh,004h,0fdh,05dh,07ah,0a6h,098h,08ah,098h,0a7h,0afh,0fdh,05fh,07ah,0b7h,0b7h	; 7adf  ...]z......._z..
	defb 0b7h,0efh,0ffh	; 7aef

; ----------------------------------------------------------------------
; DATOS voz_4: Ronda superada: 14 notas
;   0x7af2..0x7b06  (20 bytes)
DATA_voz_4:
	defb 0feh,004h,0fdh,05dh,07ah,08ah,090h,09ah,088h,07dh,0edh,075h,0edh,0efh,085h,0edh	; 7af2  ...]z....}.u....
	defb 089h,0efh,0edh,0ffh	; 7b02

; ----------------------------------------------------------------------
; DATOS voz_5: Mappy atrapado: 12 notas
;   0x7b06..0x7b1e  (24 bytes)
DATA_voz_5:
	defb 0feh,004h,0fdh,05dh,07ah,08ah,0a4h,09ah,088h,0a6h,098h,08ah,07ch,0fdh,05fh,07ah	; 7b06  ...]z.......|._z
	defb 07bh,07bh,0fdh,05dh,07ah,077h,0efh,0ffh	; 7b16  {{.]zw..

; ----------------------------------------------------------------------
; DATOS voz_6: Objeto cogido (y al encender): 16 notas que bajan
;   0x7b1e..0x7b34  (22 bytes)
DATA_voz_6:
	defb 0feh,001h,0fdh,05dh,07ah,0c0h,0bch,0b8h,0b4h,0b0h,0ach,0a8h,0a4h,0c0h,0bch,0b8h	; 7b1e  ...]z...........
	defb 0b4h,0b0h,0ach,0a8h,0a4h,0ffh	; 7b2e

; ----------------------------------------------------------------------
; DATOS voz_1: El aviso de la prisa, la sirena: 40 notas
;   0x7b34..0x7b62  (46 bytes)
DATA_voz_1:
	defb 0feh,001h,0fdh,05dh,07ah,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h	; 7b34  ...]z...........
	defb 0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h	; 7b44  ................
	defb 0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0c2h,0c6h,0ffh	; 7b54  ..............

; ----------------------------------------------------------------------
; DATOS voz_2_3: El aviso de la prisa, las otras dos voces (las dos con este
;   mismo puntero)
;   0x7b62..0x7b90  (46 bytes)
DATA_voz_2_3:
	defb 0feh,001h,0fdh,05dh,07ah,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh	; 7b62  ...]z...........
	defb 0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh	; 7b72  ................
	defb 0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,0ffh	; 7b82  ..............

; ----------------------------------------------------------------------
; DATOS voz_7: La onda: 40 notas
;   0x7b90..0x7bbe  (46 bytes)
DATA_voz_7:
	defb 0feh,002h,0fdh,05dh,07ah,088h,090h,098h,0a4h,0ach,0b8h,0ach,0a4h,098h,090h,088h	; 7b90  ...]z...........
	defb 090h,098h,0a4h,0ach,0b8h,0ach,0a4h,098h,090h,088h,090h,098h,0a4h,0ach,0b8h,0ach	; 7ba0  ................
	defb 0a4h,098h,090h,088h,090h,098h,0a4h,0ach,0b8h,0ach,0a4h,098h,090h,0ffh	; 7bb0  ..............

; ----------------------------------------------------------------------
; DATOS voz_10: La musica de la prisa, voz 1: unidad 3 (en vez de 4) y salta a
;   la de la partida
;   0x7bbe..0x7bc3  (5 bytes)
DATA_voz_10:
	defb 0feh,003h,0fch,0c5h,07bh	; 7bbe

; ----------------------------------------------------------------------
; DATOS voz_8: La musica de la partida, voz 1: 440 notas; acaba y la partida
;   la vuelve a pedir
;   0x7bc3..0x7de1  (542 bytes)
DATA_voz_8:
	defb 0feh,004h,0fdh,066h,07ah,07bh,09bh,097h,09bh,0fdh,068h,07ah,09fh,09eh,09bh,09bh	; 7bc3  ...fz{....hz....
	defb 098h,0fdh,066h,07ah,093h,09bh,092h,088h,07eh,0fdh,068h,07ah,093h,093h,093h,093h	; 7bd3  ..fz....~.hz....
	defb 090h,0fdh,066h,07ah,0efh,093h,08fh,093h,0fdh,068h,07ah,09bh,09ah,093h,093h,090h	; 7be3  ..fz.....hz.....
	defb 0fdh,066h,07ah,08bh,093h,08ah,07fh,0fdh,068h,07ah,077h,077h,077h,077h,074h,0fdh	; 7bf3  .fz.....hzwwwwt.
	defb 066h,07ah,06ah,074h,08ah,068h,076h,088h,06ah,088h,06eh,07ch,08ah,070h,07eh,088h	; 7c03  fzjt.hv.j.n|.p~.
	defb 072h,088h,0edh,0edh,09ah,094h,091h,0edh,076h,08ah,0edh,089h,0edh,085h,0edh,07dh	; 7c13  r.......v......}
	defb 0edh,07bh,09bh,097h,09bh,0fdh,068h,07ah,09fh,09eh,09bh,09bh,098h,0fdh,066h,07ah	; 7c23  .{....hz......fz
	defb 093h,09bh,092h,088h,07eh,0fdh,068h,07ah,093h,093h,093h,093h,090h,0fdh,066h,07ah	; 7c33  ....~.hz......fz
	defb 0efh,093h,08fh,093h,0fdh,068h,07ah,09bh,09ah,093h,093h,090h,0fdh,066h,07ah,08bh	; 7c43  .....hz......fz.
	defb 093h,08ah,07fh,0fdh,068h,07ah,077h,077h,077h,077h,074h,0fdh,066h,07ah,06ah,074h	; 7c53  ....hzwwwwt.fzjt
	defb 08ah,068h,076h,088h,06ah,088h,06eh,07ch,08ah,070h,07eh,088h,072h,088h,0edh,0edh	; 7c63  .hv.j.n|.p~.r...
	defb 09ah,094h,091h,0edh,076h,08ah,0edh,089h,0edh,085h,0edh,07dh,0edh,03bh,03bh,04bh	; 7c73  ....v......}.;;K
	defb 049h,055h,05fh,06bh,06bh,05fh,057h,057h,05fh,05fh,04bh,057h,057h,057h,033h,033h	; 7c83  IU_kk_WW__KWWW33
	defb 043h,041h,04dh,057h,063h,063h,057h,04fh,04fh,057h,057h,043h,04fh,04fh,04fh,05ah	; 7c93  CAMWccWOOWWCOOOZ
	defb 060h,06ah,058h,062h,068h,06eh,060h,06ah,06ch,076h,068h,06eh,074h,07eh,06ch,076h	; 7ca3  `jXbhn`jlvhnt~lv
	defb 07ch,086h,074h,07eh,084h,08ah,090h,09bh,096h,098h,096h,098h,096h,098h,07bh,09bh	; 7cb3  |.t~..........{.
	defb 097h,09bh,0fdh,068h,07ah,09fh,09eh,09bh,09bh,098h,0fdh,066h,07ah,093h,09bh,092h	; 7cc3  ...hz......fz...
	defb 088h,07eh,0fdh,068h,07ah,093h,093h,093h,093h,090h,0fdh,066h,07ah,0efh,093h,08fh	; 7cd3  .~.hz......fz...
	defb 093h,0fdh,068h,07ah,09bh,09ah,093h,093h,090h,0fdh,066h,07ah,08bh,093h,08ah,07fh	; 7ce3  ..hz......fz....
	defb 0fdh,068h,07ah,077h,077h,077h,077h,074h,0fdh,066h,07ah,06ah,074h,08ah,068h,076h	; 7cf3  .hzwwwwt.fzjt.hv
	defb 088h,06ah,088h,06eh,07ch,08ah,070h,07eh,088h,072h,088h,0edh,0edh,09ah,094h,091h	; 7d03  .j.n|.p~.r......
	defb 0edh,076h,08ah,0edh,089h,0edh,085h,0edh,07dh,0edh,0efh,09bh,097h,09bh,09fh,09bh	; 7d13  .v......}.......
	defb 097h,09bh,07fh,0b7h,0afh,09bh,08bh,08bh,08bh,0efh,0efh,093h,08fh,093h,09bh,093h	; 7d23  ................
	defb 09bh,0a3h,077h,0a7h,09fh,09bh,093h,0efh,097h,097h,0efh,09bh,097h,09bh,09fh,09bh	; 7d33  ..w.............
	defb 097h,09bh,0efh,08bh,09bh,0a7h,0b6h,0ach,0b6h,0afh,0ach,0aah,0ach,0efh,0bbh,0bbh	; 7d43  ................
	defb 0aeh,098h,0a6h,0ach,09ah,0a4h,0aeh,094h,09ah,08bh,088h,087h,07fh,077h,08bh,0edh	; 7d53  .............w..
	defb 089h,0efh,0eeh,07bh,09bh,097h,09bh,0fdh,068h,07ah,09fh,09eh,09bh,09bh,098h,0fdh	; 7d63  ...{....hz......
	defb 066h,07ah,093h,09bh,092h,088h,07eh,0fdh,068h,07ah,093h,093h,093h,093h,090h,0fdh	; 7d73  fz....~.hz......
	defb 066h,07ah,0efh,093h,08fh,093h,0fdh,068h,07ah,09bh,09ah,093h,093h,090h,0fdh,066h	; 7d83  fz.....hz......f
	defb 07ah,08bh,093h,08ah,07fh,0fdh,068h,07ah,077h,077h,077h,077h,074h,0fdh,066h,07ah	; 7d93  z.....hzwwwwt.fz
	defb 06ah,074h,08ah,068h,076h,088h,06ah,088h,06eh,07ch,08ah,070h,07eh,088h,072h,088h	; 7da3  jt.hv.j.n|.p~.r.
	defb 08ah,090h,09ah,088h,07dh,0edh,075h,0edh,0efh,085h,0edh,089h,0efh,0edh,05ah,060h	; 7db3  ....}.u.......Z`
	defb 06ah,058h,062h,068h,06eh,060h,06ah,06ch,076h,068h,06eh,074h,07eh,06ch,076h,07ch	; 7dc3  jXbhn`jlvhnt~lv|
	defb 086h,074h,07eh,084h,08ah,090h,09bh,096h,098h,096h,098h,096h,098h,0ffh	; 7dd3  .t~...........

; ----------------------------------------------------------------------
; DATOS voz_11: La musica de la prisa, voz 2: unidad 3 y salta a la de la
;   partida
;   0x7de1..0x7de6  (5 bytes)
DATA_voz_11:
	defb 0feh,003h,0fch,0e8h,07dh	; 7de1

; ----------------------------------------------------------------------
; DATOS voz_9: La musica de la partida, voz 2: 474 notas
;   0x7de6..0x7fc6  (480 bytes)
DATA_voz_9:
	defb 0feh,004h,0fdh,06dh,07ah,07fh,0efh,06bh,0eeh,07eh,0ech,07ch,06ah,0ech,07eh,084h	; 7de6  ...mz..k.~.|j.~.
	defb 08eh,0ech,093h,0efh,07fh,0eeh,092h,0ech,090h,08ah,0ech,086h,0ech,07eh,0ech,077h	; 7df6  .............~.w
	defb 0efh,063h,0eeh,076h,0ech,074h,062h,0ech,076h,07ch,086h,0ech,08bh,0efh,077h,0eeh	; 7e06  .c.v.tb.v|....w.
	defb 08ah,0ech,088h,076h,0ech,072h,0ech,06eh,0ech,05bh,08bh,05bh,08bh,063h,093h,067h	; 7e16  ...v.r.n.[.[.c.g
	defb 097h,06bh,0efh,0efh,076h,08bh,0ech,089h,0edh,091h,0edh,095h,0edh,07fh,0efh,06bh	; 7e26  .k..v..........k
	defb 0eeh,07eh,0ech,07ch,06ah,0ech,07eh,084h,08eh,0ech,093h,0efh,07fh,0eeh,092h,0ech	; 7e36  .~.|j.~.........
	defb 090h,08ah,0ech,086h,0ech,07eh,0ech,077h,0efh,063h,0eeh,076h,0ech,074h,062h,0ech	; 7e46  .....~.w.c.v.tb.
	defb 076h,07ch,086h,0ech,08bh,0efh,077h,0eeh,08ah,0ech,088h,076h,0ech,072h,0ech,06eh	; 7e56  v|....w....v.r.n
	defb 0ech,05bh,08bh,05bh,08bh,063h,093h,067h,097h,06bh,0efh,0efh,076h,08bh,0ech,089h	; 7e66  .[.[.c.g.k..v...
	defb 0edh,091h,0edh,095h,0edh,09bh,0efh,087h,0eeh,09ah,0ech,098h,096h,0ech,08eh,0ech	; 7e76  ................
	defb 086h,0ech,099h,0edh,0a1h,0edh,0a9h,0edh,0b5h,0edh,0cah,0c8h,0c6h,0ech,0beh,0ech	; 7e86  ................
	defb 0b6h,0ech,093h,0efh,07fh,0eeh,092h,0ech,090h,08eh,0ech,086h,0ech,07eh,0ech,091h	; 7e96  .............~..
	defb 0edh,099h,0edh,0a1h,0edh,0adh,0edh,0c2h,0c0h,0beh,0ech,0b6h,0ech,0aeh,0ech,05bh	; 7ea6  ...............[
	defb 08bh,063h,093h,06bh,09bh,06fh,09fh,077h,0a7h,07fh,0afh,085h,0edh,085h,0edh,079h	; 7eb6  .c.k.o.w.......y
	defb 0edh,069h,0edh,07fh,0efh,06bh,0eeh,07eh,0ech,07ch,06ah,0ech,07eh,084h,08eh,0ech	; 7ec6  .i...k.~.|j.~...
	defb 093h,0efh,07fh,0eeh,092h,0ech,090h,08ah,0ech,086h,0ech,07eh,0ech,077h,0efh,063h	; 7ed6  ...........~.w.c
	defb 0eeh,076h,0ech,074h,062h,0ech,076h,07ch,086h,0ech,08bh,0efh,077h,0eeh,08ah,0ech	; 7ee6  .v.tb.v|....w...
	defb 088h,076h,0ech,072h,0ech,06eh,0ech,05bh,08bh,05bh,08bh,063h,093h,067h,097h,06bh	; 7ef6  .v.r.n.[.[.c.g.k
	defb 0efh,0efh,076h,08bh,0ech,089h,0edh,091h,0edh,095h,0edh,09bh,0efh,087h,0eeh,09ah	; 7f06  ..v.............
	defb 0ech,098h,086h,0ech,09ah,0a0h,0aah,0ech,0afh,0efh,09bh,0eeh,0aeh,0ech,0ach,0a6h	; 7f16  ................
	defb 0ech,0a2h,0a0h,09ah,0ech,093h,0efh,07fh,0eeh,092h,0ech,090h,07eh,0ech,092h,098h	; 7f26  ............~...
	defb 0a2h,0ech,0a7h,0efh,0efh,0efh,0efh,0efh,0a7h,0a7h,09bh,0efh,087h,0eeh,09ah,0ech	; 7f36  ................
	defb 098h,09eh,0ech,09ah,098h,092h,0ech,08bh,0efh,09bh,0a7h,0afh,0bfh,0bfh,0afh,09fh	; 7f46  ................
	defb 09fh,09fh,09fh,0a7h,0a7h,0a7h,0a7h,08bh,087h,07fh,077h,08bh,0edh,089h,0efh,0eeh	; 7f56  ..........w.....
	defb 07fh,0efh,06bh,0eeh,07eh,0ech,07ch,06ah,0ech,07eh,084h,08eh,0ech,093h,0efh,07fh	; 7f66  ..k.~.|j.~......
	defb 0eeh,092h,0ech,090h,08ah,0ech,086h,0ech,07eh,0ech,077h,0efh,063h,0eeh,076h,0ech	; 7f76  ........~.w.c.v.
	defb 074h,062h,0ech,076h,07ch,086h,0ech,08bh,0efh,077h,0eeh,08ah,0ech,088h,076h,0ech	; 7f86  tb.v|....w....v.
	defb 072h,0ech,06eh,0ech,05bh,08bh,05bh,08bh,063h,093h,067h,097h,08ah,090h,09ah,088h	; 7f96  r.n.[.[.c.g.....
	defb 07dh,0edh,075h,0edh,076h,07ch,085h,0edh,089h,0efh,0edh,05bh,08bh,063h,093h,06bh	; 7fa6  }.u.v|.....[.c.k
	defb 09bh,06fh,09fh,077h,0a7h,07fh,0afh,085h,0edh,085h,0edh,079h,0edh,069h,0edh,0ffh	; 7fb6  .o.w.......y.i..

; ----------------------------------------------------------------------
; DATOS voz_12: La cama elastica: 5 notas que suben
;   0x7fc6..0x7fd1  (11 bytes)
DATA_voz_12:
	defb 0feh,001h,0fdh,05dh,07ah,080h,084h,088h,08ch,093h,0ffh	; 7fc6  ...]z......

; ----------------------------------------------------------------------
; DATOS relleno_final: 47 bytes a 0xFF hasta el final del cartucho
;   0x7fd1..0x8000  (47 bytes)
DATA_relleno_final:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fd1  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fe1  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7ff1  ...............
