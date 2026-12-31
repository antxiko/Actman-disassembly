; ==========================================================================
; Actman - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x8010
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0xaa4b  (10811 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE =====
; ----------------------------------------------------------------------
inicio:		; borra la memoria y carga los dibujos
	di			;8010   ; nada de interrupciones todavia
	ld a,0c3h		;8011   ; un JP
	ld (0fd9ah),a		;8013   ; el gancho de la interrupcion
	ld hl,interrupcion		;8016
	ld (0fd9bh),hl		;8019   ; el gancho de la interrupcion: adonde salta
	ei			;801c
	ld de,04000h		;801d
	ld hl,00000h		;8020   ; en los dibujos de los caracteres, tercio 1
	xor a			;8023   ; los 16 KB de la VRAM
	call llena_la_vram		;8024   ; DE veces A, desde HL
	call copia_las_letras		;8027   ; las cifras y las letras, de la BIOS a la VRAM
	ld sp,0f000h		;802a
	ld hl,0e000h		;802d   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
	ld de,0e001h		;8030   ; la lista: donde esta el primero
	ld (hl),000h		;8033   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
	ld bc,00fffh		;8035
	ldir		;8038
	ld b,007h		;803a   ; siete cifras del record
	ld hl,0e312h		;803c   ; el record, en caracteres
	call llena		;803f   ; escribe A en B bytes desde HL
	call pone_los_registros		;8042   ; los registros del chip de video
	call carga_caracteres		;8045   ; los caracteres y sus colores, en los tres tercios
	call carga_sprites		;8048   ; los sprites de los enemigos, y los girados
	ld hl,0e000h		;804b   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
	ld (0e1ebh),hl		;804e   ; que sprite se dibuja primero
	ld a,030h		;8051   ; el caracter "0"
	ld b,015h		;8053   ; los tres marcadores
	ld hl,0e304h		;8055   ; los puntos del primero, en caracteres
	call llena		;8058   ; escribe A en B bytes desde HL
	call portada		;805b   ; escribe la portada y espera
otra_vez_al_menu:
	ld hl,01800h		;805e   ; fila 0, columna 0
	ld de,00300h		;8061
	ld a,002h		;8064   ; el caracter vacio
	call llena_la_vram		;8066   ; DE veces A, desde HL
	ld hl,0e29dh		;8069   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld b,010h		;806c
	xor a			;806e
	ld (0e388h),a		;806f   ; bit 0, juega la demostracion
	call llena		;8072   ; escribe A en B bytes desde HL
	ld a,08dh		;8075   ; un trozo del dibujo sin poner
	ld b,028h		;8077   ; los dos dibujos, de veinte
	ld hl,0e319h		;8079   ; el dibujo del primero: veinte trozos
	call llena		;807c   ; escribe A en B bytes desde HL
	call abre_las_voces		;807f   ; tono si y ruido no, en las tres
	call calla_todo		;8082   ; para la musica y los ruidos
	call musica_del_menu		;8085   ; las dos voces
	call menu		;8088   ; escribe el menu
en_el_menu:		; Hasta que se elige, o hasta que se acaba la musica
	call espera_marca		;808b   ; apaga la marca de la interrupcion
L_808E:
	bit 0,(hl)		;808e
	jr z,L_808E		;8090
	call elige_en_el_menu		;8092   ; mueve la bola y mira el boton
	ld a,(0e29dh)		;8095   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	and 00fh		;8098   ; ya ha elegido
	jr nz,empieza_la_partida		;809a
	call suena		;809c   ; las tres voces, una detras de otra
	ld a,(0e39eh)		;809f   ; la primera voz: 0, callada; si no, que suena
	and a			;80a2
	jr nz,en_el_menu		;80a3   ; mientras suene la musica, espera
	ld hl,0e388h		;80a5   ; bit 0, juega la demostracion
	set 0,(hl)		;80a8   ; despues, la demostracion
	ld hl,0b404h		;80aa   ; teclas de la demostracion
	ld (0e389h),hl		;80ad   ; por donde va la demostracion
	ld a,(hl)			;80b0
	ld (0e38bh),a		;80b1   ; la tecla de la demostracion, y cuanto dura
	call elige_en_el_menu		;80b4   ; mueve la bola y mira el boton
empieza_la_partida:
	call calla_todo		;80b7   ; para la musica y los ruidos
	call borra_la_pantalla		;80ba   ; la llena de caracteres vacios
	call pinta_los_marcadores		;80bd   ; los puntos, los letreros y los dos dibujos
	ld hl,0e388h		;80c0   ; bit 0, juega la demostracion
	bit 0,(hl)		;80c3   ; ¿es la demostracion?
	jr nz,otra_pantalla		;80c5
	ld a,030h		;80c7   ; los puntos, a cero
	ld b,00eh		;80c9
	ld hl,0e304h		;80cb   ; los puntos del primero, en caracteres
	call llena		;80ce   ; escribe A en B bytes desde HL
otra_pantalla:
	ld ix,0e000h		;80d1   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
	ld de,0e0aah		;80d5   ; los datos de los sprites: el jugador
	ld hl,0b130h		;80d8   ; lista de sprites
	ld b,(hl)			;80db   ; 31 sprites
	inc hl			;80dc
	call monta_la_lista		;80dd   ; monta la lista de los sprites
	xor a			;80e0
	ld (0e1bah),a		;80e1   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	call prepara_la_pantalla		;80e4   ; los marcadores, los enemigos y el decorado
	call calla_todo		;80e7   ; para la musica y los ruidos
	call esconde_todo		;80ea   ; esconde todos los sprites
	ld a,006h		;80ed   ; lo que tardan las cosas al principio
	ld (0e296h),a		;80ef   ; lo que falta para que se mueva el agua
	ld (0e198h),a		;80f2   ; lo que falta para que ande el jugador
	ld (0e1edh),a		;80f5   ; 1, en marcha; 0, en pausa
	ld (0e1eeh),a		;80f8   ; la tecla de pausa ya estaba pulsada
	ld a,010h		;80fb
	ld (0e1fbh),a		;80fd   ; lo que falta para que salga el delfin
	ld (0e1fch),a		;8100   ; lo que falta para que salte solo
	call prepara_las_armas		;8103   ; las cuentas, y su color normal
	call cuenta_del_arma		;8106   ; vuelve a empezar su cuenta
	call vacia_los_armarios		;8109   ; quita las armas
	ld a,008h		;810c
	ld (0e1f9h),a		;810e   ; lo que falta de la patada
	ld (0e294h),a		;8111   ; lo que falta de la espada
	ld (0e301h),a		;8114   ; lo que falta para que salgan
	ld a,001h		;8117
	ld (0e19ch),a		;8119   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld (0e1f2h),a		;811c   ; lo que falta para que avance por el cable
	ld (0e225h),a		;811f   ; lo que falta para que anden las ratas
	ld (0e1fah),a		;8122   ; lo que falta para que ande el delfin
	ld (0e28fh),a		;8125   ; lo que falta para que avancen
	ld (0e300h),a		;8128   ; lo que falta para que anden las culebras
	ld (0e265h),a		;812b   ; lo que falta para que anden las chispas
	ld (0e29bh),a		;812e   ; lo que falta para mirar los choques
	ld (0e38eh),a		;8131   ; lo que falta para que parpadee quien lo ha matado
	ld (0e1b4h),a		;8134   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	call pierde_el_arma		;8137   ; se queda sin ella
	xor a			;813a   ; y a cero todo lo demas
	ld (0e1f1h),a		;813b   ; 1, baja por un cable
	ld (0e1f3h),a		;813e   ; 1, esta dando una patada
	ld (0e1f4h),a		;8141   ; el boton de la patada
	ld (0e1f5h),a		;8144   ; el boton
	ld (0e1f6h),a		;8147   ; el boton del hacha
	ld (0e1f7h),a		;814a   ; el boton de la espada
	ld (0e1f8h),a		;814d   ; el boton en el menu
	ld (0e28eh),a		;8150   ; cuantas hachas van por el aire
	ld (0e38dh),a		;8153   ; bit 0, lo ha matado un enemigo; 1, una trampa
	ld (0e1adh),a		;8156   ; el armario de la izquierda: que arma tiene
	ld (0e1b2h),a		;8159   ; el armario de la derecha: que arma tiene
	ld (0e1b4h),a		;815c   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	ld (0e297h),a		;815f   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	call pierde_el_arma		;8162   ; se queda sin ella
	ld a,002h		;8165
	ld (0e268h),a		;8167   ; lo que falta, cuenta larga
	ld hl,0e1bbh		;816a   ; donde pueden caer las piezas del premio
	ld (hl),010h		;816d   ; donde pueden caer las piezas del premio
	ld hl,0e1e9h		;816f   ; lo que falta para que baje el tiempo del premio
	ld (hl),a			;8172   ; lo que falta para que baje el tiempo del premio
	ld hl,0b254h		;8173   ; cuentas del principio
	ld c,(hl)			;8176   ; 33 cuentas mas
	ld b,000h		;8177
	ld de,0e226h		;8179   ; las cuentas de los demas enemigos
	inc hl			;817c
	ldir		;817d
	call jugador_en_su_sitio		;817f   ; pone al jugador a la izquierda, en el piso del medio
	call pinta_el_agua		;8182   ; ocho veces cuatro caracteres
	call espera_marca		;8185   ; apaga la marca de la interrupcion

; ----------------------------------------------------------------------
; ===== LA PARTIDA =====
; ----------------------------------------------------------------------
cada_interrupcion:		; espera a la interrupcion y da una vuelta al juego
	ld hl,0e385h		;8188   ; bit 0, ha habido interrupcion
L_818B:
	bit 0,(hl)		;818b   ; bit 0, ha habido interrupcion
	jr z,L_818B		;818d
	call espera_marca		;818f   ; apaga la marca de la interrupcion
	ld a,(0e386h)		;8192   ; el estado del chip de video
	call que_sprite_primero		;8195   ; si no caben cuatro en una linea, cambia por cual se empieza
	call pausa_y_salida		;8198   ; ESC para; CTRL y STOP, al menu
	ld a,(0e1edh)		;819b   ; 1, en marcha; 0, en pausa
	and a			;819e
	jp z,toca_la_musica		;819f   ; en pausa solo suena
	call corta_la_demostracion		;81a2   ; NZ, si se aprieta algo
	jp nz,otra_vez_al_menu		;81a5   ; cualquier tecla corta la demostracion
	call pinta_los_sprites		;81a8   ; los copia a la VRAM, siguiendo la lista
	call mueve_el_agua		;81ab   ; las olas, cada catorce interrupciones
	call mira_el_record		;81ae   ; si los puntos pasan del record, lo cambia
	call mira_como_va		;81b1   ; si ha muerto o ha acabado la pantalla, espera a la musica
	ld a,(0e297h)		;81b4   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	bit 2,a		;81b7   ; otra vida, u otra pantalla
	jp nz,otra_pantalla		;81b9
	bit 4,a		;81bc   ; al menu
	jp nz,otra_vez_al_menu		;81be
	and 0e1h		;81c1   ; muere, o se ha pasado
	jr nz,toca_la_musica		;81c3
	ld a,(0e1bah)		;81c5   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	bit 7,a		;81c8   ; en la de premio no hay enemigos
	jr nz,mueve_al_jugador		;81ca
	bit 6,a		;81cc   ; ¿va a empezar el premio?
	jr nz,toca_la_musica		;81ce
	call mira_los_choques		;81d0   ; si algun enemigo toca al jugador
	call mueve_los_armarios		;81d3   ; cada cierto tiempo sale un arma, y al rato se va
	call coge_un_arma		;81d6   ; si el jugador esta en un armario
	call mueve_a_los_enemigos		;81d9   ; cada clase que haya en esta pantalla
	call mueve_los_estallidos		;81dc   ; sus cinco dibujos
	call espada		;81df   ; con el boton y la espada, un golpe
	call hacha		;81e2   ; con el boton y el hacha, lanza una; hasta dos a la vez
mueve_al_jugador:
	call patada		;81e5   ; con el boton y sin armas, una patada
	call baja_por_el_cable		;81e8   ; cada seis interrupciones, un paso
	call anda_el_jugador		;81eb   ; un paso, segun el mando
toca_la_musica:
	call suena		;81ee   ; las tres voces, una detras de otra
	jp cada_interrupcion		;81f1   ; espera a la interrupcion y da una vuelta al juego
espera_marca:		; apaga la marca de la interrupcion
	di			;81f4
	ld hl,0e385h		;81f5   ; bit 0, ha habido interrupcion
	res 0,(hl)		;81f8   ; bit 0, ha habido interrupcion
	ei			;81fa
	ret			;81fb
interrupcion:		; solo mira el chip de video y pone una marca
	call 0013eh		;81fc   ; BIOS RDVDP - Reads VDP status register
	ld (0e386h),a		;81ff   ; el estado del chip de video
	ld hl,0e385h		;8202   ; bit 0, ha habido interrupcion
	set 0,(hl)		;8205   ; bit 0, ha habido interrupcion
	ret			;8207
jugador_en_su_sitio:		; pone al jugador a la izquierda, en el piso del medio
	ld a,010h		;8208
	ld (0e1efh),a		;820a   ; la columna del jugador, en puntos
	ld a,058h		;820d
	ld (0e1f0h),a		;820f   ; la linea del jugador, en puntos
	xor a			;8212
	ld b,003h		;8213
	call esconde_sprites		;8215   ; pone A en la marca de B sprites
	ld a,001h		;8218
	call busca_el_sprite		;821a   ; IX, a los datos del sprite numero A
	call coloca_al_jugador		;821d   ; sus tres sprites, en su sitio
	call va_a_la_derecha		;8220   ; cuatro puntos a la derecha
	call pinta_los_sprites		;8223   ; los copia a la VRAM, siguiendo la lista
	ret			;8226
mueve_a_los_enemigos:		; cada clase que haya en esta pantalla
	ld a,(0e19ah)		;8227   ; que enemigos hay: un bit por clase
	bit 0,a		;822a   ; las ratas
	call nz,mueve_las_ratas		;822c   ; dentro de su jaula, y fuera
	ld a,(0e19ah)		;822f   ; que enemigos hay: un bit por clase
	bit 1,a		;8232   ; los pajaros
	call nz,mueve_los_pajaros		;8234   ; cruzan la pantalla y se tiran a por el jugador
	ld a,(0e19ah)		;8237   ; que enemigos hay: un bit por clase
	bit 2,a		;823a   ; el delfin
	call nz,mueve_los_delfines		;823c   ; nadan por el agua y saltan a por el jugador
	ld a,(0e19ah)		;823f   ; que enemigos hay: un bit por clase
	bit 3,a		;8242   ; las bolas
	call nz,mueve_las_bolas		;8244   ; botan por los pisos
	ld a,(0e19ah)		;8247   ; que enemigos hay: un bit por clase
	bit 4,a		;824a   ; las culebras
	call nz,mueve_las_culebras		;824c   ; van por los postes y los cables hacia el jugador
	ld a,(0e19ah)		;824f   ; que enemigos hay: un bit por clase
	bit 5,a		;8252   ; las trampas
	ret z			;8254
	call mueve_las_trampas		;8255   ; aparecen en un piso y disparan chispas
	call mueve_las_chispas		;8258   ; las tres chispas
	ret			;825b
pausa_y_salida:		; ESC para; CTRL y STOP, al menu
	ld c,007h		;825c   ; la fila 7 del teclado
	call fila_del_teclado		;825e   ; la fila C
	bit 4,a		;8261   ; STOP
	jr nz,L_8278		;8263
	ld c,006h		;8265
	call fila_del_teclado		;8267   ; la fila C
	bit 1,a		;826a   ; CTRL
	jp nz,L_8278		;826c
	ld hl,0e297h		;826f   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	set 4,(hl)		;8272   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	call esconde_todo		;8274   ; esconde todos los sprites
	ret			;8277
L_8278:
	ld c,007h		;8278
	call fila_del_teclado		;827a   ; la fila C
	bit 2,a		;827d   ; ESC
	jr nz,suelta_la_pausa		;827f
	ld a,(0e1eeh)		;8281   ; la tecla de pausa ya estaba pulsada
	and a			;8284
	ret z			;8285
	xor a			;8286
	ld (0e1eeh),a		;8287   ; la tecla de pausa ya estaba pulsada
	ld a,(0e1edh)		;828a   ; 1, en marcha; 0, en pausa
	and a			;828d
	jr z,L_8293		;828e
	xor a			;8290
	jr L_8295		;8291
L_8293:
	ld a,001h		;8293
L_8295:
	ld (0e1edh),a		;8295   ; 1, en marcha; 0, en pausa
	call vuelve_mas_arriba		;8298   ; tira la vuelta: sigue quien llamo al que llama
	ret			;829b
suelta_la_pausa:
	ld a,001h		;829c
	ld (0e1eeh),a		;829e   ; la tecla de pausa ya estaba pulsada
	ret			;82a1
portada:		; escribe la portada y espera
	ld d,0e2h		;82a2
	call registro_1		;82a4   ; cambia el registro 1 del chip de video
	call borra_la_pantalla		;82a7   ; la llena de caracteres vacios
	ld hl,0b363h		;82aa   ; textos de la portada
	call escribe_textos		;82ad   ; los textos de la lista HL
	ld hl,0b3d3h		;82b0   ; textos de los derechos
	call escribe_textos		;82b3   ; los textos de la lista HL
	ld hl,001ffh		;82b6   ; cuanto
	call espera		;82b9   ; HL veces 255
	ret			;82bc
registro_1:		; cambia el registro 1 del chip de video
	ld hl,0f3e0h		;82bd   ; el registro 1 del chip de video
	ld c,001h		;82c0
	ld a,(hl)			;82c2
	or d			;82c3   ; lo que pide quien llama
	and 0e2h		;82c4
	ld (hl),a			;82c6
	ld b,a			;82c7
	call 00047h		;82c8   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;82cb
vuelve_mas_arriba:		; tira la vuelta: sigue quien llamo al que llama
	exx			;82cc
	pop hl			;82cd
	ld (hl),a			;82ce
	exx			;82cf
	ret			;82d0

; ----------------------------------------------------------------------
; ===== EL MENU =====
; ----------------------------------------------------------------------
menu:		; escribe el menu
	call borra_el_centro		;82d1   ; borra todo menos los marcadores y el agua
	ld hl,018cah		;82d4   ; fila 6, columna 10
	ld de,0010ch		;82d7
	ld a,098h		;82da   ; el letrero, de doce por uno
	call pinta_un_dibujo		;82dc   ; D renglones de E caracteres seguidos, desde A
	ld hl,0b39ch		;82df   ; textos del menu
	call escribe_textos		;82e2   ; los textos de la lista HL
	ld hl,0b3d3h		;82e5   ; textos de los derechos
	call escribe_textos		;82e8   ; los textos de la lista HL
	ld hl,0b2eah		;82eb   ; sitios del menu
	ld (0e19fh),hl		;82ee   ; por donde se lee, apuntado un momento
	ld hl,019e7h		;82f1   ; fila 15, columna 7
	ld (0e19dh),hl		;82f4   ; donde se escribe, apuntado un momento
	ld a,09bh		;82f7
	call 0004dh		;82f9   ; BIOS WRTVRM - Writes data in VRAM
	ld a,001h		;82fc
	ld (0e1a1h),a		;82fe   ; donde se copia, apuntado un momento
	ret			;8301
llena:		; escribe A en B bytes desde HL
	nop			;8302
L_8303:
	ld (hl),a			;8303
	inc hl			;8304
	djnz L_8303		;8305
	ret			;8307
elige_en_el_menu:		; mueve la bola y mira el boton
	xor a			;8308
	call lee_el_mando		;8309   ; que direccion se aprieta; Z si alguna
	jr nz,boton_del_menu		;830c
	ld hl,(0e19fh)		;830e   ; por donde se lee, apuntado un momento
	ld c,(hl)			;8311
	ld a,(0e199h)		;8312   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	cp 001h		;8315   ; arriba
	jr z,sube_en_el_menu		;8317
	cp 005h		;8319   ; abajo
	jr z,baja_en_el_menu		;831b
	cp 007h		;831d   ; izquierda
	jr z,a_la_izquierda_del_menu		;831f
	bit 1,c		;8321   ; ¿se puede ir a la derecha?
	jr z,boton_del_menu		;8323
	inc hl			;8325
	ld de,00011h		;8326
	jr cambia_de_sitio		;8329
sube_en_el_menu:
	bit 0,c		;832b   ; ¿se puede subir?
	jr z,boton_del_menu		;832d
	dec hl			;832f   ; dos sitios atras en la tabla
	dec hl			;8330
	ld de,0ffc0h		;8331   ; dos renglones mas arriba
	jr cambia_de_sitio		;8334
baja_en_el_menu:
	bit 2,c		;8336   ; ¿se puede bajar?
	jr z,boton_del_menu		;8338
	inc hl			;833a
	inc hl			;833b
	ld de,00040h		;833c   ; dos renglones mas abajo
	jr cambia_de_sitio		;833f
a_la_izquierda_del_menu:
	bit 3,c		;8341   ; ¿se puede a la izquierda?
	jr z,boton_del_menu		;8343
	dec hl			;8345
	ld de,0ffefh		;8346   ; diecisiete columnas
cambia_de_sitio:
	ld (0e19fh),hl		;8349   ; por donde se lee, apuntado un momento
	ld hl,(0e19dh)		;834c   ; donde se escribe, apuntado un momento
	call borra_la_bola		;834f   ; quita la bola del menu
	add hl,de			;8352
	ld (0e19dh),hl		;8353   ; donde se escribe, apuntado un momento
boton_del_menu:
	ld a,001h		;8356
	ld hl,0e1f8h		;8358   ; el boton en el menu
	call mira_el_boton		;835b   ; D a uno, si lo acaba de apretar
	bit 0,d		;835e   ; lo acaba de apretar
	jr z,parpadea_la_bola		;8360
	xor a			;8362
	ld hl,(0e19fh)		;8363   ; por donde se lee, apuntado un momento
	bit 0,(hl)		;8366   ; el renglon de abajo
	jr nz,arcade		;8368
	or 001h		;836a   ; normal: desde la primera pantalla
	ld c,000h		;836c
	jr cuantos_juegan		;836e
arcade:
	or 002h		;8370   ; arcade: desde la cuarta
	ld c,003h		;8372
cuantos_juegan:
	bit 3,(hl)		;8374
	jr z,L_837A		;8376
	or 004h		;8378
L_837A:
	ld hl,0e29dh		;837a   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld (hl),a			;837d   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	inc hl			;837e
	ld (hl),c			;837f
	inc hl			;8380
	ld (hl),c			;8381
	ld hl,0e2a7h		;8382   ; las vidas del primero
	ld (hl),006h		;8385   ; seis vidas
	inc hl			;8387
	ld (hl),006h		;8388
parpadea_la_bola:
	ld hl,0e1a1h		;838a   ; donde se copia, apuntado un momento
	dec (hl)			;838d   ; donde se copia, apuntado un momento
	ret nz			;838e
	ld (hl),005h		;838f   ; donde se copia, apuntado un momento
	ld hl,(0e19dh)		;8391   ; donde se escribe, apuntado un momento
	call 0004ah		;8394   ; BIOS RDVRM - Reads the content of VRAM
	bit 7,a		;8397
	jr nz,borra_la_bola		;8399
	ld a,097h		;839b   ; la bola
	jr L_83A1		;839d
borra_la_bola:		; quita la bola del menu
	ld a,002h		;839f
L_83A1:
	call 0004dh		;83a1   ; BIOS WRTVRM - Writes data in VRAM
	ret			;83a4

; ----------------------------------------------------------------------
; ===== PREPARAR LA PANTALLA =====
; ----------------------------------------------------------------------
prepara_la_pantalla:		; los marcadores, los enemigos y el decorado
	call calla_todo		;83a5   ; para la musica y los ruidos
	call borra_el_centro		;83a8   ; borra todo menos los marcadores y el agua
	call esconde_todo		;83ab   ; esconde todos los sprites
	ld hl,0e29dh		;83ae   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld c,(hl)			;83b1   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	inc hl			;83b2
	push bc			;83b3
	push hl			;83b4
	bit 3,c		;83b5   ; ¿juega el segundo?
	jr z,prepara_al_primero		;83b7
	ld de,0e30bh		;83b9   ; los puntos del segundo, en caracteres
	call pinta_los_puntos		;83bc   ; las siete cifras del que juega
	ld a,082h		;83bf
	ld de,0e32dh		;83c1   ; el dibujo del segundo: veinte trozos
	call pinta_el_dibujo		;83c4   ; el dibujo de arriba, lo que lleve hecho
	pop hl			;83c7
	inc hl			;83c8
	pop bc			;83c9
	bit 5,c		;83ca   ; sigue en la misma pantalla
	jr z,L_83E4		;83cc
	jr que_pantalla		;83ce
prepara_al_primero:
	ld de,0e304h		;83d0   ; los puntos del primero, en caracteres
	call pinta_los_puntos		;83d3   ; las siete cifras del que juega
	ld a,081h		;83d6
	ld de,0e319h		;83d8   ; el dibujo del primero: veinte trozos
	call pinta_el_dibujo		;83db   ; el dibujo de arriba, lo que lleve hecho
	pop hl			;83de
	pop bc			;83df
	bit 4,c		;83e0
	jr nz,que_pantalla		;83e2
L_83E4:
	inc (hl)			;83e4   ; la pantalla siguiente
que_pantalla:
	ld a,(hl)			;83e5
	push hl			;83e6
	and 01fh		;83e7
	cp 01ah		;83e9   ; despues de la 25
	jr nz,L_83FB		;83eb
	ld a,(hl)			;83ed
	bit 7,a		;83ee
	jr nz,L_83F4		;83f0
	set 7,a		;83f2   ; segunda vuelta: todos corren mas
L_83F4:
	and 080h		;83f4
	or 004h		;83f6   ; y vuelve a la cuarta
	ld (hl),a			;83f8
	and 01fh		;83f9
L_83FB:
	ld b,a			;83fb
	ld de,0b27ah		;83fc
L_83FF:
	inc de			;83ff
	inc de			;8400
	djnz L_83FF		;8401
	ld a,(de)			;8403
	ld (0e19ah),a		;8404   ; que enemigos hay: un bit por clase
	ld b,007h		;8407   ; las siete prisas
	ld ix,0e2a0h		;8409   ; cada cuanto andan las ratas
	ld de,0b2aeh		;840d   ; prisas
	bit 7,(hl)		;8410
	jr z,L_8415		;8412
	inc de			;8414   ; la de la segunda vuelta
L_8415:
	ld a,(de)			;8415
	ld (ix+000h),a		;8416
	inc de			;8419
	inc de			;841a
	inc ix		;841b
	djnz L_8415		;841d
	ld hl,0b2f8h		;841f   ; texto player ready
	call escribe_textos		;8422   ; los textos de la lista HL
	ld a,031h		;8425   ; el numero del jugador
	ld hl,0e29dh		;8427   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld c,(hl)			;842a   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld hl,0e2a7h		;842b   ; las vidas del primero
	bit 3,c		;842e
	jr z,L_8434		;8430
	inc a			;8432
	inc hl			;8433
L_8434:
	push hl			;8434
	ld hl,01950h		;8435   ; fila 10, columna 16
	call 0004dh		;8438   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;843b
	ld b,(hl)			;843c
	ld ix,0b2eeh		;843d   ; sitios de las vidas
L_8441:
	ld hl,0198eh		;8441   ; fila 12, columna 14
	ld e,(ix+000h)		;8444
	ld d,000h		;8447
	add hl,de			;8449
	ld de,00202h		;844a
	ld a,083h		;844d   ; una cabeza, de dos por dos
	call pinta_un_dibujo		;844f   ; D renglones de E caracteres seguidos, desde A
	inc ix		;8452
	djnz L_8441		;8454
	ld hl,003ffh		;8456   ; cuanto
	call espera		;8459   ; HL veces 255
	call borra_el_centro		;845c   ; borra todo menos los marcadores y el agua
	call cuenta_enemigos		;845f   ; cuantos hay de cada clase en esta pantalla
	pop hl			;8462
	ld a,(hl)			;8463
	and 01fh		;8464
cual_de_las_nueve:		; Los decorados se repiten cada nueve
	cp 00ah		;8466
	jp m,L_846F		;8468
	sub 009h		;846b
	jr cual_de_las_nueve		;846d
L_846F:
	call pinta_el_decorado		;846f   ; las dos mitades de la pantalla
	ret			;8472
pinta_el_dibujo:		; el dibujo de arriba, lo que lleve hecho
	ld hl,01808h		;8473   ; fila 0, columna 8
	call 0004dh		;8476   ; BIOS WRTVRM - Writes data in VRAM
	ld hl,0180bh		;8479   ; fila 0, columna 11
	ld b,00ah		;847c   ; dos renglones de diez
	call texto_a_la_pantalla		;847e   ; B caracteres de DE a la pantalla
	ld bc,00020h		;8481   ; un renglon de la pantalla
	add hl,bc			;8484
	ld b,00ah		;8485
	call texto_a_la_pantalla		;8487   ; B caracteres de DE a la pantalla
	ret			;848a
cuenta_enemigos:		; cuantos hay de cada clase en esta pantalla
	ld hl,0b276h		;848b   ; enemigos del principio
	ld bc,00006h		;848e
	ld de,0e247h		;8491   ; cuantas ratas hay
	ldir		;8494
	ld hl,0e29dh		;8496   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 3,(hl)		;8499   ; ¿juega el segundo?
	jr z,L_849E		;849b
	inc hl			;849d
L_849E:
	inc hl			;849e
	ld a,(hl)			;849f
	and 01fh		;84a0
	ld b,a			;84a2
	ld ix,0b27ch		;84a3   ; enemigos por pantalla
suma_una_pantalla:
	push bc			;84a7
	ld hl,0e247h		;84a8   ; cuantas ratas hay
	ld a,(ix+000h)		;84ab
	and (ix+001h)		;84ae   ; de cuales hay uno mas
	ld b,006h		;84b1   ; seis clases
L_84B3:
	bit 0,a		;84b3
	jr z,L_84B8		;84b5
	inc (hl)			;84b7   ; uno mas
L_84B8:
	srl a		;84b8   ; la clase siguiente
	inc hl			;84ba
	djnz L_84B3		;84bb
	inc ix		;84bd
	inc ix		;84bf
	pop bc			;84c1
	djnz suma_una_pantalla		;84c2   ; y las pantallas de antes, todas
	ret			;84c4

; ----------------------------------------------------------------------
; ===== EL MANDO =====
; ----------------------------------------------------------------------
ocupado:		; NZ, si golpea o va por un cable
	ld a,(0e293h)		;84c5   ; 1, esta usando la espada
	and a			;84c8
	ret nz			;84c9
pega_o_baja:		; NZ, si da una patada o va por un cable
	ld a,(0e1f3h)		;84ca   ; 1, esta dando una patada
	and a			;84cd
	ret nz			;84ce
en_el_cable:		; NZ, si va por un cable
	ld a,(0e1f1h)		;84cf   ; 1, baja por un cable
	and a			;84d2
	ret			;84d3
anda_el_jugador:		; un paso, segun el mando
	call ocupado		;84d4   ; NZ, si golpea o va por un cable
	ret nz			;84d7
	ld d,000h		;84d8
	ld hl,0e198h		;84da   ; lo que falta para que ande el jugador
	dec (hl)			;84dd   ; lo que falta para que ande el jugador
	jr z,L_84E8		;84de
	ld a,(hl)			;84e0   ; lo que falta para que ande el jugador
	cp 003h		;84e1   ; en un poste, tambien a mitad de cuenta
	ret nz			;84e3
	ld d,001h		;84e4
	jr L_84EA		;84e6
L_84E8:
	ld (hl),005h		;84e8
L_84EA:
	ld a,001h		;84ea
	call lee_el_mando		;84ec   ; que direccion se aprieta; Z si alguna
	ret nz			;84ef
	ld a,(0e199h)		;84f0   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	cp 005h		;84f3   ; ¿abajo?
	jp z,baja		;84f5
	cp 001h		;84f8   ; ¿arriba?
	jp z,sube		;84fa
	ld a,d			;84fd
	and a			;84fe
	ret nz			;84ff
	ld a,(0e199h)		;8500   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	cp 007h		;8503   ; ¿a la izquierda?
	jp z,va_a_la_izquierda		;8505
	cp 003h		;8508   ; ¿a la derecha?
	jp z,va_a_la_derecha		;850a   ; cuatro puntos a la derecha
	ld a,(0e39eh)		;850d   ; la primera voz: 0, callada; si no, que suena
	cp 01ah		;8510   ; quieto: calla el ruido de trepar
	jr z,L_8517		;8512
	cp 01ch		;8514
	ret nz			;8516
L_8517:
	ld a,008h		;8517
	ld (0e39bh),a		;8519   ; que registro del volumen
	call calla_la_voz		;851c   ; volumen a cero, la que toca
	ret			;851f
lee_el_mando:		; que direccion se aprieta; Z si alguna
	ld hl,0e388h		;8520   ; bit 0, juega la demostracion
	bit 0,(hl)		;8523   ; ¿es la demostracion?
	jr z,mando_de_verdad		;8525
	ld hl,0e38bh		;8527   ; la tecla de la demostracion, y cuanto dura
	ld a,(hl)			;852a   ; la tecla de la demostracion, y cuanto dura
	bit 7,a		;852b   ; en la demostracion, la tecla y lo que dura
	ret nz			;852d
	bit 4,a		;852e
	jr z,tecla_corta		;8530
	push af			;8532
	and 00fh		;8533
	ld (hl),a			;8535
	pop af			;8536
	srl a		;8537
	srl a		;8539
	srl a		;853b
	srl a		;853d
	jr apunta_la_direccion		;853f
tecla_corta:
	bit 3,a		;8541
	ret nz			;8543
	call otra_tecla		;8544   ; la tecla siguiente de la demostracion
	jr apunta_la_direccion		;8547
otra_tecla:		; la tecla siguiente de la demostracion
	push af			;8549
	ld hl,(0e389h)		;854a   ; por donde va la demostracion
	inc hl			;854d
	ld (0e389h),hl		;854e   ; por donde va la demostracion
	ld a,(hl)			;8551
	ld (0e38bh),a		;8552   ; la tecla de la demostracion, y cuanto dura
	pop af			;8555
	ret			;8556
mando_de_verdad:
	and a			;8557
	jr z,L_8563		;8558
	ld hl,0e29dh		;855a   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 3,(hl)		;855d   ; el segundo, con su joystick
	jr nz,L_856B		;855f
	jr L_856D		;8561
L_8563:
	ld a,001h		;8563
	call palanca_o_boton		;8565   ; la palanca A; con el bit 7, su boton
	and a			;8568
	jr nz,apunta_la_direccion		;8569
L_856B:
	ld a,002h		;856b
L_856D:
	call palanca_o_boton		;856d   ; la palanca A; con el bit 7, su boton
	and a			;8570
	jr nz,apunta_la_direccion		;8571
	ld c,008h		;8573   ; los cursores
	call fila_del_teclado		;8575   ; la fila C
	bit 5,a		;8578   ; arriba
	jr nz,L_8580		;857a
	ld a,001h		;857c
	jr apunta_la_direccion		;857e
L_8580:
	bit 6,a		;8580   ; abajo
	jr nz,L_8588		;8582
	ld a,005h		;8584
	jr apunta_la_direccion		;8586
L_8588:
	bit 4,a		;8588   ; izquierda
	jr nz,L_8590		;858a
	ld a,007h		;858c
	jr apunta_la_direccion		;858e
L_8590:
	bit 7,a		;8590   ; derecha
	ret nz			;8592
	ld a,003h		;8593
apunta_la_direccion:
	ld (0e199h),a		;8595   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	xor a			;8598   ; Z: hay direccion
	and a			;8599
	ret			;859a

; ----------------------------------------------------------------------
; ===== LA PATADA, LA ESPADA Y EL HACHA =====
; ----------------------------------------------------------------------
patada:		; con el boton y sin armas, una patada
	ld a,(0e1f3h)		;859b   ; 1, esta dando una patada
	and a			;859e
	jr nz,mientras_dura_la_patada		;859f
	call en_el_cable		;85a1   ; NZ, si va por un cable
	ret nz			;85a4
	ld a,(0e1b4h)		;85a5   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	and 003h		;85a8   ; con un arma, no
	ret nz			;85aa
	ld a,(0e19ch)		;85ab   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;85ae   ; en un poste, tampoco
	ret p			;85b0
	ld de,00178h		;85b1   ; ni pegado al borde
	call cerca_del_borde		;85b4   ; NZ, demasiado cerca del borde para golpear
	ret nz			;85b7
	xor a			;85b8
	ld hl,0e1f4h		;85b9   ; el boton de la patada
	call mira_el_boton		;85bc   ; D a uno, si lo acaba de apretar
	bit 0,d		;85bf
	ret z			;85c1
	ld a,001h		;85c2
	ld (0e1f3h),a		;85c4   ; 1, esta dando una patada
	call pose_de_la_patada		;85c7   ; el dibujo de la patada
	ld hl,0bd6fh		;85ca   ; ruido de la patada
	call pone_en_la_primera		;85cd   ; el sonido HL, en la primera voz
	call vuelve_mas_arriba		;85d0   ; tira la vuelta: sigue quien llamo al que llama
	ret			;85d3
mientras_dura_la_patada:
	ld hl,0e1f9h		;85d4   ; lo que falta de la patada
	dec (hl)			;85d7   ; lo que falta de la patada
	jr z,acaba_la_patada		;85d8
	ld a,(hl)			;85da   ; lo que falta de la patada
	cp 003h		;85db   ; solo da en la mitad
	ret m			;85dd
	cp 009h		;85de
	ret p			;85e0
	ld e,033h		;85e1   ; el alto y el ancho del golpe
	ld a,(0e1f0h)		;85e3   ; la linea del jugador, en puntos
	ld (0e2adh),a		;85e6   ; el golpe: linea
	ld a,(0e1efh)		;85e9   ; la columna del jugador, en puntos
	ld (0e2aeh),a		;85ec   ; el golpe: columna
	ld a,(0e19ch)		;85ef   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld (0e2afh),a		;85f2   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	ld d,001h		;85f5
da_a_los_faciles:		; el golpe, contra ratas, delfines y pajaros
	ld a,(0e19ah)		;85f7   ; que enemigos hay: un bit por clase
	bit 0,a		;85fa
	jr z,L_860B		;85fc
da_a_las_ratas:		; el golpe, contra las ratas
	ld a,(0e247h)		;85fe   ; cuantas ratas hay
	and 00fh		;8601
	ld b,a			;8603
	ld c,018h		;8604
	ld a,011h		;8606
	call da_a_una_clase		;8608   ; el golpe contra los B enemigos desde el numero A
L_860B:
	ld a,(0e19ah)		;860b   ; que enemigos hay: un bit por clase
	bit 2,a		;860e
	jr z,L_861F		;8610
	ld a,(0e249h)		;8612   ; cuantos delfines
	and 00fh		;8615
	ld b,a			;8617
	ld a,021h		;8618
	ld d,002h		;861a
	call da_a_una_clase		;861c   ; el golpe contra los B enemigos desde el numero A
L_861F:
	ld a,(0e19ah)		;861f   ; que enemigos hay: un bit por clase
	bit 1,a		;8622
	ret z			;8624
	ld a,(0e248h)		;8625   ; cuantos pajaros
	and 00fh		;8628
	ld b,a			;862a
	ld a,031h		;862b
	ld d,002h		;862d
	call da_a_una_clase		;862f   ; el golpe contra los B enemigos desde el numero A
	ret			;8632
acaba_la_patada:
	ld (hl),00bh		;8633
	xor a			;8635
	ld (0e1f3h),a		;8636   ; 1, esta dando una patada
	call fin_de_la_patada		;8639   ; vuelve al dibujo de andar
	ret			;863c
mira_el_boton:		; D a uno, si lo acaba de apretar
	ld d,000h		;863d
	push hl			;863f
	ld hl,0e388h		;8640   ; bit 0, juega la demostracion
	bit 0,(hl)		;8643   ; ¿es la demostracion?
	jr z,boton_de_verdad		;8645
	pop hl			;8647
	ld hl,0e38bh		;8648   ; la tecla de la demostracion, y cuanto dura
	ld a,(hl)			;864b   ; la tecla de la demostracion, y cuanto dura
	bit 4,a		;864c
	ret nz			;864e
	bit 7,a		;864f
	jr z,L_8658		;8651
	and 00fh		;8653
	ld (hl),a			;8655
	jr L_86A3		;8656
L_8658:
	bit 0,a		;8658
	ret nz			;865a
	call otra_tecla		;865b   ; la tecla siguiente de la demostracion
	jr L_86A3		;865e
boton_de_verdad:
	pop hl			;8660
	and a			;8661
	jr z,el_del_que_juega		;8662
	ld a,081h		;8664   ; el boton de los dos joysticks
	call palanca_o_boton		;8666   ; la palanca A; con el bit 7, su boton
	and a			;8669
	jr nz,L_8688		;866a
	ld a,082h		;866c
	call palanca_o_boton		;866e   ; la palanca A; con el bit 7, su boton
	and a			;8671
	jr nz,L_8688		;8672
	jr no_aprieta		;8674
el_del_que_juega:
	ld a,(0e29dh)		;8676   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld e,a			;8679
	ld a,081h		;867a
	bit 3,e		;867c
	jr z,L_8682		;867e
	ld a,082h		;8680
L_8682:
	call palanca_o_boton		;8682   ; la palanca A; con el bit 7, su boton
	and a			;8685
	jr z,no_aprieta		;8686
L_8688:
	bit 0,(hl)		;8688
	jr nz,L_8692		;868a
	set 0,(hl)		;868c
	jr L_86A3		;868e
no_aprieta:
	res 0,(hl)		;8690
L_8692:
	ld c,008h		;8692
	call fila_del_teclado		;8694   ; la fila C
	bit 0,a		;8697   ; la barra de espacio
	jr z,L_869E		;8699
	res 1,(hl)		;869b
	ret			;869d
L_869E:
	bit 1,(hl)		;869e   ; ya estaba apretada
	ret nz			;86a0
	set 1,(hl)		;86a1
L_86A3:
	set 0,d		;86a3
	ret			;86a5
mueve_el_agua:		; las olas, cada catorce interrupciones
	ld hl,0e296h		;86a6   ; lo que falta para que se mueva el agua
	dec (hl)			;86a9   ; lo que falta para que se mueva el agua
	ret nz			;86aa
	ld (hl),00eh		;86ab   ; lo que falta para que se mueva el agua
	ld hl,01ae0h		;86ad   ; fila 23, columna 0
	ld b,020h		;86b0   ; los 32 caracteres de abajo
L_86B2:
	call 0004ah		;86b2   ; BIOS RDVRM - Reads the content of VRAM
	cp 06ch		;86b5   ; ¿una ola?
	jr nz,L_86BB		;86b7
	jr L_86C5		;86b9
L_86BB:
	cp 06dh		;86bb   ; ¿una ola?
	jr nz,L_86C1		;86bd
	jr L_86C8		;86bf
L_86C1:
	cp 06eh		;86c1   ; ¿una ola?
	jr nz,L_86C8		;86c3
L_86C5:
	inc a			;86c5
	jr L_86C9		;86c6
L_86C8:
	dec a			;86c8
L_86C9:
	call 0004dh		;86c9   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;86cc
	djnz L_86B2		;86cd
	ret			;86cf

; ----------------------------------------------------------------------
; ===== LOS DIBUJOS A LA VRAM =====
; ----------------------------------------------------------------------
pone_los_registros:		; los registros del chip de video
	ld d,0a2h		;86d0   ; pantalla apagada
	call registro_1		;86d2   ; cambia el registro 1 del chip de video
	dec hl			;86d5
	dec c			;86d6
	ld a,(hl)			;86d7
	or 002h		;86d8   ; SCREEN 2
	ld (hl),a			;86da
	ld b,a			;86db
	call 00047h		;86dc   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00602h		;86df   ; seis, desde el 2
	ld hl,0aa4bh		;86e2   ; registros del video
L_86E5:
	push bc			;86e5
	ld b,(hl)			;86e6
	call 00047h		;86e7   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;86ea
	inc hl			;86eb
	inc c			;86ec
	djnz L_86E5		;86ed
	ret			;86ef
carga_caracteres:		; los caracteres y sus colores, en los tres tercios
	ld hl,00000h		;86f0   ; en los dibujos de los caracteres, tercio 1
	call un_tercio		;86f3   ; los caracteres de un tercio
	ld hl,00800h		;86f6   ; en los dibujos de los caracteres, tercio 2
	call un_tercio		;86f9   ; los caracteres de un tercio
	ld hl,01000h		;86fc   ; en los dibujos de los caracteres, tercio 3
	call un_tercio		;86ff   ; los caracteres de un tercio
	ld ix,0b5a2h		;8702   ; caracteres del primer tercio
	ld hl,001d0h		;8706   ; en los dibujos de los caracteres, tercio 1
	call dibujo_en_hl		;8709   ; los trozos de IX, a la VRAM en HL
	ld ix,0b5dbh		;870c   ; caracteres del segundo tercio
	ld hl,00ad8h		;8710   ; en los dibujos de los caracteres, tercio 2
	call dibujo_en_hl		;8713   ; los trozos de IX, a la VRAM en HL
	ld hl,06000h		;8716   ; los colores de los caracteres, tercio 1
	call carga_colores		;8719   ; los colores de los caracteres
	ld hl,06800h		;871c   ; los colores de los caracteres, tercio 2
	call carga_colores		;871f   ; los colores de los caracteres
	ld hl,07000h		;8722   ; los colores de los caracteres, tercio 3
	call carga_colores		;8725   ; los colores de los caracteres
	ret			;8728
un_tercio:		; los caracteres de un tercio
	push hl			;8729
	call primeros_caracteres		;872a   ; los del principio
	pop hl			;872d
	ld de,00300h		;872e   ; los segundos, desde el 60h
	add hl,de			;8731
	call segundos_caracteres		;8732   ; los del segundo grupo
	ret			;8735
repite_un_caracter:		; escribe el caracter A, B veces, en HL
	call vram_a		;8736   ; apunta la VRAM a HL
L_8739:
	call escribe_en_la_vram		;8739   ; un byte a la VRAM
	djnz L_8739		;873c
	ret			;873e
carga_sprites:		; los sprites de los enemigos, y los girados
	ld hl,0ad9dh		;873f   ; sprites de los enemigos
	ld de,03880h		;8742
	call dibujo_a_la_vram		;8745   ; los trozos de HL, a DE
	ld ix,0ad9eh		;8748
	ld hl,03d00h		;874c   ; el dibujo del sprite 40
	ld b,013h		;874f
	call carga_en_espejo		;8751   ; B dibujos, mirando al otro lado
	ret			;8754
esconde_todo:		; esconde todos los sprites
	call 0013eh		;8755   ; BIOS RDVDP - Reads VDP status register
	ld b,01fh		;8758
	ld a,001h		;875a
esconde_sprites:		; pone A en la marca de B sprites
	ld hl,0e0aah		;875c   ; los datos de los sprites: el jugador
	call pone_en_varios		;875f   ; pone A cada siete bytes, B veces
	call pinta_los_sprites		;8762   ; los copia a la VRAM, siguiendo la lista
	ret			;8765
borra_la_pantalla:		; la llena de caracteres vacios
	ld bc,00107h		;8766
	call 00047h		;8769   ; BIOS WRTVDP - Writes data in the VDP-register
	ld hl,01800h		;876c   ; fila 0, columna 0
	ld de,00300h		;876f
	ld a,002h		;8772
	call llena_la_vram		;8774   ; DE veces A, desde HL
	ret			;8777

; ----------------------------------------------------------------------
; ===== QUE ESTA PASANDO =====
; ----------------------------------------------------------------------
mira_como_va:		; si ha muerto o ha acabado la pantalla, espera a la musica
	ld hl,0e297h		;8778   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ld a,(hl)			;877b   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	and 060h		;877c   ; pantalla hecha
	jr z,L_8788		;877e
	ld a,(0e39eh)		;8780   ; la primera voz: 0, callada; si no, que suena
	and a			;8783
	ret nz			;8784
	set 2,(hl)		;8785
	ret			;8787
L_8788:
	bit 7,(hl)		;8788   ; premio acabado
	jr z,sigue_jugando		;878a
	ld a,(0e39eh)		;878c   ; la primera voz: 0, callada; si no, que suena
	and a			;878f
	ret nz			;8790
	res 7,(hl)		;8791
	call cuenta_el_premio		;8793   ; ensena las piezas cogidas, a 900 puntos cada una
	ret			;8796
sigue_jugando:
	ld a,(0e3a8h)		;8797   ; la segunda voz: 0, callada; si no, que suena
	and a			;879a
	jr nz,L_87A3		;879b
	ld hl,0bed2h		;879d   ; musica de fondo
	call pone_en_la_segunda		;87a0   ; el sonido HL, en la segunda voz
L_87A3:
	push hl			;87a3
	bit 0,(hl)		;87a4
	call nz,va_muriendo		;87a6   ; cae hasta el agua, y se decide que pasa
	pop hl			;87a9
	bit 0,(hl)		;87aa
	ret nz			;87ac
	call ocupado		;87ad   ; NZ, si golpea o va por un cable
	call z,coge_una_pieza		;87b0   ; la que pisa, y la pone en el dibujo de arriba
	ld hl,0e1bah		;87b3   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	bit 7,(hl)		;87b6   ; ¿es la de premio?
	jr z,L_87C0		;87b8
	bit 5,(hl)		;87ba   ; ¿se acabo el tiempo?
	call z,tiempo_del_premio		;87bc   ; baja uno cada 24 interrupciones
	ret			;87bf
L_87C0:
	call mira_el_dibujo		;87c0   ; si el dibujo esta completo, pantalla de premio
	ret			;87c3
pinta_los_marcadores:		; los puntos, los letreros y los dos dibujos
	ld hl,01800h		;87c4   ; fila 0, columna 0
	ld de,00060h		;87c7
	ld a,002h		;87ca
	call llena_la_vram		;87cc   ; DE veces A, desde HL
	ld hl,01816h		;87cf   ; fila 0, columna 22
	ld a,03ah		;87d2
	call 0004dh		;87d4   ; BIOS WRTVRM - Writes data in VRAM
	call borra_el_dibujo_1		;87d7   ; el dibujo del primero, sin empezar
	call borra_el_dibujo_2		;87da   ; el dibujo del segundo, sin empezar
	call pinta_la_espada		;87dd   ; el dibujo de la espada, arriba
	call pinta_el_hacha		;87e0   ; el dibujo del hacha, arriba
	ld hl,00031h		;87e3   ; en los dibujos de los caracteres, tercio 1
	ld de,00103h		;87e6
	ld a,0deh		;87e9
	call borra_un_trozo		;87eb   ; D renglones de E caracteres
	ld hl,01032h		;87ee   ; en los dibujos de los caracteres, tercio 3
	call 0004dh		;87f1   ; BIOS WRTVRM - Writes data in VRAM
pinta_el_record:		; las siete cifras
	ld hl,01818h		;87f4   ; fila 0, columna 24
	ld de,0e312h		;87f7   ; el record, en caracteres
	ld b,007h		;87fa
	call texto_a_la_pantalla		;87fc   ; B caracteres de DE a la pantalla
	ret			;87ff
pinta_los_puntos:		; las siete cifras del que juega
	ld hl,01801h		;8800   ; fila 0, columna 1
	ld b,007h		;8803
	call texto_a_la_pantalla		;8805   ; B caracteres de DE a la pantalla
	ret			;8808
pinta_la_espada:		; el dibujo de la espada, arriba
	ld hl,01823h		;8809   ; fila 1, columna 3
	ld de,00204h		;880c
	ld a,010h		;880f
	call pinta_un_dibujo		;8811   ; D renglones de E caracteres seguidos, desde A
	ret			;8814
pinta_el_hacha:		; el dibujo del hacha, arriba
	ld hl,01839h		;8815   ; fila 1, columna 25
	ld de,00104h		;8818
	ld a,03bh		;881b
	call pinta_un_dibujo		;881d   ; D renglones de E caracteres seguidos, desde A
	ld hl,01859h		;8820   ; fila 2, columna 25
	ld de,00102h		;8823
	call pinta_un_dibujo		;8826   ; D renglones de E caracteres seguidos, desde A
	ret			;8829
borra_el_dibujo_1:		; el dibujo del primero, sin empezar
	ld hl,0e319h		;882a   ; el dibujo del primero: veinte trozos
	jr L_8832		;882d
borra_el_dibujo_2:		; el dibujo del segundo, sin empezar
	ld hl,0e32dh		;882f   ; el dibujo del segundo: veinte trozos
L_8832:
	ld a,08dh		;8832
	ld b,014h		;8834
	call llena		;8836   ; escribe A en B bytes desde HL
	ret			;8839
pinta_el_agua:		; ocho veces cuatro caracteres
	ld hl,01ae0h		;883a   ; fila 23, columna 0
	ld b,008h		;883d
L_883F:
	push bc			;883f
	ld de,0b2e6h		;8840   ; agua
	ld b,004h		;8843
	call texto_a_la_pantalla		;8845   ; B caracteres de DE a la pantalla
	ld bc,00004h		;8848
	add hl,bc			;884b
	pop bc			;884c
	djnz L_883F		;884d
	ret			;884f

; ----------------------------------------------------------------------
; ===== EL DECORADO =====
; ----------------------------------------------------------------------
pinta_el_decorado:		; las dos mitades de la pantalla
	ld de,0e1fdh		;8850   ; las jaulas: seis fichas de seis bytes
	ld (0e19fh),de		;8853   ; por donde se lee, apuntado un momento
	ld de,0e26eh		;8857   ; las piezas de la izquierda: cogida, donde esta y cual es
	ld (0e1a1h),de		;885a   ; donde se copia, apuntado un momento
	ld de,0e2b0h		;885e   ; las esquinas del camino de las culebras: linea, columna y por donde se puede ir
	ld (0e1a3h),de		;8861   ; donde se copia el camino de las culebras
	ld de,0e24dh		;8865   ; donde puede salir una trampa: tres sitios de la izquierda
	ld (0e1a5h),de		;8868   ; donde se copian las trampas
	ld de,0e1a9h		;886c   ; el armario de la izquierda: donde esta en la pantalla
	ld (0e1a7h),de		;886f   ; donde se copian los armarios de las armas
	ld hl,0b8ach		;8873   ; pantallas
	ld b,002h		;8876
L_8878:
	dec a			;8878   ; cual de las nueve parejas
	jr z,una_mitad		;8879
	ld de,00004h		;887b
	add hl,de			;887e
	jr L_8878		;887f
una_mitad:
	push bc			;8881
	ld e,(hl)			;8882
	inc hl			;8883
	ld d,(hl)			;8884
	inc hl			;8885
	push hl			;8886
	ld h,d			;8887
	ld l,e			;8888
	call pinta_los_postes		;8889   ; cada poste, con su remate
	call pinta_los_pisos		;888c   ; cada piso, con sus puntas
	call pinta_los_cables		;888f   ; cada cable, en dos trozos de tres
	call pinta_el_armario		;8892   ; el armario de las armas
	ld de,(0e19fh)		;8895   ; por donde se lee, apuntado un momento
	ld bc,00012h		;8899   ; tres jaulas de seis bytes
	ldir		;889c
	call reparte_las_piezas		;889e   ; cuatro de los siete sitios
	ld bc,00009h		;88a1   ; tres trampas
	ld de,(0e1a5h)		;88a4   ; donde se copian las trampas
	ldir		;88a8
	ld b,000h		;88aa
	ld c,(hl)			;88ac   ; el camino de las culebras
	inc hl			;88ad
	ld de,(0e1a3h)		;88ae   ; donde se copia el camino de las culebras
	ldir		;88b2
	pop hl			;88b4
	pop bc			;88b5
	ld (0e1a3h),de		;88b6   ; donde se copia el camino de las culebras
	ld de,0e20fh		;88ba   ; las jaulas de la mitad derecha
	ld (0e19fh),de		;88bd   ; por donde se lee, apuntado un momento
	ld de,0e272h		;88c1   ; las demas piezas
	ld (0e1a1h),de		;88c4   ; donde se copia, apuntado un momento
	ld de,0e256h		;88c8   ; los tres de la derecha
	ld (0e1a5h),de		;88cb   ; donde se copian las trampas
	ld de,0e1aeh		;88cf   ; el armario de la derecha: donde esta en la pantalla
	ld (0e1a7h),de		;88d2   ; donde se copian los armarios de las armas
	djnz una_mitad		;88d6
	ld hl,01981h		;88d8   ; fila 12, columna 1
	ld de,00202h		;88db
	ld a,018h		;88de   ; la puerta de la izquierda
	call pinta_un_dibujo		;88e0   ; D renglones de E caracteres seguidos, desde A
	ld hl,0199dh		;88e3   ; fila 12, columna 29
	ld de,00202h		;88e6
	ld a,05ch		;88e9   ; la de la derecha
	call pinta_un_dibujo		;88eb   ; D renglones de E caracteres seguidos, desde A
	ld hl,0e1bah		;88ee   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	bit 7,(hl)		;88f1   ; en la de premio no hay piezas
	ret nz			;88f3
	call elige_las_piezas		;88f4   ; que trozo del dibujo es cada una
	ret			;88f7
pinta_el_armario:		; el armario de las armas
	push hl			;88f8
	ld d,(hl)			;88f9
	inc hl			;88fa
	ld e,(hl)			;88fb
	inc hl			;88fc
	ld h,d			;88fd
	ld l,e			;88fe
	ld a,066h		;88ff   ; de tres por dos
	ld de,00302h		;8901
	call pinta_un_dibujo		;8904   ; D renglones de E caracteres seguidos, desde A
	pop hl			;8907
	ld de,(0e1a7h)		;8908   ; donde se copian los armarios de las armas
	ld b,004h		;890c
L_890E:
	ld a,(hl)			;890e
	ld (de),a			;890f   ; donde esta y donde hay que ponerse
	inc hl			;8910
	inc de			;8911
	djnz L_890E		;8912
	xor a			;8914   ; sin arma
	ld (de),a			;8915
	ret			;8916
lee_una_pieza_del_decorado:		; DE a la posicion, y B, el largo
	ld d,(hl)			;8917
	inc hl			;8918
	ld e,(hl)			;8919
	inc hl			;891a
	ld b,(hl)			;891b
	inc hl			;891c
	ld (0e19dh),hl		;891d   ; donde se escribe, apuntado un momento
	ld h,d			;8920
	ld l,e			;8921
	ret			;8922
pinta_los_pisos:		; cada piso, con sus puntas
	ld b,(hl)			;8923
	inc hl			;8924
L_8925:
	push bc			;8925
	ld c,(hl)			;8926   ; que puntas lleva
	inc hl			;8927
	call lee_una_pieza_del_decorado		;8928   ; DE a la posicion, y B, el largo
	bit 0,c		;892b   ; punta izquierda
	jr z,L_8935		;892d
	ld a,008h		;892f
	call 0004dh		;8931   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8934
L_8935:
	call vram_a		;8935   ; apunta la VRAM a HL
	ld a,007h		;8938
L_893A:
	call escribe_en_la_vram		;893a   ; un byte a la VRAM
	djnz L_893A		;893d   ; tantos como diga
	bit 1,c		;893f   ; punta derecha
	jr z,L_8948		;8941
	ld a,009h		;8943
	call escribe_en_la_vram		;8945   ; un byte a la VRAM
L_8948:
	ld hl,(0e19dh)		;8948   ; donde se escribe, apuntado un momento
	pop bc			;894b
	djnz L_8925		;894c
	ret			;894e
pinta_los_postes:		; cada poste, con su remate
	ld c,(hl)			;894f
	inc hl			;8950
L_8951:
	call lee_una_pieza_del_decorado		;8951   ; DE a la posicion, y B, el largo
	ld a,005h		;8954
	call 0004dh		;8956   ; BIOS WRTVRM - Writes data in VRAM
	ld a,006h		;8959
	call columna_de_caracteres		;895b   ; B veces, hacia abajo
	ld hl,(0e19dh)		;895e   ; donde se escribe, apuntado un momento
	dec c			;8961   ; el poste siguiente
	jr nz,L_8951		;8962
	ret			;8964
columna_de_caracteres:		; B veces, hacia abajo
	ld de,00020h		;8965   ; un renglon de la pantalla
	add hl,de			;8968
	call 0004dh		;8969   ; BIOS WRTVRM - Writes data in VRAM
	djnz columna_de_caracteres		;896c
	ret			;896e
pinta_los_cables:		; cada cable, en dos trozos de tres
	ld c,(hl)			;896f
	inc hl			;8970
L_8971:
	call lee_una_pieza_del_decorado		;8971   ; DE a la posicion, y B, el largo
	ld a,b			;8974
	cp 022h		;8975   ; el largo dice hacia que lado baja
	jr z,L_897D		;8977
	ld a,060h		;8979
	jr L_897F		;897b
L_897D:
	ld a,00ah		;897d
L_897F:
	push hl			;897f
	ld de,00103h		;8980
	call pinta_un_dibujo		;8983   ; D renglones de E caracteres seguidos, desde A
	pop hl			;8986
	ld e,b			;8987
	ld d,000h		;8988
	add hl,de			;898a   ; el segundo trozo
	ld de,00103h		;898b
	call pinta_un_dibujo		;898e   ; D renglones de E caracteres seguidos, desde A
	ld hl,(0e19dh)		;8991   ; donde se escribe, apuntado un momento
	dec c			;8994
	jr nz,L_8971		;8995
	ret			;8997
elige_al_azar:		; C de B bits a uno, segun el registro R
	xor a			;8998
L_8999:
	push bc			;8999
	ld a,r		;899a
	push af			;899c
L_899D:
	bit 0,a		;899d
	jr z,L_89A2		;899f
	dec c			;89a1
L_89A2:
	srl a		;89a2   ; el bit siguiente
	djnz L_899D		;89a4
	ld a,c			;89a6
	and a			;89a7   ; ¿han salido justos?
	jr z,L_89AE		;89a8
	pop af			;89aa
	pop bc			;89ab
	jr L_8999		;89ac   ; no: otra vez
L_89AE:
	pop af			;89ae
	pop bc			;89af
	ret			;89b0
reparte_las_piezas:		; cuatro de los siete sitios
	ld de,(0e1a1h)		;89b1   ; donde se copia, apuntado un momento
	ld bc,00704h		;89b5
	call elige_al_azar		;89b8   ; C de B bits a uno, segun el registro R
L_89BB:
	push bc			;89bb
	bit 0,a		;89bc   ; ¿sale este sitio?
	jr z,L_89D1		;89be
	push af			;89c0
	xor a			;89c1   ; sin coger
	ld (de),a			;89c2
	pop af			;89c3
	inc de			;89c4
	ld bc,00002h		;89c5
	ldir		;89c8   ; donde esta
	inc de			;89ca   ; y un hueco para apuntar cual es
	inc de			;89cb
	inc de			;89cc
	inc de			;89cd
	inc de			;89ce
	jr L_89D3		;89cf
L_89D1:
	inc hl			;89d1   ; ese sitio no sale
	inc hl			;89d2
L_89D3:
	srl a		;89d3
	pop bc			;89d5
	djnz L_89BB		;89d6
	ret			;89d8
elige_las_piezas:		; que trozo del dibujo es cada una
	ld hl,0e29dh		;89d9   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 3,(hl)		;89dc   ; ¿juega el segundo?
	jr nz,las_del_segundo		;89de
	bit 4,(hl)		;89e0   ; despues de perder una vida, las que tenia
	jr z,piezas_nuevas		;89e2
	res 4,(hl)		;89e4   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld ix,0e342h		;89e6   ; las piezas del primero, guardadas al perder una vida
	jr vuelve_a_ponerlas		;89ea
las_del_segundo:
	bit 5,(hl)		;89ec   ; ¿sigue el segundo en la suya?
	jr z,piezas_nuevas		;89ee
	res 5,(hl)		;89f0
	ld ix,0e362h		;89f2   ; las piezas del segundo, guardadas
vuelve_a_ponerlas:
	push ix		;89f6
	ld bc,00800h		;89f8   ; ocho piezas
L_89FB:
	bit 0,(ix+000h)		;89fb   ; esa ya la cogio
	jr nz,L_8A0F		;89ff
	ld h,(ix+001h)		;8a01
	ld l,(ix+002h)		;8a04
	ld a,(ix+003h)		;8a07
	call 0004dh		;8a0a   ; BIOS WRTVRM - Writes data in VRAM
	jr L_8A10		;8a0d
L_8A0F:
	inc c			;8a0f
L_8A10:
	ld de,00004h		;8a10
	add ix,de		;8a13
	djnz L_89FB		;8a15
	ld hl,0e2a9h		;8a17   ; cuantas piezas lleva de las ocho
	ld (hl),c			;8a1a   ; cuantas piezas lleva de las ocho
	ld de,0e26eh		;8a1b   ; las piezas de la izquierda: cogida, donde esta y cual es
	pop hl			;8a1e
	ld bc,00020h		;8a1f   ; 32 bytes
	ldir		;8a22
	ret			;8a24
piezas_nuevas:		; Los trozos que falten del dibujo, casi al azar
	ld hl,0e2a9h		;8a25   ; cuantas piezas lleva de las ocho
	ld (hl),000h		;8a28   ; cuantas piezas lleva de las ocho
	ld a,r		;8a2a   ; el azar sale de los dibujos de los caracteres
	ld c,a			;8a2c
	ld b,000h		;8a2d
	ld hl,0b729h		;8a2f
	add hl,bc			;8a32
	ld de,0e26eh		;8a33   ; las piezas de la izquierda: cogida, donde esta y cual es
	ld bc,0041ch		;8a36
L_8A39:
	push bc			;8a39
	xor a			;8a3a
L_8A3B:
	ld b,005h		;8a3b
L_8A3D:
	push hl			;8a3d
	bit 7,(hl)		;8a3e
	jr z,L_8A4A		;8a40
	call apunta_la_pieza		;8a42   ; pinta la pieza y apunta cual es
	inc a			;8a45
	cp 002h		;8a46
	jr z,grupo_siguiente		;8a48
L_8A4A:
	inc c			;8a4a   ; el trozo siguiente
	pop hl			;8a4b
	inc hl			;8a4c
	djnz L_8A3D		;8a4d
	dec c			;8a4f   ; se ha pasado: otra vuelta
	dec c			;8a50
	dec c			;8a51
	dec c			;8a52
	dec c			;8a53
	jr L_8A3B		;8a54
grupo_siguiente:
	pop hl			;8a56
	inc hl			;8a57
	pop bc			;8a58
	ld a,c			;8a59
	add a,005h		;8a5a
	ld c,a			;8a5c
	djnz L_8A39		;8a5d
	ld hl,0180bh		;8a5f   ; fila 0, columna 11
	ld bc,0021ch		;8a62
L_8A65:
	push bc			;8a65
	ld b,00ah		;8a66
busca_los_que_faltan:
	call 0004ah		;8a68   ; BIOS RDVRM - Reads the content of VRAM
	cp 08dh		;8a6b   ; ¿un trozo sin poner?
	jr z,L_8A83		;8a6d
	bit 0,b		;8a6f
	jr z,L_8A75		;8a71
	inc c			;8a73
	inc c			;8a74
L_8A75:
	inc c			;8a75   ; el trozo siguiente
	inc hl			;8a76
	djnz busca_los_que_faltan		;8a77
	ld bc,00016h		;8a79
	add hl,bc			;8a7c   ; al segundo renglon
	pop bc			;8a7d
	ld c,01eh		;8a7e
	djnz L_8A65		;8a80
	ret			;8a82
L_8A83:
	ld h,c			;8a83
	pop bc			;8a84
	ld de,0e26eh		;8a85   ; las piezas de la izquierda: cogida, donde esta y cual es
	ld c,h			;8a88
apunta_la_pieza:		; pinta la pieza y apunta cual es
	push af			;8a89
	inc de			;8a8a
	ld a,(de)			;8a8b
	ld h,a			;8a8c
	inc de			;8a8d
	ld a,(de)			;8a8e
	ld l,a			;8a8f
	inc de			;8a90
	ld a,c			;8a91   ; que trozo es
	ld (de),a			;8a92
	call 0004dh		;8a93   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;8a96
	inc de			;8a97
	ret			;8a98
mira_el_dibujo:		; si el dibujo esta completo, pantalla de premio
	bit 6,(hl)		;8a99
	jp nz,empieza_el_premio		;8a9b
	ld hl,0180bh		;8a9e   ; fila 0, columna 11
	ld b,002h		;8aa1
L_8AA3:
	call 00050h		;8aa3   ; BIOS SETRD - Enables VDP to read
	push bc			;8aa6
	ld b,00ah		;8aa7
L_8AA9:
	call lee_la_vram		;8aa9   ; un byte de la VRAM
	cp 08dh		;8aac   ; falta un trozo
	jr z,mira_las_ocho		;8aae
	djnz L_8AA9		;8ab0
	ld bc,00020h		;8ab2   ; un renglon de la pantalla
	add hl,bc			;8ab5
	pop bc			;8ab6
	djnz L_8AA3		;8ab7
	ld hl,01855h		;8ab9   ; fila 2, columna 21
	ld a,039h		;8abc   ; 99 de tiempo
	ld b,002h		;8abe
	call repite_un_caracter		;8ac0   ; escribe el caracter A, B veces, en HL
	ld hl,0e297h		;8ac3   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	res 0,(hl)		;8ac6   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ld hl,0e1bah		;8ac8   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	set 6,(hl)		;8acb   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	call borra_el_centro		;8acd   ; borra todo menos los marcadores y el agua
	ld hl,0b31ah		;8ad0   ; texto good luck
	call escribe_textos		;8ad3   ; los textos de la lista HL
	call esconde_todo		;8ad6   ; esconde todos los sprites
	ld hl,0bebeh		;8ad9   ; musica del premio 1
	call pone_en_la_primera		;8adc   ; el sonido HL, en la primera voz
	ld hl,0bec8h		;8adf   ; musica del premio 2
	call pone_en_la_segunda		;8ae2   ; el sonido HL, en la segunda voz
	ret			;8ae5
mira_las_ocho:
	pop bc			;8ae6
	ld a,(0e2a9h)		;8ae7   ; cuantas piezas lleva de las ocho
	cp 008h		;8aea   ; las ocho piezas: pantalla hecha
	ret nz			;8aec
	ld hl,0e297h		;8aed   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	set 5,(hl)		;8af0   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ld hl,0e29dh		;8af2   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 3,(hl)		;8af5   ; ¿juega el segundo?
	jr nz,L_8B01		;8af7
	ld de,0e304h		;8af9   ; los puntos del primero, en caracteres
	ld bc,0e319h		;8afc   ; el dibujo del primero: veinte trozos
	jr L_8B07		;8aff
L_8B01:
	ld de,0e30bh		;8b01   ; los puntos del segundo, en caracteres
	ld bc,0e32dh		;8b04   ; el dibujo del segundo: veinte trozos
L_8B07:
	call guarda_el_dibujo		;8b07   ; los puntos y el dibujo de arriba, a la memoria
musica_de_pantalla_hecha:		; la pantalla esta hecha
	ld hl,0beaah		;8b0a   ; musica de pantalla hecha 1
	call pone_en_la_primera		;8b0d   ; el sonido HL, en la primera voz
	ld hl,0beb4h		;8b10   ; musica de pantalla hecha 2
	call pone_en_la_segunda		;8b13   ; el sonido HL, en la segunda voz
	ret			;8b16

; ----------------------------------------------------------------------
; ===== LA PANTALLA DE PREMIO =====
; ----------------------------------------------------------------------
empieza_el_premio:
	ld a,(0e39eh)		;8b17   ; la primera voz: 0, callada; si no, que suena
	and a			;8b1a
	ret nz			;8b1b
	ld hl,0e1bah		;8b1c   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	set 7,(hl)		;8b1f   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	call borra_el_centro		;8b21   ; borra todo menos los marcadores y el agua
	ld a,r		;8b24
	and a			;8b26
	jr nz,L_8B2A		;8b27
	inc a			;8b29
L_8B2A:
	cp 00ah		;8b2a   ; un decorado al azar
	jp m,L_8B33		;8b2c
	sub 009h		;8b2f
	jr L_8B2A		;8b31
L_8B33:
	call pinta_el_decorado		;8b33   ; las dos mitades de la pantalla
	call jugador_en_su_sitio		;8b36   ; pone al jugador a la izquierda, en el piso del medio
	call pinta_el_agua		;8b39   ; ocho veces cuatro caracteres
	ld de,0e1bch		;8b3c   ; donde pueden caer las piezas del premio
	ld iy,0e1feh		;8b3f   ; las jaulas: seis fichas de seis bytes
	ld b,006h		;8b43   ; en las seis jaulas
L_8B45:
	push bc			;8b45
	ld h,(iy+000h)		;8b46
	ld l,(iy+001h)		;8b49
	ld bc,0ffe0h		;8b4c
	add hl,bc			;8b4f
	ld bc,00006h		;8b50
	call apunta_un_sitio		;8b53   ; HL en la lista de DE
	pop bc			;8b56
	djnz L_8B45		;8b57
	ld b,006h		;8b59   ; y en las seis trampas
	ld iy,0e24eh		;8b5b   ; donde puede salir una trampa: tres sitios de la izquierda
L_8B5F:
	push bc			;8b5f
	ld a,(iy+000h)		;8b60
	ld (0e38ch),a		;8b63   ; una columna, para buscar su casilla
	ld a,(iy+001h)		;8b66
	call casilla		;8b69   ; de una linea y una columna, a su sitio en la pantalla
	ld bc,00003h		;8b6c
	call apunta_un_sitio		;8b6f   ; HL en la lista de DE
	pop bc			;8b72
	djnz L_8B5F		;8b73
	call pone_una_pieza_del_premio		;8b75   ; la siguiente, en su sitio
	call pone_una_pieza_del_premio		;8b78   ; la siguiente, en su sitio
pone_una_pieza_del_premio:		; la siguiente, en su sitio
	ld iy,0e1bah		;8b7b   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	ld a,(iy+000h)		;8b7f
	inc a			;8b82
	and 00fh		;8b83
	cp 00dh		;8b85   ; doce en total
	ret p			;8b87
	inc (iy+000h)		;8b88
	ld b,a			;8b8b
L_8B8C:
	inc iy		;8b8c
	inc iy		;8b8e
	djnz L_8B8C		;8b90   ; al sitio que toca
	ld h,(iy+000h)		;8b92
	ld l,(iy+001h)		;8b95
	ld de,00202h		;8b98
	ld a,r		;8b9b   ; una pieza al azar
	ld c,a			;8b9d
	ld a,01ch		;8b9e
	ld b,004h		;8ba0
L_8BA2:
	bit 0,c		;8ba2   ; una de las cinco, al azar
	jr nz,L_8BAC		;8ba4
	add a,004h		;8ba6
	srl c		;8ba8
	djnz L_8BA2		;8baa
L_8BAC:
	call pinta_un_dibujo		;8bac   ; D renglones de E caracteres seguidos, desde A
	ret			;8baf
borra_el_centro:		; borra todo menos los marcadores y el agua
	ld hl,01860h		;8bb0   ; fila 3, columna 0
	ld de,002a0h		;8bb3
	ld a,002h		;8bb6
	call llena_la_vram		;8bb8   ; DE veces A, desde HL
	ret			;8bbb
apunta_un_sitio:		; HL en la lista de DE
	ld a,h			;8bbc
	ld (de),a			;8bbd   ; primero la parte alta
	inc de			;8bbe
	ld a,l			;8bbf
	ld (de),a			;8bc0
	inc de			;8bc1
	add iy,bc		;8bc2   ; al sitio siguiente
	ret			;8bc4
ensena_sprites:		; los cuatro primeros sprites
	ld b,004h		;8bc5
	call esconde_sprites		;8bc7   ; pone A en la marca de B sprites
	ret			;8bca
texto_a_la_pantalla:		; B caracteres de DE a la pantalla
	call vram_a		;8bcb   ; apunta la VRAM a HL
	nop			;8bce
L_8BCF:
	ld a,(de)			;8bcf
	call escribe_en_la_vram		;8bd0   ; un byte a la VRAM
	inc de			;8bd3
	djnz L_8BCF		;8bd4
	ret			;8bd6
de_la_pantalla:		; B caracteres de la pantalla a DE
	call 00050h		;8bd7   ; BIOS SETRD - Enables VDP to read
L_8BDA:
	call lee_la_vram		;8bda   ; un byte de la VRAM
	ld (de),a			;8bdd
	inc de			;8bde
	djnz L_8BDA		;8bdf
	ret			;8be1
escribe_game_over:		; GAME OVER y una espera
	call esconde_todo		;8be2   ; esconde todos los sprites
	ld hl,0b30bh		;8be5   ; texto game over
	call escribe_textos		;8be8   ; los textos de la lista HL
	ld hl,003ffh		;8beb   ; cuanto
	call espera		;8bee   ; HL veces 255
	ret			;8bf1
corta_la_demostracion:		; NZ, si se aprieta algo
	ld hl,0e388h		;8bf2   ; bit 0, juega la demostracion
	bit 0,(hl)		;8bf5   ; ¿es la demostracion?
	ret z			;8bf7
	ld b,009h		;8bf8   ; nueve filas del teclado
	ld c,000h		;8bfa
L_8BFC:
	push bc			;8bfc
	ld b,008h		;8bfd
	call fila_del_teclado		;8bff   ; la fila C
L_8C02:
	bit 0,a		;8c02   ; un cero: tecla apretada
	jr z,han_apretado		;8c04
	srl a		;8c06
	djnz L_8C02		;8c08
	pop bc			;8c0a
	inc c			;8c0b
	djnz L_8BFC		;8c0c
	xor a			;8c0e   ; Z: nada
	and a			;8c0f
	ret			;8c10
han_apretado:
	pop bc			;8c11
	call esconde_todo		;8c12   ; esconde todos los sprites
	call calla_todo		;8c15   ; para la musica y los ruidos
	ld a,001h		;8c18
	and a			;8c1a
	ret			;8c1b

; ----------------------------------------------------------------------
; ===== LOS SPRITES =====
; ----------------------------------------------------------------------
que_sprite_primero:		; si no caben cuatro en una linea, cambia por cual se empieza
	bit 6,a		;8c1c   ; el chip dice si ha dejado alguno fuera
	jr nz,L_8C2C		;8c1e
	ld hl,0e000h		;8c20   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
	ld (0e1ebh),hl		;8c23   ; que sprite se dibuja primero
	ld a,001h		;8c26
	ld (0e387h),a		;8c28   ; 1, sprites en su orden
	ret			;8c2b
L_8C2C:
	and 01fh		;8c2c   ; y cual
	inc a			;8c2e
	ld b,a			;8c2f
	ld ix,(0e1ebh)		;8c30   ; que sprite se dibuja primero
busca_el_que_falto:
	ld h,(ix+002h)		;8c34
	ld l,(ix+001h)		;8c37
	ld a,(hl)			;8c3a   ; ¿se ve?
	and a			;8c3b
	jr nz,L_8C41		;8c3c
	dec b			;8c3e
	jr z,L_8C4C		;8c3f
L_8C41:
	ld h,(ix+004h)		;8c41   ; a la ficha siguiente
	ld l,(ix+003h)		;8c44
	push hl			;8c47
	pop ix		;8c48
	jr busca_el_que_falto		;8c4a
L_8C4C:
	ld (0e1ebh),ix		;8c4c   ; que sprite se dibuja primero
	xor a			;8c50
	ld (0e387h),a		;8c51   ; 1, sprites en su orden
	ret			;8c54
espera_larga:		; Nadie lo llama
	ld hl,01700h		;8c55   ; en los dibujos de los caracteres, tercio 3
espera:		; HL veces 255
	ld de,000ffh		;8c58
L_8C5B:
	dec de			;8c5b
	ld a,e			;8c5c
	or d			;8c5d
	jr nz,L_8C5B		;8c5e   ; 255 vueltas
	dec hl			;8c60
	ld a,l			;8c61
	or h			;8c62
	jr nz,espera		;8c63
	ret			;8c65

; ----------------------------------------------------------------------
; ===== DESHACER LOS DIBUJOS =====
; ----------------------------------------------------------------------
primeros_caracteres:		; los del principio
	ld ix,0b493h		;8c66   ; caracteres
	ld iy,0b45fh		;8c6a   ; como son los caracteres
	ld a,(0b492h)		;8c6e
	jr saca_un_caracter		;8c71
segundos_caracteres:		; los del segundo grupo
	ld ix,0b605h		;8c73   ; caracteres segundos
	ld iy,0b47ah		;8c77
	ld a,(0b604h)		;8c7b
saca_un_caracter:
	ld d,a			;8c7e
	ld e,000h		;8c7f
	call 00053h		;8c81   ; BIOS SETWRT - Enables VDP to write
L_8C84:
	ld h,000h		;8c84
L_8C86:
	ld a,e			;8c86
	and 00fh		;8c87
	ld c,(iy+000h)		;8c89   ; que caracter, y que linea
	srl c		;8c8c
	srl c		;8c8e
	srl c		;8c90
	srl c		;8c92
	cp c			;8c94
	jr nz,una_linea_sola		;8c95
	ld a,(iy+000h)		;8c97
	and 00fh		;8c9a   ; en que linea estan las repetidas
	cp h			;8c9c
	jr nz,L_8CA9		;8c9d
	ld l,a			;8c9f
	ld a,008h		;8ca0
	sub l			;8ca2
	ld b,a			;8ca3
	call escribe_repetidas		;8ca4   ; el mismo byte, B veces
	jr L_8CC0		;8ca7
L_8CA9:
	cp 008h		;8ca9   ; se repite en las ultimas
	jp m,una_linea_sola		;8cab
	sub 007h		;8cae
	ld b,a			;8cb0
	call escribe_repetidas		;8cb1   ; el mismo byte, B veces
	jr L_8CBB		;8cb4
una_linea_sola:
	ld b,001h		;8cb6
	call escribe_una		;8cb8   ; el byte, B veces
L_8CBB:
	ld a,h			;8cbb
	cp 008h		;8cbc   ; ocho lineas por caracter
	jr nz,L_8C86		;8cbe
L_8CC0:
	inc e			;8cc0   ; el caracter siguiente
	ld a,e			;8cc1
	cp d			;8cc2
	jr nz,L_8C84		;8cc3
	ret			;8cc5
escribe_repetidas:		; el mismo byte, B veces
	inc iy		;8cc6
escribe_una:		; el byte, B veces
	ld a,(ix+000h)		;8cc8
L_8CCB:
	call escribe_en_la_vram		;8ccb   ; un byte a la VRAM
	inc h			;8cce   ; una linea mas
	djnz L_8CCB		;8ccf
	inc ix		;8cd1
	ret			;8cd3
dibujo_en_de:		; los trozos de IX, a la VRAM en DE
	ld h,d			;8cd4
	ld l,e			;8cd5
dibujo_en_hl:		; los trozos de IX, a la VRAM en HL
	ld b,(ix+000h)		;8cd6
	inc ix		;8cd9
	call 00053h		;8cdb   ; BIOS SETWRT - Enables VDP to write
L_8CDE:
	push bc			;8cde
	ld b,008h		;8cdf
	ld a,(ix+000h)		;8ce1
	cp 0aah		;8ce4   ; un trozo vacio
	jr z,L_8CF4		;8ce6
L_8CE8:
	ld a,(ix+000h)		;8ce8
	call escribe_en_la_vram		;8ceb   ; un byte a la VRAM
	inc ix		;8cee
	djnz L_8CE8		;8cf0
	jr L_8CFC		;8cf2
L_8CF4:
	xor a			;8cf4
L_8CF5:
	call escribe_en_la_vram		;8cf5   ; un byte a la VRAM
	djnz L_8CF5		;8cf8
	inc ix		;8cfa
L_8CFC:
	pop bc			;8cfc
	djnz L_8CDE		;8cfd
	ret			;8cff
carga_colores:		; los colores de los caracteres
	ld ix,0b7c7h		;8d00   ; colores de los caracteres
	call 00053h		;8d04   ; BIOS SETWRT - Enables VDP to write
L_8D07:
	ld a,(ix+000h)		;8d07   ; cuantas veces
	cp 0ffh		;8d0a
	ret z			;8d0c
	ld b,a			;8d0d
	ld a,(ix+001h)		;8d0e   ; que color
L_8D11:
	call escribe_en_la_vram		;8d11   ; un byte a la VRAM
	djnz L_8D11		;8d14
	ld de,00002h		;8d16
	add ix,de		;8d19
	jr L_8D07		;8d1b
monta_la_lista:		; monta la lista de los sprites
	and a			;8d1d
L_8D1E:
	ld a,(hl)			;8d1e   ; el numero
	ld (ix+000h),a		;8d1f
	inc hl			;8d22
	ld (ix+001h),e		;8d23   ; donde estan sus datos
	ld (ix+002h),d		;8d26
	push bc			;8d29
	push hl			;8d2a
	push ix		;8d2b
	pop hl			;8d2d
	ld bc,00005h		;8d2e   ; cinco bytes por ficha
	add hl,bc			;8d31
	ld (ix+003h),l		;8d32   ; la ficha siguiente
	ld (ix+004h),h		;8d35
	push hl			;8d38
	pop ix		;8d39
	pop hl			;8d3b
	ld bc,00007h		;8d3c   ; y siete por sprite
	ldir		;8d3f   ; sus valores del principio
	pop bc			;8d41
	djnz L_8D1E		;8d42
	ld hl,0e000h		;8d44   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
	dec ix		;8d47   ; el ultimo apunta al primero
	dec ix		;8d49
	ld (ix+001h),h		;8d4b
	ld (ix+000h),l		;8d4e
	ret			;8d51
pinta_los_sprites:		; los copia a la VRAM, siguiendo la lista
	push bc			;8d52
	push hl			;8d53
	push ix		;8d54
	ld hl,05c00h		;8d56   ; los atributos de los sprites
	call 00053h		;8d59   ; BIOS SETWRT - Enables VDP to write
	ld c,001h		;8d5c
	ld hl,(0e1ebh)		;8d5e   ; que sprite se dibuja primero
	ld (0e19dh),hl		;8d61   ; donde se escribe, apuntado un momento
L_8D64:
	ld ix,(0e19dh)		;8d64   ; donde se escribe, apuntado un momento
	ld e,(ix+001h)		;8d68
	ld d,(ix+002h)		;8d6b
	ld a,(de)			;8d6e   ; ¿escondido?
	cp 000h		;8d6f   ; a uno: escondido
	jr nz,L_8D7D		;8d71
L_8D73:
	ld b,004h		;8d73
	inc de			;8d75
L_8D76:
	ld a,(de)			;8d76
	call escribe_en_la_vram		;8d77   ; un byte a la VRAM
	inc de			;8d7a
	djnz L_8D76		;8d7b   ; linea, columna, dibujo y color
L_8D7D:
	ld l,(ix+003h)		;8d7d
	ld h,(ix+004h)		;8d80
	ld (0e19dh),hl		;8d83   ; donde se escribe, apuntado un momento
	ld de,(0e1ebh)		;8d86   ; que sprite se dibuja primero
	ld a,d			;8d8a
	cp h			;8d8b   ; ¿ha dado la vuelta a la lista?
	jr nz,L_8D64		;8d8c
	ld a,e			;8d8e
	cp l			;8d8f
	jr nz,L_8D64		;8d90
	dec c			;8d92   ; y al final, el que cierra
	jr nz,L_8D9A		;8d93
	ld de,0b12bh		;8d95   ; fin de los sprites
	jr L_8D73		;8d98
L_8D9A:
	pop ix		;8d9a
	pop hl			;8d9c
	pop bc			;8d9d
	ret			;8d9e
esconde_mas:		; Nadie lo llama
	xor a			;8d9f
L_8DA0:
	ld (hl),001h		;8da0
	ld de,00007h		;8da2
	add hl,de			;8da5
	djnz L_8DA0		;8da6
	ret			;8da8
busca_el_sprite:		; IX, a los datos del sprite numero A
	exx			;8da9
	ld ix,0e000h		;8daa   ; la lista de sprites: por cada uno, numero, donde estan sus datos y cual es el siguiente
L_8DAE:
	cp (ix+000h)		;8dae   ; ¿es este numero?
	jr z,L_8DBE		;8db1
	ld l,(ix+003h)		;8db3   ; no: a la ficha siguiente
	ld h,(ix+004h)		;8db6
	push hl			;8db9
	pop ix		;8dba
	jr L_8DAE		;8dbc
L_8DBE:
	ld l,(ix+001h)		;8dbe   ; donde estan sus datos
	ld h,(ix+002h)		;8dc1
	push hl			;8dc4
	pop ix		;8dc5
	exx			;8dc7
	ret			;8dc8
llena_la_vram:		; DE veces A, desde HL
	push af			;8dc9
	call 00053h		;8dca   ; BIOS SETWRT - Enables VDP to write
L_8DCD:
	pop af			;8dcd
	call escribe_en_la_vram		;8dce   ; un byte a la VRAM
	push af			;8dd1
	dec de			;8dd2
	ld a,d			;8dd3
	or e			;8dd4
	jr nz,L_8DCD		;8dd5
	pop af			;8dd7
	ret			;8dd8
lee_la_vram:		; un byte de la VRAM
	push bc			;8dd9
	ld a,(00006h)		;8dda   ; el puerto del chip lo dice la BIOS
	ld c,a			;8ddd
	in a,(c)		;8dde
	pop bc			;8de0
	ret			;8de1
carga_en_espejo:		; B dibujos, mirando al otro lado
	nop			;8de2
L_8DE3:
	push bc			;8de3
	ld de,00020h		;8de4   ; un renglon de la pantalla
	add hl,de			;8de7
	ld c,002h		;8de8   ; dos mitades
L_8DEA:
	ld de,0fff0h		;8dea   ; primero la de la derecha
	add hl,de			;8ded
	call vram_a		;8dee   ; apunta la VRAM a HL
	ld b,002h		;8df1
L_8DF3:
	push bc			;8df3
	ld b,008h		;8df4
	ld a,(ix+000h)		;8df6
	cp 0aah		;8df9
	jr z,L_8E1B		;8dfb
L_8DFD:
	xor a			;8dfd
	push af			;8dfe
	ld de,08001h		;8dff   ; una mascara por cada lado
L_8E02:
	ld a,(ix+000h)		;8e02
	and d			;8e05   ; un punto de un lado
	jr z,L_8E0B		;8e06
	pop af			;8e08
	or e			;8e09   ; se pone en el otro
	push af			;8e0a
L_8E0B:
	sla e		;8e0b
	srl d		;8e0d
	jr nz,L_8E02		;8e0f
	pop af			;8e11
	call escribe_en_la_vram		;8e12   ; un byte a la VRAM
	inc ix		;8e15
	djnz L_8DFD		;8e17
	jr L_8E23		;8e19
L_8E1B:
	xor a			;8e1b
L_8E1C:
	call escribe_en_la_vram		;8e1c   ; un byte a la VRAM
	djnz L_8E1C		;8e1f
	inc ix		;8e21
L_8E23:
	pop bc			;8e23
	djnz L_8DF3		;8e24
	dec c			;8e26
	jr nz,L_8DEA		;8e27
	ld de,00020h		;8e29   ; un renglon de la pantalla
	add hl,de			;8e2c
	pop bc			;8e2d
	djnz L_8DE3		;8e2e
	ret			;8e30
escribe_en_la_vram:		; un byte a la VRAM
	push bc			;8e31
	ld b,a			;8e32
	ld a,(00007h)		;8e33   ; el puerto del chip lo dice la BIOS
	ld c,a			;8e36
	out (c),b		;8e37
	ld a,b			;8e39
	pop bc			;8e3a
	ret			;8e3b

; ----------------------------------------------------------------------
; ===== LOS PUNTOS =====
; ----------------------------------------------------------------------
suma_puntos:		; suma C a la cifra B, contando desde la derecha
	push af			;8e3c
	push de			;8e3d
	push hl			;8e3e
	ld hl,0e388h		;8e3f   ; bit 0, juega la demostracion
	bit 0,(hl)		;8e42   ; en la demostracion no
	jr nz,L_8E74		;8e44
	ld hl,01808h		;8e46   ; fila 0, columna 8
	ld a,007h		;8e49
	sub b			;8e4b
	ld d,a			;8e4c
L_8E4D:
	dec hl			;8e4d
	djnz L_8E4D		;8e4e
	call 0004ah		;8e50   ; BIOS RDVRM - Reads the content of VRAM | la cifra que habia
	ld b,c			;8e53
	call suma_a_una_cifra		;8e54   ; E, lo que se lleva
	call 0004dh		;8e57   ; BIOS WRTVRM - Writes data in VRAM
	ld a,d			;8e5a
	and a			;8e5b
	jr z,L_8E74		;8e5c
	ld b,d			;8e5e
lo_que_se_lleva:
	push bc			;8e5f
	ld a,e			;8e60
	and a			;8e61
	jr z,L_8E73		;8e62
	ld b,e			;8e64
	dec hl			;8e65
	call 0004ah		;8e66   ; BIOS RDVRM - Reads the content of VRAM
	call suma_a_una_cifra		;8e69   ; E, lo que se lleva
	call 0004dh		;8e6c   ; BIOS WRTVRM - Writes data in VRAM
	pop bc			;8e6f
	djnz lo_que_se_lleva		;8e70
	ret			;8e72
L_8E73:
	pop bc			;8e73
L_8E74:
	pop hl			;8e74
	pop de			;8e75
	pop af			;8e76
	ret			;8e77
suma_a_una_cifra:		; E, lo que se lleva
	ld e,000h		;8e78
L_8E7A:
	inc a			;8e7a
	cp 03ah		;8e7b   ; despues del 9
	jr nz,L_8E82		;8e7d
	inc e			;8e7f   ; se lleva una
	ld a,030h		;8e80
L_8E82:
	djnz L_8E7A		;8e82
	ret			;8e84
baja_el_tiempo:		; resta uno a B cifras; C a cero, se acabo
	ld c,b			;8e85
L_8E86:
	dec hl			;8e86
	call 0004ah		;8e87   ; BIOS RDVRM - Reads the content of VRAM
	dec a			;8e8a   ; una menos
	cp 02fh		;8e8b
	jr nz,resta_una		;8e8d
	djnz L_8E86		;8e8f
	ld b,c			;8e91
	ld a,030h		;8e92
L_8E94:
	call 0004dh		;8e94   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8e97
	djnz L_8E94		;8e98
	ld c,000h		;8e9a
	ret			;8e9c
resta_una:
	push af			;8e9d
	ld a,c			;8e9e
	inc a			;8e9f
	sub b			;8ea0   ; cuantas cifras eran cero
	ld b,a			;8ea1
	pop af			;8ea2
L_8EA3:
	call 0004dh		;8ea3   ; BIOS WRTVRM - Writes data in VRAM
	ld a,039h		;8ea6
	inc hl			;8ea8
	djnz L_8EA3		;8ea9
	ld b,c			;8eab
L_8EAC:
	dec hl			;8eac
	djnz L_8EAC		;8ead
	ld b,c			;8eaf
L_8EB0:
	call 0004ah		;8eb0   ; BIOS RDVRM - Reads the content of VRAM
	cp 030h		;8eb3   ; ¿pasadas las piezas?
	jr nz,L_8EBD		;8eb5
	inc hl			;8eb7
	djnz L_8EB0		;8eb8
	ld c,000h		;8eba
	ret			;8ebc
L_8EBD:
	ld c,001h		;8ebd
	ret			;8ebf
escribe_textos:		; los textos de la lista HL
	ld b,(hl)			;8ec0
	inc hl			;8ec1
L_8EC2:
	push bc			;8ec2
	ld c,(hl)			;8ec3   ; donde
	inc hl			;8ec4
	ld b,(hl)			;8ec5
	push hl			;8ec6
	ld l,c			;8ec7
	ld h,b			;8ec8
	call 00053h		;8ec9   ; BIOS SETWRT - Enables VDP to write
	pop hl			;8ecc
	inc hl			;8ecd
	ld b,(hl)			;8ece
	inc hl			;8ecf
L_8ED0:
	ld a,(hl)			;8ed0
	cp 05dh		;8ed1   ; un espacio
	jr nz,L_8ED7		;8ed3
	ld a,002h		;8ed5
L_8ED7:
	call escribe_en_la_vram		;8ed7   ; un byte a la VRAM
	inc hl			;8eda
	djnz L_8ED0		;8edb
	pop bc			;8edd
	djnz L_8EC2		;8ede
	ret			;8ee0
mira_el_record:		; si los puntos pasan del record, lo cambia
	ld hl,01801h		;8ee1   ; fila 0, columna 1
	call 00050h		;8ee4   ; BIOS SETRD - Enables VDP to read
	ld b,007h		;8ee7
	ld ix,0e312h		;8ee9   ; el record, en caracteres
	push ix		;8eed
L_8EEF:
	call lee_la_vram		;8eef   ; la cifra de los puntos
	cp (ix+000h)		;8ef2
	jr z,L_8EFD		;8ef5
	jp p,L_8F01		;8ef7   ; mayor: hay record
	pop ix		;8efa
	ret			;8efc
L_8EFD:
	inc ix		;8efd
	djnz L_8EEF		;8eff
L_8F01:
	pop de			;8f01
	push de			;8f02
	ld b,007h		;8f03
	call de_la_pantalla		;8f05   ; B caracteres de la pantalla a DE
	pop de			;8f08
	call pinta_el_record		;8f09   ; las siete cifras
	ret			;8f0c
vram_a:		; apunta la VRAM a HL
	push af			;8f0d
	call 00053h		;8f0e   ; BIOS SETWRT - Enables VDP to write
	pop af			;8f11
	ret			;8f12
pone_en_varios:		; pone A cada siete bytes, B veces
	ld de,00007h		;8f13
L_8F16:
	ld (hl),a			;8f16
	add hl,de			;8f17
	djnz L_8F16		;8f18
	ret			;8f1a
dos_seguidos:		; Nadie lo llama
	call vram_a		;8f1b   ; apunta la VRAM a HL
	call escribe_en_la_vram		;8f1e   ; un byte a la VRAM
	inc a			;8f21
	call escribe_en_la_vram		;8f22   ; un byte a la VRAM
	ret			;8f25
palanca_o_boton:		; la palanca A; con el bit 7, su boton
	push de			;8f26
	bit 7,a		;8f27
	jr nz,L_8F30		;8f29
	call 000d5h		;8f2b   ; BIOS GTSTCK - Returns the joystick status
	jr L_8F35		;8f2e
L_8F30:
	and 00fh		;8f30
	call 000d8h		;8f32   ; BIOS GTTRIG - Returns current trigger status
L_8F35:
	pop de			;8f35
	ret			;8f36
fila_del_teclado:		; la fila C
	ld a,c			;8f37
	push bc			;8f38
	call 00141h		;8f39   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	pop bc			;8f3c
	ret			;8f3d
pinta_un_dibujo:		; D renglones de E caracteres seguidos, desde A
	push bc			;8f3e
	ld b,d			;8f3f
L_8F40:
	push bc			;8f40
	call vram_a		;8f41   ; apunta la VRAM a HL
	ld b,e			;8f44
L_8F45:
	call escribe_en_la_vram		;8f45   ; un byte a la VRAM
	inc a			;8f48   ; el caracter siguiente
	djnz L_8F45		;8f49
	ld bc,00020h		;8f4b   ; un renglon de la pantalla
	add hl,bc			;8f4e   ; el renglon siguiente
	pop bc			;8f4f
	djnz L_8F40		;8f50
	ld bc,0ffe0h		;8f52
	add hl,bc			;8f55
	pop bc			;8f56
	ret			;8f57

; ----------------------------------------------------------------------
; ===== ANDAR =====
; ----------------------------------------------------------------------
va_a_la_izquierda:
	ld d,001h		;8f58
	ld a,(0e1efh)		;8f5a   ; la columna del jugador, en puntos
	sub 004h		;8f5d
	ld (0e38ch),a		;8f5f   ; una columna, para buscar su casilla
	call anda_o_trepa		;8f62   ; en el suelo o en un poste
	ret			;8f65
va_a_la_derecha:		; cuatro puntos a la derecha
	ld d,002h		;8f66
	ld a,(0e1efh)		;8f68   ; la columna del jugador, en puntos
	add a,004h		;8f6b
	ld (0e38ch),a		;8f6d   ; una columna, para buscar su casilla
	call anda_o_trepa		;8f70   ; en el suelo o en un poste
	ret			;8f73
anda_o_trepa:		; en el suelo o en un poste
	ld a,(0e19ch)		;8f74   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;8f77   ; ¿en un poste?
	jp m,anda		;8f79   ; por el suelo; en los bordes, a la otra puerta
	call en_el_poste		;8f7c   ; cambia de lado, o se baja a un piso o a un cable
	ret			;8f7f
anda:		; por el suelo; en los bordes, a la otra puerta
	ld a,d			;8f80
	ld (0e19ch),a		;8f81   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1f0h)		;8f84   ; la linea del jugador, en puntos
	cp 058h		;8f87   ; solo en el piso del medio
	jr nz,mira_el_suelo		;8f89
	ld ix,0e0aah		;8f8b   ; los datos de los sprites: el jugador
	ld e,(ix+004h)		;8f8f   ; el jugador, el pecho: color, y el bit de correrlo
	ld a,(0e19ch)		;8f92   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 001h		;8f95   ; ¿a la izquierda?
	jr z,hacia_la_izquierda		;8f97
	ld a,(0e38ch)		;8f99   ; una columna, para buscar su casilla
	bit 7,e		;8f9c
	jr nz,entra_por_la_izquierda		;8f9e
	cp 0f8h		;8fa0
	jr z,L_901B		;8fa2
	cp 0fch		;8fa4   ; sale por la derecha
	jr nz,L_8FF2		;8fa6
	ld a,018h		;8fa8
	jr pone_el_corrimiento		;8faa
entra_por_la_izquierda:
	cp 024h		;8fac
	jr nz,L_901B		;8fae
	ld a,004h		;8fb0
	jr quita_el_corrimiento		;8fb2
hacia_la_izquierda:
	ld a,(0e38ch)		;8fb4   ; una columna, para buscar su casilla
	bit 7,e		;8fb7
	jr nz,sale_por_la_izquierda		;8fb9
	and a			;8fbb
	jr z,L_8FC6		;8fbc
	cp 0fch		;8fbe
	jr nz,L_8FF2		;8fc0
	ld a,01ch		;8fc2
	jr pone_el_corrimiento		;8fc4
L_8FC6:
	ld a,020h		;8fc6
pone_el_corrimiento:		; Los sprites, 32 puntos a la izquierda
	set 7,(ix+004h)		;8fc8   ; el jugador, el pecho: color, y el bit de correrlo
	set 7,(ix+00bh)		;8fcc   ; el jugador, la cabeza: color, y el bit de correrlo
	set 7,(ix+012h)		;8fd0   ; el jugador, las piernas: color, y el bit de correrlo
	jr L_901B		;8fd4
sale_por_la_izquierda:
	cp 014h		;8fd6
	jr nz,L_901B		;8fd8
	ld a,0f8h		;8fda
quita_el_corrimiento:
	res 7,(ix+004h)		;8fdc   ; el jugador, el pecho: color, y el bit de correrlo
	res 7,(ix+00bh)		;8fe0   ; el jugador, la cabeza: color, y el bit de correrlo
	res 7,(ix+012h)		;8fe4   ; el jugador, las piernas: color, y el bit de correrlo
	jr L_901B		;8fe8
mira_el_suelo:
	ld a,(0e38ch)		;8fea   ; una columna, para buscar su casilla
	and a			;8fed   ; el borde de la pantalla
	ret z			;8fee
	cp 0f8h		;8fef
	ret z			;8ff1
L_8FF2:
	call casilla_de_los_pies		;8ff2   ; la casilla que tiene debajo
	ld a,(0e19ch)		;8ff5   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 001h		;8ff8   ; ¿a la izquierda?
	jr z,L_8FFD		;8ffa
	inc hl			;8ffc
L_8FFD:
	call 0004ah		;8ffd   ; BIOS RDVRM - Reads the content of VRAM
	cp 007h		;9000   ; del 7 al 9: un piso
	jp m,no_hay_suelo		;9002
	cp 00ah		;9005   ; ¿pasado el piso?
	jp m,L_9018		;9007
no_hay_suelo:
	ld a,(0e19ch)		;900a   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 002h		;900d   ; ¿a la derecha?
	jr z,se_cae		;900f
	ld a,(0e38ch)		;9011   ; una columna, para buscar su casilla
	and 007h		;9014   ; justo entre dos caracteres, no cae
	jr z,se_cae		;9016
L_9018:
	ld a,(0e38ch)		;9018   ; una columna, para buscar su casilla
L_901B:
	ld (0e1efh),a		;901b   ; la columna del jugador, en puntos
	call pose_de_andar		;901e   ; la pose siguiente de andar
	ret			;9021
se_cae:
	ld hl,0e38dh		;9022   ; bit 0, lo ha matado un enemigo; 1, una trampa
	ld (hl),000h		;9025   ; bit 0, lo ha matado un enemigo; 1, una trampa
	call empieza_a_morir		;9027   ; el jugador muere
	jr L_9018		;902a
en_el_poste:		; cambia de lado, o se baja a un piso o a un cable
	ld a,(0e1efh)		;902c   ; la columna del jugador, en puntos
	ld (0e38ch),a		;902f   ; una columna, para buscar su casilla
	ld a,001h		;9032
	call busca_el_sprite		;9034   ; IX, a los datos del sprite numero A
	push de			;9037
	call mira_si_hay_cable		;9038   ; si hay un cable al alcance, se suelta por el
	pop de			;903b
	ld a,(0e1f1h)		;903c   ; 1, baja por un cable
	and a			;903f
	ret nz			;9040
	ld a,d			;9041
	cp 002h		;9042
	jr z,del_poste_a_la_derecha		;9044
	ld a,(0e19ch)		;9046   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;9049   ; ¿mira a la izquierda?
	jr z,al_otro_lado		;904b
	ld a,(0e1f0h)		;904d   ; la linea del jugador, en puntos
	add a,010h		;9050
	call casilla		;9052   ; de una linea y una columna, a su sitio en la pantalla
	call 0004ah		;9055   ; BIOS RDVRM - Reads the content of VRAM
	ld b,001h		;9058
	cp 007h		;905a   ; ¿un piso?
	jp m,L_9064		;905c
	cp 00ah		;905f   ; ¿pasado el piso?
	jp m,L_906D		;9061
L_9064:
	call caracter_de_abajo		;9064   ; el caracter del renglon siguiente
	cp 007h		;9067   ; ¿un piso?
	ret m			;9069
	cp 00ah		;906a   ; ¿pasado el piso?
	ret p			;906c   ; no hay piso: se queda en el poste
L_906D:
	ld a,001h		;906d
	jr se_baja_al_piso		;906f
al_otro_lado:
	ld hl,0e19ch		;9071   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	dec (hl)			;9074   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1efh)		;9075   ; la columna del jugador, en puntos
	sub 008h		;9078
	ld (0e1efh),a		;907a   ; la columna del jugador, en puntos
	call columna_del_jugador		;907d   ; la misma columna en sus tres sprites
pose_de_trepar_1:		; el dibujo de trepar, a la derecha
	ld hl,0ab96h		;9080   ; jugador trepa 2
	ld a,(ix+005h)		;9083   ; el jugador, el pecho: que dibujo toca
	cp 001h		;9086
	jr z,L_908D		;9088
	ld hl,0ab4ah		;908a   ; jugador trepa 1
L_908D:
	call dibujo_del_jugador		;908d   ; carga su dibujo
	ret			;9090
del_poste_a_la_derecha:
	ld a,(0e19ch)		;9091   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;9094   ; ¿mira a la izquierda?
	jr nz,al_lado_izquierdo		;9096
	ld a,(0e1f0h)		;9098   ; la linea del jugador, en puntos
	add a,010h		;909b
	call casilla		;909d   ; de una linea y una columna, a su sitio en la pantalla
	inc hl			;90a0
	call 0004ah		;90a1   ; BIOS RDVRM - Reads the content of VRAM
	ld b,001h		;90a4
	cp 007h		;90a6   ; ¿un piso?
	jp m,L_90B0		;90a8
	cp 00ah		;90ab   ; ¿pasado el piso?
	jp m,L_90B9		;90ad
L_90B0:
	call caracter_de_abajo		;90b0   ; el caracter del renglon siguiente
	cp 007h		;90b3   ; ¿un piso?
	ret m			;90b5
	cp 00ah		;90b6   ; ¿pasado el piso?
	ret p			;90b8
L_90B9:
	ld a,002h		;90b9
se_baja_al_piso:
	ld (0e19ch),a		;90bb   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1f0h)		;90be   ; la linea del jugador, en puntos
	bit 0,b		;90c1
	jr z,L_90C7		;90c3
	sub 008h		;90c5
L_90C7:
	res 2,a		;90c7
	ld (0e1f0h),a		;90c9   ; la linea del jugador, en puntos
	call coloca_al_jugador		;90cc   ; sus tres sprites, en su sitio
	call pose_de_andar_2		;90cf   ; la pose siguiente
	ret			;90d2
al_lado_izquierdo:
	ld hl,0e19ch		;90d3   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	inc (hl)			;90d6   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1efh)		;90d7   ; la columna del jugador, en puntos
	add a,008h		;90da
	ld (0e1efh),a		;90dc   ; la columna del jugador, en puntos
	call columna_del_jugador		;90df   ; la misma columna en sus tres sprites
pose_de_trepar_2:		; el dibujo de trepar, a la izquierda
	ld hl,0ab96h		;90e2   ; jugador trepa 2
	ld a,(ix+005h)		;90e5   ; el jugador, el pecho: que dibujo toca
	cp 001h		;90e8
	jr z,L_90EF		;90ea
	ld hl,0ab4ah		;90ec   ; jugador trepa 1
L_90EF:
	call dibujo_en_espejo		;90ef   ; carga su dibujo, mirando al otro lado
	ret			;90f2
caracter_de_abajo:		; el caracter del renglon siguiente
	ld b,000h		;90f3
	ld de,00020h		;90f5   ; un renglon de la pantalla
	add hl,de			;90f8
	call 0004ah		;90f9   ; BIOS RDVRM - Reads the content of VRAM
	ret			;90fc
casilla_de_los_pies:		; la casilla que tiene debajo
	ld a,(0e1f0h)		;90fd   ; la linea del jugador, en puntos
	add a,018h		;9100
casilla:		; de una linea y una columna, a su sitio en la pantalla
	push bc			;9102
	push de			;9103
	push af			;9104
	ld b,a			;9105
	srl b		;9106   ; la linea, entre ocho
	srl b		;9108   ; la columna, entre ocho
	srl b		;910a
	ld hl,01800h		;910c   ; fila 0, columna 0
	ld de,00020h		;910f   ; un renglon de la pantalla
L_9112:
	add hl,de			;9112   ; un renglon mas
	djnz L_9112		;9113
	ld a,(0e38ch)		;9115   ; una columna, para buscar su casilla
	ld b,a			;9118
	srl b		;9119
	srl b		;911b
	srl b		;911d
	ld a,b			;911f
	and a			;9120
	jr z,L_9126		;9121
L_9123:
	inc hl			;9123   ; una columna mas
	djnz L_9123		;9124
L_9126:
	pop af			;9126
	pop de			;9127
	pop bc			;9128
	ret			;9129
mira_si_hay_cable:		; si hay un cable al alcance, se suelta por el
	bit 0,d		;912a
	jr z,L_913A		;912c
	ld c,062h		;912e   ; el que baja a la izquierda
	ld a,(0e19ch)		;9130   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;9133   ; ¿mira a la izquierda?
	push af			;9135
	jr nz,L_9146		;9136
	jr L_9144		;9138
L_913A:
	ld c,00ah		;913a   ; el que baja a la derecha
	ld a,(0e19ch)		;913c   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;913f   ; ¿mira a la izquierda?
	push af			;9141
	jr z,L_9146		;9142
L_9144:
	pop af			;9144
	ret			;9145
L_9146:
	ld a,(0e1f0h)		;9146   ; la linea del jugador, en puntos
	add a,008h		;9149
	call casilla		;914b   ; de una linea y una columna, a su sitio en la pantalla
	pop af			;914e
	jr nz,L_9152		;914f
	inc hl			;9151
L_9152:
	ld b,000h		;9152
	call 0004ah		;9154   ; BIOS RDVRM - Reads the content of VRAM
	cp c			;9157
	jr z,se_suelta		;9158
	ld b,001h		;915a   ; mas abajo
	ld de,00020h		;915c   ; un renglon de la pantalla
	add hl,de			;915f
	call 0004ah		;9160   ; BIOS RDVRM - Reads the content of VRAM
	cp c			;9163
	ret nz			;9164
	ld a,(0e1f0h)		;9165   ; la linea del jugador, en puntos
	bit 2,a		;9168
	ret z			;916a   ; el cable esta a media altura
se_suelta:
	ld a,(0e19ch)		;916b   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;916e   ; ¿mira a la izquierda?
	jr nz,L_9179		;9170
	ld a,(0e1efh)		;9172   ; la columna del jugador, en puntos
	add a,003h		;9175
	jr L_917E		;9177
L_9179:
	ld a,(0e1efh)		;9179   ; la columna del jugador, en puntos
	sub 003h		;917c
L_917E:
	ld (0e1efh),a		;917e   ; la columna del jugador, en puntos
	ld a,(0e1f0h)		;9181   ; la linea del jugador, en puntos
	bit 0,b		;9184
	jr z,L_918A		;9186
	add a,008h		;9188
L_918A:
	res 2,a		;918a
	add a,006h		;918c
	ld (0e1f0h),a		;918e   ; la linea del jugador, en puntos
	ld a,001h		;9191
	ld (0e1f1h),a		;9193   ; 1, baja por un cable
	ld hl,0bdb2h		;9196   ; ruido del cable
	call pone_en_la_primera		;9199   ; el sonido HL, en la primera voz
esconde_la_espada:		; los tres sprites del jugador, sin la espada
	ld c,003h		;919c
muestra_al_jugador:		; sus sprites, y la espada si C es par
	ld a,001h		;919e
	call ensena_sprites		;91a0   ; los cuatro primeros sprites
	xor a			;91a3
	ld b,003h		;91a4
	bit 0,c		;91a6
	jr nz,L_91AB		;91a8
	inc b			;91aa
L_91AB:
	ld hl,0e0aah		;91ab   ; los datos de los sprites: el jugador
	call pone_en_varios		;91ae   ; pone A cada siete bytes, B veces
	ret			;91b1

; ----------------------------------------------------------------------
; ===== POR EL CABLE =====
; ----------------------------------------------------------------------
baja_por_el_cable:		; cada seis interrupciones, un paso
	ld hl,0e1f1h		;91b2   ; 1, baja por un cable
	bit 0,(hl)		;91b5   ; ¿va por un cable?
	ret z			;91b7
	inc hl			;91b8
	dec (hl)			;91b9
	ret nz			;91ba
	ld (hl),006h		;91bb
	ld a,(0e1f0h)		;91bd   ; la linea del jugador, en puntos
	add a,002h		;91c0   ; dos lineas abajo
	ld (0e1f0h),a		;91c2   ; la linea del jugador, en puntos
	ld ix,0e0aah		;91c5   ; los datos de los sprites: el jugador
	ld a,(0e19ch)		;91c9   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;91cc   ; ¿mira a la izquierda?
	jr nz,baja_a_la_izquierda		;91ce
	ld a,(0e1efh)		;91d0   ; la columna del jugador, en puntos
	add a,005h		;91d3   ; y cinco columnas a un lado
	ld (0e1efh),a		;91d5   ; la columna del jugador, en puntos
	ld (0e38ch),a		;91d8   ; una columna, para buscar su casilla
	ld a,(0e1f0h)		;91db   ; la linea del jugador, en puntos
	call casilla		;91de   ; de una linea y una columna, a su sitio en la pantalla
	inc hl			;91e1
	call 0004ah		;91e2   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;91e5   ; ha llegado al poste
	jr z,agarra_el_poste		;91e7
	call cuerpo_en_el_cable		;91e9   ; coloca los tres sprites
	call dibujo_del_jugador		;91ec   ; carga su dibujo
	ret			;91ef
agarra_el_poste:
	ld a,003h		;91f0
	ld (0e19ch),a		;91f2   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1f0h)		;91f5   ; la linea del jugador, en puntos
	sub 006h		;91f8
	ld (0e1f0h),a		;91fa   ; la linea del jugador, en puntos
	ld a,(0e1efh)		;91fd   ; la columna del jugador, en puntos
	sub 003h		;9200
	ld (0e1efh),a		;9202   ; la columna del jugador, en puntos
	call coloca_al_jugador		;9205   ; sus tres sprites, en su sitio
	call esconde_la_espada		;9208   ; los tres sprites del jugador, sin la espada
	call pose_de_trepar_1		;920b   ; el dibujo de trepar, a la derecha
	jr L_924E		;920e
baja_a_la_izquierda:
	ld a,(0e1efh)		;9210   ; la columna del jugador, en puntos
	sub 005h		;9213
	ld (0e1efh),a		;9215   ; la columna del jugador, en puntos
	ld (0e38ch),a		;9218   ; una columna, para buscar su casilla
	ld a,(0e1f0h)		;921b   ; la linea del jugador, en puntos
	call casilla		;921e   ; de una linea y una columna, a su sitio en la pantalla
	inc hl			;9221
	call 0004ah		;9222   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;9225   ; ¿un poste?
	jr z,L_9230		;9227
	call cuerpo_en_el_cable		;9229   ; coloca los tres sprites
	call dibujo_en_espejo		;922c   ; carga su dibujo, mirando al otro lado
	ret			;922f
L_9230:
	ld a,004h		;9230
	ld (0e19ch),a		;9232   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1f0h)		;9235   ; la linea del jugador, en puntos
	sub 006h		;9238
	ld (0e1f0h),a		;923a   ; la linea del jugador, en puntos
	ld a,(0e1efh)		;923d   ; la columna del jugador, en puntos
	add a,003h		;9240
	ld (0e1efh),a		;9242   ; la columna del jugador, en puntos
	call coloca_al_jugador		;9245   ; sus tres sprites, en su sitio
	call esconde_la_espada		;9248   ; los tres sprites del jugador, sin la espada
	call pose_de_trepar_2		;924b   ; el dibujo de trepar, a la izquierda
L_924E:
	xor a			;924e
	ld (0e1f1h),a		;924f   ; 1, baja por un cable
	ret			;9252
cuerpo_en_el_cable:		; coloca los tres sprites
	ld a,(0e1f0h)		;9253   ; la linea del jugador, en puntos
	ld (ix+001h),a		;9256   ; el jugador, el pecho: linea
	ld (ix+008h),a		;9259   ; el jugador, la cabeza: linea
	add a,008h		;925c
	ld (ix+00fh),a		;925e   ; el jugador, las piernas: linea
	call columna_del_jugador		;9261   ; la misma columna en sus tres sprites
	add a,008h		;9264
	ld hl,0e19ch		;9266   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,(hl)		;9269   ; ¿mira a la izquierda?
	jr z,L_926F		;926b
	sub 010h		;926d
L_926F:
	ld (ix+010h),a		;926f   ; el jugador, las piernas: columna
	ld hl,0abe2h		;9272   ; jugador en el cable
	ret			;9275
pose_de_andar:		; la pose siguiente de andar
	ld a,001h		;9276
	call busca_el_sprite		;9278   ; IX, a los datos del sprite numero A
pose_de_andar_2:		; la pose siguiente
	ld hl,0aa51h		;927b   ; jugador anda 1
	ld a,(ix+005h)		;927e   ; el jugador, el pecho: que dibujo toca
	inc a			;9281
	cp 004h		;9282
	jr z,L_9292		;9284
	ld hl,0aaa4h		;9286   ; jugador anda 2
	cp 002h		;9289
	jr z,L_9294		;928b
	ld hl,0aaf7h		;928d   ; jugador de pie
	jr L_9294		;9290
L_9292:
	ld a,001h		;9292
L_9294:
	ld (ix+005h),a		;9294   ; el jugador, el pecho: que dibujo toca
	call columna_del_jugador		;9297   ; la misma columna en sus tres sprites
	ld a,(0e19ch)		;929a   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 001h		;929d   ; ¿a la izquierda?
	jr z,dibujo_en_espejo		;929f
dibujo_del_jugador:		; carga su dibujo
	ld de,03800h		;92a1
dibujo_a_la_vram:		; los trozos de HL, a DE
	push hl			;92a4
	pop ix		;92a5
	call dibujo_en_de		;92a7   ; los trozos de IX, a la VRAM en DE
	ret			;92aa
dibujo_en_espejo:		; carga su dibujo, mirando al otro lado
	ld b,(hl)			;92ab
	srl b		;92ac   ; cuatro trozos por sprite
	srl b		;92ae
	inc hl			;92b0
	push hl			;92b1
	pop ix		;92b2
	ld hl,03800h		;92b4   ; el dibujo del sprite 0
	call carga_en_espejo		;92b7   ; B dibujos, mirando al otro lado
	ret			;92ba
columna_del_jugador:		; la misma columna en sus tres sprites
	ld a,(0e1efh)		;92bb   ; la columna del jugador, en puntos
	ld (ix+002h),a		;92be   ; el jugador, el pecho: columna
	ld (ix+009h),a		;92c1   ; el jugador, la cabeza: columna
	ld (ix+010h),a		;92c4   ; el jugador, las piernas: columna
	ret			;92c7

; ----------------------------------------------------------------------
; ===== TREPAR =====
; ----------------------------------------------------------------------
sube:
	ld hl,0e0aeh		;92c8   ; el jugador, el bit de correr 32 puntos a la izquierda
	bit 7,(hl)		;92cb   ; medio fuera de la pantalla, no
	ret nz			;92cd
	ld a,(0e1efh)		;92ce   ; la columna del jugador, en puntos
	ld (0e38ch),a		;92d1   ; una columna, para buscar su casilla
	ld a,(0e19ch)		;92d4   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;92d7   ; ¿en un poste?
	jp m,L_92FC		;92d9
	ld a,(0e1f0h)		;92dc   ; la linea del jugador, en puntos
	call caracter_del_poste		;92df   ; el caracter que hay a esa altura del poste
	cp 005h		;92e2   ; el remate del poste
	ret z			;92e4
	ld a,(0e19ch)		;92e5   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 005h		;92e8   ; ¿bajando por un poste?
	jp m,L_92F8		;92ea
	jr z,L_92F3		;92ed
	ld a,004h		;92ef
	jr L_92F5		;92f1
L_92F3:
	ld a,003h		;92f3
L_92F5:
	ld (0e19ch),a		;92f5   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
L_92F8:
	call trepa		;92f8   ; un paso por el poste, con su dibujo y su ruido
	ret			;92fb
L_92FC:
	ld a,001h		;92fc
	jr L_9365		;92fe
baja:
	ld hl,0e0aeh		;9300   ; el jugador, el bit de correr 32 puntos a la izquierda
	bit 7,(hl)		;9303   ; ¿medio fuera de la pantalla?
	ret nz			;9305
	ld a,(0e1efh)		;9306   ; la columna del jugador, en puntos
	ld (0e38ch),a		;9309   ; una columna, para buscar su casilla
	ld a,(0e19ch)		;930c   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;930f   ; ¿en un poste?
	jp m,busca_un_poste		;9311
	ld a,(0e1f0h)		;9314   ; la linea del jugador, en puntos
	add a,020h		;9317
	call caracter_del_poste		;9319   ; el caracter que hay a esa altura del poste
	cp 006h		;931c   ; ¿un poste?
	jp m,al_pie_del_poste		;931e
	cp 00ah		;9321   ; ¿pasado el piso?
	jp m,sigue_bajando		;9323
al_pie_del_poste:
	ld a,(0e19ch)		;9326   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 005h		;9329   ; ¿bajando por un poste?
	jr nz,L_9339		;932b
	ld a,(0e1efh)		;932d   ; la columna del jugador, en puntos
	add a,004h		;9330
	ld (0e38ch),a		;9332   ; una columna, para buscar su casilla
	ld a,002h		;9335
	jr L_9343		;9337
L_9339:
	ld a,(0e1efh)		;9339   ; la columna del jugador, en puntos
	sub 004h		;933c
	ld (0e38ch),a		;933e   ; una columna, para buscar su casilla
	ld a,001h		;9341
L_9343:
	ld (0e19ch),a		;9343   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld d,a			;9346
	call anda		;9347   ; por el suelo; en los bordes, a la otra puerta
	ret			;934a
sigue_bajando:
	ld a,(0e19ch)		;934b   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 005h		;934e   ; ¿bajando por un poste?
	jp p,L_9360		;9350
	cp 004h		;9353   ; ¿en un poste, al otro lado?
	jr z,L_935B		;9355
	ld a,005h		;9357
	jr L_935D		;9359
L_935B:
	ld a,006h		;935b
L_935D:
	ld (0e19ch),a		;935d   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
L_9360:
	call trepa		;9360   ; un paso por el poste, con su dibujo y su ruido
	ret			;9363
busca_un_poste:
	xor a			;9364
L_9365:
	ld (0e19fh),a		;9365   ; por donde se lee, apuntado un momento
	and a			;9368
	jr z,L_9380		;9369
	ld a,(0e1f0h)		;936b   ; la linea del jugador, en puntos
	call casilla		;936e   ; de una linea y una columna, a su sitio en la pantalla
	call 0004ah		;9371   ; BIOS RDVRM - Reads the content of VRAM
	cp 005h		;9374   ; no sube por el remate
	ret z			;9376
	inc hl			;9377
	call 0004ah		;9378   ; BIOS RDVRM - Reads the content of VRAM
	cp 005h		;937b   ; ¿el remate de un poste?
	jr nz,L_9396		;937d
	ret			;937f
L_9380:
	ld a,(0e1f0h)		;9380   ; la linea del jugador, en puntos
	add a,020h		;9383
	call casilla		;9385   ; de una linea y una columna, a su sitio en la pantalla
	call 0004ah		;9388   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;938b   ; ¿un poste?
	jr z,L_9396		;938d
	inc hl			;938f
	call 0004ah		;9390   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;9393   ; ¿un poste?
	ret nz			;9395
L_9396:
	call se_agarra		;9396   ; se agarra al poste que tiene delante
	ret			;9399
caracter_del_poste:		; el caracter que hay a esa altura del poste
	call casilla		;939a   ; de una linea y una columna, a su sitio en la pantalla
	ld a,(0e19ch)		;939d   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;93a0   ; ¿en un poste?
	jr z,L_93AA		;93a2
	cp 005h		;93a4   ; ¿bajando por un poste?
	jr z,L_93AA		;93a6
	jr L_93AB		;93a8
L_93AA:
	inc hl			;93aa
L_93AB:
	call 0004ah		;93ab   ; BIOS RDVRM - Reads the content of VRAM
	ret			;93ae
trepa:		; un paso por el poste, con su dibujo y su ruido
	ld hl,0bda5h		;93af   ; ruido de trepar
	call pone_en_la_primera		;93b2   ; el sonido HL, en la primera voz
	ld ix,0e0aah		;93b5   ; los datos de los sprites: el jugador
	ld a,(0e19ch)		;93b9   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 005h		;93bc   ; ¿bajando por un poste?
	jp p,trepa_hacia_abajo		;93be
	cp 003h		;93c1   ; ¿en un poste?
	jr nz,L_93D7		;93c3
	ld a,(ix+005h)		;93c5   ; el jugador, el pecho: que dibujo toca
	cp 002h		;93c8
	jp z,L_9408		;93ca
	ld a,(0e1f0h)		;93cd   ; la linea del jugador, en puntos
	sub 004h		;93d0
	ld (0e1f0h),a		;93d2   ; la linea del jugador, en puntos
	jr L_93F8		;93d5
L_93D7:
	ld a,(ix+005h)		;93d7   ; el jugador, el pecho: que dibujo toca
	cp 002h		;93da
	jp z,L_942E		;93dc
	ld a,(0e1f0h)		;93df   ; la linea del jugador, en puntos
	sub 004h		;93e2
	ld (0e1f0h),a		;93e4   ; la linea del jugador, en puntos
	jp L_941B		;93e7
trepa_hacia_abajo:
	ld a,(0e19ch)		;93ea   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 005h		;93ed   ; ¿bajando por un poste?
	jr nz,L_9414		;93ef
	ld a,(ix+005h)		;93f1   ; el jugador, el pecho: que dibujo toca
	cp 002h		;93f4
	jr z,L_9400		;93f6
L_93F8:
	inc (ix+005h)		;93f8   ; el jugador, el pecho: que dibujo toca
	ld hl,0ab4ah		;93fb   ; jugador trepa 1
	jr L_940D		;93fe
L_9400:
	ld a,(0e1f0h)		;9400   ; la linea del jugador, en puntos
	add a,004h		;9403
	ld (0e1f0h),a		;9405   ; la linea del jugador, en puntos
L_9408:
	call otra_pose_de_trepar		;9408   ; el otro dibujo
	jr L_9410		;940b
L_940D:
	call coloca_al_jugador		;940d   ; sus tres sprites, en su sitio
L_9410:
	call dibujo_del_jugador		;9410   ; carga su dibujo
	ret			;9413
L_9414:
	ld a,(ix+005h)		;9414   ; el jugador, el pecho: que dibujo toca
	cp 002h		;9417
	jr z,L_9426		;9419
L_941B:
	inc (ix+005h)		;941b   ; el jugador, el pecho: que dibujo toca
	ld hl,0ab4ah		;941e   ; jugador trepa 1
	call coloca_al_jugador		;9421   ; sus tres sprites, en su sitio
	jr L_9431		;9424
L_9426:
	ld a,(0e1f0h)		;9426   ; la linea del jugador, en puntos
	add a,004h		;9429
	ld (0e1f0h),a		;942b   ; la linea del jugador, en puntos
L_942E:
	call otra_pose_de_trepar		;942e   ; el otro dibujo
L_9431:
	call dibujo_en_espejo		;9431   ; carga su dibujo, mirando al otro lado
	ret			;9434
otra_pose_de_trepar:		; el otro dibujo
	ld hl,0ab96h		;9435   ; jugador trepa 2
	dec (ix+005h)		;9438   ; el jugador, el pecho: que dibujo toca
coloca_al_jugador:		; sus tres sprites, en su sitio
	ld a,(0e1f0h)		;943b   ; la linea del jugador, en puntos
	ld (ix+001h),a		;943e   ; el jugador, el pecho: linea
	sub 008h		;9441   ; la cabeza, ocho puntos mas arriba
	ld (ix+008h),a		;9443   ; el jugador, la cabeza: linea
	add a,010h		;9446   ; y las piernas, debajo
	ld (ix+00fh),a		;9448   ; el jugador, las piernas: linea
	call columna_del_jugador		;944b   ; la misma columna en sus tres sprites
	ret			;944e
se_agarra:		; se agarra al poste que tiene delante
	ld ix,0e0aah		;944f   ; los datos de los sprites: el jugador
	ld a,(0e1f0h)		;9453   ; la linea del jugador, en puntos
	add a,008h		;9456
	call casilla		;9458   ; de una linea y una columna, a su sitio en la pantalla
	ld a,(0e1efh)		;945b   ; la columna del jugador, en puntos
	and 007h		;945e
	jr nz,L_9469		;9460
	call 0004ah		;9462   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;9465   ; ¿un poste?
	jr z,L_94BE		;9467
L_9469:
	inc hl			;9469
	call 0004ah		;946a   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;946d   ; ¿un poste?
	ret nz			;946f
	ld (ix+005h),001h		;9470   ; el jugador, el pecho: que dibujo toca
	ld a,(0e19ch)		;9474   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 002h		;9477   ; ¿a la derecha?
	jr nz,L_94A6		;9479
	ld a,(0e1efh)		;947b   ; la columna del jugador, en puntos
	res 2,a		;947e   ; en columnas enteras
L_9480:
	ld (0e1efh),a		;9480   ; la columna del jugador, en puntos
	ld a,(0e19fh)		;9483   ; por donde se lee, apuntado un momento
	and a			;9486
	jr z,L_9495		;9487
	ld a,003h		;9489
L_948B:
	ld (0e19ch),a		;948b   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1f0h)		;948e   ; la linea del jugador, en puntos
	add a,004h		;9491
	jr L_949F		;9493
L_9495:
	ld a,005h		;9495
L_9497:
	ld (0e19ch),a		;9497   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld a,(0e1f0h)		;949a   ; la linea del jugador, en puntos
	add a,008h		;949d
L_949F:
	ld (0e1f0h),a		;949f   ; la linea del jugador, en puntos
	call trepa		;94a2   ; un paso por el poste, con su dibujo y su ruido
	ret			;94a5
L_94A6:
	ld a,(0e1efh)		;94a6   ; la columna del jugador, en puntos
	res 2,a		;94a9
	add a,008h		;94ab
L_94AD:
	ld (0e1efh),a		;94ad   ; la columna del jugador, en puntos
	ld a,(0e19fh)		;94b0   ; por donde se lee, apuntado un momento
	and a			;94b3
	jr z,L_94BA		;94b4
	ld a,004h		;94b6
	jr L_948B		;94b8
L_94BA:
	ld a,006h		;94ba
	jr L_9497		;94bc
L_94BE:
	ld (ix+005h),001h		;94be   ; el jugador, el pecho: que dibujo toca
	ld a,(0e19ch)		;94c2   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 002h		;94c5   ; ¿a la derecha?
	jr nz,L_94D1		;94c7
	ld a,(0e1efh)		;94c9   ; la columna del jugador, en puntos
	sub 008h		;94cc
	jp L_9480		;94ce
L_94D1:
	ld a,(0e1efh)		;94d1   ; la columna del jugador, en puntos
	jr L_94AD		;94d4
pose_de_la_patada:		; el dibujo de la patada
	ld ix,0e0aah		;94d6   ; los datos de los sprites: el jugador
	call esconde_la_espada		;94da   ; los tres sprites del jugador, sin la espada
	ld a,(0e19ch)		;94dd   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 001h		;94e0   ; ¿a la izquierda?
	jr z,L_94EB		;94e2
	ld a,(0e1efh)		;94e4   ; la columna del jugador, en puntos
	add a,004h		;94e7
	jr L_94F0		;94e9
L_94EB:
	ld a,(0e1efh)		;94eb   ; la columna del jugador, en puntos
	sub 004h		;94ee
L_94F0:
	ld (0e1efh),a		;94f0   ; la columna del jugador, en puntos
	call columna_del_jugador		;94f3   ; la misma columna en sus tres sprites
	ld hl,0ac2eh		;94f6   ; jugador da una patada
	ld a,(0e19ch)		;94f9   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 001h		;94fc   ; ¿a la izquierda?
	jr z,L_9504		;94fe
	call dibujo_del_jugador		;9500   ; carga su dibujo
	ret			;9503
L_9504:
	call dibujo_en_espejo		;9504   ; carga su dibujo, mirando al otro lado
	ret			;9507
fin_de_la_patada:		; vuelve al dibujo de andar
	ld ix,0e0aah		;9508   ; los datos de los sprites: el jugador
	call esconde_la_espada		;950c   ; los tres sprites del jugador, sin la espada
	ld a,(0e19ch)		;950f   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 001h		;9512   ; ¿a la izquierda?
	jr z,L_951D		;9514
	ld a,(0e1efh)		;9516   ; la columna del jugador, en puntos
	sub 004h		;9519
	jr L_9522		;951b
L_951D:
	ld a,(0e1efh)		;951d   ; la columna del jugador, en puntos
	add a,004h		;9520
L_9522:
	ld (0e1efh),a		;9522   ; la columna del jugador, en puntos
	call pose_de_andar_2		;9525   ; la pose siguiente
	ret			;9528

; ----------------------------------------------------------------------
; ===== COGER PIEZAS =====
; ----------------------------------------------------------------------
coge_una_pieza:		; la que pisa, y la pone en el dibujo de arriba
	ld hl,0e0aeh		;9529   ; el jugador, el bit de correr 32 puntos a la izquierda
	bit 7,(hl)		;952c   ; ¿medio fuera de la pantalla?
	ret nz			;952e
	ld a,(0e19ch)		;952f   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;9532   ; ¿en un poste?
	ret p			;9534   ; en un poste no se cogen
	ld a,(0e1efh)		;9535   ; la columna del jugador, en puntos
	ld (0e38ch),a		;9538   ; una columna, para buscar su casilla
	ld a,(0e1f0h)		;953b   ; la linea del jugador, en puntos
	add a,010h		;953e
	push af			;9540
	ld a,(0e19ch)		;9541   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 002h		;9544   ; ¿a la derecha?
	jr z,L_955E		;9546
	pop af			;9548
	call casilla		;9549   ; de una linea y una columna, a su sitio en la pantalla
	call 0004ah		;954c   ; BIOS RDVRM - Reads the content of VRAM
	cp 01ch		;954f   ; las piezas son del 1Ch al 2Fh
	ret m			;9551
	cp 030h		;9552   ; ¿pasadas las piezas?
	ret p			;9554
	ld c,a			;9555
	ld a,(0e1efh)		;9556   ; la columna del jugador, en puntos
	bit 2,a		;9559
	ret nz			;955b
	jr pieza_cogida		;955c
L_955E:
	pop af			;955e
	call casilla		;955f   ; de una linea y una columna, a su sitio en la pantalla
	inc hl			;9562
	call 0004ah		;9563   ; BIOS RDVRM - Reads the content of VRAM
	cp 01ch		;9566   ; ¿una pieza?
	ret m			;9568
	cp 030h		;9569   ; ¿pasadas las piezas?
	ret p			;956b
	ld c,a			;956c
pieza_cogida:
	ld a,(0e1bah)		;956d   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	bit 7,a		;9570   ; ¿es la de premio?
	jp nz,pieza_del_premio		;9572
	ld a,002h		;9575   ; la quita
	call 0004dh		;9577   ; BIOS WRTVRM - Writes data in VRAM
	push bc			;957a
	call puntos_de_una_pieza		;957b   ; 250 puntos, y su ruido
	pop bc			;957e
	ld ix,0e26eh		;957f   ; las piezas de la izquierda: cogida, donde esta y cual es
	ld b,008h		;9583   ; busca cual era
L_9585:
	bit 0,(ix+000h)		;9585   ; el jugador, el pecho: 1, escondido
	jr nz,L_9591		;9589
	ld a,c			;958b
	cp (ix+003h)		;958c   ; el jugador, el pecho: dibujo
	jr z,al_dibujo		;958f
L_9591:
	ld de,00004h		;9591
	add ix,de		;9594   ; la pieza siguiente
	djnz L_9585		;9596
	ret			;9598
al_dibujo:
	set 0,(ix+000h)		;9599   ; el jugador, el pecho: 1, escondido
	ld hl,0e2a9h		;959d   ; cuantas piezas lleva de las ocho
	inc (hl)			;95a0   ; cuantas piezas lleva de las ocho
	ld hl,0180bh		;95a1   ; fila 0, columna 11
	ld b,002h		;95a4
	ld a,01ch		;95a6
L_95A8:
	push bc			;95a8
	ld b,00ah		;95a9   ; diez por renglon
L_95AB:
	cp c			;95ab   ; ¿es su sitio?
	jr z,L_95C2		;95ac
	bit 0,b		;95ae
	jr z,L_95B4		;95b0
	add a,002h		;95b2
L_95B4:
	inc a			;95b4
	inc hl			;95b5
	djnz L_95AB		;95b6
	ld a,01eh		;95b8
	ld bc,00016h		;95ba
	add hl,bc			;95bd   ; al segundo renglon
	pop bc			;95be
	djnz L_95A8		;95bf
	ret			;95c1
L_95C2:
	pop bc			;95c2
	call 0004ah		;95c3   ; BIOS RDVRM - Reads the content of VRAM
	cp 08dh		;95c6   ; ese trozo ya estaba
	ret nz			;95c8   ; ese trozo ya lo tenia
	ld a,c			;95c9
	call 0004dh		;95ca   ; BIOS WRTVRM - Writes data in VRAM
	ret			;95cd
pieza_del_premio:
	ld de,0ffe0h		;95ce
	add hl,de			;95d1
	ld a,(0e19ch)		;95d2   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 002h		;95d5   ; ¿a la derecha?
	jr z,L_95DA		;95d7
	dec hl			;95d9
L_95DA:
	call 0004ah		;95da   ; BIOS RDVRM - Reads the content of VRAM
	push af			;95dd
	ld de,00202h		;95de
	ld a,002h		;95e1
	call borra_un_trozo		;95e3   ; D renglones de E caracteres
	pop af			;95e6
	ld hl,0e1d9h		;95e7   ; cuantas piezas del premio lleva, y cuales
	inc (hl)			;95ea   ; cuantas piezas del premio lleva, y cuales
	ld c,(hl)			;95eb   ; cuantas piezas del premio lleva, y cuales
	ld b,000h		;95ec
	add hl,bc			;95ee
	ld (hl),a			;95ef   ; cuantas piezas del premio lleva, y cuales
	push bc			;95f0
	call pone_una_pieza_del_premio		;95f1   ; la siguiente, en su sitio
	pop bc			;95f4
	ld a,c			;95f5
	cp 00ch		;95f6   ; las doce
	jr nz,puntos_de_una_pieza		;95f8
	call musica_de_pantalla_hecha		;95fa   ; la pantalla esta hecha
	ld hl,0e297h		;95fd   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	set 7,(hl)		;9600   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ret			;9602
puntos_de_una_pieza:		; 250 puntos, y su ruido
	ld bc,00302h		;9603   ; 200
	call suma_puntos		;9606   ; suma C a la cifra B, contando desde la derecha
	ld bc,00205h		;9609   ; y 50
	call suma_puntos		;960c   ; suma C a la cifra B, contando desde la derecha
	ld hl,0bdf3h		;960f   ; ruido de una pieza
	call pone_en_la_tercera		;9612   ; el sonido HL, en la tercera voz
	ret			;9615
cerca_del_borde:		; NZ, demasiado cerca del borde para golpear
	ld hl,0e0aeh		;9616   ; el jugador, el bit de correr 32 puntos a la izquierda
	bit 7,(hl)		;9619   ; ¿medio fuera de la pantalla?
	ret nz			;961b
	ld b,a			;961c
	ld a,(0e1efh)		;961d   ; la columna del jugador, en puntos
	srl a		;9620
	bit 0,b		;9622
	jr z,L_962C		;9624
	cp d			;9626
	jp p,L_9630		;9627
	jr L_9633		;962a
L_962C:
	cp e			;962c
	jp p,L_9633		;962d
L_9630:
	xor a			;9630
	jr L_9635		;9631
L_9633:
	ld a,001h		;9633
L_9635:
	and a			;9635
	ret			;9636

; ----------------------------------------------------------------------
; ===== LA ESPADA =====
; ----------------------------------------------------------------------
espada:		; con el boton y la espada, un golpe
	ld a,(0e293h)		;9637   ; 1, esta usando la espada
	and a			;963a
	jp nz,mientras_dura_la_espada		;963b
	call pega_o_baja		;963e   ; NZ, si da una patada o va por un cable
	ret nz			;9641
	ld a,(0e1b4h)		;9642   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	bit 0,a		;9645   ; ¿lleva la espada?
	ret z			;9647
	ld a,(0e19ch)		;9648   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;964b   ; ¿en un poste?
	ret p			;964d
	ld de,00974h		;964e
	call cerca_del_borde		;9651   ; NZ, demasiado cerca del borde para golpear
	ret nz			;9654
	xor a			;9655
	ld hl,0e1f7h		;9656   ; el boton de la espada
	call mira_el_boton		;9659   ; D a uno, si lo acaba de apretar
	bit 0,d		;965c
	ret z			;965e
	ld a,(0e199h)		;965f   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	cp 001h		;9662   ; hacia arriba, no
	ret z			;9664
	ld hl,0bd84h		;9665   ; ruido de la espada
	call pone_en_la_primera		;9668   ; el sonido HL, en la primera voz
	ld a,001h		;966b
	ld (0e293h),a		;966d   ; 1, esta usando la espada
	ld ix,0e0aah		;9670   ; los datos de los sprites: el jugador
	ld c,004h		;9674   ; con el cuarto sprite, la espada
	call muestra_al_jugador		;9676   ; sus sprites, y la espada si C es par
	ld a,(0e19ch)		;9679   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld c,a			;967c
	ld a,(0e1f0h)		;967d   ; la linea del jugador, en puntos
	add a,004h		;9680
	ld (ix+001h),a		;9682   ; el jugador, el pecho: linea
	add a,004h		;9685
	ld (ix+016h),a		;9687   ; la espada: linea
	ld a,(0e1efh)		;968a   ; la columna del jugador, en puntos
	bit 0,c		;968d
	jr nz,L_969A		;968f
	add a,008h		;9691
	ld (ix+002h),a		;9693   ; el jugador, el pecho: columna
	add a,008h		;9696
	jr L_96A1		;9698
L_969A:
	sub 008h		;969a
	ld (ix+002h),a		;969c   ; el jugador, el pecho: columna
	sub 008h		;969f
L_96A1:
	ld (ix+017h),a		;96a1   ; la espada: columna
	ld hl,0acc3h		;96a4   ; jugador con la espada abajo
	ld a,(0e199h)		;96a7   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	cp 005h		;96aa   ; hacia abajo, mas corto
	jr nz,L_96B4		;96ac
	bit 0,c		;96ae
	jr nz,L_96BF		;96b0
	jr L_96BB		;96b2
L_96B4:
	ld hl,0ac7ah		;96b4   ; jugador con la espada
	bit 0,c		;96b7
	jr nz,L_96BF		;96b9
L_96BB:
	call dibujo_del_jugador		;96bb   ; carga su dibujo
	ret			;96be
L_96BF:
	call dibujo_en_espejo		;96bf   ; carga su dibujo, mirando al otro lado
	ret			;96c2
mientras_dura_la_espada:
	ld hl,0e294h		;96c3   ; lo que falta de la espada
	dec (hl)			;96c6   ; lo que falta de la espada
	jr z,guarda_la_espada		;96c7
	ld a,(hl)			;96c9   ; lo que falta de la espada
	cp 003h		;96ca
	ret m			;96cc
	cp 009h		;96cd
	ret p			;96cf
	ld e,064h		;96d0
	ld a,(0e19ch)		;96d2   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	or 010h		;96d5
	ld (0e2afh),a		;96d7   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	ld b,a			;96da
	ld a,(0e199h)		;96db   ; lo que dice el mando: 1, arriba; 3, derecha; 5, abajo; 7, izquierda
	ld c,a			;96de
	ld a,(0e1f0h)		;96df   ; la linea del jugador, en puntos
	bit 1,c		;96e2
	jr z,L_96EA		;96e4
	sub 004h		;96e6
	jr L_96EC		;96e8
L_96EA:
	add a,008h		;96ea
L_96EC:
	ld (0e2adh),a		;96ec   ; el golpe: linea
	ld a,(0e1efh)		;96ef   ; la columna del jugador, en puntos
	bit 1,c		;96f2
	jr z,L_9702		;96f4
	bit 0,b		;96f6
	jr z,L_96FE		;96f8
	sub 010h		;96fa
	jr donde_da_la_espada		;96fc
L_96FE:
	add a,008h		;96fe
	jr donde_da_la_espada		;9700
L_9702:
	bit 0,b		;9702
	jr z,L_970A		;9704
	sub 00ch		;9706
	jr donde_da_la_espada		;9708
L_970A:
	add a,004h		;970a
donde_da_la_espada:
	ld (0e2aeh),a		;970c   ; el golpe: columna
	ld d,002h		;970f
	bit 1,c		;9711
	jr z,L_9716		;9713
	dec d			;9715   ; de lado, a una rata solo si esta de pie; hacia abajo, siempre
L_9716:
	call da_a_los_faciles		;9716   ; el golpe, contra ratas, delfines y pajaros
	call da_a_las_bolas		;9719   ; el golpe contra las bolas
	ld a,(0e19ah)		;971c   ; que enemigos hay: un bit por clase
	bit 4,a		;971f
	ret z			;9721
	ld d,002h		;9722
	ld a,(0e24bh)		;9724   ; cuantas culebras
	and 00fh		;9727
	ld b,a			;9729
	ld a,041h		;972a   ; tambien da a las culebras
	call da_a_una_clase		;972c   ; el golpe contra los B enemigos desde el numero A
	ret			;972f
guarda_la_espada:
	ld (hl),00bh		;9730
	xor a			;9732
	ld (0e293h),a		;9733   ; 1, esta usando la espada
	ld ix,0e0aah		;9736   ; los datos de los sprites: el jugador
	call esconde_la_espada		;973a   ; los tres sprites del jugador, sin la espada
	ld a,(0e1f0h)		;973d   ; la linea del jugador, en puntos
	ld (ix+001h),a		;9740   ; el jugador, el pecho: linea
	call pose_de_andar_2		;9743   ; la pose siguiente
	ret			;9746

; ----------------------------------------------------------------------
; ===== LAS TRAMPAS =====
; ----------------------------------------------------------------------
mueve_las_trampas:		; aparecen en un piso y disparan chispas
	ld hl,0e23ah		;9747   ; lo que falta para que cambien las trampas
	dec (hl)			;974a   ; lo que falta para que cambien las trampas
	ret nz			;974b
	ld a,(0e24ch)		;974c   ; cuantas trampas
	and 00fh		;974f
	ld b,a			;9751
	ld a,(0e2a5h)		;9752   ; cada cuanto cambian las trampas
	ld (hl),a			;9755
	inc hl			;9756
L_9757:
	push bc			;9757
	push hl			;9758
	ld a,(hl)			;9759   ; hay una trampa puesta
	and a			;975a
	jr z,L_97A8		;975b
	dec (hl)			;975d
	jr z,busca_donde_ponerla		;975e
L_9760:
	pop hl			;9760
	ld bc,00006h		;9761
	add hl,bc			;9764   ; la trampa siguiente
	pop bc			;9765
	djnz L_9757		;9766
	ret			;9768
busca_donde_ponerla:		; En la mitad contraria a la del jugador
	push hl			;9769
	ld hl,0e24dh		;976a   ; donde puede salir una trampa: tres sitios de la izquierda
	ld a,(0e1efh)		;976d   ; la columna del jugador, en puntos
	srl a		;9770
	cp 040h		;9772
	jp p,L_977B		;9774
	ld bc,00009h		;9777   ; las tres de la derecha
	add hl,bc			;977a
L_977B:
	ld a,(0e1f0h)		;977b   ; la linea del jugador, en puntos
	and 00fh		;977e
	ld bc,00304h		;9780
L_9783:
	bit 0,(hl)		;9783
	jr z,L_978A		;9785
	cp c			;9787
	jr z,pone_una_trampa		;9788
L_978A:
	inc c			;978a   ; cada sitio tiene otra altura
	inc c			;978b
	inc c			;978c
	inc c			;978d
	inc hl			;978e
	inc hl			;978f
	inc hl			;9790
	djnz L_9783		;9791
	pop hl			;9793
	inc (hl)			;9794   ; ahora no cabe ninguna
	jr L_9760		;9795
pone_una_trampa:
	ld (hl),000h		;9797   ; sitio ocupado
	inc hl			;9799
	ld b,(hl)			;979a   ; su columna
	inc hl			;979b
	ld c,(hl)			;979c   ; y su linea
	pop hl			;979d
	inc hl			;979e
	inc hl			;979f
	inc hl			;97a0
	ld (hl),b			;97a1
	inc hl			;97a2
	ld (hl),c			;97a3
	dec hl			;97a4
	dec hl			;97a5
	jr cambia_de_dibujo		;97a6
L_97A8:
	inc hl			;97a8
	inc hl			;97a9
cambia_de_dibujo:
	inc (hl)			;97aa
	ld a,(hl)			;97ab
	cp 003h		;97ac
	jr nz,L_97B2		;97ae
	ld (hl),001h		;97b0
L_97B2:
	ld a,08fh		;97b2   ; dos dibujos que se turnan
	bit 0,(hl)		;97b4
	jr nz,L_97BA		;97b6
	ld a,093h		;97b8
L_97BA:
	ld c,a			;97ba
	inc hl			;97bb
	ld a,(hl)			;97bc
	ld (0e38ch),a		;97bd   ; una columna, para buscar su casilla
	inc hl			;97c0
	ld a,(hl)			;97c1
	push hl			;97c2
	call casilla		;97c3   ; de una linea y una columna, a su sitio en la pantalla
	ld a,c			;97c6
	ld de,00202h		;97c7
	call pinta_un_dibujo		;97ca   ; D renglones de E caracteres seguidos, desde A
	pop hl			;97cd
	inc hl			;97ce
	dec (hl)			;97cf
	jp nz,L_9760		;97d0
	ld (hl),018h		;97d3   ; cada 24 cambios, un disparo
	ld ix,0e144h		;97d5   ; las tres chispas
	ld b,003h		;97d9   ; tres chispas como mucho
L_97DB:
	ld a,(ix+000h)		;97db   ; el sprite: 1, escondido
	and a			;97de
	jr nz,dispara		;97df
	ld de,00007h		;97e1
	add ix,de		;97e4
	djnz L_97DB		;97e6
	jp L_9760		;97e8
dispara:		; Elige una de dieciseis direcciones
	ld (ix+000h),000h		;97eb   ; el sprite: 1, escondido
	ld e,000h		;97ef
	dec hl			;97f1
	dec hl			;97f2
	ld a,(hl)			;97f3
	ld (ix+002h),a		;97f4   ; el sprite: columna
	add a,008h		;97f7
	ld d,a			;97f9
	srl d		;97fa
	ld a,(0e1efh)		;97fc   ; la columna del jugador, en puntos
	srl a		;97ff
	sub d			;9801
	jp m,L_9809		;9802
L_9805:
	set 4,e		;9805   ; el jugador esta a la derecha
	jr y_en_vertical		;9807
L_9809:
	neg		;9809
	cp 009h		;980b
	jp m,L_9805		;980d
y_en_vertical:
	ld b,a			;9810
	inc hl			;9811
	ld a,(hl)			;9812
	ld (ix+001h),a		;9813   ; el sprite: linea
	add a,008h		;9816
	ld d,a			;9818
	srl d		;9819
	ld a,(0e1f0h)		;981b   ; la linea del jugador, en puntos
	srl a		;981e
	sub d			;9820
	jp m,L_9829		;9821
	cp 009h		;9824
	jp p,L_982D		;9826
L_9829:
	set 2,e		;9829   ; esta mas arriba
	neg		;982b
L_982D:
	ld c,a			;982d
	cp b			;982e   ; ¿mas lejos en columnas que en lineas?
	jp p,mas_alto_que_ancho		;982f
	ld h,b			;9832
	call divide		;9833   ; cuantas veces cabe C en H
	cp 002h		;9836
	jp m,L_9852		;9838
	cp 006h		;983b
	jp m,L_9848		;983d
	bit 4,e		;9840
	jr z,sale_la_chispa		;9842
	res 2,e		;9844
	jr sale_la_chispa		;9846
L_9848:
	set 0,e		;9848
	bit 4,e		;984a
	jr z,L_9856		;984c
	bit 2,e		;984e
	jr z,sale_la_chispa		;9850
L_9852:
	set 1,e		;9852
	jr sale_la_chispa		;9854
L_9856:
	bit 2,e		;9856
	jr nz,sale_la_chispa		;9858
	jr L_9852		;985a
mas_alto_que_ancho:
	ld h,c			;985c   ; se divide al reves
	ld c,b			;985d
	call divide		;985e   ; cuantas veces cabe C en H
	cp 002h		;9861
	jp m,L_9852		;9863
	cp 006h		;9866
	jp m,L_9873		;9868
	bit 2,e		;986b
	jr nz,sale_la_chispa		;986d
	res 4,e		;986f   ; casi vertical
	jr sale_la_chispa		;9871
L_9873:
	set 0,e		;9873   ; en diagonal
	bit 4,e		;9875
	jr z,L_987F		;9877
	bit 2,e		;9879   ; ¿hacia arriba?
	jr nz,sale_la_chispa		;987b
	jr L_9852		;987d
L_987F:
	bit 2,e		;987f
	jr nz,L_9852		;9881
sale_la_chispa:
	ld (ix+005h),e		;9883   ; el sprite: que dibujo toca
	ld hl,0be1ah		;9886   ; ruido de las chispas
	call pone_en_la_tercera		;9889   ; el sonido HL, en la tercera voz
	jp L_9760		;988c
mueve_las_chispas:		; las tres chispas
	ld hl,0e265h		;988f   ; lo que falta para que anden las chispas
	dec (hl)			;9892   ; lo que falta para que anden las chispas
	ret nz			;9893
	ld a,(0e2a6h)		;9894   ; cada cuanto andan las chispas
	ld (hl),a			;9897   ; lo que falta para que anden las chispas
	ld ix,0e144h		;9898   ; las tres chispas
	ld b,003h		;989c
L_989E:
	push bc			;989e
	ld a,(ix+000h)		;989f   ; el sprite: 1, escondido
	and a			;98a2
	jr nz,L_98D5		;98a3
	ld e,(ix+005h)		;98a5   ; el sprite: que dibujo toca
	ld a,(ix+002h)		;98a8   ; el sprite: columna
	srl a		;98ab
	bit 4,e		;98ad
	jr z,L_98B8		;98af
	cp 07ch		;98b1
	jp p,se_apaga_la_chispa		;98b3
	jr L_98BD		;98b6
L_98B8:
	cp 002h		;98b8
	jp m,se_apaga_la_chispa		;98ba
L_98BD:
	ld a,(ix+001h)		;98bd   ; el sprite: linea
	srl a		;98c0
	bit 2,e		;98c2
	jr z,L_98CD		;98c4
	cp 002h		;98c6
	jp m,se_apaga_la_chispa		;98c8
	jr L_98D2		;98cb
L_98CD:
	cp 058h		;98cd
	jp p,se_apaga_la_chispa		;98cf
L_98D2:
	call un_paso_de_la_chispa		;98d2   ; lo que se mueve en su direccion
L_98D5:
	ld bc,00007h		;98d5
	add ix,bc		;98d8
	pop bc			;98da
	djnz L_989E		;98db
	ret			;98dd
se_apaga_la_chispa:
	ld (ix+000h),001h		;98de   ; el sprite: 1, escondido
	jr L_98D5		;98e2
un_paso_de_la_chispa:		; lo que se mueve en su direccion
	ld hl,0b2bah		;98e4   ; las de la izquierda
	bit 4,e		;98e7
	jr z,L_98F2		;98e9
	ld hl,0b2cah		;98eb
	ld a,e			;98ee
	and 00fh		;98ef
	ld e,a			;98f1
L_98F2:
	ld b,e			;98f2   ; cual de las ocho
	inc b			;98f3
L_98F4:
	inc hl			;98f4
	inc hl			;98f5
	djnz L_98F4		;98f6
	ld a,(ix+001h)		;98f8   ; el sprite: linea
	add a,(hl)			;98fb   ; en linea
	ld (ix+001h),a		;98fc   ; el sprite: linea
	inc hl			;98ff
	ld a,(ix+002h)		;9900   ; el sprite: columna
	add a,(hl)			;9903   ; en columna
	ld (ix+002h),a		;9904   ; el sprite: columna
	ret			;9907
divide:		; cuantas veces cabe C en H
	ld a,c			;9908
	and a			;9909
	jr z,L_9919		;990a
	ld l,000h		;990c
L_990E:
	ld a,h			;990e
	sub c			;990f   ; resta hasta que no llega
	jp m,L_9917		;9910
	ld h,a			;9913
	inc l			;9914
	jr L_990E		;9915
L_9917:
	ld a,l			;9917
	ret			;9918
L_9919:
	ld a,007h		;9919   ; entre cero: muchas
	ret			;991b

; ----------------------------------------------------------------------
; ===== MORIR =====
; ----------------------------------------------------------------------
va_muriendo:		; cae hasta el agua, y se decide que pasa
	push hl			;991c
	call parpadea_quien_lo_mato		;991d   ; se enciende y se apaga
	pop hl			;9920
	ld ix,0e0aah		;9921   ; los datos de los sprites: el jugador
	bit 3,(hl)		;9925
	jr nz,ya_ha_caido		;9927
	ld d,(ix+005h)		;9929   ; el jugador, el pecho: que dibujo toca
	inc hl			;992c
	dec (hl)			;992d
	ret nz			;992e
	ld (hl),004h		;992f
	ld hl,0ad1ah		;9931   ; jugador cae 1
	inc d			;9934
	bit 1,d		;9935
	jr z,L_993E		;9937
	ld hl,0ad58h		;9939   ; jugador cae 2
	ld d,000h		;993c
L_993E:
	ld a,(0e1f0h)		;993e   ; la linea del jugador, en puntos
	srl a		;9941
	cp 060h		;9943   ; ya esta en el agua
	jp m,sigue_cayendo		;9945
ya_ha_caido:
	ld hl,0e297h		;9948   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ld a,(0e39eh)		;994b   ; la primera voz: 0, callada; si no, que suena
	and a			;994e
	jr z,L_9954		;994f
	set 3,(hl)		;9951   ; espera a que acabe la musica
	ret			;9953
L_9954:
	res 3,(hl)		;9954
	ld a,(0e388h)		;9956   ; bit 0, juega la demostracion
	bit 0,a		;9959   ; la demostracion se acaba aqui
	jr z,L_9963		;995b
	set 4,(hl)		;995d
	call esconde_todo		;995f   ; esconde todos los sprites
	ret			;9962
L_9963:
	ld a,(0e1bah)		;9963   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	bit 7,a		;9966   ; en la de premio no se pierde vida
	jr z,L_9970		;9968
	res 0,(hl)		;996a
	call cuenta_el_premio		;996c   ; ensena las piezas cogidas, a 900 puntos cada una
	ret			;996f
L_9970:
	set 2,(hl)		;9970
	call una_vida_menos		;9972   ; la quita, y decide a quien le toca
	call quita_las_trampas		;9975   ; al empezar otra vida
	ret			;9978
sigue_cayendo:
	ld (ix+005h),d		;9979   ; el jugador, el pecho: que dibujo toca
	ld a,(0e299h)		;997c   ; lo deprisa que cae
	inc a			;997f   ; cada vez mas deprisa
	ld e,a			;9980
	ld (0e299h),a		;9981   ; lo deprisa que cae
	ld a,(0e1f0h)		;9984   ; la linea del jugador, en puntos
	add a,e			;9987
	ld (0e1f0h),a		;9988   ; la linea del jugador, en puntos
	call coloca_al_jugador		;998b   ; sus tres sprites, en su sitio
	ld a,(0e19ch)		;998e   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	bit 0,a		;9991   ; ¿mira a la izquierda?
	jr z,L_9999		;9993
	call dibujo_en_espejo		;9995   ; carga su dibujo, mirando al otro lado
	ret			;9998
L_9999:
	call dibujo_del_jugador		;9999   ; carga su dibujo
	ret			;999c
parpadea_quien_lo_mato:		; se enciende y se apaga
	ld hl,0e38dh		;999d   ; bit 0, lo ha matado un enemigo; 1, una trampa
	ld a,(hl)			;99a0   ; bit 0, lo ha matado un enemigo; 1, una trampa
	and 003h		;99a1
	ret z			;99a3
	inc hl			;99a4
	dec (hl)			;99a5
	ret nz			;99a6
	ld (hl),004h		;99a7
	inc hl			;99a9
	ld e,(hl)			;99aa
	inc hl			;99ab
	ld d,(hl)			;99ac
	ld a,(de)			;99ad
	and a			;99ae
	jr nz,L_99B5		;99af
	ld a,001h		;99b1
	jr L_99B6		;99b3
L_99B5:
	xor a			;99b5
L_99B6:
	ld (de),a			;99b6
	ld hl,0e38dh		;99b7   ; bit 0, lo ha matado un enemigo; 1, una trampa
	bit 0,(hl)		;99ba   ; bit 0, lo ha matado un enemigo; 1, una trampa
	ret nz			;99bc
	push af			;99bd
	inc de			;99be
	ld a,(de)			;99bf
	ld (0e38ch),a		;99c0   ; una columna, para buscar su casilla
	inc de			;99c3
	ld a,(de)			;99c4
	call casilla		;99c5   ; de una linea y una columna, a su sitio en la pantalla
	pop af			;99c8
	ld de,00202h		;99c9
	and a			;99cc
	jr z,L_99D5		;99cd
	ld a,002h		;99cf
	call borra_un_trozo		;99d1   ; D renglones de E caracteres
	ret			;99d4
L_99D5:
	ld a,08fh		;99d5
	call pinta_un_dibujo		;99d7   ; D renglones de E caracteres seguidos, desde A
	ret			;99da
quita_las_trampas:		; al empezar otra vida
	ld hl,0e24dh		;99db   ; donde puede salir una trampa: tres sitios de la izquierda
	ld b,006h		;99de
L_99E0:
	push bc			;99e0
	bit 0,(hl)		;99e1   ; donde puede salir una trampa: tres sitios de la izquierda
	jr nz,L_99FD		;99e3
	set 0,(hl)		;99e5   ; donde puede salir una trampa: tres sitios de la izquierda
	inc hl			;99e7
	ld a,(hl)			;99e8
	ld (0e38ch),a		;99e9   ; una columna, para buscar su casilla
	inc hl			;99ec
	ld a,(hl)			;99ed
	push hl			;99ee
	call casilla		;99ef   ; de una linea y una columna, a su sitio en la pantalla
	ld de,00202h		;99f2
	ld a,002h		;99f5
	call borra_un_trozo		;99f7   ; D renglones de E caracteres
	pop hl			;99fa
	jr L_99FF		;99fb
L_99FD:
	inc hl			;99fd
	inc hl			;99fe
L_99FF:
	inc hl			;99ff
	pop bc			;9a00
	djnz L_99E0		;9a01
	ret			;9a03
una_vida_menos:		; la quita, y decide a quien le toca
	ld hl,0e29dh		;9a04   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 3,(hl)		;9a07   ; ¿juega el segundo?
	jr nz,L_9A1A		;9a09
	ld hl,0e2a7h		;9a0b   ; las vidas del primero
	ld de,0e304h		;9a0e   ; los puntos del primero, en caracteres
	ld bc,0e319h		;9a11   ; el dibujo del primero: veinte trozos
	ld ix,0e342h		;9a14   ; las piezas del primero, guardadas al perder una vida
	jr L_9A27		;9a18
L_9A1A:
	ld hl,0e2a8h		;9a1a   ; las vidas del segundo
	ld de,0e30bh		;9a1d   ; los puntos del segundo, en caracteres
	ld bc,0e32dh		;9a20   ; el dibujo del segundo: veinte trozos
	ld ix,0e362h		;9a23   ; las piezas del segundo, guardadas
L_9A27:
	dec (hl)			;9a27   ; las vidas del segundo
	jr nz,guarda_como_iba		;9a28   ; le quedan vidas
	call calla_todo		;9a2a   ; para la musica y los ruidos
	call escribe_game_over		;9a2d   ; GAME OVER y una espera
	ld hl,0e29dh		;9a30   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 2,(hl)		;9a33   ; ¿juegan dos?
	jr nz,queda_el_otro		;9a35
L_9A37:
	ld hl,0e297h		;9a37   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	res 0,(hl)		;9a3a   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	res 2,(hl)		;9a3c   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
L_9A3E:
	set 4,(hl)		;9a3e   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ret			;9a40
queda_el_otro:
	bit 3,(hl)		;9a41   ; ¿ya ha caido?
	jr nz,queda_el_primero		;9a43
	bit 7,(hl)		;9a45   ; ¿premio acabado?
	jr nz,L_9A37		;9a47
	set 6,(hl)		;9a49
L_9A4B:
	set 3,(hl)		;9a4b
	ret			;9a4d
queda_el_primero:
	bit 6,(hl)		;9a4e
	jr nz,L_9A37		;9a50
	set 7,(hl)		;9a52
L_9A54:
	res 3,(hl)		;9a54
	ret			;9a56
guarda_como_iba:
	call guarda_el_dibujo		;9a57   ; los puntos y el dibujo de arriba, a la memoria
	push ix		;9a5a
	pop de			;9a5c
	ld hl,0e26eh		;9a5d   ; las piezas de la izquierda: cogida, donde esta y cual es
	ld bc,00020h		;9a60   ; las ocho piezas
	ldir		;9a63
	ld hl,0e29dh		;9a65   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 2,(hl)		;9a68   ; ¿juegan dos?
	jr z,L_9A3E		;9a6a
	bit 3,(hl)		;9a6c   ; ¿juega el segundo?
	jr nz,L_9A77		;9a6e
	set 4,(hl)		;9a70   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 7,(hl)		;9a72   ; ¿acabo el segundo?
	ret nz			;9a74
	jr L_9A4B		;9a75
L_9A77:
	set 5,(hl)		;9a77
	bit 6,(hl)		;9a79
	ret nz			;9a7b
	jr L_9A54		;9a7c
guarda_el_dibujo:		; los puntos y el dibujo de arriba, a la memoria
	push bc			;9a7e
	ld hl,01801h		;9a7f   ; fila 0, columna 1
	ld b,007h		;9a82
	call de_la_pantalla		;9a84   ; B caracteres de la pantalla a DE
	pop de			;9a87
	ld hl,0180bh		;9a88   ; fila 0, columna 11
	ld b,00ah		;9a8b
	call de_la_pantalla		;9a8d   ; B caracteres de la pantalla a DE
	ld bc,00020h		;9a90   ; un renglon de la pantalla
	add hl,bc			;9a93
	ld b,00ah		;9a94
	call de_la_pantalla		;9a96   ; B caracteres de la pantalla a DE
	ret			;9a99

; ----------------------------------------------------------------------
; ===== LOS CHOQUES =====
; ----------------------------------------------------------------------
mira_los_choques:		; si algun enemigo toca al jugador
	ld hl,0e297h		;9a9a   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	bit 0,(hl)		;9a9d   ; ¿esta muriendo?
	ret nz			;9a9f
	ld a,(0e1f0h)		;9aa0   ; la linea del jugador, en puntos
	cp 058h		;9aa3   ; dentro de una puerta, nada le toca
	jr nz,L_9AB1		;9aa5
	ld a,(0e19ch)		;9aa7   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld de,00178h		;9aaa
	call cerca_del_borde		;9aad   ; NZ, demasiado cerca del borde para golpear
	ret nz			;9ab0
L_9AB1:
	ld hl,0e29bh		;9ab1   ; lo que falta para mirar los choques
	dec (hl)			;9ab4   ; lo que falta para mirar los choques
	ret nz			;9ab5
	ld (hl),006h		;9ab6   ; lo que falta para mirar los choques
	inc hl			;9ab8
	ld (hl),000h		;9ab9
	call en_el_cable		;9abb   ; NZ, si va por un cable
	jr nz,L_9AC8		;9abe
	ld a,(0e19ch)		;9ac0   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;9ac3   ; ¿en un poste?
	jp m,mira_cada_clase		;9ac5
L_9AC8:
	ld (hl),001h		;9ac8
mira_cada_clase:
	ld ix,0e0c6h		;9aca   ; los datos de los enemigos
	ld hl,0b229h		;9ace   ; cajas de los choques
	ld b,(hl)			;9ad1
	inc hl			;9ad2   ; de pie, unas medidas; trepando, otras
L_9AD3:
	push bc			;9ad3
	ld b,(hl)			;9ad4   ; cuantos hay de esta clase
	inc hl			;9ad5
	ld a,(0e29ch)		;9ad6   ; 1, el jugador no esta de pie
	and a			;9ad9
	jr z,L_9AE3		;9ada
	inc hl			;9adc
	inc hl			;9add
	ld d,(hl)			;9ade
	inc hl			;9adf
	ld e,(hl)			;9ae0
	jr L_9AE8		;9ae1
L_9AE3:
	ld d,(hl)			;9ae3
	inc hl			;9ae4
	ld e,(hl)			;9ae5
	inc hl			;9ae6
	inc hl			;9ae7
L_9AE8:
	inc hl			;9ae8
	ld a,(hl)			;9ae9
	inc hl			;9aea
	ld c,(hl)			;9aeb   ; en columnas
	inc hl			;9aec
	push hl			;9aed
	ld h,a			;9aee
	ld l,c			;9aef
mira_uno:
	push bc			;9af0
	ld a,(ix+000h)		;9af1   ; el sprite: 1, escondido
	and 00fh		;9af4   ; escondido
	jr nz,L_9B25		;9af6
	ld a,(ix+006h)		;9af8   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 0f0h		;9afb   ; ya va herido
	jr nz,L_9B25		;9afd
	bit 7,(ix+004h)		;9aff   ; el sprite: color, y el bit de correrlo
	jr nz,L_9B25		;9b03
	ld a,(0e1f0h)		;9b05   ; la linea del jugador, en puntos
	ld c,a			;9b08
	ld a,(ix+001h)		;9b09   ; el sprite: linea
	ld b,004h		;9b0c
L_9B0E:
	cp c			;9b0e   ; ¿a la misma altura?
	jr z,y_en_columnas		;9b0f
	add a,002h		;9b11
	djnz L_9B0E		;9b13
	ld a,(0e1f0h)		;9b15   ; la linea del jugador, en puntos
	ld c,a			;9b18
	ld a,(ix+001h)		;9b19   ; el sprite: linea
	add a,d			;9b1c
	ld b,e			;9b1d
L_9B1E:
	cp c			;9b1e
	jr z,y_en_columnas		;9b1f
	add a,002h		;9b21
	djnz L_9B1E		;9b23
L_9B25:
	ld bc,00007h		;9b25
	add ix,bc		;9b28   ; el enemigo siguiente
	pop bc			;9b2a
	djnz mira_uno		;9b2b
	pop hl			;9b2d
	pop bc			;9b2e
	djnz L_9AD3		;9b2f   ; y la clase siguiente
	jr mira_las_trampas		;9b31
y_en_columnas:
	ld a,(0e1efh)		;9b33   ; la columna del jugador, en puntos
	ld c,a			;9b36
	ld a,(ix+002h)		;9b37   ; el sprite: columna
	ld b,l			;9b3a
L_9B3B:
	cp c			;9b3b   ; ¿coinciden las columnas?
	jr z,lo_ha_tocado		;9b3c
	add a,002h		;9b3e
	and a			;9b40
	jr z,L_9B45		;9b41
	djnz L_9B3B		;9b43
L_9B45:
	ld a,(ix+002h)		;9b45   ; el sprite: columna
	srl a		;9b48
	cp 004h		;9b4a
	jp m,L_9B25		;9b4c
	sla a		;9b4f
	add a,h			;9b51
	ld b,l			;9b52
L_9B53:
	cp c			;9b53
	jr z,lo_ha_tocado		;9b54
	add a,002h		;9b56
	djnz L_9B53		;9b58
	jr L_9B25		;9b5a
lo_ha_tocado:
	pop bc			;9b5c
	pop hl			;9b5d
	pop bc			;9b5e
	ld hl,0e38dh		;9b5f   ; bit 0, lo ha matado un enemigo; 1, una trampa
	ld (hl),001h		;9b62   ; bit 0, lo ha matado un enemigo; 1, una trampa
L_9B64:
	inc hl			;9b64
	ld (hl),001h		;9b65
	ld (0e38fh),ix		;9b67   ; quien lo ha matado
empieza_a_morir:		; el jugador muere
	ld hl,0e297h		;9b6b   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	set 0,(hl)		;9b6e   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	inc hl			;9b70
	ld (hl),010h		;9b71
	inc hl			;9b73
	ld (hl),004h		;9b74
	ld hl,0bdc7h		;9b76   ; ruido de la muerte
	call pone_en_la_primera		;9b79   ; el sonido HL, en la primera voz
	ld a,001h		;9b7c
	ld (0e0bfh),a		;9b7e   ; esconde el cuarto sprite, el de la espada
	ret			;9b81
mira_las_trampas:
	ld a,(0e19ch)		;9b82   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;9b85   ; ¿en un poste?
	ret p			;9b87
	ld b,006h		;9b88
	ld ix,0e24dh		;9b8a   ; donde puede salir una trampa: tres sitios de la izquierda
L_9B8E:
	push bc			;9b8e
	bit 0,(ix+000h)		;9b8f
	jr nz,L_9BAF		;9b93
	ld a,(0e1f0h)		;9b95   ; la linea del jugador, en puntos
	add a,008h		;9b98
	cp (ix+002h)		;9b9a
	jr nz,L_9BAF		;9b9d
	ld a,(0e1efh)		;9b9f   ; la columna del jugador, en puntos
	sub 008h		;9ba2
	ld b,005h		;9ba4
L_9BA6:
	cp (ix+001h)		;9ba6
	jr z,pisa_una_trampa		;9ba9
	add a,004h		;9bab
	djnz L_9BA6		;9bad
L_9BAF:
	inc ix		;9baf   ; la trampa siguiente
	inc ix		;9bb1
	inc ix		;9bb3
	pop bc			;9bb5
	djnz L_9B8E		;9bb6
	ret			;9bb8
pisa_una_trampa:
	pop bc			;9bb9
	ld hl,0e38dh		;9bba   ; bit 0, lo ha matado un enemigo; 1, una trampa
	set 1,(hl)		;9bbd   ; bit 0, lo ha matado un enemigo; 1, una trampa
	jr L_9B64		;9bbf

; ----------------------------------------------------------------------
; ===== EL FINAL DEL PREMIO =====
; ----------------------------------------------------------------------
tiempo_del_premio:		; baja uno cada 24 interrupciones
	ld hl,0e1e9h		;9bc1   ; lo que falta para que baje el tiempo del premio
	dec (hl)			;9bc4   ; lo que falta para que baje el tiempo del premio
	ret nz			;9bc5
	ld (hl),018h		;9bc6   ; lo que falta para que baje el tiempo del premio
	ld hl,01857h		;9bc8   ; fila 2, columna 23
	ld bc,00201h		;9bcb   ; dos cifras
	call baja_el_tiempo		;9bce   ; resta uno a B cifras; C a cero, se acabo
	ld a,c			;9bd1
	and a			;9bd2
	ret nz			;9bd3
cuenta_el_premio:		; ensena las piezas cogidas, a 900 puntos cada una
	call musica_del_menu		;9bd4   ; las dos voces
	ld hl,0e297h		;9bd7   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	set 6,(hl)		;9bda   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	ld hl,01855h		;9bdc   ; fila 2, columna 21
	ld a,002h		;9bdf
	ld b,002h		;9be1
	call repite_un_caracter		;9be3   ; escribe el caracter A, B veces, en HL
	call borra_el_centro		;9be6   ; borra todo menos los marcadores y el agua
	ld a,001h		;9be9
	call ensena_sprites		;9beb   ; los cuatro primeros sprites
	ld hl,0e1bah		;9bee   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	set 5,(hl)		;9bf1   ; la pantalla de premio: 0 a 3, piezas puestas; 5 a 7, por donde va
	ld de,0e1d9h		;9bf3   ; cuantas piezas del premio lleva, y cuales
	ld a,(de)			;9bf6
	and a			;9bf7
	jr z,L_9C25		;9bf8
	ld c,000h		;9bfa
	ld b,a			;9bfc
	and a			;9bfd
	jr z,ninguna		;9bfe
	ld hl,018c4h		;9c00   ; fila 6, columna 4
L_9C03:
	inc de			;9c03
	ld a,(de)			;9c04   ; que pieza era
	push de			;9c05
	push hl			;9c06
	push bc			;9c07
	ld de,00202h		;9c08
	call pinta_un_dibujo		;9c0b   ; D renglones de E caracteres seguidos, desde A
	ld bc,00309h		;9c0e   ; 900 puntos
	call suma_puntos		;9c11   ; suma C a la cifra B, contando desde la derecha
	pop bc			;9c14
	pop hl			;9c15
	inc c			;9c16   ; una mas
	ld a,c			;9c17
	cp 006h		;9c18   ; seis por renglon
	jr nz,L_9C20		;9c1a
	ld de,00034h		;9c1c
	add hl,de			;9c1f
L_9C20:
	inc hl			;9c20
	inc hl			;9c21
	pop de			;9c22
	djnz L_9C03		;9c23
L_9C25:
	ld hl,0b32ah		;9c25   ; texto x 900
	call escribe_textos		;9c28   ; los textos de la lista HL
	ld a,(0e1d9h)		;9c2b   ; cuantas piezas del premio lleva, y cuales
	cp 00ch		;9c2e   ; todas
	jr z,todas		;9c30
ninguna:
	ld hl,0b357h		;9c32   ; texto no bonus
	jr fin_del_premio		;9c35
todas:
	ld bc,00505h		;9c37   ; 50000 puntos
	call suma_puntos		;9c3a   ; suma C a la cifra B, contando desde la derecha
	ld hl,0b33ah		;9c3d   ; texto perfect
fin_del_premio:
	call escribe_textos		;9c40   ; los textos de la lista HL
	xor a			;9c43
	ld (0e1d9h),a		;9c44   ; cuantas piezas del premio lleva, y cuales
	ld hl,0e29dh		;9c47   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	bit 3,(hl)		;9c4a   ; ¿juega el segundo?
	jr nz,L_9C5E		;9c4c
	res 4,(hl)		;9c4e   ; 0, normal; 1, arcade; 2, son dos; 3, juega el segundo; 4 y 5, sigue la misma pantalla; 6 y 7, acabo uno
	ld hl,0e319h		;9c50   ; el dibujo del primero: veinte trozos
	call borra_el_dibujo_1		;9c53   ; el dibujo del primero, sin empezar
	ld hl,0e2a7h		;9c56   ; las vidas del primero
	ld de,0e304h		;9c59   ; los puntos del primero, en caracteres
	jr L_9C6C		;9c5c
L_9C5E:
	res 5,(hl)		;9c5e   ; las vidas del primero
	ld hl,0e32dh		;9c60   ; el dibujo del segundo: veinte trozos
	call borra_el_dibujo_2		;9c63   ; el dibujo del segundo, sin empezar
	ld hl,0e2a8h		;9c66   ; las vidas del segundo
	ld de,0e30bh		;9c69   ; los puntos del segundo, en caracteres
L_9C6C:
	ld a,(hl)			;9c6c   ; las vidas del segundo
	inc a			;9c6d
	cp 00bh		;9c6e   ; una vida mas, hasta diez
	jr z,L_9C73		;9c70
	ld (hl),a			;9c72   ; las vidas del segundo
L_9C73:
	ld hl,01801h		;9c73   ; fila 0, columna 1
	ld b,007h		;9c76
	call de_la_pantalla		;9c78   ; B caracteres de la pantalla a DE
	ret			;9c7b
musica_del_menu:		; las dos voces
	ld hl,0be96h		;9c7c   ; musica del menu 1
	call pone_en_la_primera		;9c7f   ; el sonido HL, en la primera voz
	ld hl,0bea0h		;9c82   ; musica del menu 2
	call pone_en_la_segunda		;9c85   ; el sonido HL, en la segunda voz
	ret			;9c88

; ----------------------------------------------------------------------
; ===== LAS RATAS =====
; ----------------------------------------------------------------------
mueve_las_ratas:		; dentro de su jaula, y fuera
	ld ix,0e0c6h		;9c89   ; los datos de los enemigos
	ld a,(0e247h)		;9c8d   ; cuantas ratas hay
	and 00fh		;9c90
	ld b,a			;9c92
	ld hl,0e225h		;9c93   ; lo que falta para que anden las ratas
	dec (hl)			;9c96   ; lo que falta para que anden las ratas
	jr z,L_9C9D		;9c97
mueve_los_heridos:		; los que han recibido un golpe, volando
	call vuelan_los_heridos		;9c99   ; ocho puntos cada vez, hasta salir de la pantalla
	ret			;9c9c
L_9C9D:
	ld a,(0e2a0h)		;9c9d   ; cada cuanto andan las ratas
	ld (hl),a			;9ca0
	ld iy,0e1fdh		;9ca1   ; las jaulas: seis fichas de seis bytes
una_rata:
	push bc			;9ca5
	call abre_la_jaula		;9ca6   ; si el jugador se acerca, la rata sale
	call rata_suelta		;9ca9   ; anda por su piso; si vuelve a la jaula sin que la vean, entra
	ld a,(iy+000h)		;9cac   ; la jaula: 1, la rata ha salido
	and a			;9caf
	jp nz,L_9D39		;9cb0
	ld h,(iy+001h)		;9cb3   ; la jaula: donde esta
	ld l,(iy+002h)		;9cb6   ; la jaula: donde esta
	push hl			;9cb9
	bit 2,(iy+003h)		;9cba   ; hacia donde mira
	jr nz,L_9CC4		;9cbe
	ld a,075h		;9cc0
	jr L_9CC6		;9cc2
L_9CC4:
	ld a,07ah		;9cc4
L_9CC6:
	push af			;9cc6
	ld a,(iy+003h)		;9cc7   ; la jaula: hacia donde mira la rata
	bit 0,a		;9cca
	jr nz,L_9CD9		;9ccc
	pop af			;9cce
	inc a			;9ccf   ; la rata mira al otro lado
	inc a			;9cd0
	ld de,00103h		;9cd1
	call pinta_un_dibujo		;9cd4   ; D renglones de E caracteres seguidos, desde A
	jr techo_de_la_jaula		;9cd7
L_9CD9:
	cp 001h		;9cd9
	jr z,L_9CE1		;9cdb
	cp 007h		;9cdd
	jr nz,asoma_por_el_otro_lado		;9cdf
L_9CE1:
	pop af			;9ce1
	ld de,00102h		;9ce2
	call pinta_un_dibujo		;9ce5   ; D renglones de E caracteres seguidos, desde A
	bit 2,(iy+003h)		;9ce8   ; la jaula: hacia donde mira la rata
	jr z,L_9CF8		;9cec
	ld a,071h		;9cee
	call 0004dh		;9cf0   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9cf3
	inc hl			;9cf4
	call 00053h		;9cf5   ; BIOS SETWRT - Enables VDP to write
L_9CF8:
	ld a,080h		;9cf8
	call escribe_en_la_vram		;9cfa   ; un byte a la VRAM
	jr techo_de_la_jaula		;9cfd
asoma_por_el_otro_lado:
	ld a,07fh		;9cff
	call 0004dh		;9d01   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9d04
	pop af			;9d05
	ld de,00102h		;9d06
	call pinta_un_dibujo		;9d09   ; D renglones de E caracteres seguidos, desde A
	bit 1,(iy+003h)		;9d0c   ; la jaula: hacia donde mira la rata
	jr z,techo_de_la_jaula		;9d10
	ld a,070h		;9d12
	inc hl			;9d14
	call 0004dh		;9d15   ; BIOS WRTVRM - Writes data in VRAM
techo_de_la_jaula:
	pop hl			;9d18
	ld de,0ffe0h		;9d19
	add hl,de			;9d1c
	ld de,00103h		;9d1d
	ld a,072h		;9d20
	call pinta_un_dibujo		;9d22   ; D renglones de E caracteres seguidos, desde A
	ld a,(iy+003h)		;9d25   ; la jaula: hacia donde mira la rata
	inc a			;9d28
	cp 004h		;9d29
	jr nz,L_9D30		;9d2b
	inc a			;9d2d
	jr L_9D36		;9d2e
L_9D30:
	cp 008h		;9d30
	jr nz,L_9D36		;9d32
	ld a,001h		;9d34
L_9D36:
	ld (iy+003h),a		;9d36   ; la jaula: hacia donde mira la rata
L_9D39:
	ld de,00006h		;9d39
	add iy,de		;9d3c   ; la jaula siguiente
	inc e			;9d3e
	add ix,de		;9d3f   ; y su rata
	pop bc			;9d41
	dec b			;9d42
	jp nz,una_rata		;9d43
	ret			;9d46
rata_suelta:		; anda por su piso; si vuelve a la jaula sin que la vean, entra
	ld a,(ix+000h)		;9d47   ; el sprite: 1, escondido
	and a			;9d4a
	ret nz			;9d4b   ; esta dentro
	ld a,(ix+006h)		;9d4c   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld e,a			;9d4f
	and 0f0h		;9d50
	ret nz			;9d52   ; esta volando
	ld a,(0e1f0h)		;9d53   ; la linea del jugador, en puntos
	add a,008h		;9d56
	cp (ix+001h)		;9d58   ; el sprite: linea
	jr z,L_9D6E		;9d5b
	ld a,(ix+002h)		;9d5d   ; el sprite: columna
	cp (iy+005h)		;9d60   ; la jaula: su columna
	jr nz,L_9D6E		;9d63
	ld (ix+000h),001h		;9d65   ; el sprite: 1, escondido
	ld (iy+000h),000h		;9d69   ; la jaula: 1, la rata ha salido
	ret			;9d6d
L_9D6E:
	ld a,(ix+002h)		;9d6e   ; el sprite: columna
	ld (0e38ch),a		;9d71   ; una columna, para buscar su casilla
	cp 004h		;9d74   ; el borde de la pantalla
	jr z,da_media_vuelta		;9d76
	ld a,(ix+001h)		;9d78   ; el sprite: linea
	add a,010h		;9d7b
	call casilla		;9d7d   ; de una linea y una columna, a su sitio en la pantalla
	ld a,e			;9d80
	and 00fh		;9d81
	jr nz,L_9D87		;9d83
	inc hl			;9d85
	inc hl			;9d86
L_9D87:
	call 0004ah		;9d87   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;9d8a   ; un poste no es el final del piso
	jr z,L_9D9F		;9d8c
	cp 007h		;9d8e   ; ¿un piso?
	jr z,L_9D9F		;9d90
da_media_vuelta:
	ld a,e			;9d92
	and 00fh		;9d93
	jr z,L_9D9B		;9d95
	res 0,e		;9d97
	jr da_un_paso		;9d99
L_9D9B:
	set 0,e		;9d9b
	jr da_un_paso		;9d9d
L_9D9F:
	call persigue		;9d9f   ; si el jugador esta en su piso, va hacia el
da_un_paso:
	ld d,00ch		;9da2
	ld a,e			;9da4
	and 00fh		;9da5
	jr z,L_9DB2		;9da7
	ld d,09ch		;9da9
	ld a,(ix+002h)		;9dab   ; el sprite: columna
	sub 004h		;9dae
	jr L_9DB7		;9db0
L_9DB2:
	ld a,(ix+002h)		;9db2   ; el sprite: columna
	add a,004h		;9db5
L_9DB7:
	ld (ix+002h),a		;9db7   ; el sprite: columna
	ld b,(ix+005h)		;9dba   ; el sprite: que dibujo toca
	ld a,d			;9dbd
L_9DBE:
	add a,004h		;9dbe   ; el dibujo siguiente
	djnz L_9DBE		;9dc0
	ld (ix+003h),a		;9dc2   ; el sprite: dibujo
	ld a,(ix+005h)		;9dc5   ; el sprite: que dibujo toca
	inc a			;9dc8
	cp 004h		;9dc9
	jr nz,L_9DCF		;9dcb
	ld a,001h		;9dcd
L_9DCF:
	ld (ix+005h),a		;9dcf   ; el sprite: que dibujo toca
	ld (ix+006h),e		;9dd2   ; el sprite: hacia donde va; de 10h en adelante, herido
	ret			;9dd5
persigue:		; si el jugador esta en su piso, va hacia el
	ld a,(0e19ch)		;9dd6   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;9dd9   ; ¿en un poste?
	ret p			;9ddb   ; no esta en el suelo
	ld a,(0e1f0h)		;9ddc   ; la linea del jugador, en puntos
	add a,008h		;9ddf
	cp (ix+001h)		;9de1   ; el sprite: linea
	ret nz			;9de4   ; ni en este piso
	ld a,(0e1efh)		;9de5   ; la columna del jugador, en puntos
	srl a		;9de8
	ld d,(ix+002h)		;9dea   ; el sprite: columna
	srl d		;9ded
	sub d			;9def
	jp m,L_9DF9		;9df0
	cp 020h		;9df3   ; a menos de 64 puntos
	ret p			;9df5
	res 0,e		;9df6
	ret			;9df8
L_9DF9:
	neg		;9df9   ; la distancia, sin signo
	cp 020h		;9dfb
	ret p			;9dfd
	set 0,e		;9dfe
	ret			;9e00
abre_la_jaula:		; si el jugador se acerca, la rata sale
	ld a,(iy+000h)		;9e01   ; la jaula: 1, la rata ha salido
	and a			;9e04
	ret nz			;9e05
	ld a,(0e1f0h)		;9e06   ; la linea del jugador, en puntos
	add a,008h		;9e09   ; en el mismo piso
	cp (iy+004h)		;9e0b   ; la jaula: su linea
	ret nz			;9e0e
	ld a,(0e19ch)		;9e0f   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;9e12   ; ¿en un poste?
	ret p			;9e14
	ld a,(0e1efh)		;9e15   ; la columna del jugador, en puntos
	ld d,a			;9e18
	ld a,(iy+005h)		;9e19   ; la jaula: su columna
	sub 030h		;9e1c   ; de 48 puntos a la izquierda
	ld b,00bh		;9e1e
L_9E20:
	cp d			;9e20   ; ¿esta ahi el jugador?
	jr z,L_9E29		;9e21
	add a,004h		;9e23
	djnz L_9E20		;9e25
	jr sale_a_la_derecha		;9e27
L_9E29:
	ld (ix+006h),001h		;9e29   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld a,(iy+005h)		;9e2d   ; la jaula: su columna
	jr sale_la_rata		;9e30
sale_a_la_derecha:
	ld b,00eh		;9e32
L_9E34:
	cp d			;9e34
	jr z,L_9E3C		;9e35
	add a,004h		;9e37
	djnz L_9E34		;9e39
	ret			;9e3b
L_9E3C:
	ld (ix+006h),000h		;9e3c   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld a,(iy+005h)		;9e40   ; la jaula: su columna
	add a,004h		;9e43
sale_la_rata:
	ld (ix+002h),a		;9e45   ; el sprite: columna
	ld (ix+000h),000h		;9e48   ; el sprite: 1, escondido
	ld a,(iy+004h)		;9e4c   ; la jaula: su linea
	ld (ix+001h),a		;9e4f   ; el sprite: linea
	ld hl,0be2eh		;9e52   ; ruido de la jaula
	call pone_en_la_tercera		;9e55   ; dos veces: la segunda sobra
	ld (iy+000h),001h		;9e58   ; la jaula: 1, la rata ha salido
	ld hl,0be2eh		;9e5c   ; ruido de la jaula
	call pone_en_la_tercera		;9e5f   ; el sonido HL, en la tercera voz
	ld h,(iy+001h)		;9e62   ; la jaula: donde esta
	ld l,(iy+002h)		;9e65   ; la jaula: donde esta
	call borra_un_renglon		;9e68   ; tres caracteres vacios
	ld de,0ffe0h		;9e6b
	add hl,de			;9e6e
borra_un_renglon:		; tres caracteres vacios
	ld a,002h		;9e6f
	ld b,003h		;9e71
	call repite_un_caracter		;9e73   ; escribe el caracter A, B veces, en HL
	ret			;9e76

; ----------------------------------------------------------------------
; ===== EL GOLPE CONTRA LOS ENEMIGOS =====
; ----------------------------------------------------------------------
da_a_una_clase:		; el golpe contra los B enemigos desde el numero A
	push ix		;9e77
	call busca_el_sprite		;9e79   ; IX, a los datos del sprite numero A
	push hl			;9e7c
	ld hl,0e297h		;9e7d   ; lo que pasa: 0, muere; 2, otra vida; 4, al menu; 5, pantalla hecha; 6 y 7, premio acabado
	bit 0,(hl)		;9e80   ; muriendo no se pega
	jr nz,L_9E8B		;9e82
	ld hl,0e0aeh		;9e84   ; el jugador, el bit de correr 32 puntos a la izquierda
	bit 7,(hl)		;9e87   ; ¿medio fuera de la pantalla?
	jr z,L_9E8F		;9e89
L_9E8B:
	pop hl			;9e8b
	pop ix		;9e8c
	ret			;9e8e
L_9E8F:
	pop hl			;9e8f
da_a_uno:
	push bc			;9e90
	push af			;9e91
	ld a,(ix+000h)		;9e92   ; el sprite: 1, escondido
	and a			;9e95
	jp nz,L_9F57		;9e96
	bit 7,(ix+004h)		;9e99   ; el sprite: color, y el bit de correrlo
	jp nz,L_9F57		;9e9d
	ld a,(ix+006h)		;9ea0   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 0f0h		;9ea3
	jp nz,L_9F57		;9ea5
	ld a,d			;9ea8
	cp 002h		;9ea9   ; las ratas, solo cuando se ponen de pie, y de cara
	jp p,a_su_altura		;9eab
	ld a,(ix+003h)		;9eae   ; el sprite: dibujo
	cp c			;9eb1
	jr nz,L_9EB8		;9eb2
	ld c,001h		;9eb4
	jr L_9EC5		;9eb6
L_9EB8:
	ld a,090h		;9eb8
	add a,c			;9eba
	ld c,a			;9ebb
	ld a,(ix+003h)		;9ebc   ; el sprite: dibujo
	cp c			;9ebf
	jp nz,L_9F57		;9ec0
	ld c,000h		;9ec3
L_9EC5:
	ld a,d			;9ec5
	and a			;9ec6
	jr z,a_su_altura		;9ec7
	ld a,(0e2afh)		;9ec9   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	and 001h		;9ecc
	cp c			;9ece
	jp nz,L_9F57		;9ecf
a_su_altura:
	ld a,e			;9ed2
	and 00fh		;9ed3
	ld b,a			;9ed5
	sla b		;9ed6
	ld a,(0e2adh)		;9ed8   ; el golpe: linea
L_9EDB:
	cp (ix+001h)		;9edb   ; el sprite: linea
	jr z,y_a_su_lado		;9ede
	add a,002h		;9ee0
	djnz L_9EDB		;9ee2
	jr L_9F57		;9ee4
y_a_su_lado:
	ld a,(0e2afh)		;9ee6   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	bit 0,a		;9ee9   ; ¿hacia la izquierda?
	jr nz,L_9F09		;9eeb
	ld a,(0e2aeh)		;9eed   ; el golpe: columna
	add a,008h		;9ef0
	jr z,le_ha_dado		;9ef2
L_9EF4:
	push af			;9ef4
	ld a,e			;9ef5
	srl a		;9ef6   ; el ancho del golpe
	srl a		;9ef8
	srl a		;9efa
	ld b,a			;9efc
	pop af			;9efd
L_9EFE:
	cp (ix+002h)		;9efe   ; ¿a la misma columna?
	jr z,le_ha_dado		;9f01
	add a,002h		;9f03
	djnz L_9EFE		;9f05
	jr L_9F57		;9f07
L_9F09:
	ld a,(0e2aeh)		;9f09   ; el golpe: columna
	ld h,002h		;9f0c
	ld b,004h		;9f0e
L_9F10:
	sub 004h		;9f10
	jr nz,L_9F17		;9f12
	ld b,h			;9f14
	jr L_9EFE		;9f15
L_9F17:
	inc h			;9f17   ; el ancho crece hacia atras
	inc h			;9f18
	djnz L_9F10		;9f19
	jr L_9EF4		;9f1b
le_ha_dado:
	ld a,(0e2afh)		;9f1d   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	bit 4,a		;9f20   ; con la espada y el hacha, muere
	jr z,sale_volando		;9f22
	ld (ix+000h),001h		;9f24   ; el sprite: 1, escondido
	set 5,a		;9f28
	ld (0e2afh),a		;9f2a   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	call pone_un_estallido		;9f2d   ; donde estaba el enemigo
	jr L_9F51		;9f30
sale_volando:		; Con la patada, vuela hacia un lado
	bit 0,a		;9f32
	jr nz,L_9F3D		;9f34
	ld a,(ix+006h)		;9f36   ; el sprite: hacia donde va; de 10h en adelante, herido
	or 01fh		;9f39
	jr L_9F4E		;9f3b
L_9F3D:
	ld a,(ix+002h)		;9f3d   ; el sprite: columna
	add a,010h		;9f40
	ld (ix+002h),a		;9f42   ; el sprite: columna
	set 7,(ix+004h)		;9f45   ; el sprite: color, y el bit de correrlo
	ld a,(ix+006h)		;9f49   ; el sprite: hacia donde va; de 10h en adelante, herido
	or 03fh		;9f4c
L_9F4E:
	ld (ix+006h),a		;9f4e   ; el sprite: hacia donde va; de 10h en adelante, herido
L_9F51:
	pop af			;9f51
	call puntos_por_el		;9f52   ; los que vale el de la clase C
	jr L_9F58		;9f55
L_9F57:
	pop af			;9f57
L_9F58:
	ld bc,00007h		;9f58
	add ix,bc		;9f5b   ; el enemigo siguiente
	pop bc			;9f5d
	dec b			;9f5e
	jp nz,da_a_uno		;9f5f
	pop ix		;9f62
	ret			;9f64
puntos_por_el:		; los que vale el de la clase C
	push hl			;9f65
	ld bc,00517h		;9f66   ; cinco clases, de 10h en 10h
	ld hl,0b2dch		;9f69   ; puntos de cada enemigo
L_9F6C:
	cp c			;9f6c   ; ¿es de esta clase?
	jp m,L_9F7C		;9f6d
	inc hl			;9f70   ; la clase siguiente
	inc hl			;9f71
	push af			;9f72
	ld a,c			;9f73
	add a,010h		;9f74
	ld c,a			;9f76
	pop af			;9f77
	djnz L_9F6C		;9f78
	pop hl			;9f7a
	ret			;9f7b
L_9F7C:
	ld b,(hl)			;9f7c
	inc hl			;9f7d
	ld c,(hl)			;9f7e
	call suma_puntos		;9f7f   ; suma C a la cifra B, contando desde la derecha
	pop hl			;9f82
	ret			;9f83
vuelan_los_heridos:		; ocho puntos cada vez, hasta salir de la pantalla
	nop			;9f84
L_9F85:
	push bc			;9f85
	ld a,(ix+000h)		;9f86   ; el sprite: 1, escondido
	and a			;9f89
	jr nz,L_9FBC		;9f8a
	ld a,(ix+006h)		;9f8c   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 0f0h		;9f8f
	jr z,L_9FBC		;9f91
	bit 5,(ix+006h)		;9f93   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr z,vuela_a_la_derecha		;9f97
	ld a,(ix+002h)		;9f99   ; el sprite: columna
	sub 008h		;9f9c
	srl a		;9f9e
	cp 009h		;9fa0
	jp p,L_9FB7		;9fa2
L_9FA5:
	ld (ix+000h),001h		;9fa5   ; el sprite: 1, escondido
	jr L_9FBC		;9fa9
vuela_a_la_derecha:
	ld a,(ix+002h)		;9fab   ; el sprite: columna
	add a,008h		;9fae
	srl a		;9fb0
	cp 07ch		;9fb2
	jp p,L_9FA5		;9fb4
L_9FB7:
	sla a		;9fb7
	ld (ix+002h),a		;9fb9   ; el sprite: columna
L_9FBC:
	ld de,00007h		;9fbc
	add ix,de		;9fbf
	pop bc			;9fc1
	djnz L_9F85		;9fc2
	ret			;9fc4
pone_un_estallido:		; donde estaba el enemigo
	push de			;9fc5
	ld b,(ix+001h)		;9fc6   ; el sprite: linea
	ld c,(ix+002h)		;9fc9   ; el sprite: columna
	ld d,(ix+004h)		;9fcc   ; el sprite: color, y el bit de correrlo
	call estallido		;9fcf   ; el primero de los cuatro que este libre
	pop de			;9fd2
	ret			;9fd3
estallido:		; el primero de los cuatro que este libre
	push ix		;9fd4
	push bc			;9fd6
	ld a,081h		;9fd7
	call busca_el_sprite		;9fd9   ; IX, a los datos del sprite numero A
L_9FDC:
	ld a,(ix+000h)		;9fdc   ; el sprite: 1, escondido
	and a			;9fdf
	jr nz,L_9FE9		;9fe0
	ld bc,00007h		;9fe2
	add ix,bc		;9fe5
	jr L_9FDC		;9fe7
L_9FE9:
	pop bc			;9fe9
	ld (ix+000h),000h		;9fea   ; el sprite: 1, escondido
	ld (ix+001h),b		;9fee   ; el sprite: linea
	ld (ix+002h),c		;9ff1   ; el sprite: columna
	ld (ix+004h),d		;9ff4   ; el sprite: color, y el bit de correrlo
	pop ix		;9ff7
	ret			;9ff9
mueve_los_estallidos:		; sus cinco dibujos
	ld a,081h		;9ffa
	call busca_el_sprite		;9ffc   ; IX, a los datos del sprite numero A
	ld b,004h		;9fff
L_A001:
	push bc			;a001
	bit 0,(ix+000h)		;a002   ; el sprite: 1, escondido
	jr nz,L_A034		;a006
	ld a,07ch		;a008
	dec (ix+006h)		;a00a   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr nz,L_A034		;a00d
	ld (ix+006h),005h		;a00f   ; el sprite: hacia donde va; de 10h en adelante, herido
	push af			;a013
	ld a,(ix+005h)		;a014   ; el sprite: que dibujo toca
	inc a			;a017
	cp 005h		;a018
	jr z,L_A02B		;a01a
	ld (ix+005h),a		;a01c   ; el sprite: que dibujo toca
	inc a			;a01f
	ld b,a			;a020
	pop af			;a021
L_A022:
	add a,004h		;a022
	djnz L_A022		;a024
	ld (ix+003h),a		;a026   ; el sprite: dibujo
	jr L_A034		;a029
L_A02B:
	ld (ix+000h),001h		;a02b   ; el sprite: 1, escondido
	ld (ix+005h),000h		;a02f   ; el sprite: que dibujo toca
	pop af			;a033
L_A034:
	ld bc,00007h		;a034
	add ix,bc		;a037
	pop bc			;a039
	djnz L_A001		;a03a
	ret			;a03c
esconde_unos:		; esconde B enemigos y vuelve a empezar
	push ix		;a03d
	push de			;a03f
	push bc			;a040
	and 00fh		;a041
	ld b,a			;a043
L_A044:
	ld (ix+000h),000h		;a044   ; el sprite: 1, escondido
	ld de,00007h		;a048
	add ix,de		;a04b
	djnz L_A044		;a04d
	pop bc			;a04f
	pop de			;a050
	pop ix		;a051
	ret			;a053

; ----------------------------------------------------------------------
; ===== EL DELFIN =====
; ----------------------------------------------------------------------
mueve_los_delfines:		; nadan por el agua y saltan a por el jugador
	ld a,021h		;a054
	call busca_el_sprite		;a056   ; IX, a los datos del sprite numero A
	ld a,(0e249h)		;a059   ; cuantos delfines
	and 00fh		;a05c
	ld b,a			;a05e
	ld hl,0e1fah		;a05f   ; lo que falta para que ande el delfin
	dec (hl)			;a062   ; todavia no toca
	jr z,L_A069		;a063
	call mueve_los_heridos		;a065   ; los que han recibido un golpe, volando
	ret			;a068
L_A069:
	ld a,(0e2a1h)		;a069   ; cada cuanto anda el delfin
	ld (hl),a			;a06c
	inc hl			;a06d
	ld a,(hl)			;a06e
	and a			;a06f
	jr z,L_A07A		;a070
	dec (hl)			;a072
	ret nz			;a073
	ld a,(0e249h)		;a074   ; cuantos delfines
	call esconde_unos		;a077   ; esconde B enemigos y vuelve a empezar
L_A07A:
	push bc			;a07a
	ld a,(ix+000h)		;a07b   ; el sprite: 1, escondido
	and a			;a07e
	jr z,uno_nada		;a07f
L_A081:
	ld de,00007h		;a081
	add ix,de		;a084
	pop bc			;a086
	djnz L_A07A		;a087
	ret			;a089
uno_nada:
	ld a,(ix+005h)		;a08a   ; el sprite: que dibujo toca
	and 0f0h		;a08d   ; esta saltando
	jp nz,en_el_aire		;a08f
	ld a,(ix+006h)		;a092   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 00fh		;a095
	jr nz,nada_a_la_izquierda		;a097
	ld a,(ix+002h)		;a099   ; el sprite: columna
	srl a		;a09c
	cp 068h		;a09e
	jp p,nada		;a0a0
	jr L_A0AF		;a0a3
nada_a_la_izquierda:
	ld a,(ix+002h)		;a0a5   ; el sprite: columna
	srl a		;a0a8
	cp 015h		;a0aa
	jp m,nada		;a0ac
L_A0AF:
	ld a,(0e1f0h)		;a0af   ; la linea del jugador, en puntos
	srl a		;a0b2
	cp 044h		;a0b4   ; el jugador esta en lo alto: no salta
	jp m,nada		;a0b6
	ld b,008h		;a0b9
	ld a,(0e1efh)		;a0bb   ; la columna del jugador, en puntos
	ld d,a			;a0be
	ld a,(ix+006h)		;a0bf   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 00fh		;a0c2
	jr nz,L_A0CB		;a0c4
	ld a,(ix+002h)		;a0c6   ; el sprite: columna
	jr L_A0D0		;a0c9
L_A0CB:
	ld a,(ix+002h)		;a0cb   ; el sprite: columna
	sub 020h		;a0ce
L_A0D0:
	cp d			;a0d0   ; ¿esta encima el jugador?
	jr z,L_A120		;a0d1
	add a,004h		;a0d3
	djnz L_A0D0		;a0d5
nada:
	ld hl,0e1fch		;a0d7   ; lo que falta para que salte solo
	dec (hl)			;a0da   ; lo que falta para que salte solo
	jr z,salta		;a0db
	ld a,(ix+006h)		;a0dd   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 00fh		;a0e0
	jr nz,L_A0FF		;a0e2
	ld a,(ix+002h)		;a0e4   ; el sprite: columna
	add a,004h		;a0e7
	srl a		;a0e9
	cp 078h		;a0eb
	jp p,L_A0F4		;a0ed
	sla a		;a0f0
	jr L_A10D		;a0f2
L_A0F4:
	ld (ix+006h),001h		;a0f4   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld (ix+003h),0b0h		;a0f8   ; el sprite: dibujo
	jp L_A081		;a0fc
L_A0FF:
	ld a,(ix+002h)		;a0ff   ; el sprite: columna
	sub 004h		;a102
	srl a		;a104
	cp 004h		;a106
	jp m,L_A113		;a108
	sla a		;a10b
L_A10D:
	ld (ix+002h),a		;a10d   ; el sprite: columna
	jp L_A081		;a110
L_A113:
	ld (ix+006h),000h		;a113   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld (ix+003h),020h		;a117   ; el sprite: dibujo
	jp L_A081		;a11b
salta:
	ld (hl),010h		;a11e
L_A120:
	ld a,(ix+005h)		;a120   ; el sprite: que dibujo toca
	or 01fh		;a123
	ld (ix+005h),a		;a125   ; el sprite: que dibujo toca
	ld hl,0be24h		;a128   ; ruido del delfin
	call pone_en_la_segunda		;a12b   ; el sonido HL, en la segunda voz
en_el_aire:
	ld d,0a8h		;a12e
	ld a,(ix+006h)		;a130   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 00fh		;a133
	jr nz,L_A139		;a135
	ld d,018h		;a137
L_A139:
	ld b,001h		;a139
	ld a,(ix+005h)		;a13b   ; el sprite: que dibujo toca
	and 00fh		;a13e
	cp 006h		;a140   ; tres dibujos: sube, arriba y baja
	jp m,L_A161		;a142
	inc b			;a145
	cp 009h		;a146
	jp m,L_A161		;a148
	inc b			;a14b
	cp 00eh		;a14c
	jr nz,L_A161		;a14e
	ld (ix+005h),001h		;a150   ; el sprite: que dibujo toca
	ld (ix+001h),0bch		;a154   ; el sprite: linea
	ld a,d			;a158
	add a,008h		;a159
	ld (ix+003h),a		;a15b   ; el sprite: dibujo
	jp L_A081		;a15e
L_A161:
	ld a,d			;a161
L_A162:
	add a,004h		;a162
	djnz L_A162		;a164
	ld (ix+003h),a		;a166   ; el sprite: dibujo
	ld a,(ix+005h)		;a169   ; el sprite: que dibujo toca
	and 00fh		;a16c
	cp 007h		;a16e
	jp m,L_A17F		;a170
	cp 009h		;a173
	jp m,L_A187		;a175
	ld a,(ix+001h)		;a178   ; el sprite: linea
	add a,00ah		;a17b
	jr L_A184		;a17d
L_A17F:
	ld a,(ix+001h)		;a17f   ; el sprite: linea
	sub 00ah		;a182
L_A184:
	ld (ix+001h),a		;a184   ; el sprite: linea
L_A187:
	ld a,(ix+006h)		;a187   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 00fh		;a18a
	jr nz,L_A195		;a18c
	ld a,(ix+002h)		;a18e   ; el sprite: columna
	add a,004h		;a191
	jr L_A19A		;a193
L_A195:
	ld a,(ix+002h)		;a195   ; el sprite: columna
	sub 004h		;a198
L_A19A:
	ld (ix+002h),a		;a19a   ; el sprite: columna
	inc (ix+005h)		;a19d   ; el sprite: que dibujo toca
	jp L_A081		;a1a0

; ----------------------------------------------------------------------
; ===== LOS PAJAROS =====
; ----------------------------------------------------------------------
mueve_los_pajaros:		; cruzan la pantalla y se tiran a por el jugador
	ld a,031h		;a1a3
	call busca_el_sprite		;a1a5   ; IX, a los datos del sprite numero A
	ld a,(0e248h)		;a1a8   ; cuantos pajaros
	and 00fh		;a1ab
	ld b,a			;a1ad
	ld hl,0e227h		;a1ae   ; lo que falta para que vuelen los pajaros
	dec (hl)			;a1b1   ; lo que falta para que vuelen los pajaros
	jr z,L_A1B8		;a1b2
	call mueve_los_heridos		;a1b4   ; los que han recibido un golpe, volando
	ret			;a1b7
L_A1B8:
	ld a,(0e2a2h)		;a1b8   ; cada cuanto vuelan los pajaros
	ld (hl),a			;a1bb
	inc hl			;a1bc
un_pajaro:
	push bc			;a1bd
	push hl			;a1be
	ld d,(ix+005h)		;a1bf   ; el sprite: que dibujo toca
	ld e,(ix+006h)		;a1c2   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld a,(hl)			;a1c5
	and a			;a1c6
	jr z,vuela_el_pajaro		;a1c7
	dec (hl)			;a1c9
	jr z,L_A1DA		;a1ca
L_A1CC:
	pop hl			;a1cc
	ld bc,00003h		;a1cd   ; tres cuentas por pajaro
	add hl,bc			;a1d0
	ld bc,00007h		;a1d1   ; y siete bytes de sprite
	add ix,bc		;a1d4
	pop bc			;a1d6
	djnz un_pajaro		;a1d7
	ret			;a1d9
L_A1DA:
	ld a,(0e1efh)		;a1da   ; la columna del jugador, en puntos
	srl a		;a1dd
	bit 0,e		;a1df
	jr nz,L_A1EA		;a1e1
	cp 020h		;a1e3   ; sale por el lado contrario al del jugador
	jp p,sale_un_pajaro		;a1e5
	jr L_A1EE		;a1e8
L_A1EA:
	cp 060h		;a1ea
	jr c,sale_un_pajaro		;a1ec
L_A1EE:
	ld (hl),008h		;a1ee
	jr L_A1CC		;a1f0
sale_un_pajaro:
	push de			;a1f2
	push hl			;a1f3
	ld hl,0be38h		;a1f4   ; ruido del pajaro
	call pone_en_la_segunda		;a1f7   ; el sonido HL, en la segunda voz
	pop hl			;a1fa
	pop de			;a1fb
	ld (ix+001h),000h		;a1fc   ; el sprite: linea
	ld (ix+002h),000h		;a200   ; el sprite: columna
	ld (ix+000h),000h		;a204   ; el sprite: 1, escondido
	set 4,d		;a208
	set 5,d		;a20a
	bit 0,e		;a20c
	jr z,vuela_el_pajaro		;a20e
	ld (ix+002h),0f0h		;a210   ; el sprite: columna
vuela_el_pajaro:
	ld a,(ix+000h)		;a214   ; el sprite: 1, escondido
	and a			;a217
	jr nz,L_A1CC		;a218
	bit 4,e		;a21a
	jr nz,L_A1CC		;a21c
	inc hl			;a21e
	inc hl			;a21f
	dec (hl)			;a220
	ld a,(hl)			;a221
	and 00fh		;a222
	jp nz,mueve_al_pajaro		;a224
	bit 0,e		;a227
	jr nz,L_A233		;a229
	ld a,(0e1efh)		;a22b   ; la columna del jugador, en puntos
	ld c,(ix+002h)		;a22e   ; el sprite: columna
	jr mira_donde_esta		;a231
L_A233:
	ld a,(0e1efh)		;a233   ; la columna del jugador, en puntos
	ld c,a			;a236
	ld a,(ix+002h)		;a237   ; el sprite: columna
mira_donde_esta:
	srl a		;a23a
	srl c		;a23c
	sub c			;a23e
	jp m,sigue_recto		;a23f
	cp 00ch		;a242   ; ya lo tiene debajo
	jp m,sigue_recto		;a244
	bit 4,d		;a247
	jr nz,calcula_la_bajada		;a249
	set 4,d		;a24b
	ld a,(0e1f0h)		;a24d   ; la linea del jugador, en puntos
	ld c,a			;a250
	ld a,(ix+001h)		;a251   ; el sprite: linea
	srl c		;a254
	srl a		;a256
	cp c			;a258
	jp p,L_A261		;a259
	ld b,c			;a25c
	ld c,a			;a25d
	ld a,b			;a25e
	set 5,d		;a25f   ; hacia abajo
L_A261:
	sub c			;a261
	srl a		;a262   ; la mitad
	jr L_A27B		;a264
calcula_la_bajada:
	ld a,d			;a266
	and 00fh		;a267
	ld d,a			;a269
	ld a,(0e1efh)		;a26a   ; la columna del jugador, en puntos
	srl a		;a26d
	ld c,(ix+002h)		;a26f   ; el sprite: columna
	srl c		;a272
	jp p,L_A27A		;a274
	ld b,c			;a277
	ld c,a			;a278
	ld a,b			;a279
L_A27A:
	sub c			;a27a
L_A27B:
	srl a		;a27b
	jr nz,L_A281		;a27d
	ld a,001h		;a27f
L_A281:
	call cuenta_alta		;a281   ; la mitad alta de la cuenta
	cp c			;a284
	jp m,L_A291		;a285
	ld a,c			;a288
	jr L_A291		;a289
sigue_recto:
	res 4,d		;a28b
	res 5,d		;a28d
	ld a,004h		;a28f
L_A291:
	or (hl)			;a291   ; en la mitad baja, lo que falta
	ld (hl),a			;a292
mueve_al_pajaro:
	ld b,0cch		;a293
	ld c,0fch		;a295   ; cuatro puntos cada vez
	ld a,(ix+002h)		;a297   ; el sprite: columna
	srl a		;a29a
	bit 0,e		;a29c
	jr z,L_A2A5		;a29e
	and a			;a2a0
	jr z,se_ha_ido		;a2a1
	jr L_A2AD		;a2a3
L_A2A5:
	cp 07ah		;a2a5
	jp p,se_ha_ido		;a2a7
	ld bc,03c04h		;a2aa
L_A2AD:
	ld a,(ix+001h)		;a2ad   ; el sprite: linea
	srl a		;a2b0
	cp 050h		;a2b2   ; abajo del todo, vuelve a subir
	jp m,L_A2BF		;a2b4
	bit 5,d		;a2b7
	jr z,L_A2BF		;a2b9
	res 4,d		;a2bb
	res 5,d		;a2bd
L_A2BF:
	ld a,(ix+002h)		;a2bf   ; el sprite: columna
	add a,c			;a2c2   ; cuatro puntos a un lado
	ld (ix+002h),a		;a2c3   ; el sprite: columna
	ld a,(ix+001h)		;a2c6   ; el sprite: linea
	bit 4,d		;a2c9
	jr z,L_A2DA		;a2cb
	bit 5,d		;a2cd
	jr nz,L_A2D5		;a2cf
	sub 008h		;a2d1
	jr L_A2D7		;a2d3
L_A2D5:
	add a,008h		;a2d5
L_A2D7:
	ld (ix+001h),a		;a2d7   ; el sprite: linea
L_A2DA:
	bit 2,d		;a2da   ; cuatro dibujos
	jr z,L_A2E9		;a2dc
	ld a,d			;a2de
	and 0f0h		;a2df
	or 001h		;a2e1
	ld d,a			;a2e3
	ld a,b			;a2e4
	add a,008h		;a2e5
	jr L_A2F4		;a2e7
L_A2E9:
	ld c,b			;a2e9
	ld a,d			;a2ea
	and 00fh		;a2eb
	ld b,a			;a2ed
	ld a,c			;a2ee
dibujo_del_pajaro:
	add a,004h		;a2ef
	djnz dibujo_del_pajaro		;a2f1
	inc d			;a2f3   ; el dibujo siguiente
L_A2F4:
	ld (ix+003h),a		;a2f4   ; el sprite: dibujo
	ld (ix+005h),d		;a2f7   ; el sprite: que dibujo toca
	ld (ix+006h),e		;a2fa   ; el sprite: hacia donde va; de 10h en adelante, herido
	jp L_A1CC		;a2fd
se_ha_ido:
	ld (ix+000h),001h		;a300   ; el sprite: 1, escondido
	call cuenta_alta		;a304   ; la mitad alta de la cuenta
	ld a,(hl)			;a307
	and 0f0h		;a308
	or c			;a30a
	ld (hl),a			;a30b
	dec hl			;a30c
	ld a,(hl)			;a30d
	dec hl			;a30e
	ld (hl),a			;a30f
	jp L_A1CC		;a310
cuenta_alta:		; la mitad alta de la cuenta
	ld c,(hl)			;a313
	srl c		;a314   ; los cuatro bits de arriba
	srl c		;a316
	srl c		;a318
	srl c		;a31a
	ret			;a31c

; ----------------------------------------------------------------------
; ===== LOS ARMARIOS DE LAS ARMAS =====
; ----------------------------------------------------------------------
mueve_los_armarios:		; cada cierto tiempo sale un arma, y al rato se va
	ld hl,0e268h		;a31d   ; lo que falta, cuenta larga
	ld a,(hl)			;a320   ; lo que falta, cuenta larga
	and a			;a321
	jr z,hay_armas		;a322
	dec hl			;a324
	dec (hl)			;a325
	ret nz			;a326
	inc hl			;a327
	dec (hl)			;a328
	ret nz			;a329
	call vacia_los_armarios		;a32a   ; quita las armas
hay_armas:
	inc hl			;a32d
	dec (hl)			;a32e   ; una menos
	jr nz,L_A338		;a32f
	inc hl			;a331
	dec (hl)			;a332
	jr z,se_reparten		;a333   ; se acabo: cambian
	dec hl			;a335
	ld (hl),020h		;a336
L_A338:
	ld a,(hl)			;a338
	and 003h		;a339
	ret nz			;a33b
	ld b,003h		;a33c
	ld hl,02340h		;a33e   ; los colores de los caracteres, tercio 1
L_A341:
	push bc			;a341
	push hl			;a342
	ld b,010h		;a343
	call parpadean		;a345   ; cambia los colores de los dos dibujos
	pop hl			;a348
	ld bc,00800h		;a349
	add hl,bc			;a34c
	pop bc			;a34d
	djnz L_A341		;a34e
	ret			;a350
parpadean:		; cambia los colores de los dos dibujos
	nop			;a351
L_A352:
	call 0004ah		;a352   ; BIOS RDVRM - Reads the content of VRAM
	ld c,a			;a355
	and 00fh		;a356
	cp 00fh		;a358
	jr nz,L_A361		;a35a
	ld a,c			;a35c
	and 0f1h		;a35d
	jr L_A368		;a35f
L_A361:
	cp 001h		;a361
	jr nz,L_A36B		;a363
	ld a,c			;a365
	or 00fh		;a366
L_A368:
	call 0004dh		;a368   ; BIOS WRTVRM - Writes data in VRAM
L_A36B:
	inc hl			;a36b
	djnz L_A352		;a36c
	ret			;a36e
se_reparten:		; Que arma en cada uno, casi al azar
	call prepara_las_armas		;a36f   ; las cuentas, y su color normal
	ld a,r		;a372
	ld c,a			;a374
	ld b,000h		;a375
	ld hl,0b729h		;a377
	add hl,bc			;a37a
	ld b,002h		;a37b
	ld de,0e1a9h		;a37d   ; el armario de la izquierda: donde esta en la pantalla
L_A380:
	push hl			;a380
	ld c,(hl)			;a381
	ld a,(de)			;a382
	ld h,a			;a383   ; donde esta el armario
	inc de			;a384
	ld a,(de)			;a385
	ld l,a			;a386
	inc de			;a387
	inc de			;a388
	inc de			;a389
	bit 0,c		;a38a
	jr nz,L_A39A		;a38c
	bit 4,c		;a38e
	jr z,L_A3A3		;a390
	ld a,(de)			;a392
	or 002h		;a393
	ld (de),a			;a395
	ld a,08bh		;a396   ; el hacha
	jr L_A3A0		;a398
L_A39A:
	ld a,(de)			;a39a
	or 001h		;a39b
	ld (de),a			;a39d
	ld a,089h		;a39e   ; la espada
L_A3A0:
	call pinta_un_arma		;a3a0   ; dos caracteres debajo de HL
L_A3A3:
	inc de			;a3a3
	pop hl			;a3a4
	inc hl			;a3a5
	djnz L_A380		;a3a6
	ret			;a3a8
prepara_las_armas:		; las cuentas, y su color normal
	ld hl,0e267h		;a3a9   ; lo que falta para que salga un arma
	ld (hl),040h		;a3ac   ; lo que falta para que salga un arma
	inc hl			;a3ae
	ld (hl),005h		;a3af
	inc hl			;a3b1
	ld (hl),020h		;a3b2
	inc hl			;a3b4
	ld (hl),004h		;a3b5
	ld hl,02340h		;a3b7   ; los colores de los caracteres, tercio 1
	call 0004ah		;a3ba   ; BIOS RDVRM - Reads the content of VRAM
	bit 3,a		;a3bd
	ld a,011h		;a3bf
	call nz,color_de_las_armas		;a3c1   ; el color A en los tres tercios
	ret			;a3c4
vacia_los_armarios:		; quita las armas
	xor a			;a3c5
	ld (0e1adh),a		;a3c6   ; el armario de la izquierda: que arma tiene
	ld (0e1b2h),a		;a3c9   ; el armario de la derecha: que arma tiene
	push hl			;a3cc
	ld b,002h		;a3cd
	ld de,0e1a9h		;a3cf   ; el armario de la izquierda: donde esta en la pantalla
L_A3D2:
	ld a,(de)			;a3d2
	ld h,a			;a3d3   ; donde esta
	inc de			;a3d4
	ld a,(de)			;a3d5
	ld l,a			;a3d6
	ld a,068h		;a3d7   ; el hueco vacio del armario
	call pinta_un_arma		;a3d9   ; dos caracteres debajo de HL
	inc de			;a3dc
	inc de			;a3dd
	inc de			;a3de
	inc de			;a3df
	djnz L_A3D2		;a3e0
	pop hl			;a3e2
	ret			;a3e3
pinta_un_arma:		; dos caracteres debajo de HL
	push de			;a3e4
	ld de,00020h		;a3e5   ; un renglon de la pantalla
	add hl,de			;a3e8
	ld de,00102h		;a3e9
	call pinta_un_dibujo		;a3ec   ; D renglones de E caracteres seguidos, desde A
	pop de			;a3ef
	ret			;a3f0
color_de_las_armas:		; el color A en los tres tercios
	push hl			;a3f1
	ld hl,02340h		;a3f2   ; los colores de los caracteres, tercio 1
	ld b,003h		;a3f5
L_A3F7:
	push bc			;a3f7
	ld b,010h		;a3f8   ; dos caracteres
	call vram_a		;a3fa   ; apunta la VRAM a HL
L_A3FD:
	call escribe_en_la_vram		;a3fd   ; un byte a la VRAM
	djnz L_A3FD		;a400
	ld bc,00800h		;a402
	add hl,bc			;a405   ; el tercio siguiente
	pop bc			;a406
	djnz L_A3F7		;a407
	pop hl			;a409
	ret			;a40a
coge_un_arma:		; si el jugador esta en un armario
	ld hl,0e26bh		;a40b   ; lo que falta para mirar los armarios
	dec (hl)			;a40e   ; lo que falta para mirar los armarios
	ret nz			;a40f
	ld (hl),004h		;a410   ; lo que falta para mirar los armarios
	ld b,002h		;a412
	ld hl,0e1abh		;a414   ; el armario de la izquierda: donde hay que ponerse
L_A417:
	ld a,(0e1efh)		;a417   ; la columna del jugador, en puntos
	cp (hl)			;a41a   ; ¿en su columna?
	jr z,L_A420		;a41b
	inc hl			;a41d
	jr L_A427		;a41e
L_A420:
	ld a,(0e1f0h)		;a420   ; la linea del jugador, en puntos
	inc hl			;a423
	cp (hl)			;a424   ; ¿y en su linea?
	jr z,L_A42C		;a425
L_A427:
	inc hl			;a427
	res 7,(hl)		;a428
	jr armario_siguiente		;a42a
L_A42C:
	inc hl			;a42c
	bit 7,(hl)		;a42d   ; ya la habia cogido
	jr nz,armario_siguiente		;a42f
	set 7,(hl)		;a431
	push hl			;a433
	push bc			;a434
	ld hl,0be06h		;a435   ; ruido de un arma
	call pone_en_la_primera		;a438   ; el sonido HL, en la primera voz
	pop bc			;a43b
	pop hl			;a43c
	ld a,(0e1b4h)		;a43d   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	and 003h		;a440
	jr z,L_A44E		;a442
	ld d,(hl)			;a444
	res 7,d		;a445
	cp d			;a447   ; la misma que lleva: dura mas
	call z,cuenta_del_arma		;a448   ; vuelve a empezar su cuenta
	call nz,pierde_el_arma		;a44b   ; se queda sin ella
L_A44E:
	ld a,(hl)			;a44e
	and 003h		;a44f
	jr nz,L_A45A		;a451
armario_siguiente:
	ld hl,0e1b0h		;a453   ; el armario de la derecha: donde hay que ponerse
	djnz L_A417		;a456
	jr dura_el_arma		;a458
L_A45A:
	ld (0e1b4h),a		;a45a   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	call cuenta_del_arma		;a45d   ; vuelve a empezar su cuenta
dura_el_arma:
	ld a,(0e1b4h)		;a460   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	and 003h		;a463
	ret z			;a465
	ld hl,0e26ch		;a466   ; lo que dura el arma en la mano
	dec (hl)			;a469   ; lo que dura el arma en la mano
	jr nz,parpadea_arriba		;a46a
	ld (hl),040h		;a46c   ; 64 interrupciones, y cuatro veces
	inc hl			;a46e
	dec (hl)			;a46f
	jr nz,parpadea_arriba		;a470
	call pierde_el_arma		;a472   ; se queda sin ella
	ret			;a475
parpadea_arriba:
	ld hl,01823h		;a476   ; fila 1, columna 3
	ld a,(0e1b4h)		;a479   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	bit 0,a		;a47c   ; ¿lleva la espada?
	jr nz,L_A483		;a47e
	ld hl,01839h		;a480   ; fila 1, columna 25
L_A483:
	call 0004ah		;a483   ; BIOS RDVRM - Reads the content of VRAM
	cp 002h		;a486   ; ¿vacio?
	jr nz,L_A48E		;a488
	call pinta_la_que_lleva		;a48a   ; la espada o el hacha
	ret			;a48d
L_A48E:
	ld de,00204h		;a48e
	ld a,002h		;a491
borra_un_trozo:		; D renglones de E caracteres
	ld b,d			;a493
L_A494:
	push bc			;a494
	push hl			;a495
	ld b,e			;a496
L_A497:
	call 0004dh		;a497   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;a49a
	djnz L_A497		;a49b
	pop hl			;a49d
	ld bc,00020h		;a49e   ; un renglon de la pantalla
	add hl,bc			;a4a1
	pop bc			;a4a2
	djnz L_A494		;a4a3
	ret			;a4a5
pierde_el_arma:		; se queda sin ella
	push bc			;a4a6
	push hl			;a4a7
	call pinta_la_que_lleva		;a4a8   ; la espada o el hacha
	ld a,(0e1b4h)		;a4ab   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	and 0fch		;a4ae
	ld (0e1b4h),a		;a4b0   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	call cuenta_del_arma		;a4b3   ; vuelve a empezar su cuenta
	pop hl			;a4b6
	pop bc			;a4b7
	ret			;a4b8
pinta_la_que_lleva:		; la espada o el hacha
	ld a,(0e1b4h)		;a4b9   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	bit 0,a		;a4bc   ; ¿lleva la espada?
	jr z,L_A4C4		;a4be
	call pinta_la_espada		;a4c0   ; el dibujo de la espada, arriba
	ret			;a4c3
L_A4C4:
	call pinta_el_hacha		;a4c4   ; el dibujo del hacha, arriba
	ret			;a4c7
cuenta_del_arma:		; vuelve a empezar su cuenta
	push hl			;a4c8
	ld hl,0e26ch		;a4c9   ; lo que dura el arma en la mano
	ld (hl),040h		;a4cc   ; lo que dura el arma en la mano
	inc hl			;a4ce
	ld (hl),004h		;a4cf
	pop hl			;a4d1
	ret			;a4d2

; ----------------------------------------------------------------------
; ===== EL HACHA =====
; ----------------------------------------------------------------------
hacha:		; con el boton y el hacha, lanza una; hasta dos a la vez
	ld hl,0e28fh		;a4d3   ; lo que falta para que avancen
	dec (hl)			;a4d6   ; lo que falta para que avancen
	ret nz			;a4d7
	ld (hl),002h		;a4d8   ; lo que falta para que avancen
	ld a,(0e28eh)		;a4da   ; cuantas hachas van por el aire
	ld hl,0e1b4h		;a4dd   ; el arma que lleva: 0, ninguna; 1, la espada; 2, el hacha
	bit 1,(hl)		;a4e0   ; ¿lleva el hacha?
	jr nz,L_A4E8		;a4e2
	and a			;a4e4
	jr nz,vuelan_las_hachas		;a4e5
	ret			;a4e7
L_A4E8:
	bit 1,a		;a4e8
	jr nz,vuelan_las_hachas		;a4ea
	ld a,(0e1f1h)		;a4ec   ; 1, baja por un cable
	and a			;a4ef
	jr nz,vuelan_las_hachas		;a4f0
	ld hl,0e1f6h		;a4f2   ; el boton del hacha
	call mira_el_boton		;a4f5   ; D a uno, si lo acaba de apretar
	bit 0,d		;a4f8
	jr z,vuelan_las_hachas		;a4fa
	ld a,(0e19ch)		;a4fc   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	ld de,00178h		;a4ff
	call cerca_del_borde		;a502   ; NZ, demasiado cerca del borde para golpear
	jr nz,vuelan_las_hachas		;a505
	ld a,071h		;a507
	call busca_el_sprite		;a509   ; IX, a los datos del sprite numero A
	bit 0,(ix+000h)		;a50c   ; el sprite: 1, escondido
	jr nz,L_A51D		;a510
	ld de,00007h		;a512
	add ix,de		;a515
	bit 0,(ix+000h)		;a517   ; el sprite: 1, escondido
	jr z,vuelan_las_hachas		;a51b
L_A51D:
	ld a,(0e1f0h)		;a51d   ; la linea del jugador, en puntos
	add a,004h		;a520
	ld (ix+001h),a		;a522   ; el sprite: linea
	ld hl,0bd8eh		;a525   ; ruido del hacha
	call pone_en_la_primera		;a528   ; el sonido HL, en la primera voz
	ld hl,0e28eh		;a52b   ; cuantas hachas van por el aire
	inc (hl)			;a52e   ; cuantas hachas van por el aire
	res 0,(ix+000h)		;a52f   ; el sprite: 1, escondido
	ld a,(0e19ch)		;a533   ; hacia donde va: 1 y 2, andando; de 3 a 6, en un poste
	cp 003h		;a536   ; ¿en un poste?
	jp p,L_A545		;a538
	bit 0,a		;a53b   ; ¿mira a la izquierda?
	jr z,L_A549		;a53d
L_A53F:
	set 0,(ix+006h)		;a53f   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr L_A54D		;a543
L_A545:
	bit 0,a		;a545   ; ¿mira a la izquierda?
	jr z,L_A53F		;a547
L_A549:
	res 0,(ix+006h)		;a549   ; el sprite: hacia donde va; de 10h en adelante, herido
L_A54D:
	ld a,(0e1efh)		;a54d   ; la columna del jugador, en puntos
	ld (ix+002h),a		;a550   ; el sprite: columna
vuelan_las_hachas:
	ld a,071h		;a553
	call busca_el_sprite		;a555   ; IX, a los datos del sprite numero A
	ld b,002h		;a558
L_A55A:
	push bc			;a55a
	bit 0,(ix+000h)		;a55b   ; el sprite: 1, escondido
	jp nz,L_A5E4		;a55f
	inc (ix+005h)		;a562   ; el sprite: que dibujo toca
	bit 2,(ix+005h)		;a565   ; cuatro dibujos
	jr z,L_A56F		;a569
	res 2,(ix+005h)		;a56b   ; el sprite: que dibujo toca
L_A56F:
	ld a,048h		;a56f
	ld c,(ix+006h)		;a571   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld b,(ix+005h)		;a574   ; el sprite: que dibujo toca
	inc b			;a577
	bit 0,c		;a578
	jr z,L_A57E		;a57a
	add a,090h		;a57c
L_A57E:
	add a,004h		;a57e
	djnz L_A57E		;a580
	ld (ix+003h),a		;a582   ; el sprite: dibujo
	ld a,(ix+002h)		;a585   ; el sprite: columna
	bit 0,c		;a588
	jr z,L_A594		;a58a
	sub 004h		;a58c
	cp 000h		;a58e
	jr z,se_acaba_el_hacha		;a590
	jr donde_da_el_hacha		;a592
L_A594:
	add a,004h		;a594
	cp 0fch		;a596
	jr z,se_acaba_el_hacha		;a598
donde_da_el_hacha:
	ld (ix+002h),a		;a59a   ; el sprite: columna
	ld e,044h		;a59d
	add a,004h		;a59f
	bit 0,c		;a5a1
	jr nz,L_A5A7		;a5a3
	sub 00ch		;a5a5
L_A5A7:
	ld (0e2aeh),a		;a5a7   ; el golpe: columna
	ld a,(ix+001h)		;a5aa   ; el sprite: linea
	sub 008h		;a5ad
	ld (0e2adh),a		;a5af   ; el golpe: linea
	ld a,c			;a5b2
	or 010h		;a5b3
	ld (0e2afh),a		;a5b5   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	ld d,001h		;a5b8
	call da_a_las_ratas		;a5ba   ; el golpe, contra las ratas
	ld b,003h		;a5bd
	ld a,061h		;a5bf   ; tambien apaga las chispas
	ld d,002h		;a5c1
	call da_a_una_clase		;a5c3   ; el golpe contra los B enemigos desde el numero A
	call da_a_las_bolas		;a5c6   ; el golpe contra las bolas
	ld a,(0e19ah)		;a5c9   ; que enemigos hay: un bit por clase
	bit 5,a		;a5cc
	call nz,da_a_las_trampas		;a5ce   ; solo el hacha las rompe
	ld a,(0e2afh)		;a5d1   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	bit 5,a		;a5d4   ; ¿ha dado?
	jr z,L_A5E4		;a5d6
se_acaba_el_hacha:
	res 0,(ix+006h)		;a5d8   ; el sprite: hacia donde va; de 10h en adelante, herido
	set 0,(ix+000h)		;a5dc   ; el sprite: 1, escondido
	ld hl,0e28eh		;a5e0   ; cuantas hachas van por el aire
	dec (hl)			;a5e3   ; cuantas hachas van por el aire
L_A5E4:
	ld bc,00007h		;a5e4
	add ix,bc		;a5e7   ; la otra hacha
	pop bc			;a5e9
	dec b			;a5ea
	jp nz,L_A55A		;a5eb
	ret			;a5ee
da_a_las_trampas:		; solo el hacha las rompe
	ld b,002h		;a5ef
	ld iy,0e23bh		;a5f1   ; las trampas en marcha: dos fichas de seis bytes
L_A5F5:
	push bc			;a5f5
	ld a,(iy+000h)		;a5f6
	and a			;a5f9   ; no hay trampa en esta ficha
	jr nz,L_A60C		;a5fa
	ld a,(ix+001h)		;a5fc   ; el sprite: linea
	sub 00ch		;a5ff
	ld b,005h		;a601
L_A603:
	cp (iy+004h)		;a603
	jr z,y_en_columna		;a606
	add a,004h		;a608
	djnz L_A603		;a60a
L_A60C:
	ld bc,00006h		;a60c
	add iy,bc		;a60f
	pop bc			;a611
	djnz L_A5F5		;a612
	ret			;a614
y_en_columna:
	ld b,004h		;a615
	ld a,(ix+002h)		;a617   ; el sprite: columna
	bit 0,(ix+006h)		;a61a   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr z,L_A622		;a61e
	sub 00ch		;a620
L_A622:
	cp (iy+003h)		;a622
	jr z,rompe_la_trampa		;a625
	add a,004h		;a627
	djnz L_A622		;a629
	jr L_A60C		;a62b
rompe_la_trampa:
	ld b,(iy+004h)		;a62d
	ld c,(iy+003h)		;a630
	push bc			;a633
	ld d,002h		;a634
	call estallido		;a636   ; el primero de los cuatro que este libre
	ld a,c			;a639
	ld (0e38ch),a		;a63a   ; una columna, para buscar su casilla
	ld a,b			;a63d
	call casilla		;a63e   ; de una linea y una columna, a su sitio en la pantalla
	ld b,002h		;a641
L_A643:
	push bc			;a643
	ld b,002h		;a644
	ld a,002h		;a646
	call repite_un_caracter		;a648   ; escribe el caracter A, B veces, en HL
	ld bc,00020h		;a64b   ; un renglon de la pantalla
	add hl,bc			;a64e
	pop bc			;a64f
	djnz L_A643		;a650
	ld hl,0e2afh		;a652   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	set 5,(hl)		;a655   ; el golpe: bit 0, hacia donde; 4, basta con uno; 5, ha dado
	ld a,(iy+001h)		;a657
	ld (iy+000h),a		;a65a
	pop bc			;a65d
	ld hl,0e24eh		;a65e   ; donde puede salir una trampa: tres sitios de la izquierda
L_A661:
	ld a,(hl)			;a661   ; donde puede salir una trampa: tres sitios de la izquierda
	cp c			;a662
	jr nz,L_A670		;a663
	inc hl			;a665
	ld a,(hl)			;a666
	cp b			;a667
	jr nz,L_A671		;a668
	dec hl			;a66a
	dec hl			;a66b
	ld (hl),001h		;a66c   ; ese sitio queda libre
	jr L_A675		;a66e
L_A670:
	inc hl			;a670   ; el sitio siguiente
L_A671:
	inc hl			;a671
	inc hl			;a672
	jr L_A661		;a673
L_A675:
	ld bc,00402h		;a675   ; 2000 puntos
	call suma_puntos		;a678   ; suma C a la cifra B, contando desde la derecha
	pop bc			;a67b
	ret			;a67c

; ----------------------------------------------------------------------
; ===== LAS CULEBRAS =====
; ----------------------------------------------------------------------
mueve_las_culebras:		; van por los postes y los cables hacia el jugador
	ld a,041h		;a67d
	call busca_el_sprite		;a67f   ; IX, a los datos del sprite numero A
	ld a,(0e24bh)		;a682   ; cuantas culebras
	and 00fh		;a685
	ld b,a			;a687
	ld hl,0e300h		;a688   ; lo que falta para que anden las culebras
	dec (hl)			;a68b   ; lo que falta para que anden las culebras
	jr z,L_A692		;a68c
	call vuelan_los_heridos		;a68e   ; ocho puntos cada vez, hasta salir de la pantalla
	ret			;a691
L_A692:
	ld a,(0e2a4h)		;a692   ; cada cuanto andan las culebras
	ld (hl),a			;a695
	inc hl			;a696
	ld a,(hl)			;a697
	and a			;a698
	jr z,una_culebra		;a699
	dec (hl)			;a69b
	ret nz			;a69c
	push bc			;a69d
	ld hl,0be42h		;a69e   ; ruido de las culebras
	call pone_en_la_tercera		;a6a1   ; el sonido HL, en la tercera voz
	pop bc			;a6a4
	ld a,(0e24bh)		;a6a5   ; cuantas culebras
	call esconde_unos		;a6a8   ; esconde B enemigos y vuelve a empezar
una_culebra:
	push bc			;a6ab
	ld a,(ix+000h)		;a6ac   ; el sprite: 1, escondido
	and a			;a6af
	jr nz,L_A719		;a6b0
	ld a,(ix+005h)		;a6b2   ; el sprite: que dibujo toca
	inc a			;a6b5
	bit 2,a		;a6b6   ; tres dibujos
	jr z,L_A6BE		;a6b8
	res 2,a		;a6ba
	set 0,a		;a6bc
L_A6BE:
	ld (ix+005h),a		;a6be   ; el sprite: que dibujo toca
	jr mira_si_es_una_esquina		;a6c1
entre_dos_esquinas:
	ld a,(ix+006h)		;a6c3   ; el sprite: hacia donde va; de 10h en adelante, herido
	and 00fh		;a6c6
	cp 004h		;a6c8   ; va por un cable
	jp p,por_el_cable		;a6ca
	cp 003h		;a6cd
	jp z,anda_la_culebra		;a6cf
	push af			;a6d2
	ld a,(ix+002h)		;a6d3   ; el sprite: columna
	ld (0e38ch),a		;a6d6   ; una columna, para buscar su casilla
	ld a,(ix+001h)		;a6d9   ; el sprite: linea
	bit 1,(ix+006h)		;a6dc   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr nz,L_A6E4		;a6e0
	add a,008h		;a6e2
L_A6E4:
	call casilla		;a6e4   ; de una linea y una columna, a su sitio en la pantalla
	pop af			;a6e7
	and a			;a6e8
	jr z,L_A6F0		;a6e9
	inc hl			;a6eb
	cp 002h		;a6ec
	jr z,L_A709		;a6ee
L_A6F0:
	call 0004ah		;a6f0   ; BIOS RDVRM - Reads the content of VRAM
	cp 002h		;a6f3   ; ¿vacio?
	jr z,L_A6FC		;a6f5
	cp 00fh		;a6f7   ; ¿un cable?
	jp nz,anda_la_culebra		;a6f9
L_A6FC:
	bit 0,(ix+006h)		;a6fc   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr nz,L_A706		;a700
	ld a,001h		;a702   ; al reves
	jr L_A713		;a704
L_A706:
	xor a			;a706
	jr L_A713		;a707
L_A709:
	call 0004ah		;a709   ; BIOS RDVRM - Reads the content of VRAM
	cp 005h		;a70c   ; el remate del poste: da la vuelta
	jp nz,anda_la_culebra		;a70e
	ld a,003h		;a711
L_A713:
	ld (ix+006h),a		;a713   ; el sprite: hacia donde va; de 10h en adelante, herido
	jp anda_la_culebra		;a716
L_A719:
	ld bc,00007h		;a719
	add ix,bc		;a71c   ; la culebra siguiente
	pop bc			;a71e
	dec b			;a71f
	jp nz,una_culebra		;a720
	ret			;a723
mira_si_es_una_esquina:		; Alli elige el camino que la acerca
	ld hl,0e2b0h		;a724   ; las esquinas del camino de las culebras: linea, columna y por donde se puede ir
L_A727:
	ld a,(hl)			;a727   ; un cero: no quedan mas
	and a			;a728
	jr z,entre_dos_esquinas		;a729
	cp (ix+001h)		;a72b   ; el sprite: linea
	jr nz,L_A739		;a72e
	inc hl			;a730
	ld a,(hl)			;a731
	cp (ix+002h)		;a732   ; el sprite: columna
	jr z,en_una_esquina		;a735
	jr L_A73A		;a737
L_A739:
	inc hl			;a739   ; la esquina siguiente
L_A73A:
	inc hl			;a73a
	inc hl			;a73b
	jr L_A727		;a73c
en_una_esquina:
	inc hl			;a73e
	bit 1,(ix+006h)		;a73f   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr nz,llega_por_un_poste		;a743
	call encima_o_debajo		;a745   ; M, el jugador esta mas arriba
	jp p,el_jugador_esta_debajo		;a748
	bit 2,(hl)		;a74b   ; se puede subir
	jr z,L_A753		;a74d
L_A74F:
	ld a,002h		;a74f
	jr L_A76A		;a751
L_A753:
	call a_que_lado		;a753   ; M, el jugador esta a la izquierda
	jp m,L_A761		;a756
	bit 1,(hl)		;a759   ; a la derecha
	jr z,L_A768		;a75b
L_A75D:
	ld a,001h		;a75d
	jr L_A76A		;a75f
L_A761:
	bit 0,(hl)		;a761   ; a la izquierda
	jr z,L_A768		;a763
L_A765:
	xor a			;a765
	jr L_A76A		;a766
L_A768:
	ld a,003h		;a768
L_A76A:
	ld (ix+006h),a		;a76a   ; el sprite: hacia donde va; de 10h en adelante, herido
	jp anda_la_culebra		;a76d
el_jugador_esta_debajo:
	bit 3,(hl)		;a770   ; se puede bajar
	jr nz,L_A768		;a772
	call a_que_lado		;a774   ; M, el jugador esta a la izquierda
	jp m,L_A780		;a777
	bit 1,(hl)		;a77a
	jr z,L_A74F		;a77c
	jr L_A75D		;a77e
L_A780:
	bit 0,(hl)		;a780
	jr z,L_A74F		;a782
	jr L_A765		;a784
llega_por_un_poste:
	bit 4,(hl)		;a786   ; empieza un cable
	jr nz,cable_a_la_izquierda		;a788
	bit 5,(hl)		;a78a
	jr nz,cable_a_la_derecha		;a78c
	call a_que_lado		;a78e   ; M, el jugador esta a la izquierda
	jp p,L_A7AA		;a791
	bit 0,(hl)		;a794
	jr nz,L_A765		;a796
	call encima_o_debajo		;a798   ; M, el jugador esta mas arriba
	jp p,L_A7A4		;a79b
	bit 2,(hl)		;a79e
	jr nz,L_A74F		;a7a0
	jr L_A75D		;a7a2
L_A7A4:
	bit 3,(hl)		;a7a4
	jr nz,L_A768		;a7a6
	jr L_A75D		;a7a8
L_A7AA:
	bit 1,(hl)		;a7aa
	jr nz,L_A75D		;a7ac
	call encima_o_debajo		;a7ae   ; M, el jugador esta mas arriba
	jp p,L_A7BA		;a7b1
	bit 2,(hl)		;a7b4
	jr nz,L_A74F		;a7b6
	jr L_A765		;a7b8
L_A7BA:
	bit 3,(hl)		;a7ba
	jr nz,L_A768		;a7bc
	jr L_A765		;a7be
cable_a_la_izquierda:
	call a_que_lado		;a7c0   ; M, el jugador esta a la izquierda
	jp p,anda_la_culebra		;a7c3
	ld a,004h		;a7c6
	jr se_mete_en_el_cable		;a7c8
cable_a_la_derecha:
	call a_que_lado		;a7ca   ; M, el jugador esta a la izquierda
	jp m,anda_la_culebra		;a7cd
	ld a,005h		;a7d0
se_mete_en_el_cable:
	ld (ix+006h),a		;a7d2   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld (ix+005h),001h		;a7d5   ; el sprite: que dibujo toca
	ld e,(ix+002h)		;a7d9   ; el sprite: columna
	bit 0,a		;a7dc
	jr nz,L_A7E4		;a7de
	dec e			;a7e0
	dec e			;a7e1
	jr L_A7E6		;a7e2
L_A7E4:
	inc e			;a7e4
	inc e			;a7e5
L_A7E6:
	ld (ix+002h),e		;a7e6   ; el sprite: columna
	jp dibujo_del_cable		;a7e9
anda_la_culebra:
	ld a,(ix+001h)		;a7ec   ; el sprite: linea
	ld d,(ix+006h)		;a7ef   ; el sprite: hacia donde va; de 10h en adelante, herido
	bit 1,d		;a7f2
	jr z,en_horizontal		;a7f4
	bit 0,d		;a7f6
	jr nz,L_A800		;a7f8
	sub 004h		;a7fa
	ld c,064h		;a7fc
	jr L_A804		;a7fe
L_A800:
	add a,004h		;a800
	ld c,058h		;a802
L_A804:
	ld (ix+001h),a		;a804   ; el sprite: linea
	jp dibujo_de_la_culebra		;a807
en_horizontal:
	ld a,(ix+002h)		;a80a   ; el sprite: columna
	bit 0,d		;a80d
	jr nz,L_A817		;a80f
	sub 004h		;a811
	ld c,0b4h		;a813
	jr L_A81B		;a815
L_A817:
	add a,004h		;a817
	ld c,024h		;a819
L_A81B:
	ld (ix+002h),a		;a81b   ; el sprite: columna
	jp dibujo_de_la_culebra		;a81e
encima_o_debajo:		; M, el jugador esta mas arriba
	ld a,(0e1f0h)		;a821   ; la linea del jugador, en puntos
	add a,008h		;a824
	srl a		;a826
	ld b,(ix+001h)		;a828   ; el sprite: linea
	srl b		;a82b
	cp b			;a82d
	ret			;a82e
a_que_lado:		; M, el jugador esta a la izquierda
	ld a,(0e1efh)		;a82f   ; la columna del jugador, en puntos
	srl a		;a832
	ld b,(ix+002h)		;a834   ; el sprite: columna
	srl b		;a837
	cp b			;a839
	ret			;a83a
por_el_cable:
	ld d,(ix+006h)		;a83b   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld e,(ix+002h)		;a83e   ; el sprite: columna
	ld a,(ix+005h)		;a841   ; el sprite: que dibujo toca
	add a,010h		;a844
	ld (ix+005h),a		;a846   ; el sprite: que dibujo toca
	and 0f0h		;a849
	cp 010h		;a84b
	jr z,L_A87F		;a84d
	ld a,e			;a84f
	ld (0e38ch),a		;a850   ; una columna, para buscar su casilla
	ld a,(ix+001h)		;a853   ; el sprite: linea
	call casilla		;a856   ; de una linea y una columna, a su sitio en la pantalla
	inc hl			;a859
	call 0004ah		;a85a   ; BIOS RDVRM - Reads the content of VRAM
	cp 006h		;a85d   ; ha llegado al poste
	jr nz,L_A87F		;a85f
	ld (ix+005h),001h		;a861   ; el sprite: que dibujo toca
	dec (ix+001h)		;a865   ; el sprite: linea
	dec (ix+001h)		;a868   ; el sprite: linea
	bit 0,d		;a86b
	jr nz,L_A872		;a86d
	dec e			;a86f
	jr L_A873		;a870
L_A872:
	inc e			;a872
L_A873:
	ld (ix+002h),e		;a873   ; el sprite: columna
	call encima_o_debajo		;a876   ; M, el jugador esta mas arriba
	jp p,L_A768		;a879
	jp L_A74F		;a87c
L_A87F:
	ld a,(ix+001h)		;a87f   ; el sprite: linea
	add a,002h		;a882   ; dos abajo y cinco de lado, como el jugador
	ld (ix+001h),a		;a884   ; el sprite: linea
	ld a,e			;a887
	bit 0,d		;a888
	jr nz,L_A890		;a88a
	sub 005h		;a88c
	jr L_A892		;a88e
L_A890:
	add a,005h		;a890
L_A892:
	ld (ix+002h),a		;a892   ; el sprite: columna
dibujo_del_cable:
	ld c,030h		;a895
	bit 0,d		;a897
	jr nz,dibujo_de_la_culebra		;a899
	ld c,0c0h		;a89b
dibujo_de_la_culebra:
	ld a,(ix+005h)		;a89d   ; el sprite: que dibujo toca
	and 00fh		;a8a0
	ld b,a			;a8a2
	ld a,c			;a8a3
L_A8A4:
	add a,004h		;a8a4
	djnz L_A8A4		;a8a6
	ld (ix+003h),a		;a8a8   ; el sprite: dibujo
	jp L_A719		;a8ab

; ----------------------------------------------------------------------
; ===== LA BOLA =====
; ----------------------------------------------------------------------
mueve_las_bolas:		; botan por los pisos
	ld a,051h		;a8ae
	call busca_el_sprite		;a8b0   ; IX, a los datos del sprite numero A
	ld a,(0e24ah)		;a8b3   ; cuantas bolas
	and 00fh		;a8b6
	ld b,a			;a8b8
	ld hl,0e235h		;a8b9   ; lo que falta para que ande la bola
	dec (hl)			;a8bc   ; lo que falta para que ande la bola
	jr z,L_A8C3		;a8bd
	call vuelan_los_heridos		;a8bf   ; ocho puntos cada vez, hasta salir de la pantalla
	ret			;a8c2
L_A8C3:
	ld a,(0e2a3h)		;a8c3   ; cada cuanto anda la bola
	ld (hl),a			;a8c6
	inc hl			;a8c7
una_bola:
	push bc			;a8c8
	push hl			;a8c9
	ld d,(ix+005h)		;a8ca   ; el sprite: que dibujo toca
	ld e,(ix+006h)		;a8cd   ; el sprite: hacia donde va; de 10h en adelante, herido
	ld a,(hl)			;a8d0
	and a			;a8d1
	jr z,sigue_la_bola		;a8d2
	dec (hl)			;a8d4
	jr z,sale_una_bola		;a8d5
L_A8D7:
	pop hl			;a8d7
	inc hl			;a8d8
	inc hl			;a8d9
	ld bc,00007h		;a8da
	add ix,bc		;a8dd   ; la bola siguiente
	pop bc			;a8df
	djnz una_bola		;a8e0
	ret			;a8e2
sale_una_bola:
	ld (ix+000h),000h		;a8e3   ; el sprite: 1, escondido
	ld (ix+003h),078h		;a8e7   ; el sprite: dibujo
	res 0,d		;a8eb
	res 1,d		;a8ed
	ld a,(0e1efh)		;a8ef   ; la columna del jugador, en puntos
	srl a		;a8f2
	cp 040h		;a8f4   ; por el lado contrario al del jugador
	jp m,L_A903		;a8f6
	set 1,e		;a8f9
	set 7,(ix+004h)		;a8fb   ; el sprite: color, y el bit de correrlo
	ld a,014h		;a8ff
	jr L_A907		;a901
L_A903:
	res 1,e		;a903
	ld a,0fch		;a905
L_A907:
	ld (ix+002h),a		;a907   ; el sprite: columna
	ld a,(0e1f0h)		;a90a   ; la linea del jugador, en puntos
	srl a		;a90d
	cp 020h		;a90f   ; y cerca de su altura
	jp m,L_A91D		;a911
	cp 040h		;a914
	jp p,L_A921		;a916
	ld a,058h		;a919
	jr L_A923		;a91b
L_A91D:
	ld a,028h		;a91d
	jr L_A923		;a91f
L_A921:
	ld a,0a0h		;a921
L_A923:
	ld (ix+001h),a		;a923   ; el sprite: linea
	ld a,d			;a926
	add a,010h		;a927
	bit 6,a		;a929
	jr z,L_A931		;a92b
	res 6,a		;a92d
	set 4,a		;a92f
L_A931:
	ld d,a			;a931
	jr avanza_la_bola		;a932
sigue_la_bola:
	ld a,(ix+000h)		;a934   ; el sprite: 1, escondido
	and a			;a937
	jr nz,L_A8D7		;a938
	bit 4,e		;a93a
	jr nz,L_A8D7		;a93c
	ld a,(ix+002h)		;a93e   ; el sprite: columna
	ld (0e38ch),a		;a941   ; una columna, para buscar su casilla
	ld a,(ix+001h)		;a944   ; el sprite: linea
	bit 0,e		;a947
	jr z,L_A953		;a949
	bit 2,(ix+001h)		;a94b   ; el sprite: linea
	jr nz,mira_los_bordes		;a94f
	add a,010h		;a951
L_A953:
	call casilla		;a953   ; de una linea y una columna, a su sitio en la pantalla
	bit 1,e		;a956
	jr z,L_A95B		;a958
	inc hl			;a95a
L_A95B:
	call 0004ah		;a95b   ; BIOS RDVRM - Reads the content of VRAM
	cp 007h		;a95e   ; un piso: bota
	jp m,mira_los_bordes		;a960
	cp 00ah		;a963   ; ¿pasado el piso?
	jp m,bota		;a965
mira_los_bordes:
	ld a,(ix+002h)		;a968   ; el sprite: columna
	srl a		;a96b
	bit 1,e		;a96d
	jr z,L_A978		;a96f
	cp 07ch		;a971
	jp p,se_va_la_bola		;a973
	jr L_A983		;a976
L_A978:
	bit 7,(ix+004h)		;a978   ; el sprite: color, y el bit de correrlo
	jr z,L_A983		;a97c
	cp 009h		;a97e
	jp m,se_va_la_bola		;a980
L_A983:
	ld a,(ix+001h)		;a983   ; el sprite: linea
	srl a		;a986
	cp 00dh		;a988
	jp m,bota		;a98a
	cp 054h		;a98d
	jp m,avanza_la_bola		;a98f   ; Tres maneras de avanzar, segun la bola
bota:
	bit 0,e		;a992
	jr z,L_A99C		;a994
	res 0,e		;a996
	ld a,074h		;a998   ; aplastada
	jr L_A9A0		;a99a
L_A99C:
	set 0,e		;a99c
	ld a,07ch		;a99e
L_A9A0:
	ld (ix+003h),a		;a9a0   ; el sprite: dibujo
	set 1,d		;a9a3
	push de			;a9a5
	ld hl,0be10h		;a9a6   ; ruido del bote
	call pone_en_la_tercera		;a9a9   ; el sonido HL, en la tercera voz
	pop de			;a9ac
avanza_la_bola:		; Tres maneras de avanzar, segun la bola
	ld a,(ix+002h)		;a9ad   ; el sprite: columna
	bit 1,e		;a9b0
	jr z,L_A9D6		;a9b2
	add a,002h		;a9b4
	bit 4,d		;a9b6
	jr z,L_A9C2		;a9b8
	bit 5,d		;a9ba
	jr z,L_A9C4		;a9bc
	add a,004h		;a9be
	jr L_A9C4		;a9c0
L_A9C2:
	add a,002h		;a9c2
L_A9C4:
	bit 7,(ix+004h)		;a9c4   ; el sprite: color, y el bit de correrlo
	jr z,y_sube_o_baja		;a9c8
	bit 5,a		;a9ca
	jr z,y_sube_o_baja		;a9cc
	res 5,a		;a9ce
	res 7,(ix+004h)		;a9d0   ; el sprite: color, y el bit de correrlo
	jr y_sube_o_baja		;a9d4
L_A9D6:
	sub 002h		;a9d6
	bit 4,d		;a9d8
	jr z,L_A9E4		;a9da
	bit 5,d		;a9dc
	jr z,L_A9E6		;a9de
	sub 004h		;a9e0   ; la bola rapida
	jr L_A9E6		;a9e2
L_A9E4:
	sub 002h		;a9e4
L_A9E6:
	bit 7,(ix+004h)		;a9e6   ; el sprite: color, y el bit de correrlo
	jr nz,y_sube_o_baja		;a9ea
	cp 002h		;a9ec
	jr z,L_A9F3		;a9ee
	and a			;a9f0
	jr nz,y_sube_o_baja		;a9f1
L_A9F3:
	set 5,a		;a9f3
	set 7,(ix+004h)		;a9f5   ; el sprite: color, y el bit de correrlo
y_sube_o_baja:
	ld (ix+002h),a		;a9f9   ; el sprite: columna
	ld a,(ix+001h)		;a9fc   ; el sprite: linea
	bit 0,e		;a9ff
	jr z,L_AA07		;aa01
	add a,004h		;aa03
	jr L_AA09		;aa05
L_AA07:
	sub 004h		;aa07
L_AA09:
	ld (ix+001h),a		;aa09   ; el sprite: linea
	ld a,d			;aa0c
	and 00fh		;aa0d   ; lo que dura aplastada
	jr z,L_AA14		;aa0f
	dec d			;aa11
	jr L_AA18		;aa12
L_AA14:
	ld (ix+003h),078h		;aa14   ; el sprite: dibujo
L_AA18:
	ld (ix+005h),d		;aa18   ; el sprite: que dibujo toca
	ld (ix+006h),e		;aa1b   ; el sprite: hacia donde va; de 10h en adelante, herido
	jr L_AA2E		;aa1e
se_va_la_bola:
	ld (ix+000h),001h		;aa20   ; el sprite: 1, escondido
	res 7,(ix+004h)		;aa24   ; el sprite: color, y el bit de correrlo
	pop hl			;aa28
	inc hl			;aa29
	ld a,(hl)			;aa2a
	dec hl			;aa2b
	ld (hl),a			;aa2c
	push hl			;aa2d
L_AA2E:
	jp L_A8D7		;aa2e
da_a_las_bolas:		; el golpe contra las bolas
	ld a,(0e19ah)		;aa31   ; que enemigos hay: un bit por clase
	bit 3,a		;aa34
	ret z			;aa36
	ld a,(0e24ah)		;aa37   ; cuantas bolas
	and 00fh		;aa3a
	ld b,a			;aa3c
	ld a,(0e234h)		;aa3d   ; lo alta que es la bola ahora
	ld h,a			;aa40
	ld l,004h		;aa41
	ld a,051h		;aa43
	ld d,002h		;aa45
	call da_a_una_clase		;aa47   ; el golpe contra los B enemigos desde el numero A
	ret			;aa4a

; ----------------------------------------------------------------------
; DATOS registros_del_video: Los registros 2 al 7
;   0xaa4b..0xaa51  (6 bytes)
DATA_registros_del_video:
	defb 006h,0ffh,003h,038h,007h,003h	; aa4b

; ----------------------------------------------------------------------
; DATOS jugador_anda_1: Lo primero, cuantos trozos de ocho bytes; AAh, uno
;   vacio
;   0xaa51..0xaaa4  (83 bytes)
DATA_jugador_anda_1:
	defb 00ch,000h,000h,000h,000h,001h,003h,003h,000h,001h,003h,003h,007h,007h,003h,003h	; aa51  ................
	defb 001h,000h,000h,000h,0c0h,0e0h,0c0h,0c0h,000h,000h,080h,0a0h,030h,03ch,09ch,080h	; aa61  ............0<..
	defb 000h,0aah,000h,007h,00fh,00eh,004h,000h,000h,003h,0aah,000h,0c0h,0f0h,000h,000h	; aa71  ................
	defb 000h,000h,080h,006h,006h,006h,006h,006h,007h,007h,003h,003h,007h,007h,00fh,00eh	; aa81  ................
	defb 01ch,00ch,00eh,0c0h,040h,040h,0c0h,0c0h,0c0h,0e0h,0f0h,0f8h,0b8h,018h,018h,01ch	; aa91  ....@@..........
	defb 01eh,000h,000h	; aaa1

; ----------------------------------------------------------------------
; DATOS jugador_anda_2: Tres sprites
;   0xaaa4..0xaaf7  (83 bytes)
DATA_jugador_anda_2:
	defb 00ch,000h,000h,000h,000h,001h,003h,003h,000h,000h,008h,008h,018h,018h,008h,000h	; aaa4  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0c0h,0c0h,000h,0c0h,0c0h,0d8h,0f8h,070h,000h,000h	; aab4  .............p..
	defb 000h,0aah,000h,007h,00fh,00eh,004h,000h,000h,003h,0aah,000h,0c0h,0f0h,000h,000h	; aac4  ................
	defb 000h,000h,080h,007h,007h,007h,007h,003h,007h,007h,007h,003h,003h,007h,01fh,01eh	; aad4  ................
	defb 018h,010h,000h,000h,020h,020h,000h,0c0h,0c0h,0e0h,0f0h,0f8h,0b8h,0b8h,098h,018h	; aae4  ....  ..........
	defb 018h,01ch,01eh	; aaf4

; ----------------------------------------------------------------------
; DATOS jugador_de_pie: Tres sprites
;   0xaaf7..0xab4a  (83 bytes)
DATA_jugador_de_pie:
	defb 00ch,000h,000h,000h,000h,001h,003h,003h,000h,001h,001h,001h,001h,001h,000h,000h	; aaf7  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0c0h,0c0h,000h,080h,080h,080h,080h,0c0h,0e0h,060h	; ab07  ...............`
	defb 000h,0aah,000h,007h,00fh,00eh,004h,000h,000h,003h,0aah,000h,0c0h,0f0h,000h,000h	; ab17  ................
	defb 000h,000h,080h,006h,006h,006h,006h,006h,007h,007h,003h,003h,001h,001h,003h,003h	; ab27  ................
	defb 003h,001h,001h,040h,060h,060h,040h,040h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,080h	; ab37  ...@``@@........
	defb 080h,0c0h,0e0h	; ab47

; ----------------------------------------------------------------------
; DATOS jugador_trepa_1: Tres sprites
;   0xab4a..0xab96  (76 bytes)
DATA_jugador_trepa_1:
	defb 00ch,000h,000h,001h,003h,007h,007h,000h,001h,003h,001h,000h,000h,000h,000h,000h	; ab4a  ................
	defb 000h,000h,018h,0b8h,0d8h,098h,098h,038h,0f8h,0f0h,0c0h,000h,000h,000h,000h,000h	; ab5a  .......8........
	defb 000h,0aah,007h,00fh,00eh,004h,000h,000h,007h,00eh,0aah,080h,0c0h,000h,000h,000h	; ab6a  ................
	defb 000h,000h,000h,00ch,00eh,00fh,007h,00fh,00fh,007h,001h,0aah,000h,000h,080h,080h	; ab7a  ................
	defb 000h,0c0h,0f0h,0f8h,038h,070h,070h,0e0h,0f0h,078h,000h,000h	; ab8a  ....8pp..x..

; ----------------------------------------------------------------------
; DATOS jugador_trepa_2: Tres sprites
;   0xab96..0xabe2  (76 bytes)
DATA_jugador_trepa_2:
	defb 00ch,000h,000h,001h,003h,007h,001h,003h,007h,003h,001h,000h,000h,000h,000h,000h	; ab96  ................
	defb 000h,000h,000h,080h,0c0h,080h,080h,018h,0b8h,0f8h,0f0h,0e0h,000h,000h,000h,000h	; aba6  ................
	defb 000h,0aah,007h,00fh,00eh,004h,000h,006h,00ch,008h,0aah,080h,0e0h,000h,000h,000h	; abb6  ................
	defb 000h,000h,000h,00ch,00eh,007h,00fh,00fh,007h,000h,001h,0aah,000h,000h,010h,0f8h	; abc6  ................
	defb 0f8h,070h,0f0h,0e0h,0f0h,038h,000h,000h,000h,000h,000h,000h	; abd6  .p...8......

; ----------------------------------------------------------------------
; DATOS jugador_en_el_cable: Tres sprites
;   0xabe2..0xac2e  (76 bytes)
DATA_jugador_en_el_cable:
	defb 00ch,000h,000h,019h,03dh,079h,07bh,047h,03fh,03eh,018h,000h,000h,000h,000h,000h	; abe2  ....=y{G?>......
	defb 000h,000h,000h,080h,080h,0c0h,0e0h,0a0h,060h,0c0h,080h,000h,000h,000h,000h,000h	; abf2  ........`.......
	defb 000h,078h,0feh,0e0h,040h,000h,000h,078h,0c0h,040h,067h,03fh,01fh,007h,007h,003h	; ac02  .x..@..x.@g?....
	defb 000h,0aah,0aah,000h,000h,080h,0e0h,0f0h,0f0h,0f8h,07ch,01fh,00fh,002h,000h,000h	; ac12  ..........|.....
	defb 000h,000h,000h,0aah,080h,000h,000h,000h,000h,000h,000h,000h	; ac22  ............

; ----------------------------------------------------------------------
; DATOS jugador_da_una_patada: Tres sprites
;   0xac2e..0xac7a  (76 bytes)
DATA_jugador_da_una_patada:
	defb 00ch,000h,000h,000h,018h,03ch,078h,040h,011h,031h,03bh,01fh,00fh,006h,000h,000h	; ac2e  .....<x@.1;.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,000h,000h,000h,000h,000h	; ac3e  ................
	defb 000h,0aah,000h,078h,0feh,0e0h,040h,000h,038h,06ch,0aah,000h,000h,000h,000h,000h	; ac4e  ...x..@.8l......
	defb 000h,000h,001h,04eh,046h,020h,010h,009h,01fh,01fh,01eh,00eh,00eh,00ch,01ch,01ch	; ac5e  ...NF ..........
	defb 018h,01ch,01eh,003h,007h,03fh,0fch,0f0h,080h,000h,000h,0aah	; ac6e  .....?......

; ----------------------------------------------------------------------
; DATOS jugador_con_la_espada: Cuatro sprites: el cuarto es la espada
;   0xac7a..0xacc3  (73 bytes)
DATA_jugador_con_la_espada:
	defb 010h,00ch,01eh,03ch,00ch,000h,01fh,03fh,01fh,0aah,000h,000h,000h,000h,000h,0e0h	; ac7a  ...<...?........
	defb 0e0h,000h,0aah,0aah,0aah,0aah,000h,000h,03ch,07fh,070h,020h,000h,030h,0aah,000h	; ac8a  ........<.p .0..
	defb 000h,000h,003h,007h,00fh,00eh,007h,078h,0e4h,0e0h,0fch,078h,0f8h,0f0h,0feh,07fh	; ac9a  .......x...x....
	defb 07bh,0fah,0f6h,0eeh,08ch,01eh,00fh,010h,01fh,010h,000h,000h,000h,000h,000h,0aah	; acaa  {...............
	defb 000h,0fch,000h,000h,000h,000h,000h,000h,0aah	; acba  .........

; ----------------------------------------------------------------------
; DATOS jugador_con_la_espada_abajo: Cuatro sprites
;   0xacc3..0xad1a  (87 bytes)
DATA_jugador_con_la_espada_abajo:
	defb 010h,00ch,01eh,03ch,00ch,000h,018h,01ch,01ch,00eh,00eh,007h,003h,000h,000h,000h	; acc3  ...<............
	defb 000h,0aah,000h,000h,080h,0c0h,0c0h,000h,000h,000h,0aah,0aah,0aah,000h,000h,03ch	; acd3  ...............<
	defb 07fh,070h,020h,000h,030h,0aah,000h,000h,000h,003h,007h,00fh,00eh,007h,078h,0e4h	; ace3  .p .0.........x.
	defb 0e0h,0fch,078h,0f8h,0f0h,0feh,07fh,07bh,0fah,0f6h,0eeh,08ch,01eh,00fh,000h,000h	; acf3  ..x....{........
	defb 000h,000h,000h,000h,000h,018h,020h,050h,048h,004h,002h,001h,000h,000h,0aah,000h	; ad03  ...... PH.......
	defb 000h,000h,000h,000h,000h,080h,040h	; ad13

; ----------------------------------------------------------------------
; DATOS jugador_cae_1: Tres sprites
;   0xad1a..0xad58  (62 bytes)
DATA_jugador_cae_1:
	defb 00ch,000h,000h,018h,03ch,078h,038h,000h,000h,018h,038h,038h,070h,078h,07ch,01fh	; ad1a  ....<x8...88px|.
	defb 007h,0aah,000h,000h,000h,000h,000h,000h,000h,080h,0aah,078h,0feh,0e0h,040h,000h	; ad2a  ...........x..@.
	defb 040h,078h,0fch,0aah,000h,000h,000h,000h,000h,000h,070h,0f8h,0e5h,0c7h,04fh,00fh	; ad3a  @x........p...O.
	defb 007h,000h,000h,000h,0aah,0fdh,0dfh,0cfh,082h,000h,000h,000h,000h,0aah	; ad4a  ..............

; ----------------------------------------------------------------------
; DATOS jugador_cae_2: Tres sprites
;   0xad58..0xad9d  (69 bytes)
DATA_jugador_cae_2:
	defb 00ch,000h,000h,018h,03ch,078h,018h,000h,030h,038h,03dh,01fh,007h,000h,000h,000h	; ad58  ....<x..08=.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,060h,0e0h,0c0h,080h,000h,000h,000h,000h	; ad68  ........`.......
	defb 000h,0aah,078h,0feh,0e0h,040h,000h,060h,0f8h,0edh,0aah,000h,000h,000h,000h,000h	; ad78  ..x..@.`........
	defb 060h,0f0h,090h,047h,042h,020h,018h,007h,000h,000h,000h,0aah,018h,038h,038h,09ch	; ad88  `..GB .......88.
	defb 01eh,00fh,000h,000h,0aah	; ad98

; ----------------------------------------------------------------------
; DATOS sprites_de_los_enemigos: 132 trozos de ocho bytes; AAh, uno vacio. Los
;   que miran al otro lado se sacan girando estos
;   0xad9d..0xb12b  (910 bytes)
DATA_sprites_de_los_enemigos:
	defb 084h,0aah,00fh,03fh,07fh,0ffh,0ffh,0fdh,0e0h,0cch,0aah,0e0h,0e0h,0f8h,0efh,0feh	; ad9d  ...?............
	defb 0d8h,0c0h,060h,0aah,00fh,03fh,07fh,0ffh,0ffh,030h,09ch,0ceh,0aah,0e0h,0f8h,0cfh	; adad  ..`..?...0......
	defb 0feh,0fch,0e0h,070h,038h,000h,000h,000h,000h,000h,000h,001h,007h,01fh,03fh,07fh	; adbd  ...p8.........?.
	defb 07fh,07eh,07dh,03bh,019h,003h,006h,00eh,01ch,0fch,0dch,0f8h,0f8h,0f0h,0eeh,0e6h	; adcd  .~};............
	defb 0f0h,038h,008h,080h,080h,000h,03fh,07fh,007h,00fh,00fh,01fh,01fh,01fh,01eh,01ch	; addd  .8....?.........
	defb 01ch,018h,01eh,033h,020h,078h,0feh,0d6h,0c7h,0feh,0fch,0f8h,0d8h,098h,010h,000h	; aded  ...3 x..........
	defb 000h,000h,000h,000h,000h,000h,003h,001h,000h,000h,003h,00fh,01fh,03fh,03fh,07fh	; adfd  .............??.
	defb 07fh,078h,0f0h,0dch,084h,000h,000h,0c0h,0c0h,0e0h,0f0h,0fch,0d6h,0c7h,0ffh,0feh	; ae0d  .x..............
	defb 0b8h,030h,060h,000h,000h,000h,000h,000h,000h,010h,010h,030h,0f8h,03fh,01fh,00fh	; ae1d  .0`........0.?..
	defb 00fh,007h,001h,000h,000h,000h,000h,000h,000h,080h,0c2h,067h,03fh,0fch,0f9h,0ffh	; ae2d  ...........g?...
	defb 0feh,0feh,0ech,018h,010h,000h,000h,000h,000h,080h,081h,0c3h,067h,006h,00eh,00ch	; ae3d  ............g...
	defb 03ch,018h,000h,000h,000h,000h,000h,000h,000h,000h,081h,0c3h,065h,007h,00eh,01ch	; ae4d  <...........e...
	defb 038h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh,01fh,01ch,038h,070h	; ae5d  8.............8p
	defb 0e1h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,00fh,01ch,038h,0f0h	; ae6d  ..............8.
	defb 0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,00ch,01eh,03ah,070h,0c0h,081h	; ae7d  ............:p..
	defb 083h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,070h,0e0h,0c0h	; ae8d  ............<p..
	defb 085h,006h,004h,000h,000h,000h,080h,080h,001h,003h,067h,03fh,01eh,00ch,000h,000h	; ae9d  ..........g?....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,0c1h,063h,025h,007h,00eh,03ch,018h	; aead  ..........c%..<.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00eh,01fh,079h,030h,001h,0aah,000h,000h	; aebd  ..........y0....
	defb 000h,000h,000h,08ch,01eh,03bh,0f1h,060h,000h,000h,000h,000h,000h,000h,000h,000h	; aecd  .....;.`........
	defb 00ch,01eh,03bh,061h,040h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aedd  ..;a@...........
	defb 000h,000h,000h,030h,078h,0ceh,0c0h,000h,005h,006h,004h,000h,000h,000h,000h,00ch	; aeed  ...0x...........
	defb 03eh,07fh,01fh,007h,03fh,0ffh,07fh,03fh,00fh,000h,000h,000h,000h,000h,000h,000h	; aefd  >...?..?........
	defb 000h,000h,080h,080h,0b8h,0ech,0ffh,0f8h,0c0h,000h,000h,000h,000h,000h,000h,000h	; af0d  ................
	defb 000h,000h,000h,006h,00fh,0ffh,06fh,030h,01fh,000h,000h,000h,000h,000h,000h,000h	; af1d  ......o0........
	defb 000h,000h,000h,000h,0b8h,0ech,0ffh,0d8h,080h,000h,000h,000h,000h,000h,000h,000h	; af2d  ................
	defb 000h,000h,000h,007h,01fh,03fh,0ffh,03fh,00fh,01fh,03fh,07ch,000h,000h,000h,000h	; af3d  .....?.?..?|....
	defb 000h,000h,000h,000h,0b8h,0ech,0ffh,0b8h,0c0h,080h,000h,000h,000h,000h,0aah,0aah	; af4d  ................
	defb 008h,01fh,03fh,06eh,0cch,080h,000h,000h,0aah,0aah,0aah,030h,018h,00ch,006h,01fh	; af5d  ..?n.......0....
	defb 01eh,00eh,006h,0aah,0aah,0aah,001h,033h,076h,0fch,0f8h,010h,000h,000h,0aah,0aah	; af6d  .......3v.......
	defb 0aah,060h,070h,078h,0fch,060h,030h,018h,00ch,0aah,000h,001h,000h,000h,018h,038h	; af7d  .`px.`0........8
	defb 034h,01fh,00fh,003h,000h,008h,018h,03ch,01ah,00fh,000h,0e0h,070h,038h,018h,010h	; af8d  4......<....p8..
	defb 000h,000h,0e0h,0f8h,038h,010h,000h,000h,000h,000h,000h,000h,008h,01ch,01fh,00fh	; af9d  ....8...........
	defb 001h,000h,001h,008h,018h,01ch,00fh,007h,001h,000h,000h,010h,000h,000h,080h,0e0h	; afad  ................
	defb 0f0h,078h,018h,010h,000h,000h,000h,0e0h,0d0h,078h,000h,000h,000h,008h,01fh,00fh	; afbd  .x.......x......
	defb 000h,000h,008h,018h,01ch,00fh,007h,001h,000h,000h,000h,000h,000h,000h,0c0h,0f0h	; afcd  ................
	defb 0f8h,018h,010h,000h,000h,080h,0f0h,0f8h,038h,010h,00eh,01dh,03fh,018h,008h,000h	; afdd  ........8...?...
	defb 003h,00fh,01fh,03ch,038h,018h,000h,000h,000h,000h,000h,000h,080h,000h,010h,038h	; afed  ...<8..........8
	defb 0f8h,0f0h,000h,000h,010h,018h,038h,070h,0e0h,000h,000h,001h,007h,00fh,01ch,018h	; affd  ......8p........
	defb 008h,000h,000h,001h,00fh,01fh,01ch,008h,000h,000h,030h,0e4h,0fch,000h,000h,000h	; b00d  ..........0.....
	defb 010h,038h,078h,0f0h,0e0h,080h,000h,000h,010h,000h,000h,000h,001h,007h,00fh,01ch	; b01d  .8x.............
	defb 018h,008h,000h,000h,00fh,018h,008h,000h,000h,000h,010h,038h,0f8h,0f0h,080h,000h	; b02d  ...........8....
	defb 000h,010h,038h,0f8h,0f0h,0c0h,000h,000h,000h,000h,0aah,00fh,03fh,07dh,0fdh,0ffh	; b03d  ..8.........?}..
	defb 0ffh,07fh,01fh,0aah,0f0h,0fch,0beh,0bfh,0ffh,0ffh,0feh,0f8h,000h,003h,007h,00fh	; b04d  ................
	defb 00fh,01dh,01dh,01dh,01fh,01fh,01fh,01fh,00fh,00fh,003h,000h,000h,0c0h,0e0h,0f0h	; b05d  ................
	defb 0f0h,0b8h,0b8h,0b8h,0f8h,0f8h,0f8h,0f8h,0f0h,0f0h,0c0h,000h,01fh,07fh,0fdh,0fdh	; b06d  ................
	defb 0ffh,07fh,03fh,00fh,0aah,0f8h,0feh,0bfh,0bfh,0ffh,0feh,0fch,0f0h,0aah,007h,018h	; b07d  ..?.............
	defb 020h,040h,080h,080h,080h,080h,080h,080h,080h,040h,040h,020h,018h,007h,0e0h,018h	; b08d   @.......@@ ....
	defb 004h,002h,002h,001h,001h,001h,001h,001h,001h,002h,002h,004h,018h,0e0h,006h,010h	; b09d  ................
	defb 000h,040h,000h,080h,080h,000h,000h,080h,080h,000h,040h,000h,010h,000h,060h,008h	; b0ad  .@........@...`.
	defb 000h,002h,000h,001h,001h,000h,000h,001h,001h,000h,002h,000h,008h,060h,000h,000h	; b0bd  .............`..
	defb 000h,003h,004h,008h,010h,010h,010h,010h,008h,004h,003h,000h,000h,000h,000h,000h	; b0cd  ................
	defb 000h,0c0h,020h,010h,080h,080h,080h,080h,010h,020h,0c0h,000h,000h,000h,000h,000h	; b0dd  .. ...... ......
	defb 000h,000h,002h,000h,009h,004h,002h,008h,001h,002h,000h,000h,000h,000h,000h,000h	; b0ed  ................
	defb 000h,000h,040h,080h,010h,040h,020h,090h,000h,040h,000h,000h,000h,000h,000h,000h	; b0fd  ..@..@ ..@......
	defb 000h,000h,001h,005h,007h,00bh,007h,005h,001h,000h,000h,000h,000h,000h,000h,000h	; b10d  ................
	defb 000h,000h,000h,040h,0c0h,0a0h,0c0h,040h,000h,000h,000h,000h,000h,000h	; b11d  ...@...@......

; ----------------------------------------------------------------------
; DATOS fin_de_los_sprites: La linea D0h: el chip no pinta mas
;   0xb12b..0xb130  (5 bytes)
DATA_fin_de_los_sprites:
	defb 0d0h,0d0h,0d0h,0d0h,0d0h	; b12b

; ----------------------------------------------------------------------
; DATOS lista_de_sprites: Treinta y uno: numero, linea, columna, dibujo, color
;   y dos cuentas
;   0xb130..0xb229  (249 bytes)
DATA_lista_de_sprites:
	defb 01fh,001h,000h,098h,018h,000h,009h,001h,000h,002h,000h,090h,018h,004h,00ch,000h	; b130  ................
	defb 000h,003h,000h,0a0h,018h,008h,00ch,000h,000h,004h,001h,000h,000h,00ch,00fh,000h	; b140  ................
	defb 000h,011h,001h,000h,000h,010h,00bh,001h,000h,012h,001h,000h,000h,010h,00bh,001h	; b150  ................
	defb 000h,013h,001h,000h,000h,010h,00bh,001h,000h,014h,001h,000h,000h,010h,00bh,001h	; b160  ................
	defb 000h,015h,001h,000h,000h,010h,00bh,001h,000h,016h,001h,000h,000h,010h,00bh,001h	; b170  ................
	defb 000h,021h,001h,0bch,060h,0b0h,00fh,001h,001h,022h,001h,0bch,090h,020h,00fh,001h	; b180  .!..`...."... ..
	defb 000h,023h,001h,0bch,010h,020h,00fh,001h,000h,031h,001h,000h,000h,0d0h,00fh,021h	; b190  .#... ...1.....!
	defb 001h,032h,001h,000h,000h,044h,00fh,023h,000h,033h,001h,000h,000h,0d0h,00fh,021h	; b1a0  .2...D.#.3.....!
	defb 001h,034h,001h,000h,000h,044h,00fh,023h,000h,041h,001h,040h,04ch,06ch,007h,002h	; b1b0  .4...D.#.A.@Ll..
	defb 002h,042h,001h,040h,07ch,06ch,007h,002h,002h,043h,001h,0a8h,0e8h,0b8h,007h,001h	; b1c0  .B.@|l...C......
	defb 000h,051h,001h,000h,000h,000h,009h,000h,000h,052h,001h,000h,000h,000h,009h,020h	; b1d0  .Q.......R..... 
	defb 000h,061h,001h,000h,000h,090h,003h,000h,001h,062h,001h,000h,000h,090h,003h,000h	; b1e0  .a.......b......
	defb 001h,063h,001h,000h,000h,090h,003h,000h,002h,071h,001h,000h,000h,000h,00bh,000h	; b1f0  .c.......q......
	defb 000h,072h,001h,000h,000h,000h,00bh,000h,000h,081h,001h,000h,000h,000h,000h,000h	; b200  .r..............
	defb 001h,082h,001h,000h,000h,000h,000h,000h,001h,083h,001h,000h,000h,000h,000h,000h	; b210  ................
	defb 001h,084h,001h,000h,000h,000h,000h,000h,001h	; b220  .........

; ----------------------------------------------------------------------
; DATOS cajas_de_los_choques: Por cada clase: cuantos, y las medidas de pie y
;   de lado
;   0xb229..0xb254  (43 bytes)
DATA_cajas_de_los_choques:
	defb 006h,006h,0f8h,007h,0fch,003h,0f8h,005h,003h,0f0h,009h,0f8h,005h,0f8h,003h,004h	; b229  ................
	defb 0f0h,009h,0f8h,005h,0f8h,005h,003h,0f0h,009h,0f8h,005h,0f8h,005h,002h,0f0h,009h	; b239  ................
	defb 0f8h,005h,0f8h,005h,003h,0f4h,007h,0f8h,005h,0fch,003h	; b249  ...........

; ----------------------------------------------------------------------
; DATOS cuentas_del_principio: Lo que tardan en salir los enemigos
;   0xb254..0xb276  (34 bytes)
DATA_cuentas_del_principio:
	defb 021h,004h,001h,040h,040h,088h,050h,050h,0aah,060h,060h,0cch,070h,070h,0eeh,002h	; b254  !..@@.PP.``.pp..
	defb 001h,080h,080h,0a0h,0a0h,00ah,080h,080h,000h,000h,000h,018h,080h,080h,000h,000h	; b264  ................
	defb 000h,018h	; b274

; ----------------------------------------------------------------------
; DATOS enemigos_del_principio: Cuantos de cada clase en la primera pantalla
;   0xb276..0xb27c  (6 bytes)
DATA_enemigos_del_principio:
	defb 003h,001h,000h,000h,000h,000h	; b276

; ----------------------------------------------------------------------
; DATOS enemigos_por_pantalla: 25 parejas: que clases salen y de cuales hay
;   uno mas
;   0xb27c..0xb2ae  (50 bytes)
DATA_enemigos_por_pantalla:
	defb 001h,001h,003h,002h,007h,004h,007h,001h,007h,002h,007h,005h,00fh,00ah,00fh,004h	; b27c  ................
	defb 00fh,008h,01bh,010h,01dh,000h,017h,000h,017h,010h,02dh,020h,02bh,000h,033h,000h	; b28c  ..........- +.3.
	defb 037h,010h,01dh,000h,01fh,000h,039h,020h,02fh,000h,037h,000h,03bh,000h,03dh,000h	; b29c  7.....9 /.7.;.=.
	defb 03fh,000h	; b2ac

; ----------------------------------------------------------------------
; DATOS prisas: Cada cuanto anda cada uno: en la primera vuelta y en la
;   segunda
;   0xb2ae..0xb2bc  (14 bytes)
DATA_prisas:
	defb 020h,01ch,00ah,008h,00ah,008h,005h,004h,010h,00dh,00ah,008h,006h,004h	; b2ae   .............

; ----------------------------------------------------------------------
; DATOS pasos_de_las_chispas: Dieciseis parejas: lo que se mueven en cada
;   direccion
;   0xb2bc..0xb2dc  (32 bytes)
DATA_pasos_de_las_chispas:
	defb 004h,000h,008h,0fch,004h,0fch,004h,0f8h,000h,0fch,0fch,0f8h,0fch,0fch,0f8h,0fch	; b2bc  ................
	defb 000h,004h,004h,008h,004h,004h,008h,004h,0fch,000h,0f8h,004h,0fch,004h,0fch,008h	; b2cc  ................

; ----------------------------------------------------------------------
; DATOS puntos_de_cada_enemigo: Cinco parejas: en que cifra y cuanto se suma
;   0xb2dc..0xb2e6  (10 bytes)
DATA_puntos_de_cada_enemigo:
	defb 003h,006h,004h,001h,003h,008h,004h,002h,004h,001h	; b2dc  ..........

; ----------------------------------------------------------------------
; DATOS agua: Cuatro caracteres
;   0xb2e6..0xb2ea  (4 bytes)
DATA_agua:
	defb 06ch,06eh,06dh,06fh	; b2e6

; ----------------------------------------------------------------------
; DATOS sitios_del_menu: Por donde se puede mover la bola en cada uno
;   0xb2ea..0xb2ee  (4 bytes)
DATA_sitios_del_menu:
	defb 006h,00ch,003h,009h	; b2ea

; ----------------------------------------------------------------------
; DATOS sitios_de_las_vidas: Donde se pinta cada cabeza
;   0xb2ee..0xb2f8  (10 bytes)
DATA_sitios_de_las_vidas:
	defb 000h,002h,03eh,044h,07ch,086h,0bah,0beh,0c3h,0c8h	; b2ee  ..>D|.....

; ----------------------------------------------------------------------
; DATOS texto_player_ready: Cuantos textos, donde, cuanto miden y las letras;
;   5Dh, un espacio
;   0xb2f8..0xb30b  (19 bytes)
DATA_texto_player_ready:
	defb 001h,049h,059h,00fh,050h,04ch,041h,059h,045h,052h,05dh,05dh,05dh,052h,045h,041h	; b2f8  .IY.PLAYER]]]REA
	defb 044h,059h,05dh	; b308

; ----------------------------------------------------------------------
; DATOS texto_game_over: Lo mismo
;   0xb30b..0xb31a  (15 bytes)
DATA_texto_game_over:
	defb 001h,06ah,059h,00bh,05dh,047h,041h,04dh,045h,05dh,04fh,056h,045h,052h,05dh	; b30b  .jY.]GAME]OVER]

; ----------------------------------------------------------------------
; DATOS texto_good_luck: Al empezar la pantalla de premio
;   0xb31a..0xb32a  (16 bytes)
DATA_texto_good_luck:
	defb 001h,06bh,019h,00ch,047h,04fh,04fh,044h,05dh,04ch,055h,043h,04bh,05dh,05bh,05bh	; b31a  .k..GOOD]LUCK][[

; ----------------------------------------------------------------------
; DATOS texto_x_900: "X 900 POINTS"
;   0xb32a..0xb33a  (16 bytes)
DATA_texto_x_900:
	defb 001h,0f1h,018h,00ch,058h,05dh,039h,030h,030h,05dh,050h,04fh,049h,04eh,054h,053h	; b32a  ....X]900]POINTS

; ----------------------------------------------------------------------
; DATOS texto_perfect: "PERFECT" y "50000 POINTS"
;   0xb33a..0xb357  (29 bytes)
DATA_texto_perfect:
	defb 002h,0ebh,019h,00ah,050h,045h,052h,046h,045h,043h,054h,05dh,05bh,05bh,04ah,01ah	; b33a  ....PERFECT][[J.
	defb 00ch,035h,030h,030h,030h,030h,05dh,050h,04fh,049h,04eh,054h,053h	; b34a  .50000]POINTS

; ----------------------------------------------------------------------
; DATOS texto_no_bonus: "NO BONUS"
;   0xb357..0xb363  (12 bytes)
DATA_texto_no_bonus:
	defb 001h,06ch,01ah,008h,04eh,04fh,05dh,042h,04fh,04eh,055h,053h	; b357  .l..NO]BONUS

; ----------------------------------------------------------------------
; DATOS textos_de_la_portada: "ASCII COPORATION PRESENTS MASS TAEL LTD
;   ACTMAN": falta una R
;   0xb363..0xb39c  (57 bytes)
DATA_textos_de_la_portada:
	defb 004h,008h,058h,010h,041h,053h,043h,049h,049h,05dh,043h,04fh,050h,04fh,052h,041h	; b363  ..X.ASCII]COPORA
	defb 054h,049h,04fh,04eh,04ch,058h,008h,050h,052h,045h,053h,045h,04eh,054h,053h,089h	; b373  TIONLX.PRESENTS.
	defb 058h,00eh,04dh,041h,053h,053h,05dh,054h,041h,045h,04ch,05dh,04ch,054h,044h,087h	; b383  X.MASS]TAEL]LTD.
	defb 04ch,059h,006h,041h,043h,054h,04dh,041h,04eh	; b393  LY.ACTMAN

; ----------------------------------------------------------------------
; DATOS textos_del_menu: Los jugadores y los niveles
;   0xb39c..0xb3d3  (55 bytes)
DATA_textos_del_menu:
	defb 004h,0a3h,059h,008h,049h,05dh,050h,04ch,041h,059h,045h,052h,0b3h,059h,00ah,049h	; b39c  ..Y.I]PLAYER.Y.I
	defb 049h,05dh,050h,04ch,041h,059h,045h,052h,053h,0eah,059h,00ch,04eh,04fh,052h,04dh	; b3ac  I]PLAYERS.Y.NORM
	defb 041h,04ch,05dh,04ch,045h,056h,045h,04ch,02ah,05ah,00ch,041h,052h,043h,041h,044h	; b3bc  AL]LEVEL*Z.ARCAD
	defb 045h,05dh,04ch,045h,056h,045h,04ch	; b3cc

; ----------------------------------------------------------------------
; DATOS textos_de_los_derechos: "(c) 1984 MASS TAEL LTD'S ALL RIGHTS RESERVED"
;   0xb3d3..0xb404  (49 bytes)
DATA_textos_de_los_derechos:
	defb 002h,0a5h,05ah,017h,088h,05dh,08eh,05dh,031h,039h,038h,034h,05dh,04dh,041h,053h	; b3d3  ..Z..].]1984]MAS
	defb 053h,05dh,054h,041h,045h,04ch,05dh,04ch,054h,044h,087h,0c7h,05ah,013h,041h,04ch	; b3e3  S]TAEL]LTD..Z.AL
	defb 04ch,05dh,052h,049h,047h,048h,054h,053h,05dh,052h,045h,053h,045h,052h,056h,045h	; b3f3  L]RIGHTS]RESERVE
	defb 044h	; b403

; ----------------------------------------------------------------------
; DATOS teclas_de_la_demostracion: Cada media cifra, una tecla; 8, el boton
;   0xb404..0xb45f  (91 bytes)
DATA_teclas_de_la_demostracion:
	defb 058h,033h,077h,077h,077h,033h,077h,033h,077h,033h,077h,033h,077h,033h,088h,033h	; b404  X3www3w3w3w3w3.3
	defb 033h,033h,033h,033h,033h,033h,033h,033h,033h,077h,077h,077h,077h,077h,077h,055h	; b414  333333333wwwwwwU
	defb 055h,055h,055h,055h,053h,011h,011h,011h,011h,033h,033h,011h,011h,011h,011h,011h	; b424  UUUUS....33.....
	defb 011h,011h,011h,011h,011h,011h,011h,077h,077h,077h,077h,077h,077h,077h,077h,033h	; b434  .......wwwwwwww3
	defb 033h,033h,033h,033h,033h,033h,033h,033h,033h,088h,033h,033h,033h,033h,033h,033h	; b444  333333333.333333
	defb 033h,033h,033h,033h,033h,033h,033h,033h,033h,033h,033h	; b454  33333333333

; ----------------------------------------------------------------------
; DATOS como_son_los_caracteres: Cuantas lineas iguales tiene cada caracter
;   0xb45f..0xb492  (51 bytes)
DATA_como_son_los_caracteres:
	defb 000h,010h,020h,030h,040h,05ah,060h,0a3h,0bah,0cdh,0d2h,0e5h,0fbh,00bh,02dh,03dh	; b45f  .. 0@Z`.......-=
	defb 043h,055h,061h,071h,08bh,0cah,0dah,01bh,0cah,0ddh,0cch,00dh,01ah,023h,03bh,045h	; b46f  CUaq.........#;E
	defb 052h,080h,090h,0c3h,0dbh,0e3h,0fbh,02dh,03dh,04dh,0f0h,000h,09bh,0a4h,097h,0c3h	; b47f  R......-=M......
	defb 0d3h,025h,011h	; b48f

; ----------------------------------------------------------------------
; DATOS cuantos_caracteres: Los del principio
;   0xb492..0xb493  (1 bytes)
DATA_cuantos_caracteres:
	defb 030h	; b492

; ----------------------------------------------------------------------
; DATOS caracteres: Los dibujos, sin las lineas repetidas
;   0xb493..0xb5a2  (271 bytes)
DATA_caracteres:
	defb 000h,000h,000h,000h,000h,000h,07ch,0ceh,0beh,0feh,07ch,05ch,0ffh,0ffh,0cch,077h	; b493  ......|...|\...w
	defb 0ffh,0ffh,000h,000h,07fh,03fh,01ch,00fh,007h,003h,000h,000h,0feh,0fch,0d8h,070h	; b4a3  .....?.........p
	defb 0e0h,0c0h,000h,000h,0a0h,02ch,007h,000h,000h,0c0h,038h,006h,001h,000h,000h,0c0h	; b4b3  .....,....8.....
	defb 028h,014h,003h,000h,000h,080h,070h,00ch,003h,000h,000h,080h,060h,01ch,002h,000h	; b4c3  (.....p.....`...
	defb 001h,001h,03fh,07fh,000h,000h,070h,0e0h,0c0h,0c0h,00fh,0f2h,000h,0afh,027h,000h	; b4d3  ..?...p.......'.
	defb 0fch,08ah,03fh,001h,001h,000h,0f0h,0c0h,0c0h,0e0h,070h,000h,0d8h,000h,0fch,000h	; b4e3  ..?.......p.....
	defb 000h,03fh,0ffh,07fh,00fh,000h,000h,07ch,07ch,0ffh,087h,087h,0c3h,01fh,000h,000h	; b4f3  .?.....||.......
	defb 001h,001h,000h,001h,003h,0ffh,0f8h,0f0h,0e0h,0f0h,0f0h,0f8h,0fch,000h,007h,008h	; b503  ................
	defb 010h,02fh,022h,000h,0e0h,010h,008h,0f4h,024h,01eh,01dh,009h,005h,002h,001h,000h	; b513  ./".....$.......
	defb 000h,05ch,0c8h,050h,0a0h,040h,080h,000h,000h,000h,000h,018h,01ch,01fh,013h,03fh	; b523  .\.P.@.........?
	defb 03fh,000h,08ch,08eh,0feh,0b6h,077h,003h,003h,003h,003h,007h,00fh,000h,086h,0ffh	; b533  ?.....w.........
	defb 0ffh,0fch,00ch,00ch,0feh,000h,000h,007h,003h,001h,001h,001h,003h,003h,000h,0e0h	; b543  ................
	defb 0c0h,080h,080h,080h,0c0h,0c0h,00fh,00fh,01bh,01dh,00eh,007h,002h,000h,0f0h,0f0h	; b553  ................
	defb 0d8h,0b8h,070h,0e0h,0c0h,000h,000h,014h,01eh,01eh,03fh,06dh,03fh,01eh,000h,028h	; b563  ..p.......?m?..(
	defb 078h,078h,0fch,0b6h,0fch,078h,00ch,006h,003h,007h,00dh,019h,013h,003h,030h,060h	; b573  xx...x........0`
	defb 0c0h,0e0h,030h,058h,048h,000h,000h,006h,002h,002h,03eh,007h,000h,00eh,0fch,005h	; b583  ..0XH.....>.....
	defb 006h,003h,001h,001h,006h,007h,000h,0f8h,0f0h,0e0h,0c0h,080h,060h,0e0h,000h	; b593  ............`..

; ----------------------------------------------------------------------
; DATOS caracteres_del_primer_tercio: Siete, solo para la parte de arriba
;   0xb5a2..0xb5db  (57 bytes)
DATA_caracteres_del_primer_tercio:
	defb 007h,000h,066h,066h,07eh,07eh,066h,066h,000h,000h,000h,000h,03fh,03fh,03fh,01fh	; b5a2  ..ff~~ff....???.
	defb 03fh,000h,000h,000h,0fch,0f8h,0f8h,0e0h,0e0h,000h,000h,000h,000h,0ffh,0ffh,000h	; b5b2  ?...............
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,03fh,07fh,07fh,07fh,00fh,000h,000h	; b5c2  .........?......
	defb 000h,0e0h,0f0h,0f8h,0f0h,0c0h,000h,000h,000h	; b5d2  .........

; ----------------------------------------------------------------------
; DATOS caracteres_del_segundo_tercio: Cinco, solo para el centro
;   0xb5db..0xb604  (41 bytes)
DATA_caracteres_del_segundo_tercio:
	defb 005h,018h,018h,018h,018h,018h,000h,018h,018h,000h,000h,03eh,03eh,0ffh,0e8h,0e8h	; b5db  ...........>>...
	defb 0c3h,000h,000h,000h,000h,0fch,0ffh,0feh,0f0h,0ffh,01fh,00fh,007h,00fh,00fh,01fh	; b5eb  ................
	defb 03fh,0f8h,000h,000h,080h,080h,000h,080h,0c0h	; b5fb  ?........

; ----------------------------------------------------------------------
; DATOS cuantos_mas: Los del segundo grupo
;   0xb604..0xb605  (1 bytes)
DATA_cuantos_mas:
	defb 044h	; b604

; ----------------------------------------------------------------------
; DATOS caracteres_segundos: Los dibujos, sin las lineas repetidas
;   0xb605..0xb7c7  (450 bytes)
DATA_caracteres_segundos:
	defb 000h,003h,014h,000h,003h,01ch,060h,080h,000h,005h,01ah,0e0h,000h,000h,001h,006h	; b605  ......`.........
	defb 038h,040h,000h,001h,00eh,030h,0c0h,000h,028h,080h,000h,07fh,03fh,01fh,01fh,00fh	; b615  8@...0..(...?...
	defb 00fh,000h,000h,0feh,0fch,0f8h,0f8h,0f0h,0f0h,000h,000h,0f0h,00fh,000h,000h,00fh	; b625  ................
	defb 00fh,01fh,01fh,03fh,07fh,000h,000h,0f0h,0f0h,0f8h,0f8h,0fch,0feh,000h,003h,01fh	; b635  ...?............
	defb 0ffh,000h,0f0h,0fch,0ffh,0ffh,000h,0c0h,0f0h,0ffh,000h,007h,03fh,0ffh,0ffh,0e1h	; b645  ............?...
	defb 0f1h,0f8h,0efh,0feh,0d8h,0c1h,061h,087h,08fh,01fh,0f7h,07fh,01bh,083h,086h,000h	; b655  ......a.........
	defb 0ffh,080h,000h,0ffh,000h,000h,0ffh,001h,00fh,03fh,07fh,0ffh,0ffh,0fdh,0e0h,0cch	; b665  .........?......
	defb 0e0h,0f0h,0f8h,0efh,0feh,0d8h,0c0h,060h,080h,083h,087h,08fh,08fh,083h,089h,08ch	; b675  .......`........
	defb 0feh,0ffh,0feh,0ffh,0ffh,09eh,0c7h,0e3h,001h,081h,0f1h,0e1h,0c1h,001h,001h,081h	; b685  ................
	defb 007h,00fh,01fh,0f7h,07fh,01bh,003h,006h,0f0h,0fch,0feh,0ffh,0ffh,0bfh,007h,033h	; b695  ...............3
	defb 080h,081h,08fh,087h,083h,080h,080h,081h,07fh,0ffh,07fh,0ffh,0ffh,079h,0e3h,0c7h	; b6a5  .............y..
	defb 001h,0c1h,0e1h,0f1h,0f1h,0c1h,091h,031h,080h,001h,000h,03ch,018h,018h,018h,018h	; b6b5  .......1...<....
	defb 03ch,000h,000h,07eh,024h,024h,024h,024h,07eh,000h,000h,000h,007h,00fh,01fh,01fh	; b6c5  <..~$$$$~.......
	defb 03fh,03fh,000h,000h,0f0h,0f8h,0fch,0feh,0ffh,0e0h,03fh,03fh,03eh,03eh,01eh,00ch	; b6d5  ??........??>>..
	defb 001h,001h,004h,07eh,0ffh,0feh,0f8h,0fch,0fch,0f0h,04eh,051h,090h,00eh,001h,011h	; b6e5  ...~......NQ....
	defb 00eh,000h,03ch,042h,099h,0a1h,0a5h,099h,042h,03ch,000h,005h,002h,005h,008h,010h	; b6f5  ..<B....B<......
	defb 020h,040h,080h,000h,000h,001h,00fh,00fh,007h,003h,000h,000h,000h,000h,080h,0c0h	; b705   @..............
	defb 060h,030h,010h,000h,000h,081h,0c3h,0e7h,0e7h,0c3h,081h,000h,03ch,042h,08dh,0a5h	; b715  `0..........<B..
	defb 08dh,0a1h,042h,03ch,004h,00ch,01bh,016h,01ch,00eh,00fh,007h,020h,030h,0d8h,068h	; b725  ..B<........ 0.h
	defb 0b8h,070h,0f0h,0e0h,003h,001h,007h,00fh,00fh,019h,038h,070h,0c0h,0b8h,0ech,0f4h	; b735  .p........8p....
	defb 0f0h,098h,01ch,00eh,010h,013h,016h,01dh,00eh,00fh,007h,001h,008h,0c8h,068h,038h	; b745  ..............h8
	defb 070h,0f0h,0e4h,08ch,003h,007h,007h,00fh,03dh,038h,000h,000h,0f8h,0e0h,0e0h,0f0h	; b755  p.......=8......
	defb 0bch,01ch,000h,000h,03ch,07eh,0e7h,0c3h,0c3h,0e7h,07eh,03ch,000h,001h,003h,007h	; b765  ....<~....~<....
	defb 00eh,01ch,03fh,038h,000h,080h,0c0h,0e0h,070h,038h,0fch,01ch,000h,007h,01fh,038h	; b775  ..?8....p8.....8
	defb 038h,038h,03ch,01fh,000h,0e0h,0f8h,01ch,000h,000h,07ch,0f8h,000h,03fh,03fh,003h	; b785  88<.......|..??.
	defb 000h,0fch,0fch,0c0h,000h,038h,03ch,03eh,03bh,039h,038h,038h,000h,01ch,03ch,07ch	; b795  .....8<>;988..<|
	defb 0dch,09ch,01ch,01ch,000h,001h,003h,007h,00eh,01ch,03fh,038h,000h,080h,0c0h,0e0h	; b7a5  ..........?8....
	defb 070h,038h,0fch,01ch,000h,038h,03ch,03fh,03bh,038h,000h,01ch,01ch,01ch,0dch,0fch	; b7b5  p8...8<?;8......
	defb 03ch,01ch	; b7c5

; ----------------------------------------------------------------------
; DATOS colores_de_los_caracteres: Parejas: cuantas veces y que color; FFh, el
;   final
;   0xb7c7..0xb8ac  (229 bytes)
DATA_colores_de_los_caracteres:
	defb 010h,000h,008h,001h,008h,007h,008h,0c9h,008h,081h,008h,061h,002h,0a1h,002h,051h	; b7c7  ...........a...Q
	defb 004h,061h,002h,0a1h,002h,051h,004h,061h,002h,0a1h,002h,051h,004h,061h,030h,0f1h	; b7d7  .a...Q.a...Q.a0.
	defb 006h,0b1h,001h,031h,001h,021h,006h,0d1h,001h,0fdh,001h,0d4h,006h,001h,001h,0feh	; b7e7  ...1.!..........
	defb 001h,0e4h,007h,0f1h,001h,0e4h,001h,0c1h,007h,0b1h,001h,0d7h,007h,0d1h,001h,047h	; b7f7  ...............G
	defb 007h,001h,008h,071h,008h,0f1h,004h,021h,003h,0f8h,001h,0f4h,003h,0f1h,006h,0f1h	; b807  ...q...!........
	defb 001h,041h,006h,021h,020h,0f4h,020h,034h,020h,0b4h,020h,094h,020h,034h,050h,0f1h	; b817  .A.! . 4 . . 4P.
	defb 008h,013h,004h,041h,002h,04bh,002h,041h,004h,041h,002h,04bh,002h,041h,010h,0b1h	; b827  ...A.K.A.A.K.A..
	defb 003h,041h,005h,0f1h,003h,041h,005h,0f1h,0d8h,0f1h,004h,021h,003h,0f8h,001h,0f4h	; b837  .A...A.....!....
	defb 008h,0f1h,001h,021h,001h,041h,006h,021h,003h,0f1h,005h,021h,030h,0f1h,002h,021h	; b847  ...!.A.!...!0..!
	defb 001h,0a1h,001h,021h,001h,0a1h,003h,021h,002h,021h,001h,0a1h,001h,021h,001h,0a1h	; b857  ...!...!.!...!..
	defb 003h,021h,010h,011h,003h,021h,001h,0a1h,001h,021h,001h,0a1h,002h,021h,003h,021h	; b867  .!...!...!...!.!
	defb 001h,0a1h,001h,021h,001h,0a1h,002h,021h,020h,051h,088h,0b1h,010h,013h,016h,031h	; b877  ...!...! Q.....1
	defb 00ah,091h,010h,0f1h,010h,0f1h,010h,0b1h,004h,03fh,004h,03ch,008h,0f1h,040h,071h	; b887  .........?.<..@q
	defb 008h,081h,060h,091h,0ffh,011h,011h,0f6h,0f7h,0f7h,0f6h,075h,075h,0f8h,075h,075h	; b897  ..`........uu.uu
	defb 075h,0f9h,054h,054h,0f9h	; b8a7

; ----------------------------------------------------------------------
; DATOS pantallas: Nueve parejas: la mitad izquierda y la derecha
;   0xb8ac..0xb8d0  (36 bytes)
DATA_pantallas:
	defb 0d0h,0b8h,03ch,0b9h,0b8h,0b9h,02fh,0bah,0b6h,0bah,038h,0bbh,0d0h,0b8h,02fh,0bah	; b8ac  ..<.../...8.../.
	defb 0d0h,0b8h,038h,0bbh,0b8h,0b9h,03ch,0b9h,0b8h,0b9h,038h,0bbh,0b6h,0bah,03ch,0b9h	; b8bc  ..8...<...8...<.
	defb 0b6h,0bah,02fh,0bah	; b8cc

; ----------------------------------------------------------------------
; DATOS mitad_izquierda_1: Postes, pisos, cables, armario, jaulas, piezas,
;   trampas y camino de las culebras
;   0xb8d0..0xb93c  (108 bytes)
DATA_mitad_izquierda_1:
	defb 002h,018h,0a4h,010h,018h,06ah,012h,005h,003h,018h,0c6h,006h,002h,019h,020h,005h	; b8d0  .....j........ .
	defb 001h,019h,0ach,003h,002h,019h,0c0h,008h,000h,01ah,0c0h,010h,004h,019h,027h,01eh	; b8e0  ..............'.
	defb 019h,00dh,01eh,01ah,005h,022h,01ah,00bh,022h,018h,0c2h,010h,030h,000h,018h,0a7h	; b8f0  .....".."...0...
	defb 005h,020h,03ch,000h,019h,0a5h,002h,060h,02ch,000h,01ah,0a7h,007h,0a0h,03ch,019h	; b900  . <....`,.....<.
	defb 08ch,018h,0a6h,018h,0adh,019h,005h,01ah,0a1h,019h,0a8h,01ah,0a6h,001h,068h,0a0h	; b910  ..............h.
	defb 001h,068h,058h,001h,000h,038h,015h,068h,01ch,00fh,078h,01ch,020h,0a8h,01ch,007h	; b920  .hX..8.h..x. ...
	defb 028h,04ch,00bh,040h,04ch,010h,078h,04ch,020h,0a8h,04ch,007h	; b930  (L.@L.xL .L.

; ----------------------------------------------------------------------
; DATOS mitad_derecha_1: Lo mismo
;   0xb93c..0xb9b8  (124 bytes)
DATA_mitad_derecha_1:
	defb 003h,018h,0b0h,010h,018h,076h,012h,018h,0bch,010h,005h,003h,018h,0d2h,007h,001h	; b93c  .....v..........
	defb 019h,03bh,004h,002h,019h,0b0h,004h,001h,019h,0d8h,007h,000h,01ah,0d0h,010h,004h	; b94c  .;..............
	defb 019h,013h,01eh,01ah,019h,01eh,019h,037h,022h,019h,0f1h,022h,018h,0ddh,0e8h,030h	; b95c  .......7".."...0
	defb 000h,018h,0b7h,001h,020h,0bch,000h,019h,0b9h,006h,060h,0cch,000h,01ah,0b2h,003h	; b96c  .... .....`.....
	defb 0a0h,094h,01ah,0beh,019h,094h,01ah,0bbh,018h,0bah,019h,0b8h,01ah,0b7h,018h,0b2h	; b97c  ................
	defb 001h,098h,020h,001h,090h,058h,001h,0d0h,0a0h,022h,038h,07ch,010h,060h,07ch,00eh	; b98c  .. ..X..."8|.`|.
	defb 070h,07ch,020h,0a8h,07ch,007h,028h,0ach,00bh,038h,0ach,010h,040h,0ach,020h,0a8h	; b99c  p| .|.(..8..@. .
	defb 0ach,007h,068h,0dch,00fh,078h,0dch,010h,0a8h,0dch,007h,000h	; b9ac  ..h..x......

; ----------------------------------------------------------------------
; DATOS mitad_izquierda_2: Lo mismo
;   0xb9b8..0xba2f  (119 bytes)
DATA_mitad_izquierda_2:
	defb 002h,018h,0a4h,010h,018h,08ah,00fh,007h,003h,018h,0e6h,006h,002h,019h,020h,005h	; b9b8  .............. .
	defb 003h,019h,0a7h,006h,002h,019h,0c0h,005h,003h,01ah,086h,007h,002h,01ah,0c0h,005h	; b9c8  ................
	defb 000h,01ah,0cfh,001h,004h,019h,027h,01eh,019h,00dh,01eh,01ah,005h,022h,01ah,00bh	; b9d8  ......'......"..
	defb 022h,018h,0c2h,010h,030h,000h,018h,0c7h,007h,028h,03ch,000h,019h,08bh,002h,058h	; b9e8  "...0....(<....X
	defb 05ch,000h,01ah,06bh,005h,090h,05ch,019h,08eh,01ah,066h,01ah,0a1h,01ah,06eh,019h	; b9f8  \..k..\...f...n.
	defb 087h,018h,0c6h,018h,0cdh,001h,058h,028h,001h,040h,058h,001h,010h,0a0h,018h,068h	; ba08  ......X(.@X....h
	defb 01ch,00dh,078h,01ch,020h,0a8h,01ch,005h,030h,04ch,00bh,040h,04ch,010h,060h,04ch	; ba18  ..x. ...0L.@L.`L
	defb 00fh,078h,04ch,020h,098h,04ch,007h	; ba28

; ----------------------------------------------------------------------
; DATOS mitad_derecha_2: Lo mismo
;   0xba2f..0xbab6  (135 bytes)
DATA_mitad_derecha_2:
	defb 003h,018h,070h,012h,018h,096h,00fh,018h,0bch,010h,007h,003h,018h,0f2h,007h,001h	; ba2f  ..p.............
	defb 019h,03bh,004h,002h,019h,0b0h,009h,001h,019h,0dbh,004h,003h,01ah,092h,007h,000h	; ba3f  .;..............
	defb 01ah,0d0h,002h,001h,01ah,0dbh,004h,004h,019h,013h,01eh,019h,059h,01eh,01ah,011h	; ba4f  ............Y...
	defb 022h,01ah,017h,022h,018h,0ddh,0e8h,030h,000h,018h,0d7h,003h,028h,0bch,000h,019h	; ba5f  ".."...0....(...
	defb 093h,006h,058h,09ch,000h,01ah,077h,001h,090h,0bch,018h,0d2h,019h,099h,01ah,0bfh	; ba6f  ..X...w.........
	defb 01ah,07ah,01ah,072h,019h,092h,018h,0dah,001h,0a0h,028h,001h,0e8h,0a0h,001h,0a0h	; ba7f  .z.r......(.....
	defb 090h,025h,038h,07ch,010h,078h,07ch,020h,0a8h,07ch,004h,038h,0ach,010h,060h,0ach	; ba8f  .%8|.x| .|.8..`.
	defb 00eh,078h,0ach,020h,098h,0ach,007h,048h,0dch,010h,068h,0dch,00eh,0a8h,0dch,006h	; ba9f  .x. ...H..h.....
	defb 030h,0ach,00bh,060h,07ch,00eh,000h	; baaf

; ----------------------------------------------------------------------
; DATOS mitad_izquierda_3: Lo mismo
;   0xbab6..0xbb38  (130 bytes)
DATA_mitad_izquierda_3:
	defb 005h,018h,062h,006h,018h,06ah,00eh,018h,0e6h,006h,019h,063h,00ah,019h,0e7h,006h	; bab6  ..b..j.....c....
	defb 006h,002h,018h,0c0h,00dh,002h,019h,040h,008h,002h,019h,0c0h,00eh,003h,01ah,045h	; bac6  .......@.......E
	defb 005h,002h,01ah,0c0h,00dh,000h,01ah,0cfh,001h,002h,019h,00dh,01eh,01ah,00bh,022h	; bad6  ..............."
	defb 019h,0e5h,028h,078h,000h,018h,0a6h,002h,020h,034h,000h,019h,0a7h,005h,060h,038h	; bae6  ..(x.... 4....`8
	defb 000h,01ah,0a8h,007h,0a0h,044h,019h,0aeh,019h,0a4h,018h,0adh,018h,0a1h,01ah,028h	; baf6  .....D.........(
	defb 01ah,0adh,019h,028h,001h,020h,020h,001h,058h,060h,001h,020h,0a0h,024h,028h,00ch	; bb06  ...(.  .X`. .$(.
	defb 00ah,048h,00ch,006h,068h,014h,00bh,0a8h,014h,006h,048h,02ch,009h,068h,02ch,007h	; bb16  .H..h.....H,.h,.
	defb 088h,034h,00ah,0a8h,034h,007h,028h,04ch,00bh,068h,04ch,00fh,078h,04ch,020h,088h	; bb26  .4..4.(L.hL.xL .
	defb 04ch,005h	; bb36

; ----------------------------------------------------------------------
; DATOS mitad_derecha_3: Lo mismo
;   0xbb38..0xbbc5  (141 bytes)
DATA_mitad_derecha_3:
	defb 006h,018h,070h,006h,018h,07ah,00ah,018h,0f7h,009h,018h,0f3h,009h,019h,07ch,00ah	; bb38  ..p..z........|.
	defb 019h,0d5h,007h,007h,001h,018h,0cfh,010h,003h,019h,04fh,008h,002h,019h,0b0h,004h	; bb48  ..........O.....
	defb 001h,019h,0d9h,006h,001h,01ah,030h,00fh,000h,01ah,0d0h,001h,001h,01ah,0d2h,00dh	; bb58  ......0.........
	defb 001h,01ah,050h,022h,019h,0d1h,088h,070h,000h,018h,0b7h,006h,020h,0bch,000h,01ah	; bb68  ..P"...p.... ...
	defb 019h,003h,078h,0cch,000h,01ah,0b7h,001h,0a0h,0bch,01ah,0b2h,01ah,0beh,018h,0beh	; bb78  ..x.............
	defb 018h,0b2h,019h,034h,01ah,010h,01ah,01eh,001h,0e0h,020h,001h,088h,040h,001h,0d0h	; bb88  ...4...... ..@..
	defb 0a0h,02bh,028h,07ch,00ah,038h,07ch,010h,048h,07ch,006h,080h,0a4h,00ah,048h,094h	; bb98  .+(|.8|.H|....H.
	defb 00bh,080h,094h,006h,0a8h,0a4h,007h,048h,0b4h,009h,080h,0b4h,007h,028h,0cch,00bh	; bba8  .......H.....(..
	defb 068h,0cch,006h,068h,0dch,00bh,080h,0dch,00dh,0a8h,0dch,005h,000h	; bbb8  h..h.........

; ----------------------------------------------------------------------
; DATOS tonos: Seis octavas de doce notas
;   0xbbc5..0xbc55  (144 bytes)
DATA_tonos:
	defb 057h,003h,027h,003h,0fah,002h,0cfh,002h,0a7h,002h,081h,002h,05dh,002h,03bh,002h	; bbc5  W.'.........].;.
	defb 01bh,002h,0fch,001h,0e0h,001h,0c5h,001h,0ach,001h,094h,001h,07dh,001h,068h,001h	; bbd5  ............}.h.
	defb 053h,001h,040h,001h,02eh,001h,01dh,001h,00dh,001h,0feh,000h,0f0h,000h,0e2h,000h	; bbe5  S.@.............
	defb 0d6h,000h,0cah,000h,0beh,000h,0b4h,000h,0aah,000h,0a0h,000h,097h,000h,08fh,000h	; bbf5  ................
	defb 087h,000h,07fh,000h,078h,000h,071h,000h,06bh,000h,065h,000h,05fh,000h,05ah,000h	; bc05  ....x.q.k.e._.Z.
	defb 055h,000h,050h,000h,04ch,000h,047h,000h,043h,000h,040h,000h,03ch,000h,039h,000h	; bc15  U.P.L.G.C.@.<.9.
	defb 035h,000h,032h,000h,030h,000h,02dh,000h,02ah,000h,028h,000h,026h,000h,024h,000h	; bc25  5.2.0.-.*.(.&.$.
	defb 022h,000h,020h,000h,01eh,000h,01ch,000h,01bh,000h,019h,000h,018h,000h,016h,000h	; bc35  ". .............
	defb 015h,000h,014h,000h,013h,000h,012h,000h,011h,000h,010h,000h,00fh,000h,00eh,000h	; bc45  ................

; ======================================================================
; CODIGO 0xbc55..0xbd6f  (282 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
suena:		; las tres voces, una detras de otra
	ld hl,0e39eh		;bc55   ; la primera voz: 0, callada; si no, que suena
	ld b,008h		;bc58   ; el volumen de la voz A
	call una_voz		;bc5a   ; si suena algo, un paso
	ld hl,0e3a8h		;bc5d   ; la segunda voz: 0, callada; si no, que suena
	ld b,009h		;bc60
	call una_voz		;bc62   ; si suena algo, un paso
	ld hl,0e3b2h		;bc65   ; la tercera voz: 0, callada; si no, que suena
	ld b,00ah		;bc68
una_voz:		; si suena algo, un paso
	ld a,(hl)			;bc6a   ; la tercera voz: 0, callada; si no, que suena
	and a			;bc6b
	jr nz,la_trae		;bc6c
	ld a,b			;bc6e
	call calla_el_canal		;bc6f   ; volumen a cero, el registro A
	ret			;bc72
la_trae:
	ld a,b			;bc73
	ld (0e39bh),a		;bc74   ; que registro del volumen
	sub 008h		;bc77
	rlca			;bc79   ; dos registros de tono por voz
	ld c,a			;bc7a
	inc a			;bc7b
	ld b,a			;bc7c
	ld (0e39ch),bc		;bc7d   ; que registros del tono
	push hl			;bc81
	ld de,0e391h		;bc82   ; la voz que toca: que suena
	ld bc,0000ah		;bc85
	ldir		;bc88
	call un_paso_de_musica		;bc8a   ; la nota sigue, baja o cambia
	pop de			;bc8d
	ld hl,0e391h		;bc8e   ; la voz que toca: que suena
	ld bc,0000ah		;bc91
	ldir		;bc94
	ret			;bc96
un_paso_de_musica:		; la nota sigue, baja o cambia
	ld hl,0e392h		;bc97   ; la voz que toca: lo que falta para el paso
	dec (hl)			;bc9a   ; la voz que toca: lo que falta para el paso
	ret nz			;bc9b   ; todavia no toca
	ld a,(0e396h)		;bc9c   ; la voz que toca: el compas
	ld (hl),a			;bc9f   ; la voz que toca: lo que falta para el paso
	inc hl			;bca0
	ld a,(hl)			;bca1
	and a			;bca2   ; ¿se acabo la nota?
	jr z,nota_nueva		;bca3
	cp 001h		;bca5   ; en el ultimo paso, silencio
	jr nz,L_BCAC		;bca7
	call calla_la_voz		;bca9   ; volumen a cero, la que toca
L_BCAC:
	dec (hl)			;bcac
	ld a,(0e397h)		;bcad   ; la voz que toca: lo que baja el volumen
	ld b,a			;bcb0
	call baja_el_volumen		;bcb1   ; suma B al volumen
	ret			;bcb4
nota_nueva:
	ld a,(0e39ah)		;bcb5   ; la voz que toca: lo que se sube el tono
	ld hl,(0e394h)		;bcb8   ; la voz que toca: por donde va
	push hl			;bcbb
	pop ix		;bcbc
	add a,(hl)			;bcbe   ; la nota
	sla a		;bcbf
	ld e,a			;bcc1
	ld d,000h		;bcc2
	ld iy,0bbc5h		;bcc4   ; tonos
	add iy,de		;bcc8   ; su tono
	ld a,(0e399h)		;bcca   ; la voz que toca: pasos fijos
	and a			;bccd
	jr nz,L_BCD4		;bcce
	ld a,(ix+001h)		;bcd0
	inc hl			;bcd3
L_BCD4:
	inc hl			;bcd4
	ld (0e394h),hl		;bcd5   ; la voz que toca: por donde va
	ld (0e393h),a		;bcd8   ; la voz que toca: los pasos de la nota
	ld a,(ix+000h)		;bcdb
	cp 063h		;bcde   ; el final
	jr nz,L_BCE7		;bce0
	xor a			;bce2
	ld (0e391h),a		;bce3   ; la voz que toca: que suena
	ret			;bce6
L_BCE7:
	cp 0ffh		;bce7   ; un silencio
	jr nz,L_BCEF		;bce9
	call calla_la_voz		;bceb   ; volumen a cero, la que toca
	xor a			;bcee
L_BCEF:
	call nz,toca_la_nota		;bcef   ; tono y volumen
	ld hl,0e393h		;bcf2   ; la voz que toca: los pasos de la nota
	dec (hl)			;bcf5   ; la voz que toca: los pasos de la nota
	ret			;bcf6
abre_las_voces:		; tono si y ruido no, en las tres
	ld a,007h		;bcf7
	call 00096h		;bcf9   ; BIOS RDPSG - Reads value from PSG-register
	and 0f8h		;bcfc
	or 038h		;bcfe
	ld e,a			;bd00
	ld a,007h		;bd01   ; que voces suenan, y cual lleva ruido
	call 00093h		;bd03   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;bd06
calla_todo:		; para la musica y los ruidos
	xor a			;bd07
	ld (0e39eh),a		;bd08   ; la primera voz: 0, callada; si no, que suena
	ld (0e3a8h),a		;bd0b   ; la segunda voz: 0, callada; si no, que suena
	ld (0e3b2h),a		;bd0e   ; la tercera voz: 0, callada; si no, que suena
	ld a,007h		;bd11
L_BD13:
	inc a			;bd13
	cp 00bh		;bd14
	ret z			;bd16
	call calla_el_canal		;bd17   ; volumen a cero, el registro A
	jr L_BD13		;bd1a
calla_la_voz:		; volumen a cero, la que toca
	ld a,(0e39bh)		;bd1c   ; que registro del volumen
calla_el_canal:		; volumen a cero, el registro A
	ld e,000h		;bd1f
	call 00093h		;bd21   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;bd24
pone_en_la_primera:		; el sonido HL, en la primera voz
	ld de,0e39eh		;bd25   ; la primera voz: 0, callada; si no, que suena
	jr pone_un_sonido		;bd28
pone_en_la_segunda:		; el sonido HL, en la segunda voz
	ld de,0e3a8h		;bd2a   ; la segunda voz: 0, callada; si no, que suena
	jr pone_un_sonido		;bd2d
pone_en_la_tercera:		; el sonido HL, en la tercera voz
	ld de,0e3b2h		;bd2f   ; la tercera voz: 0, callada; si no, que suena
pone_un_sonido:
	ld a,(de)			;bd32
	and a			;bd33
	jr z,L_BD39		;bd34
	dec a			;bd36
	cp (hl)			;bd37   ; si no suena algo mas importante
	ret m			;bd38
L_BD39:
	ld bc,0000ah		;bd39
	ldir		;bd3c
	ret			;bd3e
toca_la_nota:		; tono y volumen
	ld e,(iy+000h)		;bd3f
	ld bc,(0e39ch)		;bd42   ; que registros del tono
	ld a,c			;bd46
	call 00093h		;bd47   ; BIOS WRTPSG - Writes data to PSG-register
	ld e,(iy+001h)		;bd4a
	ld a,b			;bd4d
	call 00093h		;bd4e   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(0e398h)		;bd51   ; la voz que toca: el volumen
	ld e,a			;bd54
	ld a,(0e39bh)		;bd55   ; que registro del volumen
	call 00093h		;bd58   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;bd5b
baja_el_volumen:		; suma B al volumen
	ld a,(0e39bh)		;bd5c   ; que registro del volumen
	ld c,a			;bd5f
	call 00096h		;bd60   ; BIOS RDPSG - Reads value from PSG-register
	and a			;bd63
	ret z			;bd64   ; ya esta callada
	cp 0e0h		;bd65
	ret p			;bd67
	add a,b			;bd68
	ld e,a			;bd69
	ld a,c			;bd6a
	call 00093h		;bd6b   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;bd6e

; ----------------------------------------------------------------------
; DATOS ruido_de_la_patada: Diez bytes: que suena, cuentas, donde estan las
;   notas, compas y volumen
;   0xbd6f..0xbd79  (10 bytes)
DATA_ruido_de_la_patada:
	defb 014h,002h,000h,079h,0bdh,001h,000h,00ch,000h,0d0h	; bd6f  ...y......

; ----------------------------------------------------------------------
; DATOS notas_de_la_patada: Solo notas; 63h, el final
;   0xbd79..0xbd84  (11 bytes)
DATA_notas_de_la_patada:
	defb 02fh,001h,030h,001h,031h,001h,032h,001h,033h,002h,063h	; bd79  /.0.1.2.3.c

; ----------------------------------------------------------------------
; DATOS ruido_de_la_espada: Lo mismo
;   0xbd84..0xbd8e  (10 bytes)
DATA_ruido_de_la_espada:
	defb 016h,001h,000h,09eh,0bdh,001h,000h,00ch,001h,0fch	; bd84  ..........

; ----------------------------------------------------------------------
; DATOS ruido_del_hacha: Lo mismo
;   0xbd8e..0xbd98  (10 bytes)
DATA_ruido_del_hacha:
	defb 018h,001h,000h,098h,0bdh,002h,000h,00ah,001h,00ah	; bd8e  ..........

; ----------------------------------------------------------------------
; DATOS notas_del_hacha: Notas y pasos
;   0xbd98..0xbd9e  (6 bytes)
DATA_notas_del_hacha:
	defb 00dh,00fh,0ffh,016h,015h,014h	; bd98

; ----------------------------------------------------------------------
; DATOS notas_de_la_espada: Notas y pasos
;   0xbd9e..0xbda5  (7 bytes)
DATA_notas_de_la_espada:
	defb 00dh,00fh,0ffh,016h,015h,014h,063h	; bd9e

; ----------------------------------------------------------------------
; DATOS ruido_de_trepar: Lo mismo
;   0xbda5..0xbdaf  (10 bytes)
DATA_ruido_de_trepar:
	defb 01ch,001h,000h,0afh,0bdh,004h,000h,00ah,002h,000h	; bda5  ..........

; ----------------------------------------------------------------------
; DATOS notas_de_trepar: Dos notas
;   0xbdaf..0xbdb2  (3 bytes)
DATA_notas_de_trepar:
	defb 03bh,030h,063h	; bdaf

; ----------------------------------------------------------------------
; DATOS ruido_del_cable: Al soltarse por un cable
;   0xbdb2..0xbdbc  (10 bytes)
DATA_ruido_del_cable:
	defb 010h,002h,000h,0bch,0bdh,006h,0f8h,00bh,001h,0feh	; bdb2  ..........

; ----------------------------------------------------------------------
; DATOS notas_del_cable: Diez notas que bajan
;   0xbdbc..0xbdc7  (11 bytes)
DATA_notas_del_cable:
	defb 00eh,00dh,00ch,00bh,00ah,009h,008h,007h,006h,005h,063h	; bdbc  ..........c

; ----------------------------------------------------------------------
; DATOS ruido_de_la_muerte: Lo mismo
;   0xbdc7..0xbdd1  (10 bytes)
DATA_ruido_de_la_muerte:
	defb 00ah,001h,000h,0d1h,0bdh,002h,0f8h,00eh,001h,0f4h	; bdc7  ..........

; ----------------------------------------------------------------------
; DATOS notas_de_la_muerte: Notas y pasos
;   0xbdd1..0xbdf3  (34 bytes)
DATA_notas_de_la_muerte:
	defb 010h,010h,010h,00fh,00fh,00fh,00fh,00fh,00fh,02ah,02ah,029h,029h,028h,028h,027h	; bdd1  .........**))(('
	defb 027h,026h,026h,025h,025h,024h,024h,023h,023h,022h,022h,021h,021h,020h,020h,01fh	; bde1  '&&%%$$##""!!  .
	defb 01fh,063h	; bdf1

; ----------------------------------------------------------------------
; DATOS ruido_de_una_pieza: Lo mismo
;   0xbdf3..0xbdfd  (10 bytes)
DATA_ruido_de_una_pieza:
	defb 00ch,001h,000h,0fdh,0bdh,002h,0f8h,00ch,000h,000h	; bdf3  ..........

; ----------------------------------------------------------------------
; DATOS notas_de_una_pieza: Notas y pasos
;   0xbdfd..0xbe06  (9 bytes)
DATA_notas_de_una_pieza:
	defb 02ah,004h,02ah,002h,02ah,002h,02ah,004h,063h	; bdfd  *.*.*.*.c

; ----------------------------------------------------------------------
; DATOS ruido_de_un_arma: Al coger un arma del armario
;   0xbe06..0xbe10  (10 bytes)
DATA_ruido_de_un_arma:
	defb 00eh,001h,000h,052h,0beh,001h,000h,00ch,003h,000h	; be06  ...R......

; ----------------------------------------------------------------------
; DATOS ruido_del_bote: La bola bota
;   0xbe10..0xbe1a  (10 bytes)
DATA_ruido_del_bote:
	defb 00eh,001h,001h,04ch,0beh,001h,0fch,00ch,001h,0f8h	; be10  ...L......

; ----------------------------------------------------------------------
; DATOS ruido_de_las_chispas: Una trampa dispara
;   0xbe1a..0xbe24  (10 bytes)
DATA_ruido_de_las_chispas:
	defb 00ah,001h,000h,081h,0beh,001h,000h,00dh,001h,00ah	; be1a  ..........

; ----------------------------------------------------------------------
; DATOS ruido_del_delfin: Sale del agua
;   0xbe24..0xbe2e  (10 bytes)
DATA_ruido_del_delfin:
	defb 00ah,001h,000h,056h,0beh,001h,000h,00ch,003h,010h	; be24  ...V......

; ----------------------------------------------------------------------
; DATOS ruido_de_la_jaula: Sale una rata
;   0xbe2e..0xbe38  (10 bytes)
DATA_ruido_de_la_jaula:
	defb 010h,001h,000h,05ch,0beh,001h,000h,00dh,001h,0fch	; be2e  ...\......

; ----------------------------------------------------------------------
; DATOS ruido_del_pajaro: Sale un pajaro
;   0xbe38..0xbe42  (10 bytes)
DATA_ruido_del_pajaro:
	defb 00ch,001h,000h,06fh,0beh,001h,000h,00eh,001h,020h	; be38  ...o..... 

; ----------------------------------------------------------------------
; DATOS ruido_de_las_culebras: Salen las culebras
;   0xbe42..0xbe4c  (10 bytes)
DATA_ruido_de_las_culebras:
	defb 00ch,001h,000h,081h,0beh,001h,000h,00dh,001h,028h	; be42  .........(

; ----------------------------------------------------------------------
; DATOS notas_del_bote: Solo notas
;   0xbe4c..0xbe52  (6 bytes)
DATA_notas_del_bote:
	defb 00ah,00ah,008h,008h,007h,063h	; be4c

; ----------------------------------------------------------------------
; DATOS notas_de_un_arma: Solo notas
;   0xbe52..0xbe56  (4 bytes)
DATA_notas_de_un_arma:
	defb 00ch,00fh,012h,012h	; be52

; ----------------------------------------------------------------------
; DATOS notas_del_delfin: Solo notas
;   0xbe56..0xbe5c  (6 bytes)
DATA_notas_del_delfin:
	defb 00fh,00ch,008h,011h,011h,063h	; be56

; ----------------------------------------------------------------------
; DATOS notas_de_la_jaula: Solo notas
;   0xbe5c..0xbe6f  (19 bytes)
DATA_notas_de_la_jaula:
	defb 005h,006h,007h,008h,00ah,00ch,00ch,00ah,008h,005h,006h,007h,008h,00ah,00ch,00ch	; be5c  ................
	defb 00ah,008h,063h	; be6c

; ----------------------------------------------------------------------
; DATOS notas_del_pajaro: Solo notas
;   0xbe6f..0xbe81  (18 bytes)
DATA_notas_del_pajaro:
	defb 00eh,010h,012h,00eh,010h,012h,0ffh,0ffh,0ffh,0ffh,00eh,010h,012h,014h,016h,012h	; be6f  ................
	defb 00eh,063h	; be7f

; ----------------------------------------------------------------------
; DATOS notas_de_las_culebras: Solo notas; las usan tambien las chispas
;   0xbe81..0xbe96  (21 bytes)
DATA_notas_de_las_culebras:
	defb 014h,014h,012h,012h,012h,014h,014h,012h,012h,012h,014h,014h,012h,012h,012h,014h	; be81  ................
	defb 014h,012h,012h,012h,063h	; be91

; ----------------------------------------------------------------------
; DATOS musica_del_menu_1: Primera voz
;   0xbe96..0xbea0  (10 bytes)
DATA_musica_del_menu_1:
	defb 004h,001h,000h,0dch,0beh,003h,0ffh,00eh,000h,001h	; be96  ..........

; ----------------------------------------------------------------------
; DATOS musica_del_menu_2: Segunda voz
;   0xbea0..0xbeaa  (10 bytes)
DATA_musica_del_menu_2:
	defb 004h,001h,000h,01dh,0bfh,003h,0ffh,00ch,004h,001h	; bea0  ..........

; ----------------------------------------------------------------------
; DATOS musica_de_pantalla_hecha_1: Primera voz
;   0xbeaa..0xbeb4  (10 bytes)
DATA_musica_de_pantalla_hecha_1:
	defb 009h,001h,000h,03dh,0bfh,003h,0ffh,00eh,000h,00ah	; beaa  ...=......

; ----------------------------------------------------------------------
; DATOS musica_de_pantalla_hecha_2: Segunda voz
;   0xbeb4..0xbebe  (10 bytes)
DATA_musica_de_pantalla_hecha_2:
	defb 009h,001h,000h,04eh,0bfh,003h,0ffh,00ch,004h,00ah	; beb4  ...N......

; ----------------------------------------------------------------------
; DATOS musica_del_premio_1: Primera voz
;   0xbebe..0xbec8  (10 bytes)
DATA_musica_del_premio_1:
	defb 008h,001h,000h,05ch,0bfh,003h,0ffh,00eh,000h,00ah	; bebe  ...\......

; ----------------------------------------------------------------------
; DATOS musica_del_premio_2: Segunda voz
;   0xbec8..0xbed2  (10 bytes)
DATA_musica_del_premio_2:
	defb 008h,001h,000h,075h,0bfh,003h,0ffh,00ch,002h,00ah	; bec8  ...u......

; ----------------------------------------------------------------------
; DATOS musica_de_fondo: Segunda voz
;   0xbed2..0xbedc  (10 bytes)
DATA_musica_de_fondo:
	defb 014h,001h,000h,09ah,0bfh,004h,0ffh,00ah,000h,001h	; bed2  ..........

; ----------------------------------------------------------------------
; DATOS notas_del_menu_1: Notas y pasos
;   0xbedc..0xbf1d  (65 bytes)
DATA_notas_del_menu_1:
	defb 018h,004h,018h,004h,01ah,004h,017h,004h,018h,004h,018h,002h,018h,002h,018h,008h	; bedc  ................
	defb 01ch,004h,01ch,004h,01dh,004h,01ah,004h,01ch,004h,01ch,002h,01ch,002h,01ch,008h	; beec  ................
	defb 01fh,004h,01fh,004h,021h,004h,01eh,004h,01fh,004h,01ch,004h,018h,004h,013h,004h	; befc  ....!...........
	defb 015h,004h,018h,004h,017h,004h,01ah,004h,018h,004h,024h,002h,024h,002h,018h,004h	; bf0c  ..........$.$...
	defb 063h	; bf1c

; ----------------------------------------------------------------------
; DATOS notas_del_menu_2: Solo notas
;   0xbf1d..0xbf3d  (32 bytes)
DATA_notas_del_menu_2:
	defb 010h,010h,011h,00eh,010h,007h,010h,007h,013h,013h,015h,011h,013h,00ch,013h,00ch	; bf1d  ................
	defb 010h,010h,011h,00fh,010h,00ch,007h,00ch,011h,010h,00eh,00bh,007h,010h,013h,063h	; bf2d  ...............c

; ----------------------------------------------------------------------
; DATOS notas_de_pantalla_hecha_1: Notas y pasos
;   0xbf3d..0xbf4e  (17 bytes)
DATA_notas_de_pantalla_hecha_1:
	defb 010h,006h,00eh,002h,00ch,004h,007h,008h,00ch,004h,00bh,008h,00eh,004h,00ch,010h	; bf3d  ................
	defb 063h	; bf4d

; ----------------------------------------------------------------------
; DATOS notas_de_pantalla_hecha_2: Solo notas
;   0xbf4e..0xbf5c  (14 bytes)
DATA_notas_de_pantalla_hecha_2:
	defb 000h,004h,007h,000h,004h,007h,002h,005h,00bh,000h,004h,007h,000h,063h	; bf4e  .............c

; ----------------------------------------------------------------------
; DATOS notas_del_premio_1: Notas y pasos
;   0xbf5c..0xbf75  (25 bytes)
DATA_notas_del_premio_1:
	defb 018h,008h,013h,004h,018h,004h,01ah,008h,013h,008h,01ch,008h,01ah,004h,017h,004h	; bf5c  ................
	defb 018h,008h,01ch,004h,01fh,004h,024h,008h,063h	; bf6c  ......$.c

; ----------------------------------------------------------------------
; DATOS notas_del_premio_2: Solo notas
;   0xbf75..0xbf9a  (37 bytes)
DATA_notas_del_premio_2:
	defb 010h,013h,010h,013h,010h,013h,010h,013h,011h,017h,011h,017h,010h,00ch,010h,00ch	; bf75  ................
	defb 00ch,013h,010h,013h,009h,013h,00eh,013h,00ch,013h,010h,013h,00ch,013h,010h,013h	; bf85  ................
	defb 00ch,00ch,00ch,00ch,063h	; bf95

; ----------------------------------------------------------------------
; DATOS notas_de_fondo: Notas y pasos
;   0xbf9a..0xbfbb  (33 bytes)
DATA_notas_de_fondo:
	defb 004h,002h,007h,002h,007h,002h,009h,002h,007h,002h,005h,002h,004h,001h,005h,001h	; bf9a  ................
	defb 004h,002h,005h,002h,002h,002h,002h,002h,007h,002h,000h,002h,004h,002h,000h,004h	; bfaa  ................
	defb 063h	; bfba

; ======================================================================
; CODIGO 0xbfbb..0xbfff  (68 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS LETRAS =====
; ----------------------------------------------------------------------
copia_las_letras:		; las cifras y las letras, de la BIOS a la VRAM
	ld de,00180h		;bfbb   ; desde el caracter 30h
	ld hl,(0f920h)		;bfbe
	add hl,de			;bfc1
	ld de,0e200h		;bfc2   ; en el arranque, donde se copian las letras de la BIOS; luego, las jaulas
	ld bc,00158h		;bfc5   ; hasta el 5Ah
	ld a,(0f91fh)		;bfc8
L_BFCB:
	push af			;bfcb   ; la ranura
	push hl			;bfcc
	push de			;bfcd
	push bc			;bfce
	call 0000ch		;bfcf   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT, un byte de otra ranura
	ei			;bfd2
	pop bc			;bfd3
	pop de			;bfd4
	pop hl			;bfd5
	ld (de),a			;bfd6
	inc hl			;bfd7
	inc de			;bfd8
	ld a,b			;bfd9
	or c			;bfda
	jr z,L_BFE1		;bfdb
	dec bc			;bfdd
	pop af			;bfde
	jr L_BFCB		;bfdf
L_BFE1:
	pop af			;bfe1
	ld de,00180h		;bfe2
	call letras_a_un_tercio		;bfe5   ; las letras, a un tercio de la pantalla
	ld de,00980h		;bfe8
	call letras_a_un_tercio		;bfeb   ; las letras, a un tercio de la pantalla
	ld de,01180h		;bfee
	call letras_a_un_tercio		;bff1   ; las letras, a un tercio de la pantalla
	ret			;bff4
letras_a_un_tercio:		; las letras, a un tercio de la pantalla
	ld hl,0e200h		;bff5   ; en el arranque, donde se copian las letras de la BIOS; luego, las jaulas
	ld bc,00158h		;bff8
	call 0005ch		;bffb   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;bffe

; ----------------------------------------------------------------------
; DATOS un_byte_de_mas: No lo lee nadie
;   0xbfff..0xc000  (1 bytes)
DATA_un_byte_de_mas:
	defb 000h	; bfff
