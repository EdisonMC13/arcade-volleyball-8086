; =========================================================================
; Proyecto:      Arcade Volleyball (Ensamblador Intel 8086 - MASM 5.00)
; Autor:         Edison Machay
; Materia:       Arquitectura del Computador
; Entorno:       DOSBox 0.74-3 | Video: CGA 320x200 (INT 10h, Modo 04h)
; Controles:     J1: Z (Izq), X (Salto), C (Der)
;                J2: Flechas Izq / Arriba / Der
;                Menus: Flechas Arriba / Abajo + Enter | ESC: Volver
; =========================================================================
STACK SEGMENT PARA STACK
    DB 256 DUP (' ')                                ;reservar 256 bytes de pila (seguro ante interrupciones IRQ)
STACK ENDS

DATA SEGMENT PARA 'DATA'

    WINDOW_WIDTH DW 320                             ;ancho de la ventana CGA (320 pixeles)
    WINDOW_HEIGHT DW 200                            ;alto de la ventana CGA (200 pixeles)
    WINDOW_BOUNDS DW 6                              ;margen de seguridad para paredes laterales
    TOP_BOUNDARY DW 20                              ;limite superior de juego (debajo del marcador)
    FLOOR_Y DW 190                                  ;posicion Y de la linea del suelo

    TIME_AUX DB 0                                   ;variable usada para verificar si cambio el tiempo
    CURRENT_SCENE DB 00h                            ;escena actual (00h=menu, 01h=juego, 02h=game over, 03h=nivel IA)
    MENU_SELECTION DB 00h                           ;opcion activa en menu principal (00h=2P, 01h=IA, 02h=Salir)
    AI_DIFFICULTY_SELECTION DB 01h                  ;opcion activa en submenu IA (00h=Facil, 01h=Medio, 02h=Dificil, 03h=Volver)
    GAME_OVER_SELECTION DB 00h                      ;opcion activa en Game Over (00h=Reiniciar, 01h=Menu, 02h=Salir)
    GAME_MODE DB 00h                                ;modo de partida (00h = 2 jugadores, 01h = 1 jugador vs IA)
    WINNER_INDEX DB 00h                             ;indice del jugador ganador (01h = J1, 02h = J2/IA)
    EXIT_FLAG DB 0                                  ;bandera para salir del programa (1 = salir a DOS)

    OLD_INT09_OFFSET DW 0                           ;offset original de la interrupcion 09h de la BIOS
    OLD_INT09_SEGMENT DW 0                          ;segmento original de la interrupcion 09h de la BIOS
    KEY_STATE DB 128 DUP (0)                        ;tabla de estado de teclas (1 = pulsada, 0 = suelta)

    TEXT_PLAYER_ONE_POINTS DB '0','$'               ;texto con los puntos del jugador uno
    TEXT_PLAYER_TWO_POINTS DB '0','$'               ;texto con los puntos del jugador dos
    TEXT_GAME_TITLE DB 'Arcade Volleyball','$'      ;titulo centrado en la parte superior de la cancha

    TEXT_MENU_TITLE DB '=== ARCADE VOLLEYBALL ===','$'
    TEXT_MENU_SUBTITLE DB 'MENU PRINCIPAL','$'
    TEXT_MENU_ARROW DB '>','$'                      ;selector visual de la opcion activa
    TEXT_MENU_BLANK DB ' ','$'                      ;espacio para borrar selector en opciones inactivas
    TEXT_MENU_PLAY_2P DB 'JUGAR (2 JUGADORES)','$'
    TEXT_MENU_PLAY_AI DB 'JUGAR VS IA','$'
    TEXT_MENU_EXIT DB 'SALIR','$'
    TEXT_MENU_CONTROLS DB 'CONTROLES:','$'
    TEXT_MENU_P1_CTRL DB 'JUGADOR 1: Z, X, C','$'
    TEXT_MENU_P2_CTRL DB 'JUGADOR 2: IZQ / ARRIBA / DER','$'

    TEXT_AI_MENU_TITLE DB '=== NIVEL DE LA IA ===','$'
    TEXT_AI_MENU_SUB DB 'SELECCIONA DIFICULTAD','$'
    TEXT_AI_EASY DB 'FACIL','$'
    TEXT_AI_MEDIUM DB 'MEDIO','$'
    TEXT_AI_HARD DB 'DIFICIL','$'
    TEXT_AI_BACK DB 'VOLVER AL MENU','$'

    TEXT_GAME_OVER_TITLE DB '=== GAME OVER ===','$'
    TEXT_PLAYER_ONE_WINS DB 'JUGADOR 1 HA GANADO!','$'
    TEXT_PLAYER_TWO_WINS DB 'JUGADOR 2 HA GANADO!','$'
    TEXT_AI_WINS DB 'LA IA HA GANADO!','$'          ;mensaje si gana la computadora en modo vs IA
    TEXT_FINAL_SCORE DB 'MARCADOR FINAL: ','$'
    TEXT_SCORE_SEP DB ' - ','$'
    TEXT_GAME_OVER_RESTART DB 'JUGAR DE NUEVO','$'
    TEXT_GAME_OVER_MENU DB 'MENU PRINCIPAL','$'
    TEXT_GAME_OVER_EXIT DB 'SALIR','$'

	NET_X DW 158                                    ;posicion X de la red central
    NET_Y DW 136                                    ;posicion Y superior de la red (ajustada al tamano 2x)
    NET_WIDTH DW 4                                  ;ancho de la red central
    NET_HEIGHT DW 54                                ;alto de la red central (136 + 54 = 190)

    BALL_ORIGINAL_X DW 71                           ;posicion X inicial del balon al sacar
    BALL_ORIGINAL_Y DW 45                           ;posicion Y inicial del balon al sacar
    BALL_INITIAL_VX DW 0                            ;velocidad X inicial del balon al sacar
    BALL_INITIAL_VY DW 0                            ;velocidad Y inicial del balon al sacar
    BALL_X DW 71                                    ;posicion X actual (columna) del balon
    BALL_Y DW 45                                    ;posicion Y actual (fila) del balon
    BALL_SIZE DW 16                                 ;tamano grande del balon (16x16 pixeles)
    BALL_VELOCITY_X DW 0                            ;velocidad horizontal actual del balon
    BALL_VELOCITY_Y DW 0                            ;velocidad vertical actual del balon
    GRAVITY_COUNTER DB 0                            ;contador de fotogramas para aplicar gravedad cada 2 ticks

    PLAYER_ONE_X DW 63                              ;posicion X actual del jugador uno (izquierda)
    PLAYER_ONE_Y DW 166                             ;posicion Y actual del jugador uno (190 - 24 = 166)
    PLAYER_ONE_VY DW 0                              ;velocidad vertical actual del jugador uno (salto)
    PLAYER_ONE_POINTS DB 0                          ;puntos actuales del jugador uno (1 byte)

    PLAYER_TWO_X DW 225                             ;posicion X actual del jugador dos (derecha)
    PLAYER_TWO_Y DW 166                             ;posicion Y actual del jugador dos (190 - 24 = 166)
    PLAYER_TWO_VY DW 0                              ;velocidad vertical actual del jugador dos (salto)
    PLAYER_TWO_POINTS DB 0                          ;puntos actuales del jugador dos (1 byte)

    PLAYER_WIDTH DW 32                              ;ancho 2x de las cabezas (32 pixeles)
    PLAYER_HEIGHT DW 24                             ;alto 2x de las cabezas (24 pixeles)
    PLAYER_GROUND_Y DW 166                          ;posicion Y apoyados en el suelo (190 - 24)
    PLAYER_VELOCITY DW 6                            ;velocidad horizontal continua por fotograma (px)
    PLAYER_JUMP_VY DW -10                           ;impulso vertical de salto ajustado al tamano 2x
    
	AI_VELOCITY DW 4                                ;velocidad horizontal de la IA (3=facil, 4=medio, 6=dificil)
    AI_DEADZONE DW 4                                ;tolerancia horizontal de la IA (6=facil, 4=medio, 2=dificil)
    AI_ALLOW_JUMP DB 1                              ;permiso de salto de la IA (0=no salta en facil, 1=salta)

    RECT_X DW 0                                     ;parametro X para el procedimiento DRAW_RECT
    RECT_Y DW 0                                     ;parametro Y para el procedimiento DRAW_RECT
    RECT_WIDTH DW 0                                 ;parametro ancho para DRAW_RECT
    RECT_HEIGHT DW 0                                ;parametro alto para DRAW_RECT
    RECT_COLOR DB 03h                               ;parametro color CGA (01h=cian, 02h=magenta, 03h=blanco)

	SOUND_FREQ DW 0                                 ;divisor de frecuencia para el Canal 2 del PIT 8253
    SOUND_DURATION DW 0                             ;duracion aproximada del tono en ciclos de espera

	COURT_DRAWN DB 0                                ;bandera para dibujar cancha y UI solo una vez (0=no, 1=si)
    SPRITE_ERASE_MODE DB 0                          ;modo de DRAW_SPRITE (0=dibujar color, 1=borrar con 00h)

	OLD_BALL_X DW 71
    OLD_BALL_Y DW 45
    OLD_PLAYER_ONE_X DW 63
    OLD_PLAYER_ONE_Y DW 166
    OLD_PLAYER_TWO_X DW 225
    OLD_PLAYER_TWO_Y DW 166
	
;   Sprite 16x16 del balon de voleibol (3=blanco, 1=costuras cian)
    SPRITE_BALL LABEL BYTE
    DB 0,0,0,0,0,3,3,3,3,3,3,0,0,0,0,0
    DB 0,0,0,3,3,3,3,1,3,3,3,3,3,0,0,0
    DB 0,0,3,3,3,3,1,3,3,3,1,3,3,3,0,0
    DB 0,3,3,3,3,1,3,3,3,3,3,1,3,3,3,0
    DB 0,3,3,1,1,3,3,3,3,3,3,3,1,3,3,0
    DB 3,3,1,3,3,1,3,3,3,3,3,1,3,3,3,3
    DB 3,3,3,3,3,3,1,1,1,1,1,3,3,3,3,3
    DB 3,3,3,3,3,1,3,3,3,3,3,1,3,3,3,3
    DB 3,3,3,3,1,3,3,3,3,3,3,3,1,3,3,3
    DB 3,3,3,1,3,3,3,1,1,3,3,3,3,1,3,3
    DB 3,3,1,3,3,3,1,3,3,1,3,3,3,3,1,3
    DB 0,3,3,3,3,1,3,3,3,3,1,3,3,3,3,0
    DB 0,3,3,3,1,3,3,3,3,3,3,1,3,3,3,0
    DB 0,0,3,3,3,3,3,3,3,3,3,3,3,3,0,0
    DB 0,0,0,3,3,3,3,3,3,3,3,3,3,0,0,0
    DB 0,0,0,0,0,3,3,3,3,3,3,0,0,0,0,0

;   Sprite 32x24 jugador 1 (cabeza grande cian, ojo detallado, nariz y tenis)
    SPRITE_PLAYER_ONE LABEL BYTE
    DB 0,0,0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,1,1,1,1,2,2,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,1,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,1,1,1,2,2,1,1,1,1,1,1,1,3,3,3,3,3,1,1,1,0,0,0,0,0,0,0,0
    DB 0,0,0,1,1,1,2,2,1,1,1,1,1,1,1,3,3,3,3,3,3,3,1,1,1,0,0,0,0,0,0,0
    DB 0,0,1,1,1,1,1,1,1,1,2,2,1,1,1,3,3,3,2,2,3,3,1,1,1,0,0,0,0,0,0,0
    DB 0,0,1,1,2,2,1,1,1,1,2,2,1,1,1,3,3,3,2,2,3,3,1,1,1,1,1,1,0,0,0,0
    DB 0,1,1,1,2,2,1,1,1,1,1,1,1,1,1,3,3,3,3,3,3,3,1,1,1,1,1,1,1,1,0,0
    DB 0,1,1,1,1,1,1,2,2,1,1,1,1,1,1,1,3,3,3,3,3,1,1,1,1,1,1,1,1,1,1,0
    DB 0,1,1,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0
    DB 0,1,1,2,2,1,1,1,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0
    DB 0,1,1,2,2,1,1,1,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0
    DB 0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0
    DB 0,0,0,0,1,1,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,1,1,1,1,1,2,2,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,3,3,3,3,3,3,3,3,0,0,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,3,3,3,1,1,1,3,3,3,3,3,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,3,3,3,3,3,3,3,3,3,3,3,3,0,0,0,0,0,0,0,0,0,0,0

;   Sprite 32x24 jugador 2 (espejo mirando a la izquierda, magenta con detalles)
    SPRITE_PLAYER_TWO LABEL BYTE
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,1,1,2,2,2,2,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,2,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,2,2,2,3,3,3,3,3,2,2,2,2,2,2,2,1,1,2,2,2,0,0,0,0
    DB 0,0,0,0,0,0,0,2,2,2,3,3,3,3,3,3,3,2,2,2,2,2,2,2,1,1,2,2,2,0,0,0
    DB 0,0,0,0,0,0,0,2,2,2,3,3,1,1,3,3,3,2,2,2,1,1,2,2,2,2,2,2,2,2,0,0
    DB 0,0,0,0,2,2,2,2,2,2,3,3,1,1,3,3,3,2,2,2,1,1,2,2,2,2,1,1,2,2,0,0
    DB 0,0,2,2,2,2,2,2,2,2,3,3,3,3,3,3,3,2,2,2,2,2,2,2,2,2,1,1,2,2,2,0
    DB 0,2,2,2,2,2,2,2,2,2,2,3,3,3,3,3,2,2,2,2,2,2,2,1,1,2,2,2,2,2,2,0
    DB 0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,2,2,0
    DB 0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,2,2,2,1,1,2,2,0
    DB 0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,2,2,2,1,1,2,2,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,0,0
    DB 0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,0,0,0
    DB 0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,2,2,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,1,1,2,2,2,2,2,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,2,2,2,2,2,2,2,2,2,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,2,2,2,2,0,0,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,0,0,3,3,3,3,3,3,3,3,0,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,0,3,3,3,3,3,2,2,2,3,3,3,0,0,0,0,0,0,0,0,0
    DB 0,0,0,0,0,0,0,0,0,0,0,3,3,3,3,3,3,3,3,3,3,3,3,0,0,0,0,0,0,0,0,0
	
DATA ENDS

CODE SEGMENT PARA 'CODE'

    MAIN PROC FAR
    ASSUME CS:CODE,DS:DATA,SS:STACK                 ;asociar segmentos de codigo, datos y pila a sus registros
    MOV AX,DATA                                     ;cargar direccion del segmento de datos en AX
    MOV DS,AX                                       ;guardar la direccion del segmento de datos en DS

        CALL INSTALL_KEYBOARD_ISR                   ;instalar manejador de hardware INT 09h (puerto 60h)
        CALL CLEAR_SCREEN                           ;configurar modo grafico CGA inicial

        MAIN_LOOP:                                  ;despachador principal de escenas (FSM)

            CMP EXIT_FLAG,1                         ;verificar si se solicito salir a DOS
            JNE CHECK_SCENE_MAIN_MENU
            JMP EXIT_PROGRAM                        ;salto cercano seguro hacia la salida

        CHECK_SCENE_MAIN_MENU:
            CMP CURRENT_SCENE,00h                   ;escena 00h = Menu Principal
            JE RUN_MAIN_MENU

            CMP CURRENT_SCENE,02h                   ;escena 02h = Pantalla de Game Over
            JE RUN_GAME_OVER_MENU

            CMP CURRENT_SCENE,03h                   ;escena 03h = Submenu de dificultad de IA
            JE RUN_AI_DIFFICULTY_MENU

;       Escena 01h = Partida activa: dibujar escenario estatico solo una vez al iniciar
            CMP COURT_DRAWN,01h                     ;ya se dibujo la cancha y el marcador inicial?
            JE CHECK_GAME_TICK
            CALL INIT_COURT_SCREEN                  ;limpia pantalla y dibuja cancha, UI y sprites iniciales
            JMP MAIN_LOOP

        CHECK_GAME_TICK:
            MOV AH,2Ch                              ;obtener la hora del sistema
            INT 21h                                 ;CH=hora, CL=minuto, DH=segundo, DL=1/100 segundos

            CMP DL,TIME_AUX                         ;el tiempo actual es igual al anterior (TIME_AUX)?
            JE MAIN_LOOP                            ;si es igual, volver a comprobar

            MOV TIME_AUX,DL                         ;actualizar tiempo guardado

            CALL SAVE_OLD_POSITIONS                 ;respaldar posiciones actuales antes de mover
            CALL MOVE_PLAYERS                       ;leer teclado (o IA en modo 1P) y mover jugadores
            CMP CURRENT_SCENE,01h                   ;si ESC devolvio al menu, saltar fotograma
            JNE MAIN_LOOP

            CALL UPDATE_PLAYERS_PHYSICS             ;aplicar fisica de salto y gravedad a los jugadores
            CALL MOVE_BALL                          ;mover el balon y revisar bordes, gravedad y puntos
            CALL CHECK_NET_COLLISION                ;revisar colision del balon con la red central
            CALL CHECK_PLAYER_ONE_COLLISION         ;revisar colision del balon con el jugador uno
            CALL CHECK_PLAYER_TWO_COLLISION         ;revisar colision del balon con el jugador dos

            CMP CURRENT_SCENE,01h                   ;si se alcanzo Game Over, no redibujar cancha
            JNE MAIN_LOOP

            CALL UPDATE_SCREEN_OBJECTS              ;borrar solo rastros movidos y dibujar nuevas posiciones

            JMP MAIN_LOOP                           ;volver al inicio del bucle principal

        RUN_MAIN_MENU:                              ;ejecutar pantalla de Menu Principal
            CALL DRAW_MAIN_MENU
            JMP MAIN_LOOP

        RUN_GAME_OVER_MENU:                         ;ejecutar pantalla de Game Over
            CALL DRAW_GAME_OVER_MENU
            JMP MAIN_LOOP

        RUN_AI_DIFFICULTY_MENU:                     ;ejecutar submenu de dificultad de la IA
            CALL DRAW_AI_DIFFICULTY_MENU
            JMP MAIN_LOOP

        EXIT_PROGRAM:                               ;restaurar teclado, modo texto y regresar a MS-DOS
            CALL RESTORE_KEYBOARD_ISR               ;obligatorio: devolver INT 09h original a la BIOS

            MOV AH,00h                              ;establecer configuracion de modo de video
            MOV AL,03h                              ;modo texto estandar 80x25
            INT 10h                                 ;ejecutar interrupcion de video BIOS

            MOV AH,4Ch                              ;servicio DOS para terminar ejecucion
            MOV AL,00h                              ;codigo de salida sin errores
            INT 21h                                 ;devolver el control al sistema operativo

    MAIN ENDP

    INSTALL_KEYBOARD_ISR PROC NEAR                  ;guardar vector INT 09h original e instalar KEYBOARD_ISR

;       Obtener y respaldar la direccion original de INT 09h de la BIOS
        MOV AH,35h                                  ;servicio DOS: obtener vector de interrupcion
        MOV AL,09h                                  ;interrupcion 09h (IRQ 1 - teclado)
        INT 21h                                     ;devuelve ES:BX con la rutina original
        MOV OLD_INT09_OFFSET,BX                     ;guardar offset original en memoria
        MOV OLD_INT09_SEGMENT,ES                    ;guardar segmento original en memoria

;       Instalar nuestra rutina KEYBOARD_ISR en la IVT (requiere DS:DX = CODE:KEYBOARD_ISR)
        PUSH DS                                     ;respaldar segmento DATA en la pila
        PUSH CS                                     ;copiar segmento CODE hacia la pila
        POP DS                                      ;DS ahora apunta a CODE
        MOV DX,OFFSET KEYBOARD_ISR                  ;DX apunta al inicio de KEYBOARD_ISR
        MOV AH,25h                                  ;servicio DOS: establecer vector de interrupcion
        MOV AL,09h                                  ;vector 09h (teclado)
        INT 21h                                     ;registrar nueva rutina en la IVT
        POP DS                                      ;restaurar DS apuntando nuevamente a DATA
        RET

    INSTALL_KEYBOARD_ISR ENDP

    RESTORE_KEYBOARD_ISR PROC NEAR                  ;devolver el control de INT 09h a la BIOS antes de salir

        PUSH DS                                     ;respaldar segmento DATA en la pila
        MOV DX,OLD_INT09_OFFSET                     ;cargar offset original de la BIOS en DX
        MOV AX,OLD_INT09_SEGMENT                    ;cargar segmento original de la BIOS en AX
        MOV DS,AX                                   ;colocar segmento original en DS (DS:DX)
        MOV AH,25h                                  ;servicio DOS: establecer vector de interrupcion
        MOV AL,09h                                  ;vector 09h (teclado)
        INT 21h                                     ;restaurar vector original en la IVT
        POP DS                                      ;restaurar DS apuntando a DATA
        RET

    RESTORE_KEYBOARD_ISR ENDP

    KEYBOARD_ISR PROC FAR                           ;rutina de interrupcion de hardware para teclado (IRQ 1)

        PUSH AX                                     ;respaldar registros para no corromper el juego
        PUSH BX
        PUSH DS

        MOV AX,DATA                                 ;asegurar que DS apunte a nuestras variables
        MOV DS,AX

        IN AL,60h                                   ;leer scan code directamente del puerto 60h

        CMP AL,0E0h                                 ;ignorar prefijo extendido de flechas (E0h)
        JE SEND_KEYBOARD_EOI
        CMP AL,0E1h                                 ;ignorar prefijo extendido de Pause (E1h)
        JE SEND_KEYBOARD_EOI

        XOR BX,BX                                   ;limpiar BX completo (BH = 0, BL = 0)
        MOV BL,AL                                   ;copiar scan code en BL
        AND BL,7Fh                                  ;quitar bit 7 -> indice puro de tecla (0..127)

        TEST AL,80h                                 ;comprobar bit 7 (0 = pulsada, 1 = soltada)
        JNZ KEYBOARD_KEY_RELEASED                   ;si bit 7 es 1, la tecla fue soltada

        MOV AL,1                                    ;tecla pulsada: marcar como activa (1)
        MOV KEY_STATE[BX],AL
        JMP SEND_KEYBOARD_EOI

        KEYBOARD_KEY_RELEASED:
            MOV AL,0                                ;tecla soltada: marcar como inactiva (0)
            MOV KEY_STATE[BX],AL

        SEND_KEYBOARD_EOI:
            MOV AL,20h                              ;comando End of Interrupt (EOI) para PIC 8259A
            OUT 20h,AL                              ;confirmar atencion al puerto 20h del PIC

        POP DS                                      ;restaurar registros en orden inverso (LIFO)
        POP BX
        POP AX
        IRET                                        ;retorno de interrupcion (restaura IP, CS y FLAGS)

    KEYBOARD_ISR ENDP

    DRAW_MAIN_MENU PROC NEAR                        ;mostrar menu interactivo con flechas arriba/abajo y ENTER

        CALL CLEAR_SCREEN                           ;limpiar pantalla una sola vez (sin parpadeo)

;       Limpiar teclas previas para evitar saltos accidentales al entrar al menu
        MOV KEY_STATE + 48h,0                       ;limpiar Flecha Arriba
        MOV KEY_STATE + 50h,0                       ;limpiar Flecha Abajo
        MOV KEY_STATE + 1Ch,0                       ;limpiar ENTER

;       Titulo en Cian (01h) y subtitulo en Magenta (02h)
        MOV DH,03h
        MOV DL,07h
        MOV BL,01h
        LEA SI,TEXT_MENU_TITLE
        CALL PRINT_COLOR_STRING

        MOV DH,05h
        MOV DL,0Dh
        MOV BL,02h
        LEA SI,TEXT_MENU_SUBTITLE
        CALL PRINT_COLOR_STRING

;       Opciones interactivas en Blanco (03h)
        MOV DH,09h
        MOV DL,0Ah
        MOV BL,03h
        LEA SI,TEXT_MENU_PLAY_2P
        CALL PRINT_COLOR_STRING

        MOV DH,0Bh
        MOV DL,0Ah
        MOV BL,03h
        LEA SI,TEXT_MENU_PLAY_AI
        CALL PRINT_COLOR_STRING

        MOV DH,0Dh
        MOV DL,0Ah
        MOV BL,03h
        LEA SI,TEXT_MENU_EXIT
        CALL PRINT_COLOR_STRING

;       Controles: encabezado Blanco, J1 en Cian (01h) y J2 en Magenta (02h)
        MOV DH,11h
        MOV DL,05h
        MOV BL,03h
        LEA SI,TEXT_MENU_CONTROLS
        CALL PRINT_COLOR_STRING

        MOV DH,13h
        MOV DL,05h
        MOV BL,01h
        LEA SI,TEXT_MENU_P1_CTRL
        CALL PRINT_COLOR_STRING

        MOV DH,15h
        MOV DL,05h
        MOV BL,02h
        LEA SI,TEXT_MENU_P2_CTRL
        CALL PRINT_COLOR_STRING

        CALL DRAW_MENU_CURSOR                       ;dibujar selector '>' en la opcion actual

;       Bucle interactivo: Flecha Arriba (48h), Flecha Abajo (50h), ENTER (1Ch)
        WAIT_MAIN_MENU_KEY:
            CMP KEY_STATE + 48h,1                   ;se presiono Flecha Arriba?
            JE MENU_MOVE_UP

            CMP KEY_STATE + 50h,1                   ;se presiono Flecha Abajo?
            JE MENU_MOVE_DOWN

            CMP KEY_STATE + 1Ch,1                   ;se presiono ENTER?
            JE MENU_CONFIRM_OPTION

            JMP WAIT_MAIN_MENU_KEY

        MENU_MOVE_UP:
            MOV KEY_STATE + 48h,0                   ;evitar multiples saltos en una pulsacion
            CMP MENU_SELECTION,00h                  ;esta en la primera opcion?
            JE MENU_WRAP_BOTTOM                     ;si es asi, bajar hasta SALIR (02h)
            DEC MENU_SELECTION                      ;subir una opcion
            JMP MENU_REFRESH_CURSOR

        MENU_WRAP_BOTTOM:
            MOV MENU_SELECTION,02h                  ;dar la vuelta a la ultima opcion
            JMP MENU_REFRESH_CURSOR

        MENU_MOVE_DOWN:
            MOV KEY_STATE + 50h,0                   ;evitar multiples saltos en una pulsacion
            CMP MENU_SELECTION,02h                  ;esta en la ultima opcion?
            JE MENU_WRAP_TOP                        ;si es asi, subir hasta JUGAR (00h)
            INC MENU_SELECTION                      ;bajar una opcion
            JMP MENU_REFRESH_CURSOR

        MENU_WRAP_TOP:
            MOV MENU_SELECTION,00h                  ;dar la vuelta a la primera opcion

		MENU_REFRESH_CURSOR:
            CALL DRAW_MENU_CURSOR                   ;actualizar posicion de '>' en pantalla
            CALL PLAY_SOUND_MENU_MOVE               ;sonido de navegacion en el menu
            JMP WAIT_MAIN_MENU_KEY

        MENU_CONFIRM_OPTION:
            CMP KEY_STATE + 1Ch,1                   ;esperar a que el usuario suelte ENTER
            JE MENU_CONFIRM_OPTION                  ;evita confirmar accidentalmente en el submenu
            CALL PLAY_SOUND_MENU_SELECT             ;sonido de confirmacion al pulsar ENTER

            CMP MENU_SELECTION,00h                  ;opcion 0 = JUGAR (2 JUGADORES)?
            JE MENU_START_TWO_PLAYERS
            CMP MENU_SELECTION,01h                  ;opcion 1 = JUGAR VS IA?
            JE MENU_OPEN_AI_SUBMENU

            MOV EXIT_FLAG,1                         ;opcion 2 = SALIR a MS-DOS
            RET

        MENU_START_TWO_PLAYERS:
            MOV GAME_MODE,00h                       ;establecer modo 2 jugadores
            CALL RESET_GAME_STATE                   ;iniciar marcadores y posiciones
            MOV CURRENT_SCENE,01h                   ;entrar a la cancha
            RET

        MENU_OPEN_AI_SUBMENU:
            MOV CURRENT_SCENE,03h                   ;abrir submenu de seleccion de nivel de IA
            RET

    DRAW_MAIN_MENU ENDP

    DRAW_MENU_CURSOR PROC NEAR                      ;borrar '>' previo y dibujarlo en la opcion activa

;       Limpiar las 3 posiciones posibles del cursor en columna 8 (filas 9, 11 y 13)
        MOV AH,02h
        MOV BH,00h
        MOV DH,09h
        MOV DL,08h
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,0Bh
        MOV DL,08h
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,0Dh
        MOV DL,08h
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

;       Determinar la fila donde dibujar '>' segun MENU_SELECTION
        CMP MENU_SELECTION,00h
        JE CURSOR_AT_ROW_0
        CMP MENU_SELECTION,01h
        JE CURSOR_AT_ROW_1
        MOV DH,0Dh                                  ;opcion 2 -> fila 13 (SALIR)
        JMP PRINT_MENU_ARROW

        CURSOR_AT_ROW_0:
            MOV DH,09h                              ;opcion 0 -> fila 9 (JUGAR 2 JUGADORES)
            JMP PRINT_MENU_ARROW

        CURSOR_AT_ROW_1:
            MOV DH,0Bh                              ;opcion 1 -> fila 11 (JUGAR VS IA)

        PRINT_MENU_ARROW:
            MOV DL,08h
            MOV BL,02h                              ;selector '>' en color Magenta
            LEA SI,TEXT_MENU_ARROW
            CALL PRINT_COLOR_STRING
            RET

    DRAW_MENU_CURSOR ENDP

    DRAW_AI_DIFFICULTY_MENU PROC NEAR               ;mostrar submenu interactivo para elegir dificultad de IA

        CALL CLEAR_SCREEN                           ;limpiar pantalla una sola vez (sin parpadeo)

;       Limpiar teclas de navegacion al entrar al submenu
        MOV KEY_STATE + 48h,0                       ;limpiar Flecha Arriba
        MOV KEY_STATE + 50h,0                       ;limpiar Flecha Abajo
        MOV KEY_STATE + 1Ch,0                       ;limpiar ENTER
        MOV KEY_STATE + 01h,0                       ;limpiar ESC

		MOV DH,04h
        MOV DL,09h
        MOV BL,01h                                  ;titulo en Cian
        LEA SI,TEXT_AI_MENU_TITLE
        CALL PRINT_COLOR_STRING

        MOV DH,06h
        MOV DL,09h
        MOV BL,02h                                  ;subtitulo en Magenta
        LEA SI,TEXT_AI_MENU_SUB
        CALL PRINT_COLOR_STRING

        MOV DH,0Ah
        MOV DL,0Dh
        MOV BL,01h                                  ;FACIL en Cian
        LEA SI,TEXT_AI_EASY
        CALL PRINT_COLOR_STRING

        MOV DH,0Ch
        MOV DL,0Dh
        MOV BL,03h                                  ;MEDIO en Blanco
        LEA SI,TEXT_AI_MEDIUM
        CALL PRINT_COLOR_STRING

        MOV DH,0Eh
        MOV DL,0Dh
        MOV BL,02h                                  ;DIFICIL en Magenta
        LEA SI,TEXT_AI_HARD
        CALL PRINT_COLOR_STRING

        MOV DH,11h
        MOV DL,0Dh
        MOV BL,03h                                  ;VOLVER AL MENU en Blanco
        LEA SI,TEXT_AI_BACK
        CALL PRINT_COLOR_STRING

        CALL DRAW_AI_CURSOR                         ;dibujar selector '>' en la dificultad actual

;       Bucle interactivo del submenu: Arriba (48h), Abajo (50h), ESC (01h), ENTER (1Ch)
        WAIT_AI_MENU_KEY:
            CMP KEY_STATE + 48h,1                   ;se presiono Flecha Arriba?
            JE AI_MENU_MOVE_UP

            CMP KEY_STATE + 50h,1                   ;se presiono Flecha Abajo?
            JE AI_MENU_MOVE_DOWN

            CMP KEY_STATE + 01h,1                   ;se presiono ESC?
            JE AI_MENU_GO_BACK

            CMP KEY_STATE + 1Ch,1                   ;se presiono ENTER?
            JE AI_MENU_CONFIRM

            JMP WAIT_AI_MENU_KEY

        AI_MENU_GO_BACK:
            CMP KEY_STATE + 01h,1                   ;esperar a que se suelte ESC
            JE AI_MENU_GO_BACK
            MOV CURRENT_SCENE,00h                   ;regresar al Menu Principal
            RET

        AI_MENU_MOVE_UP:
            MOV KEY_STATE + 48h,0                   ;evitar multiples saltos en una pulsacion
            CMP AI_DIFFICULTY_SELECTION,00h         ;esta en FACIL (00h)?
            JE AI_MENU_WRAP_BOTTOM                  ;dar la vuelta hacia VOLVER AL MENU (03h)
            DEC AI_DIFFICULTY_SELECTION
            JMP AI_MENU_REFRESH

        AI_MENU_WRAP_BOTTOM:
            MOV AI_DIFFICULTY_SELECTION,03h
            JMP AI_MENU_REFRESH

        AI_MENU_MOVE_DOWN:
            MOV KEY_STATE + 50h,0                   ;evitar multiples saltos en una pulsacion
            CMP AI_DIFFICULTY_SELECTION,03h         ;esta en VOLVER AL MENU (03h)?
            JE AI_MENU_WRAP_TOP                     ;dar la vuelta hacia FACIL (00h)
            INC AI_DIFFICULTY_SELECTION
            JMP AI_MENU_REFRESH

        AI_MENU_WRAP_TOP:
            MOV AI_DIFFICULTY_SELECTION,00h

		AI_MENU_REFRESH:
            CALL DRAW_AI_CURSOR                     ;actualizar posicion de '>' en el submenu
            CALL PLAY_SOUND_MENU_MOVE               ;sonido de navegacion en el submenu IA
            JMP WAIT_AI_MENU_KEY

        AI_MENU_CONFIRM:
            CMP KEY_STATE + 1Ch,1                   ;esperar a que el usuario suelte ENTER
            JE AI_MENU_CONFIRM
            CALL PLAY_SOUND_MENU_SELECT             ;sonido de confirmacion al elegir dificultad

            CMP AI_DIFFICULTY_SELECTION,00h         ;opcion 0 = FACIL?
            JE AI_SET_EASY
            CMP AI_DIFFICULTY_SELECTION,01h         ;opcion 1 = MEDIO?
            JE AI_SET_MEDIUM
            CMP AI_DIFFICULTY_SELECTION,02h         ;opcion 2 = DIFICIL?
            JE AI_SET_HARD

            MOV CURRENT_SCENE,00h                   ;opcion 3 = VOLVER AL MENU
            RET

        AI_SET_EASY:
            MOV AI_VELOCITY,3                       ;IA lenta (3 px/frame)
            MOV AI_DEADZONE,6                       ;reaccion menos precisa (+/- 6 px)
            MOV AI_ALLOW_JUMP,0                     ;no salta (solo recibe desde el suelo)
            JMP AI_START_MATCH

        AI_SET_MEDIUM:
            MOV AI_VELOCITY,4                       ;IA equilibrada (4 px/frame)
            MOV AI_DEADZONE,4                       ;precision intermedia (+/- 4 px)
            MOV AI_ALLOW_JUMP,1                     ;salta para rematar
            JMP AI_START_MATCH

        AI_SET_HARD:
            MOV AI_VELOCITY,6                       ;IA rapida (misma velocidad que el humano)
            MOV AI_DEADZONE,2                       ;precision alta (+/- 2 px)
            MOV AI_ALLOW_JUMP,1                     ;salta para rematar

        AI_START_MATCH:
            MOV GAME_MODE,01h                       ;activar modo 1 jugador vs IA
            CALL RESET_GAME_STATE                   ;reiniciar marcadores, jugadores y balon
            MOV CURRENT_SCENE,01h                   ;entrar a la cancha
            RET

    DRAW_AI_DIFFICULTY_MENU ENDP

    DRAW_AI_CURSOR PROC NEAR                        ;borrar '>' previo y dibujarlo en la dificultad activa

;       Limpiar las 4 posiciones posibles del cursor en columna 11 (filas 10, 12, 14 y 17)
        MOV AH,02h
        MOV BH,00h
        MOV DH,0Ah
        MOV DL,0Bh
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,0Ch
        MOV DL,0Bh
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,0Eh
        MOV DL,0Bh
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,11h
        MOV DL,0Bh
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

;       Determinar fila activa segun AI_DIFFICULTY_SELECTION
        CMP AI_DIFFICULTY_SELECTION,00h
        JE AI_CURSOR_ROW_0
        CMP AI_DIFFICULTY_SELECTION,01h
        JE AI_CURSOR_ROW_1
        CMP AI_DIFFICULTY_SELECTION,02h
        JE AI_CURSOR_ROW_2
        MOV DH,11h                                  ;opcion 3 -> fila 17 (VOLVER AL MENU)
        JMP PRINT_AI_ARROW

        AI_CURSOR_ROW_0:
            MOV DH,0Ah                              ;opcion 0 -> fila 10 (FACIL)
            JMP PRINT_AI_ARROW

        AI_CURSOR_ROW_1:
            MOV DH,0Ch                              ;opcion 1 -> fila 12 (MEDIO)
            JMP PRINT_AI_ARROW

        AI_CURSOR_ROW_2:
            MOV DH,0Eh                              ;opcion 2 -> fila 14 (DIFICIL)

        PRINT_AI_ARROW:
            MOV DL,0Bh
            MOV BL,02h                              ;selector '>' en Magenta
            LEA SI,TEXT_MENU_ARROW
            CALL PRINT_COLOR_STRING
            RET

    DRAW_AI_CURSOR ENDP

    DRAW_GAME_OVER_MENU PROC NEAR                   ;mostrar Game Over interactivo con flechas y ENTER

        CALL CLEAR_SCREEN                           ;limpiar pantalla una sola vez (sin parpadeo)

;       Reiniciar opcion por defecto a JUGAR DE NUEVO y limpiar teclas residuales
        MOV GAME_OVER_SELECTION,00h                 ;iniciar cursor en JUGAR DE NUEVO
        MOV KEY_STATE + 48h,0                       ;limpiar Flecha Arriba (evita salto residual de P2)
        MOV KEY_STATE + 50h,0                       ;limpiar Flecha Abajo
        MOV KEY_STATE + 1Ch,0                       ;limpiar ENTER

		MOV DH,04h
        MOV DL,0Bh
        MOV BL,02h                                  ;GAME OVER en Magenta
        LEA SI,TEXT_GAME_OVER_TITLE
        CALL PRINT_COLOR_STRING

        MOV DH,07h
        MOV DL,0Ah
        CMP WINNER_INDEX,01h
        JE SHOW_PLAYER_ONE_WINNER
        MOV BL,02h                                  ;victoria J2/IA en Magenta
        CMP GAME_MODE,01h
        JE SHOW_AI_WINNER
        LEA SI,TEXT_PLAYER_TWO_WINS
        JMP PRINT_WINNER_TEXT

        SHOW_AI_WINNER:
            LEA SI,TEXT_AI_WINS
            JMP PRINT_WINNER_TEXT

        SHOW_PLAYER_ONE_WINNER:
            MOV BL,01h                              ;victoria J1 en Cian
            LEA SI,TEXT_PLAYER_ONE_WINS

        PRINT_WINNER_TEXT:
            CALL PRINT_COLOR_STRING

;       Marcador final en Blanco (fila 10)
        MOV DH,0Ah
        MOV DL,09h
        MOV BL,03h
        LEA SI,TEXT_FINAL_SCORE
        CALL PRINT_COLOR_STRING

        MOV DH,0Ah
        MOV DL,19h                                  ;columna 25 (despues de "MARCADOR FINAL: ")
        MOV BL,01h                                  ;puntaje J1 en Cian
        LEA SI,TEXT_PLAYER_ONE_POINTS
        CALL PRINT_COLOR_STRING

        MOV DH,0Ah
        MOV DL,1Ah
        MOV BL,03h
        LEA SI,TEXT_SCORE_SEP
        CALL PRINT_COLOR_STRING

        MOV DH,0Ah
        MOV DL,1Dh
        MOV BL,02h                                  ;puntaje J2 en Magenta
        LEA SI,TEXT_PLAYER_TWO_POINTS
        CALL PRINT_COLOR_STRING

;       Opciones de Game Over en Blanco
        MOV DH,0Eh
        MOV DL,0Ch
        MOV BL,03h
        LEA SI,TEXT_GAME_OVER_RESTART
        CALL PRINT_COLOR_STRING

        MOV DH,10h
        MOV DL,0Ch
        MOV BL,03h
        LEA SI,TEXT_GAME_OVER_MENU
        CALL PRINT_COLOR_STRING

        MOV DH,12h
        MOV DL,0Ch
        MOV BL,03h
        LEA SI,TEXT_GAME_OVER_EXIT
        CALL PRINT_COLOR_STRING

       CALL DRAW_GAME_OVER_CURSOR                  ;dibujar selector '>' en JUGAR DE NUEVO
       CALL PLAY_SOUND_GAME_OVER                   ;fanfarria corta de victoria al llegar a 5 puntos
	   
;       Bucle interactivo de Game Over: Arriba (48h), Abajo (50h), ENTER (1Ch)
        WAIT_GAME_OVER_KEY:
            CMP KEY_STATE + 48h,1                   ;se presiono Flecha Arriba?
            JE GAME_OVER_MOVE_UP

            CMP KEY_STATE + 50h,1                   ;se presiono Flecha Abajo?
            JE GAME_OVER_MOVE_DOWN

            CMP KEY_STATE + 1Ch,1                   ;se presiono ENTER?
            JE GAME_OVER_CONFIRM

            JMP WAIT_GAME_OVER_KEY

        GAME_OVER_MOVE_UP:
            MOV KEY_STATE + 48h,0                   ;evitar multiples saltos en una pulsacion
            CMP GAME_OVER_SELECTION,00h             ;esta en JUGAR DE NUEVO (00h)?
            JE GAME_OVER_WRAP_BOTTOM                ;dar la vuelta hacia SALIR (02h)
            DEC GAME_OVER_SELECTION                 ;subir una opcion
            JMP GAME_OVER_REFRESH_CURSOR

        GAME_OVER_WRAP_BOTTOM:
            MOV GAME_OVER_SELECTION,02h
            JMP GAME_OVER_REFRESH_CURSOR

        GAME_OVER_MOVE_DOWN:
            MOV KEY_STATE + 50h,0                   ;evitar multiples saltos en una pulsacion
            CMP GAME_OVER_SELECTION,02h             ;esta en SALIR (02h)?
            JE GAME_OVER_WRAP_TOP                   ;dar la vuelta hacia JUGAR DE NUEVO (00h)
            INC GAME_OVER_SELECTION                 ;bajar una opcion
            JMP GAME_OVER_REFRESH_CURSOR

        GAME_OVER_WRAP_TOP:
            MOV GAME_OVER_SELECTION,00h

		GAME_OVER_REFRESH_CURSOR:
            CALL DRAW_GAME_OVER_CURSOR              ;actualizar posicion de '>' en Game Over
            CALL PLAY_SOUND_MENU_MOVE               ;sonido de navegacion en Game Over
            JMP WAIT_GAME_OVER_KEY

        GAME_OVER_CONFIRM:
            CMP KEY_STATE + 1Ch,1                   ;esperar a que el usuario suelte ENTER
            JE GAME_OVER_CONFIRM                    ;evita confirmar accidentalmente al volver al menu
            CALL PLAY_SOUND_MENU_SELECT             ;sonido de confirmacion al pulsar ENTER

            CMP GAME_OVER_SELECTION,00h             ;opcion 0 = JUGAR DE NUEVO?
            JE GAME_OVER_RESTART
            CMP GAME_OVER_SELECTION,01h             ;opcion 1 = MENU PRINCIPAL?
            JE GAME_OVER_TO_MENU

            MOV EXIT_FLAG,1                         ;opcion 2 = SALIR a MS-DOS
            RET

        GAME_OVER_RESTART:
            CALL RESET_GAME_STATE                   ;reiniciar puntos, jugadores y balon (conserva nivel IA)
            MOV CURRENT_SCENE,01h                   ;volver directamente a jugar
            RET

        GAME_OVER_TO_MENU:
            MOV CURRENT_SCENE,00h                   ;volver al Menu Principal
            RET

    DRAW_GAME_OVER_MENU ENDP

    DRAW_GAME_OVER_CURSOR PROC NEAR                 ;borrar '>' previo y dibujarlo en la opcion de Game Over

;       Limpiar las 3 posiciones posibles del cursor en columna 10 (filas 14, 16 y 18)
        MOV AH,02h
        MOV BH,00h
        MOV DH,0Eh
        MOV DL,0Ah
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,10h
        MOV DL,0Ah
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

        MOV AH,02h
        MOV BH,00h
        MOV DH,12h
        MOV DL,0Ah
        INT 10h
        MOV AH,09h
        LEA DX,TEXT_MENU_BLANK
        INT 21h

;       Determinar fila activa segun GAME_OVER_SELECTION
        CMP GAME_OVER_SELECTION,00h
        JE GO_CURSOR_ROW_0
        CMP GAME_OVER_SELECTION,01h
        JE GO_CURSOR_ROW_1
        MOV DH,12h                                  ;opcion 2 -> fila 18 (SALIR)
        JMP PRINT_GO_ARROW

        GO_CURSOR_ROW_0:
            MOV DH,0Eh                              ;opcion 0 -> fila 14 (JUGAR DE NUEVO)
            JMP PRINT_GO_ARROW

        GO_CURSOR_ROW_1:
            MOV DH,10h                              ;opcion 1 -> fila 16 (MENU PRINCIPAL)

		PRINT_GO_ARROW:
            MOV DL,0Ah
            MOV BL,02h                              ;selector '>' en Magenta
            LEA SI,TEXT_MENU_ARROW
            CALL PRINT_COLOR_STRING
            RET

    DRAW_GAME_OVER_CURSOR ENDP

    RESET_GAME_STATE PROC NEAR                      ;reiniciar marcadores, jugadores y balon para partida nueva

        MOV PLAYER_ONE_POINTS,00h                   ;reiniciar puntos del jugador uno a 0
        MOV PLAYER_TWO_POINTS,00h                   ;reiniciar puntos del jugador dos a 0
        CALL UPDATE_TEXT_PLAYER_ONE_POINTS          ;actualizar cadena ASCII del marcador uno a '0'
        CALL UPDATE_TEXT_PLAYER_TWO_POINTS          ;actualizar cadena ASCII del marcador dos a '0'

        MOV PLAYER_ONE_X,63                        ;restaurar posicion inicial del jugador uno
        MOV AX,PLAYER_GROUND_Y
        MOV PLAYER_ONE_Y,AX                         ;colocar jugador uno en el suelo
        MOV PLAYER_ONE_VY,0                         ;detener salto

        MOV PLAYER_TWO_X,225                        ;restaurar posicion inicial del jugador dos
        MOV AX,PLAYER_GROUND_Y
        MOV PLAYER_TWO_Y,AX                         ;colocar jugador dos en el suelo
        MOV PLAYER_TWO_VY,0                         ;detener salto

        MOV BALL_ORIGINAL_X,71                     ;saque inicial sobre la cancha izquierda
        CALL RESET_BALL_POSITION                    ;reiniciar posicion y velocidad del balon
        MOV COURT_DRAWN,00h                         ;forzar dibujado inicial de cancha al entrar a partida
		RET

    RESET_GAME_STATE ENDP

    MOVE_BALL PROC NEAR                             ;procesar movimiento, gravedad, bordes y puntuacion del balon

;       Mover el balon horizontalmente
        MOV AX,BALL_VELOCITY_X
        ADD BALL_X,AX                               ;BALL_X = BALL_X + BALL_VELOCITY_X

;       Verificar si el balon golpeo la pared izquierda (BALL_X < WINDOW_BOUNDS)
        MOV AX,WINDOW_BOUNDS
        CMP BALL_X,AX                               ;compara BALL_X con el limite izquierdo
        JGE CHECK_RIGHT_BOUNDARY                    ;si es mayor o igual, revisar limite derecho
        MOV BALL_X,AX                               ;evitar que quede fuera del borde izquierdo
        NEG BALL_VELOCITY_X                         ;invertir velocidad horizontal hacia la derecha
        CALL PLAY_SOUND_BOUNCE
		JMP APPLY_BALL_GRAVITY

;       Verificar si el balon golpeo la pared derecha
        CHECK_RIGHT_BOUNDARY:
            MOV AX,WINDOW_WIDTH
            SUB AX,BALL_SIZE
            SUB AX,WINDOW_BOUNDS
            CMP BALL_X,AX                           ;compara BALL_X con el limite derecho
            JLE APPLY_BALL_GRAVITY                  ;si es menor o igual, pasar a la gravedad
            MOV BALL_X,AX                           ;evitar que quede fuera del borde derecho
            NEG BALL_VELOCITY_X                     ;invertir velocidad horizontal hacia la izquierda
			CALL PLAY_SOUND_BOUNCE
;       Aplicar gravedad parabolica al balon (acelera +1 cada 2 fotogramas)
        APPLY_BALL_GRAVITY:
            INC GRAVITY_COUNTER                     ;contar fotograma transcurrido
            CMP GRAVITY_COUNTER,2                   ;ya pasaron 2 fotogramas?
            JL MOVE_BALL_VERTICALLY                 ;si aun no, mantener velocidad vertical actual
            MOV GRAVITY_COUNTER,0                   ;reiniciar contador de gravedad
            CMP BALL_VELOCITY_Y,9                   ;limitar velocidad maxima de caida a 9 px/frame
            JGE MOVE_BALL_VERTICALLY
            INC BALL_VELOCITY_Y                     ;incrementar velocidad hacia abajo (gravedad)

;       Mover el balon verticalmente
        MOVE_BALL_VERTICALLY:
            MOV AX,BALL_VELOCITY_Y
            ADD BALL_Y,AX                           ;BALL_Y = BALL_Y + BALL_VELOCITY_Y

;       Verificar si el balon golpeo el techo debajo del marcador (BALL_Y < TOP_BOUNDARY)
        MOV AX,TOP_BOUNDARY
        CMP BALL_Y,AX                               ;compara BALL_Y con el limite superior
        JGE CHECK_FLOOR_BOUNDARY                    ;si es mayor o igual, verificar el suelo
        MOV BALL_Y,AX                               ;fijar debajo de la linea del techo
        NEG BALL_VELOCITY_Y                         ;invertir velocidad vertical hacia abajo
        CALL PLAY_SOUND_BOUNCE
		RET

;       Verificar si el balon toco el suelo (BALL_Y >= FLOOR_Y - BALL_SIZE)
        CHECK_FLOOR_BOUNDARY:
            MOV AX,FLOOR_Y
            SUB AX,BALL_SIZE
            CMP BALL_Y,AX                           ;compara la base del balon con la linea del suelo
            JL EXIT_MOVE_BALL                       ;si aun esta en el aire, terminar

            MOV AX,BALL_X
            ADD AX,8                                ;calcular centro X aproximado del balon
            CMP AX,NET_X                            ;compara el centro X del balon con la red central
            JL GIVE_POINT_TO_PLAYER_TWO             ;si cayo a la izquierda, dar punto al jugador dos
            JMP GIVE_POINT_TO_PLAYER_ONE            ;si cayo a la derecha, dar punto al jugador uno

        EXIT_MOVE_BALL:
            RET

        GIVE_POINT_TO_PLAYER_ONE:                   ;dar un punto al jugador uno y verificar victoria
            INC PLAYER_ONE_POINTS                   ;incrementar puntos del jugador uno
            MOV BALL_ORIGINAL_X,71                  ;preparar siguiente saque sobre cancha izquierda
            CALL RESET_BALL_POSITION                ;reiniciar posicion y velocidades del balon
            CALL UPDATE_TEXT_PLAYER_ONE_POINTS      ;actualizar cadena ASCII del marcador uno
			CALL DRAW_UI
            CMP PLAYER_ONE_POINTS,05h               ;verificar si este jugador alcanzo 5 puntos
            JGE PLAYER_ONE_WINS                     ;si tiene 5 o mas puntos, gana el jugador uno
			CALL PLAY_SOUND_SCORE
		   RET

        PLAYER_ONE_WINS:
            MOV WINNER_INDEX,01h                    ;registrar ganador = jugador uno
            MOV CURRENT_SCENE,02h                   ;cambiar a pantalla de Game Over (conservando marcador)
            RET

        GIVE_POINT_TO_PLAYER_TWO:                   ;dar un punto al jugador dos y verificar victoria
            INC PLAYER_TWO_POINTS                   ;incrementar puntos del jugador dos
            MOV BALL_ORIGINAL_X,225                ;preparar siguiente saque sobre cancha derecha
            CALL RESET_BALL_POSITION                ;reiniciar posicion y velocidades del balon
            CALL UPDATE_TEXT_PLAYER_TWO_POINTS      ;actualizar cadena ASCII del marcador dos
			CALL DRAW_UI
            CMP PLAYER_TWO_POINTS,05h               ;verificar si este jugador alcanzo 5 puntos
            JGE PLAYER_TWO_WINS                     ;si tiene 5 o mas puntos, gana el jugador dos
            CALL PLAY_SOUND_SCORE					;sonido de puntaje
			RET

        PLAYER_TWO_WINS:
            MOV WINNER_INDEX,02h                    ;registrar ganador = jugador dos / IA
            MOV CURRENT_SCENE,02h                   ;cambiar a pantalla de Game Over (conservando marcador)
            RET

    MOVE_BALL ENDP

    RESET_BALL_POSITION PROC NEAR                   ;reiniciar la posicion y velocidad del balon al saque
        MOV AX,BALL_ORIGINAL_X
        MOV BALL_X,AX                               ;restaurar posicion X de saque

        MOV AX,BALL_ORIGINAL_Y
        MOV BALL_Y,AX                               ;restaurar posicion Y de saque

        MOV AX,BALL_INITIAL_VX
        MOV BALL_VELOCITY_X,AX                      ;reiniciar velocidad horizontal

        MOV AX,BALL_INITIAL_VY
        MOV BALL_VELOCITY_Y,AX                      ;reiniciar velocidad vertical

        MOV GRAVITY_COUNTER,0                       ;reiniciar contador de gravedad
        RET
    RESET_BALL_POSITION ENDP

    MOVE_PLAYERS PROC NEAR                          ;leer matriz KEY_STATE para P1 y delegar P2 (teclado o IA)

;       Verificar tecla ESC (scan code 01h) para volver al Menu Principal
        CMP KEY_STATE + 01h,1                       ;esta pulsada la tecla ESC?
        JNE CHECK_PLAYER_ONE_LEFT
        MOV KEY_STATE + 01h,0                       ;limpiar estado de ESC
        MOV CURRENT_SCENE,00h                       ;volver al Menu Principal
        RET

;       Verificar movimiento continuo a la izquierda del jugador uno ('Z' = scan code 2Ch)
        CHECK_PLAYER_ONE_LEFT:
            CMP KEY_STATE + 2Ch,1                   ;esta mantenida la tecla Z?
            JNE CHECK_PLAYER_ONE_RIGHT
            MOV AX,PLAYER_VELOCITY
            SUB PLAYER_ONE_X,AX                     ;desplazar jugador uno hacia la izquierda
            MOV AX,WINDOW_BOUNDS
            CMP PLAYER_ONE_X,AX                     ;verificar limite con pared izquierda
            JGE CHECK_PLAYER_ONE_RIGHT
            MOV PLAYER_ONE_X,AX                     ;fijar en el borde izquierdo

;       Verificar movimiento continuo a la derecha del jugador uno ('C' = scan code 2Eh)
        CHECK_PLAYER_ONE_RIGHT:
            CMP KEY_STATE + 2Eh,1                   ;esta mantenida la tecla C?
            JNE CHECK_PLAYER_ONE_JUMP
            MOV AX,PLAYER_VELOCITY
            ADD PLAYER_ONE_X,AX                     ;desplazar jugador uno hacia la derecha
            MOV AX,NET_X
            SUB AX,PLAYER_WIDTH                     ;limite derecho = borde izquierdo de la red
            CMP PLAYER_ONE_X,AX
            JLE CHECK_PLAYER_ONE_JUMP
            MOV PLAYER_ONE_X,AX                     ;impedir que cruce la red central

;       Verificar salto del jugador uno ('X' = scan code 2Dh)
        CHECK_PLAYER_ONE_JUMP:
            CMP KEY_STATE + 2Dh,1                   ;esta pulsada la tecla X?
            JNE CHECK_PLAYER_TWO_CONTROL
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_ONE_Y,AX                     ;verificar si esta apoyado en el suelo
            JNE CHECK_PLAYER_TWO_CONTROL            ;si ya esta en el aire, evitar doble salto
            MOV AX,PLAYER_JUMP_VY
            MOV PLAYER_ONE_VY,AX                    ;asignar impulso vertical de salto

;       Decidir si el jugador dos lo controla la IA o las flechas del teclado
        CHECK_PLAYER_TWO_CONTROL:
            CMP GAME_MODE,01h                       ;esta activo el modo 1 jugador vs IA?
            JNE CHECK_PLAYER_TWO_LEFT               ;si es modo 2 jugadores, leer flechas
            CALL MOVE_PLAYER_TWO_AI                 ;si es modo IA, ejecutar inteligencia artificial
            RET

;       Verificar movimiento continuo a la izquierda del jugador dos (Flecha Izquierda = 4Bh)
        CHECK_PLAYER_TWO_LEFT:
            CMP KEY_STATE + 4Bh,1                   ;esta mantenida Flecha Izquierda?
            JNE CHECK_PLAYER_TWO_RIGHT
            MOV AX,PLAYER_VELOCITY
            SUB PLAYER_TWO_X,AX                     ;desplazar jugador dos hacia la izquierda
            MOV AX,NET_X
            ADD AX,NET_WIDTH                        ;limite izquierdo = borde derecho de la red
            CMP PLAYER_TWO_X,AX
            JGE CHECK_PLAYER_TWO_RIGHT
            MOV PLAYER_TWO_X,AX                     ;impedir que cruce la red central

;       Verificar movimiento continuo a la derecha del jugador dos (Flecha Derecha = 4Dh)
        CHECK_PLAYER_TWO_RIGHT:
            CMP KEY_STATE + 4Dh,1                   ;esta mantenida Flecha Derecha?
            JNE CHECK_PLAYER_TWO_JUMP
            MOV AX,PLAYER_VELOCITY
            ADD PLAYER_TWO_X,AX                     ;desplazar jugador dos hacia la derecha
            MOV AX,WINDOW_WIDTH
            SUB AX,PLAYER_WIDTH
            SUB AX,WINDOW_BOUNDS                    ;limite derecho = pared derecha
            CMP PLAYER_TWO_X,AX
            JLE CHECK_PLAYER_TWO_JUMP
            MOV PLAYER_TWO_X,AX                     ;fijar en el borde derecho

;       Verificar salto del jugador dos (Flecha Arriba = 48h)
        CHECK_PLAYER_TWO_JUMP:
            CMP KEY_STATE + 48h,1                   ;esta pulsada Flecha Arriba?
            JNE EXIT_MOVE_PLAYERS
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_TWO_Y,AX                     ;solo permitir salto desde el suelo
            JNE EXIT_MOVE_PLAYERS
            MOV AX,PLAYER_JUMP_VY
            MOV PLAYER_TWO_VY,AX                    ;asignar impulso vertical de salto

        EXIT_MOVE_PLAYERS:
            RET

    MOVE_PLAYERS ENDP

    MOVE_PLAYER_TWO_AI PROC NEAR                    ;controlar al jugador dos mediante IA segun dificultad

;       Si el balon esta en cancha izquierda, volver al centro defensivo (X = 231)
        MOV AX,BALL_X
        ADD AX,8                                    ;calcular centro X del balon
        CMP AX,NET_X                                ;el balon esta del lado izquierdo de la red?
        JL AI_DEFEND_CENTER

;       Si el balon esta en cancha derecha, alinearse en BALL_X para devolverlo hacia la izquierda
        MOV BX,BALL_X                               ;BX = objetivo X (desfasado a la derecha del centro)
        JMP AI_MOVE_HORIZONTAL

        AI_DEFEND_CENTER:
            MOV BX,225                             ;posicion defensiva centrada en cancha derecha

        AI_MOVE_HORIZONTAL:
;       Zona muerta dinamica segun dificultad elegida (AI_DEADZONE)
            MOV AX,PLAYER_TWO_X
            ADD AX,AI_DEADZONE                      ;PLAYER_TWO_X + AI_DEADZONE < objetivo?
            CMP AX,BX
            JL AI_MOVE_RIGHT                        ;desplazar IA hacia la derecha

            MOV AX,PLAYER_TWO_X
            SUB AX,AI_DEADZONE                      ;PLAYER_TWO_X - AI_DEADZONE > objetivo?
            CMP AX,BX
            JG AI_MOVE_LEFT                         ;desplazar IA hacia la izquierda
            JMP AI_CHECK_JUMP                       ;ya esta alineada, evaluar si debe saltar

        AI_MOVE_LEFT:
            MOV AX,AI_VELOCITY
            SUB PLAYER_TWO_X,AX                     ;mover IA hacia la izquierda
            MOV AX,NET_X
            ADD AX,NET_WIDTH                        ;limite izquierdo = borde derecho de la red
            CMP PLAYER_TWO_X,AX
            JGE AI_CHECK_JUMP
            MOV PLAYER_TWO_X,AX                     ;impedir que cruce la red central
            JMP AI_CHECK_JUMP

        AI_MOVE_RIGHT:
            MOV AX,AI_VELOCITY
            ADD PLAYER_TWO_X,AX                     ;mover IA hacia la derecha
            MOV AX,WINDOW_WIDTH
            SUB AX,PLAYER_WIDTH
            SUB AX,WINDOW_BOUNDS                    ;limite derecho = pared derecha
            CMP PLAYER_TWO_X,AX
            JLE AI_CHECK_JUMP
            MOV PLAYER_TWO_X,AX                     ;fijar en el borde derecho

        AI_CHECK_JUMP:
;       Comprobar si la dificultad seleccionada permite remates en salto
            CMP AI_ALLOW_JUMP,1                     ;0 = facil (no salta), 1 = medio/dificil (salta)
            JNE EXIT_PLAYER_TWO_AI

;       Saltar para rematar solo si esta en el suelo y el balon cae cerca en su cancha
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_TWO_Y,AX                     ;esta apoyada en el suelo?
            JNE EXIT_PLAYER_TWO_AI

            MOV AX,BALL_X
            CMP AX,NET_X                            ;el balon esta en cancha derecha?
            JL EXIT_PLAYER_TWO_AI

            CMP BALL_VELOCITY_Y,0                   ;el balon esta cayendo (VY > 0)?
            JLE EXIT_PLAYER_TWO_AI

            CMP BALL_Y,90                          ;esta lo suficientemente bajo para rematar?
            JL EXIT_PLAYER_TWO_AI
            CMP BALL_Y,150                          ;no esta ya demasiado cerca del suelo?
            JG EXIT_PLAYER_TWO_AI

            MOV AX,BALL_X
            SUB AX,PLAYER_TWO_X                     ;distancia horizontal relativa con signo
            CMP AX,-20                              ;esta demasiado a la izquierda?
            JL EXIT_PLAYER_TWO_AI
            CMP AX,26                               ;esta demasiado a la derecha?
            JG EXIT_PLAYER_TWO_AI

            MOV AX,PLAYER_JUMP_VY
            MOV PLAYER_TWO_VY,AX                    ;ejecutar salto de remate de la IA

        EXIT_PLAYER_TWO_AI:
            RET

    MOVE_PLAYER_TWO_AI ENDP

    UPDATE_PLAYERS_PHYSICS PROC NEAR                ;aplicar gravedad y aterrizaje a ambos jugadores

;       Actualizar salto del jugador uno
        MOV AX,PLAYER_ONE_Y
        CMP AX,PLAYER_GROUND_Y                      ;esta el jugador uno en el aire?
        JL PLAYER_ONE_IN_AIR
        CMP PLAYER_ONE_VY,0                         ;tiene impulso vertical activo?
        JE CHECK_PLAYER_TWO_PHYSICS

        PLAYER_ONE_IN_AIR:
            MOV AX,PLAYER_ONE_VY
            ADD PLAYER_ONE_Y,AX                     ;actualizar posicion vertical
            INC PLAYER_ONE_VY                       ;aplicar gravedad (+1 por fotograma)
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_ONE_Y,AX                     ;ya aterrizo en el suelo?
            JL CHECK_PLAYER_TWO_PHYSICS
            MOV PLAYER_ONE_Y,AX                     ;fijar exactamente en el suelo
            MOV PLAYER_ONE_VY,0                     ;detener velocidad vertical

;       Actualizar salto del jugador dos
        CHECK_PLAYER_TWO_PHYSICS:
            MOV AX,PLAYER_TWO_Y
            CMP AX,PLAYER_GROUND_Y                  ;esta el jugador dos en el aire?
            JL PLAYER_TWO_IN_AIR
            CMP PLAYER_TWO_VY,0
            JE EXIT_PLAYERS_PHYSICS

        PLAYER_TWO_IN_AIR:
            MOV AX,PLAYER_TWO_VY
            ADD PLAYER_TWO_Y,AX                     ;actualizar posicion vertical
            INC PLAYER_TWO_VY                       ;aplicar gravedad (+1 por fotograma)
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_TWO_Y,AX                     ;ya aterrizo en el suelo?
            JL EXIT_PLAYERS_PHYSICS
            MOV PLAYER_TWO_Y,AX                     ;fijar exactamente en el suelo
            MOV PLAYER_TWO_VY,0                     ;detener velocidad vertical

        EXIT_PLAYERS_PHYSICS:
            RET

    UPDATE_PLAYERS_PHYSICS ENDP

    CHECK_NET_COLLISION PROC NEAR                   ;verificar colision AABB entre el balon y la red central

;       4 condiciones AABB donde NO existe colision con la red
        MOV AX,BALL_X
        ADD AX,BALL_SIZE
        CMP AX,NET_X                                ;borde derecho del balon <= borde izquierdo de la red?
        JLE NO_NET_COLLISION

        MOV AX,NET_X
        ADD AX,NET_WIDTH
        CMP BALL_X,AX                               ;borde izquierdo del balon >= borde derecho de la red?
        JGE NO_NET_COLLISION

        MOV AX,BALL_Y
        ADD AX,BALL_SIZE
        CMP AX,NET_Y                                ;borde inferior del balon <= borde superior de la red?
        JLE NO_NET_COLLISION

        MOV AX,NET_Y
        ADD AX,NET_HEIGHT
        CMP BALL_Y,AX                               ;borde superior del balon >= borde inferior de la red?
        JGE NO_NET_COLLISION

        JMP PROCESS_NET_COLLISION

        NO_NET_COLLISION:
            RET

        PROCESS_NET_COLLISION:
;       Comprobar si el balon golpeo la cinta superior de la red cayendo
            MOV AX,BALL_Y
            ADD AX,BALL_SIZE
            MOV BX,NET_Y
            ADD BX,9                                ;margen superior igual a la velocidad max de caida
            CMP AX,BX
            JG NET_SIDE_COLLISION
            CMP BALL_VELOCITY_Y,0
            JL NET_SIDE_COLLISION
			
			MOV AX,NET_Y
            SUB AX,BALL_SIZE
            MOV BALL_Y,AX                           ;colocar el balon encima de la red
            MOV BALL_VELOCITY_Y,-5                  ;rebote suave hacia arriba
            CMP BALL_VELOCITY_X,0                   ;el balon cayo completamente vertical sobre la red?
            JNE NET_TOP_BOUNCE_DONE
            CALL GET_RANDOM_BOUNCE_VX               ;desviar aleatoriamente (-3,-2,+2,+3) hacia un lado
            MOV BALL_VELOCITY_X,AX
        NET_TOP_BOUNCE_DONE:
            MOV GRAVITY_COUNTER,0
			CALL PLAY_SOUND_BOUNCE
            RET

        NET_SIDE_COLLISION:
;       Comparar centro X del balon contra el centro X de la red
            MOV AX,BALL_X
            MOV BX,BALL_SIZE
            SAR BX,1                                ;BX = BALL_SIZE / 2
            ADD AX,BX                               ;AX = centro X del balon

            MOV BX,NET_X
            ADD BX,2                                ;BX = centro X de la red
            CMP AX,BX
            JGE NET_RIGHT_SIDE_HIT

            MOV AX,NET_X
            SUB AX,BALL_SIZE
            MOV BALL_X,AX                           ;expulsar balon hacia la izquierda de la red
            CMP BALL_VELOCITY_X,0
            JLE EXIT_NET_COLLISION
            NEG BALL_VELOCITY_X                     ;invertir velocidad hacia la izquierda
            CALL PLAY_SOUND_BOUNCE
			RET

        NET_RIGHT_SIDE_HIT:
            MOV AX,NET_X
            ADD AX,NET_WIDTH
            MOV BALL_X,AX                           ;expulsar balon hacia la derecha de la red
            CMP BALL_VELOCITY_X,0
            JGE EXIT_NET_COLLISION
            NEG BALL_VELOCITY_X                     ;invertir velocidad hacia la derecha
			CALL PLAY_SOUND_BOUNCE
			
        EXIT_NET_COLLISION:
            RET

    CHECK_NET_COLLISION ENDP

    CHECK_PLAYER_ONE_COLLISION PROC NEAR            ;verificar colision AABB, angulo y remate con jugador uno

;       4 condiciones AABB donde NO existe colision con el jugador uno
        MOV AX,BALL_X
        ADD AX,BALL_SIZE
        CMP AX,PLAYER_ONE_X
        JLE NO_PLAYER_ONE_COLLISION

        MOV AX,PLAYER_ONE_X
        ADD AX,PLAYER_WIDTH
        CMP BALL_X,AX
        JGE NO_PLAYER_ONE_COLLISION

        MOV AX,BALL_Y
        ADD AX,BALL_SIZE
        CMP AX,PLAYER_ONE_Y
        JLE NO_PLAYER_ONE_COLLISION

        MOV AX,PLAYER_ONE_Y
        ADD AX,PLAYER_HEIGHT
        CMP BALL_Y,AX
        JGE NO_PLAYER_ONE_COLLISION

        JMP PROCESS_PLAYER_ONE_HIT

        NO_PLAYER_ONE_COLLISION:
            RET

        PROCESS_PLAYER_ONE_HIT:
;       Calcular direccion horizontal segun zona de la cabeza golpeada
            MOV AX,BALL_X
            MOV BX,BALL_SIZE
            SAR BX,1
            ADD AX,BX                               ;AX = centro X del balon

            MOV BX,PLAYER_WIDTH
            SAR BX,1
            ADD BX,PLAYER_ONE_X                     ;BX = centro X del jugador uno

            SUB AX,BX                               ;diferencia con signo (<0 izq, >0 der)
            SAR AX,1                                ;dividir entre 2 conservando signo
            SAR AX,1								;dividir entre 4 para cabeza ancha de 32px
			CMP AX,0                                ;el impacto coincidio con el centro exacto (VX = 0)?
            JNE STORE_PLAYER_ONE_VX                 ;si no es cero, conservar direccion calculada
            CALL GET_RANDOM_BOUNCE_VX               ;si es cero, asignar rebote horizontal aleatorio
        STORE_PLAYER_ONE_VX:
            MOV BALL_VELOCITY_X,AX                  ;asignar nueva velocidad horizontal
		   
;       Determinar potencia segun si el jugador uno esta en el suelo o saltando
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_ONE_Y,AX
            JL PLAYER_ONE_JUMP_SPIKE                ;si esta en el aire, aplicar cabezazo potente

   		    MOV BALL_VELOCITY_Y,-6                  ;parado en el suelo: rebote suave
			CALL PLAY_SOUND_BOUNCE
            JMP SEPARATE_BALL_PLAYER_ONE

        PLAYER_ONE_JUMP_SPIKE:
            MOV BALL_VELOCITY_Y,-9                  ;saltando: remate alto y rapido
			CALL PLAY_SOUND_SPIKE
            CMP BALL_VELOCITY_X,0
            JG BOOST_P1_RIGHT
            JL BOOST_P1_LEFT
            JMP SEPARATE_BALL_PLAYER_ONE

        BOOST_P1_RIGHT:
            ADD BALL_VELOCITY_X,2                   ;impulso extra hacia la derecha
            JMP SEPARATE_BALL_PLAYER_ONE

        BOOST_P1_LEFT:
            SUB BALL_VELOCITY_X,2                   ;impulso extra hacia la izquierda

        SEPARATE_BALL_PLAYER_ONE:
            MOV AX,PLAYER_ONE_Y
            SUB AX,BALL_SIZE
            MOV BALL_Y,AX                           ;separar balon sobre la cabeza para evitar doble choque
            MOV GRAVITY_COUNTER,0
            RET

    CHECK_PLAYER_ONE_COLLISION ENDP

    CHECK_PLAYER_TWO_COLLISION PROC NEAR            ;verificar colision AABB, angulo y remate con jugador dos

;       4 condiciones AABB donde NO existe colision con el jugador dos
        MOV AX,BALL_X
        ADD AX,BALL_SIZE
        CMP AX,PLAYER_TWO_X
        JLE NO_PLAYER_TWO_COLLISION

        MOV AX,PLAYER_TWO_X
        ADD AX,PLAYER_WIDTH
        CMP BALL_X,AX
        JGE NO_PLAYER_TWO_COLLISION

        MOV AX,BALL_Y
        ADD AX,BALL_SIZE
        CMP AX,PLAYER_TWO_Y
        JLE NO_PLAYER_TWO_COLLISION

        MOV AX,PLAYER_TWO_Y
        ADD AX,PLAYER_HEIGHT
        CMP BALL_Y,AX
        JGE NO_PLAYER_TWO_COLLISION

        JMP PROCESS_PLAYER_TWO_HIT

        NO_PLAYER_TWO_COLLISION:
            RET

        PROCESS_PLAYER_TWO_HIT:
;       Calcular direccion horizontal segun zona de la cabeza golpeada
            MOV AX,BALL_X
            MOV BX,BALL_SIZE
            SAR BX,1
            ADD AX,BX                               ;AX = centro X del balon

            MOV BX,PLAYER_WIDTH
            SAR BX,1
            ADD BX,PLAYER_TWO_X                     ;BX = centro X del jugador dos

			SUB AX,BX                               ;diferencia con signo (<0 izq, >0 der)
            SAR AX,1                                ;dividir entre 2 conservando signo
            CMP AX,0                                ;el impacto coincidio con el centro exacto (VX = 0)?
            JNE STORE_PLAYER_TWO_VX                 ;si no es cero, conservar direccion calculada
            CALL GET_RANDOM_BOUNCE_VX               ;si es cero, asignar rebote horizontal aleatorio
        STORE_PLAYER_TWO_VX:
            MOV BALL_VELOCITY_X,AX                  ;asignar nueva velocidad horizontal

;       Determinar potencia segun si el jugador dos esta en el suelo o saltando
            MOV AX,PLAYER_GROUND_Y
            CMP PLAYER_TWO_Y,AX
            JL PLAYER_TWO_JUMP_SPIKE                ;si esta en el aire, aplicar cabezazo potente

            MOV BALL_VELOCITY_Y,-6                  ;parado en el suelo: rebote suave
			CALL PLAY_SOUND_BOUNCE
            JMP SEPARATE_BALL_PLAYER_TWO

        PLAYER_TWO_JUMP_SPIKE:
            MOV BALL_VELOCITY_Y,-9                  ;saltando: remate alto y rapido
			CALL PLAY_SOUND_SPIKE
            CMP BALL_VELOCITY_X,0
            JG BOOST_P2_RIGHT
            JL BOOST_P2_LEFT
            JMP SEPARATE_BALL_PLAYER_TWO

        BOOST_P2_RIGHT:
            ADD BALL_VELOCITY_X,2                   ;impulso extra hacia la derecha
            JMP SEPARATE_BALL_PLAYER_TWO

        BOOST_P2_LEFT:
            SUB BALL_VELOCITY_X,2                   ;impulso extra hacia la izquierda

        SEPARATE_BALL_PLAYER_TWO:
            MOV AX,PLAYER_TWO_Y
            SUB AX,BALL_SIZE
            MOV BALL_Y,AX                           ;separar balon sobre la cabeza para evitar doble choque
            MOV GRAVITY_COUNTER,0
            RET

    CHECK_PLAYER_TWO_COLLISION ENDP

GET_RANDOM_BOUNCE_VX PROC NEAR                  ;generar velocidad X aleatoria (-3,-2,+2,+3) con el PIT 8253

;       Capturar el contador actual del Canal 0 del PIT 8253 sin alterar el reloj
        MOV AL,00h                                  ;comando latch para el Canal 0 del PIT
        OUT 43h,AL                                  ;enviar comando al puerto de control 43h
        IN AL,40h                                   ;leer byte bajo (LSB) del contador hardware
        MOV BL,AL                                   ;guardar LSB en BL
        IN AL,40h                                   ;leer byte alto (MSB) para dejar el PIT sincronizado
        XOR BL,AL                                   ;mezclar LSB y MSB
        XOR BL,TIME_AUX                             ;mezclar tambien con las centesimas del reloj DOS

;       Usar bit 1 para elegir magnitud (2 o 3) y bit 0 para elegir signo (- o +)
        MOV AX,2                                    ;velocidad horizontal base = 2 px/frame
        TEST BL,02h                                 ;comprobar bit 1 de entropia
        JZ CHECK_RANDOM_BOUNCE_SIGN
        MOV AX,3                                    ;si bit 1 es 1, usar velocidad = 3 px/frame

        CHECK_RANDOM_BOUNCE_SIGN:
            TEST BL,01h                             ;comprobar bit 0 de entropia
            JZ EXIT_RANDOM_BOUNCE                   ;si bit 0 es 0, salir con direccion positiva (+2 o +3)
            NEG AX                                  ;si bit 0 es 1, invertir a direccion negativa (-2 o -3)

        EXIT_RANDOM_BOUNCE:
            RET                                     ;devuelve en AX la velocidad horizontal aleatoria

    GET_RANDOM_BOUNCE_VX ENDP
	
	DRAW_COURT PROC NEAR                            ;dibujar techo, linea del suelo y red central bicolor
;       Linea superior blanca debajo del marcador (Y=19)
        MOV RECT_X,0
        MOV RECT_Y,19
        MOV AX,WINDOW_WIDTH
        MOV RECT_WIDTH,AX
        MOV RECT_HEIGHT,1
        MOV RECT_COLOR,03h
        CALL DRAW_RECT

;       Linea blanca del suelo (Y=FLOOR_Y)
        MOV RECT_X,0
        MOV AX,FLOOR_Y
        MOV RECT_Y,AX
        MOV AX,WINDOW_WIDTH
        MOV RECT_WIDTH,AX
        MOV RECT_HEIGHT,1
        MOV RECT_COLOR,03h
        CALL DRAW_RECT

;       Red central bicolor (cian izquierda, magenta derecha, cinta superior blanca)
        MOV AX,NET_X
        MOV RECT_X,AX
        MOV AX,NET_Y
        MOV RECT_Y,AX
        MOV RECT_WIDTH,2
        MOV AX,NET_HEIGHT
        MOV RECT_HEIGHT,AX
        MOV RECT_COLOR,01h
        CALL DRAW_RECT

        MOV AX,NET_X
        ADD AX,2
        MOV RECT_X,AX
        MOV AX,NET_Y
        MOV RECT_Y,AX
        MOV RECT_WIDTH,2
        MOV AX,NET_HEIGHT
        MOV RECT_HEIGHT,AX
        MOV RECT_COLOR,02h
        CALL DRAW_RECT

        MOV AX,NET_X
        MOV RECT_X,AX
        MOV AX,NET_Y
        MOV RECT_Y,AX
        MOV AX,NET_WIDTH
        MOV RECT_WIDTH,AX
        MOV RECT_HEIGHT,2
        MOV RECT_COLOR,03h
        CALL DRAW_RECT
        RET
    DRAW_COURT ENDP

DRAW_PLAYERS PROC NEAR                          ;dibujar ambos jugadores con sus sprites CGA
        MOV AX,PLAYER_ONE_X
        MOV RECT_X,AX
        MOV AX,PLAYER_ONE_Y
        MOV RECT_Y,AX
        MOV AX,PLAYER_WIDTH
        MOV RECT_WIDTH,AX
        MOV AX,PLAYER_HEIGHT
        MOV RECT_HEIGHT,AX
        LEA SI,SPRITE_PLAYER_ONE                    ;apuntar SI al sprite 20x14 del jugador uno
        CALL DRAW_SPRITE

        MOV AX,PLAYER_TWO_X
        MOV RECT_X,AX
        MOV AX,PLAYER_TWO_Y
        MOV RECT_Y,AX
        MOV AX,PLAYER_WIDTH
        MOV RECT_WIDTH,AX
        MOV AX,PLAYER_HEIGHT
        MOV RECT_HEIGHT,AX
        LEA SI,SPRITE_PLAYER_TWO                    ;apuntar SI al sprite 20x14 del jugador dos
        CALL DRAW_SPRITE
        RET
    DRAW_PLAYERS ENDP

    DRAW_BALL PROC NEAR                             ;dibujar el balon redondo con costuras usando sprite
        MOV AX,BALL_X
        MOV RECT_X,AX
        MOV AX,BALL_Y
        MOV RECT_Y,AX
        MOV AX,BALL_SIZE
        MOV RECT_WIDTH,AX
        MOV AX,BALL_SIZE
        MOV RECT_HEIGHT,AX
        LEA SI,SPRITE_BALL                          ;apuntar SI al sprite 10x10 del balon
        CALL DRAW_SPRITE
        RET
    DRAW_BALL ENDP

    DRAW_UI PROC NEAR                               ;dibujar marcadores a color y titulo en la cancha
        MOV DH,01h
        MOV DL,05h
        MOV BL,01h                                  ;puntos J1 en Cian
        LEA SI,TEXT_PLAYER_ONE_POINTS
        CALL PRINT_COLOR_STRING

        MOV DH,01h
        MOV DL,0Bh
        MOV BL,03h                                  ;titulo en Blanco
        LEA SI,TEXT_GAME_TITLE
        CALL PRINT_COLOR_STRING

        MOV DH,01h
        MOV DL,22h
        MOV BL,02h                                  ;puntos J2 en Magenta
        LEA SI,TEXT_PLAYER_TWO_POINTS
        CALL PRINT_COLOR_STRING
        RET
    DRAW_UI ENDP
	
	PRINT_COLOR_STRING PROC NEAR                    ;imprimir cadena [SI] en (DH,DL) con color BL (BIOS 10h)
        PUSH AX
        PUSH BX
        PUSH DX
        PUSH SI

        MOV AH,02h                                  ;posicionar cursor en fila DH, columna DL
        MOV BH,00h                                  ;pagina de video 0
        INT 10h

        PRINT_COLOR_LOOP:
            MOV AL,[SI]                             ;leer caracter actual
            CMP AL,'$'                              ;fin de cadena?
            JE EXIT_PRINT_COLOR
            MOV AH,0Eh                              ;BIOS teletype: imprime AL en color BL y avanza cursor
            MOV BH,00h                              ;pagina 0 (BL mantiene 01h=cian, 02h=magenta, 03h=blanco)
            INT 10h
            INC SI
            JMP PRINT_COLOR_LOOP

        EXIT_PRINT_COLOR:
            POP SI
            POP DX
            POP BX
            POP AX
            RET
    PRINT_COLOR_STRING ENDP
	
UPDATE_TEXT_PLAYER_ONE_POINTS PROC NEAR         ;convertir puntaje numerico de P1 a caracter ASCII
        XOR AX,AX                                   ;limpiar registro AX (AX = 0)
        MOV AL,PLAYER_ONE_POINTS                    ;cargar puntaje actual del jugador uno (ej: 2)
        ADD AL,30h                                  ;sumar 30h para convertir numero a ASCII ('2' = 32h)
        MOV [TEXT_PLAYER_ONE_POINTS],AL             ;guardar el caracter ASCII en la cadena
        RET
    UPDATE_TEXT_PLAYER_ONE_POINTS ENDP

    UPDATE_TEXT_PLAYER_TWO_POINTS PROC NEAR         ;convertir puntaje numerico de P2 a caracter ASCII
        XOR AX,AX                                   ;limpiar registro AX (AX = 0)
        MOV AL,PLAYER_TWO_POINTS                    ;cargar puntaje actual del jugador dos
        ADD AL,30h                                  ;sumar 30h para convertir numero a ASCII ('2' = 32h)
        MOV [TEXT_PLAYER_TWO_POINTS],AL             ;guardar el caracter ASCII en la cadena
        RET
    UPDATE_TEXT_PLAYER_TWO_POINTS ENDP

    DRAW_RECT PROC NEAR                             ;dibujar un rectangulo generico en modo CGA
        MOV CX,RECT_X                               ;establecer columna inicial (X)
        MOV DX,RECT_Y                               ;establecer fila inicial (Y)

        DRAW_RECT_HORIZONTAL:
            MOV AH,0Ch                              ;servicio BIOS para escribir un pixel
            MOV AL,RECT_COLOR                       ;elegir color CGA desde variable
            MOV BH,00h                              ;pagina de video 0
            INT 10h                                 ;pintar pixel en (CX, DX)

            INC CX                                  ;avanzar una columna a la derecha
            MOV AX,CX
            SUB AX,RECT_X                           ;calcular pixeles dibujados en la fila actual
            CMP AX,RECT_WIDTH                       ;comparar con el ancho del rectangulo
            JL DRAW_RECT_HORIZONTAL                 ;si es menor, seguir en la misma fila

            MOV CX,RECT_X                           ;reiniciar columna al borde izquierdo
            INC DX                                  ;avanzar a la siguiente fila
            MOV AX,DX
            SUB AX,RECT_Y                           ;calcular filas dibujadas hasta ahora
            CMP AX,RECT_HEIGHT                      ;comparar con el alto del rectangulo
            JL DRAW_RECT_HORIZONTAL                 ;si es menor, dibujar la siguiente fila

        RET
    DRAW_RECT ENDP
DRAW_SPRITE PROC NEAR                           ;dibujar una matriz de pixeles desde [SI] (0 = transparente)

        PUSH AX                                     ;respaldar registros en la pila
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI

        MOV DX,RECT_Y                               ;establecer fila inicial (Y)
        MOV BX,RECT_HEIGHT                          ;BX = contador de filas restantes

        DRAW_SPRITE_ROW:
            MOV CX,RECT_X                           ;reiniciar columna inicial (X)
            PUSH BX                                 ;guardar contador de filas en la pila
            MOV BX,RECT_WIDTH                       ;BX = contador de columnas restantes

		DRAW_SPRITE_COL:
            MOV AL,[SI]                             ;leer color CGA del pixel actual (0, 1, 2 o 3)
            INC SI                                  ;avanzar puntero al siguiente byte del sprite
            CMP AL,00h                              ;es 0 (transparente)?
            JE SKIP_SPRITE_PIXEL                    ;si es transparente, omitir llamada a la BIOS

            CMP SPRITE_ERASE_MODE,01h               ;estamos borrando el fotograma anterior?
            JNE PLOT_SPRITE_PIXEL
			MOV AL,00h
        PLOT_SPRITE_PIXEL:
            PUSH BX                                 ;respaldar contador de columnas (INT 10h modifica BH)
            MOV AH,0Ch                              ;servicio BIOS para escribir un pixel
            MOV BH,00h                              ;pagina de video 0
            INT 10h                                 ;pintar pixel de color AL en (CX, DX)
            POP BX                                  ;restaurar contador de columnas

        SKIP_SPRITE_PIXEL:
            INC CX                                  ;avanzar a la siguiente columna
            DEC BX                                  ;decrementar columnas restantes
            JNZ DRAW_SPRITE_COL                     ;repetir mientras falten columnas en la fila

            POP BX                                  ;restaurar contador de filas
            INC DX                                  ;bajar a la siguiente fila
            DEC BX                                  ;decrementar filas restantes
            JNZ DRAW_SPRITE_ROW                     ;repetir mientras falten filas por dibujar

        POP SI                                      ;restaurar registros en orden inverso (LIFO)
        POP DX
        POP CX
        POP BX
        POP AX
        RET

    DRAW_SPRITE ENDP
	
	INIT_COURT_SCREEN PROC NEAR                     ;dibujar cancha, marcador y sprites iniciales una sola vez
        MOV SPRITE_ERASE_MODE,00h                   ;asegurar modo de dibujo normal
        CALL CLEAR_SCREEN                           ;limpiar pantalla una sola vez al iniciar partida
	    CALL DRAW_COURT                             ;dibujar techo, suelo y red bicolor
        CALL DRAW_UI                                ;dibujar titulo y marcadores iniciales (0 - 0)
        CALL DRAW_PLAYERS                           ;dibujar ambos jugadores en posicion inicial
        CALL DRAW_BALL                              ;dibujar balon en posicion inicial
        CALL SAVE_OLD_POSITIONS                     ;sincronizar posiciones anteriores con las actuales
        MOV COURT_DRAWN,01h                         ;marcar escenario estatico como ya dibujado
        RET
    INIT_COURT_SCREEN ENDP

    SAVE_OLD_POSITIONS PROC NEAR                    ;respaldar coordenadas actuales antes de actualizar fisica
        MOV AX,BALL_X
        MOV OLD_BALL_X,AX
        MOV AX,BALL_Y
        MOV OLD_BALL_Y,AX

        MOV AX,PLAYER_ONE_X
        MOV OLD_PLAYER_ONE_X,AX
        MOV AX,PLAYER_ONE_Y
        MOV OLD_PLAYER_ONE_Y,AX

        MOV AX,PLAYER_TWO_X
        MOV OLD_PLAYER_TWO_X,AX
        MOV AX,PLAYER_TWO_Y
        MOV OLD_PLAYER_TWO_Y,AX
        RET
    SAVE_OLD_POSITIONS ENDP

    WAIT_VSYNC PROC NEAR                            ;esperar retrazo vertical CGA (puerto 3DAh)
        PUSH AX
        PUSH DX
        MOV DX,03DAh                                ;puerto de estado de entrada de video CGA
        WAIT_VSYNC_END:
            IN AL,DX                                ;leer estado de video
            TEST AL,08h                             ;bit 3 = 1 si ya esta en retrazo vertical
            JNZ WAIT_VSYNC_END                      ;esperar a que termine el retrazo actual
        WAIT_VSYNC_START:
            IN AL,DX
            TEST AL,08h                             ;esperar al inicio del proximo retrazo vertical
            JZ WAIT_VSYNC_START
        POP DX
        POP AX
        RET
    WAIT_VSYNC ENDP

	UPDATE_SCREEN_OBJECTS PROC NEAR                 ;actualizar cada objeto por separado (borrar + dibujar)

;       --- 1. JUGADOR 1: solo borrar y redibujar si realmente se movio ---
        MOV AX,PLAYER_ONE_X
        CMP AX,OLD_PLAYER_ONE_X
        JNE UPDATE_P1_NOW
        MOV AX,PLAYER_ONE_Y
        CMP AX,OLD_PLAYER_ONE_Y
        JNE UPDATE_P1_NOW
        JMP CHECK_UPDATE_P2                         ;P1 quieto: 0 pixeles borrados ni dibujados

        UPDATE_P1_NOW:
            CALL WAIT_VSYNC                         ;iniciar P1 al principio de un retrazo vertical
            MOV SPRITE_ERASE_MODE,01h
            MOV AX,OLD_PLAYER_ONE_X
            MOV RECT_X,AX
            MOV AX,OLD_PLAYER_ONE_Y
            MOV RECT_Y,AX
            MOV AX,PLAYER_WIDTH
            MOV RECT_WIDTH,AX
            MOV AX,PLAYER_HEIGHT
            MOV RECT_HEIGHT,AX
            LEA SI,SPRITE_PLAYER_ONE
            CALL DRAW_SPRITE                        ;borrar rastro anterior de P1

            MOV SPRITE_ERASE_MODE,00h
            MOV AX,PLAYER_ONE_X
            MOV RECT_X,AX
            MOV AX,PLAYER_ONE_Y
            MOV RECT_Y,AX
            LEA SI,SPRITE_PLAYER_ONE
            CALL DRAW_SPRITE                        ;redibujar P1 de inmediato

;       --- 2. JUGADOR 2 (o IA): solo borrar y redibujar si realmente se movio ---
        CHECK_UPDATE_P2:
            MOV AX,PLAYER_TWO_X
            CMP AX,OLD_PLAYER_TWO_X
            JNE UPDATE_P2_NOW
            MOV AX,PLAYER_TWO_Y
            CMP AX,OLD_PLAYER_TWO_Y
            JNE UPDATE_P2_NOW
            JMP CHECK_UPDATE_BALL                   ;P2 quieto: 0 pixeles borrados ni dibujados

        UPDATE_P2_NOW:
            CALL WAIT_VSYNC                         ;iniciar P2 al principio de un retrazo vertical limpio
            MOV SPRITE_ERASE_MODE,01h
            MOV AX,OLD_PLAYER_TWO_X
            MOV RECT_X,AX
            MOV AX,OLD_PLAYER_TWO_Y
            MOV RECT_Y,AX
            MOV AX,PLAYER_WIDTH
            MOV RECT_WIDTH,AX
            MOV AX,PLAYER_HEIGHT
            MOV RECT_HEIGHT,AX
            LEA SI,SPRITE_PLAYER_TWO
            CALL DRAW_SPRITE                        ;borrar rastro anterior de P2

            MOV SPRITE_ERASE_MODE,00h
            MOV AX,PLAYER_TWO_X
            MOV RECT_X,AX
            MOV AX,PLAYER_TWO_Y
            MOV RECT_Y,AX
            LEA SI,SPRITE_PLAYER_TWO
            CALL DRAW_SPRITE                        ;redibujar P2 de inmediato

;       --- 3. BALON: borrar y redibujar al instante en su propio VSync ---
        CHECK_UPDATE_BALL:
            MOV AX,BALL_X
            CMP AX,OLD_BALL_X
            JNE UPDATE_BALL_NOW
            MOV AX,BALL_Y
            CMP AX,OLD_BALL_Y
            JNE UPDATE_BALL_NOW
            JMP EXIT_UPDATE_OBJECTS

        UPDATE_BALL_NOW:
            CALL WAIT_VSYNC                         ;iniciar balon al principio de un retrazo vertical
            MOV SPRITE_ERASE_MODE,01h
            MOV AX,OLD_BALL_X
            MOV RECT_X,AX
            MOV AX,OLD_BALL_Y
            MOV RECT_Y,AX
            MOV AX,BALL_SIZE
            MOV RECT_WIDTH,AX
            MOV RECT_HEIGHT,AX
            LEA SI,SPRITE_BALL
            CALL DRAW_SPRITE                        ;borrar rastro anterior del balon

            MOV SPRITE_ERASE_MODE,00h
            CALL DRAW_BALL                          ;redibujar balon de inmediato

;       Proteger jugadores si el rastro anterior del balon rozo su caja AABB
            MOV AX,OLD_BALL_X
            ADD AX,BALL_SIZE
            CMP AX,PLAYER_ONE_X
            JLE CHECK_OLD_BALL_P2
            MOV AX,PLAYER_ONE_X
            ADD AX,PLAYER_WIDTH
            CMP OLD_BALL_X,AX
            JGE CHECK_OLD_BALL_P2
            MOV AX,OLD_BALL_Y
            ADD AX,BALL_SIZE
            CMP AX,PLAYER_ONE_Y
            JLE CHECK_OLD_BALL_P2
            MOV AX,PLAYER_ONE_Y
            ADD AX,PLAYER_HEIGHT
            CMP OLD_BALL_Y,AX
            JGE CHECK_OLD_BALL_P2

            MOV AX,PLAYER_ONE_X
            MOV RECT_X,AX
            MOV AX,PLAYER_ONE_Y
            MOV RECT_Y,AX
            MOV AX,PLAYER_WIDTH
            MOV RECT_WIDTH,AX
            MOV AX,PLAYER_HEIGHT
            MOV RECT_HEIGHT,AX
            LEA SI,SPRITE_PLAYER_ONE
            CALL DRAW_SPRITE                        ;repintar P1 si el balon rozo su silueta

        CHECK_OLD_BALL_P2:
            MOV AX,OLD_BALL_X
            ADD AX,BALL_SIZE
            CMP AX,PLAYER_TWO_X
            JLE EXIT_UPDATE_OBJECTS
            MOV AX,PLAYER_TWO_X
            ADD AX,PLAYER_WIDTH
            CMP OLD_BALL_X,AX
            JGE EXIT_UPDATE_OBJECTS
            MOV AX,OLD_BALL_Y
            ADD AX,BALL_SIZE
            CMP AX,PLAYER_TWO_Y
            JLE EXIT_UPDATE_OBJECTS
            MOV AX,PLAYER_TWO_Y
            ADD AX,PLAYER_HEIGHT
            CMP OLD_BALL_Y,AX
            JGE EXIT_UPDATE_OBJECTS

            MOV AX,PLAYER_TWO_X
            MOV RECT_X,AX
            MOV AX,PLAYER_TWO_Y
            MOV RECT_Y,AX
            MOV AX,PLAYER_WIDTH
            MOV RECT_WIDTH,AX
            MOV AX,PLAYER_HEIGHT
            MOV RECT_HEIGHT,AX
            LEA SI,SPRITE_PLAYER_TWO
            CALL DRAW_SPRITE                        ;repintar P2 si el balon rozo su silueta

        EXIT_UPDATE_OBJECTS:
            RET

    UPDATE_SCREEN_OBJECTS ENDP
	
    CLEAR_SCREEN PROC NEAR                          ;limpiar la pantalla reiniciando el modo de video CGA
        MOV AH,00h                                  ;establecer configuracion de modo de video
        MOV AL,04h                                  ;modo CGA 320x200 de 4 colores (requisito PDF)
        INT 10h                                     ;ejecutar interrupcion de video BIOS

        MOV AH,0Bh                                  ;configurar color de fondo
        MOV BH,00h
        MOV BL,00h                                  ;00h = fondo negro
        INT 10h

        MOV AH,0Bh                                  ;seleccionar paleta CGA
        MOV BH,01h
        MOV BL,01h                                  ;paleta 1 (1=cian, 2=magenta, 3=blanco)
        INT 10h

        RET
    CLEAR_SCREEN ENDP

PLAY_TONE PROC NEAR                             ;emitir un tono en el PC Speaker (PIT 8253 + puerto 61h)

        PUSH AX                                     ;respaldar registros para evitar conflictos con otros modulos
        PUSH BX
        PUSH CX

;       1. Configurar Canal 2 del PIT 8253 en Modo 3 (generador de onda cuadrada)
        MOV AL,0B6h                                 ;10110110b: canal 2, byte bajo/alto, modo 3, binario
        OUT 43h,AL                                  ;enviar byte de control al puerto 43h

;       2. Cargar divisor de frecuencia (1193180 / Hz) en el puerto 42h
        MOV AX,SOUND_FREQ                           ;cargar divisor de 16 bits
        OUT 42h,AL                                  ;enviar byte bajo (LSB)
        MOV AL,AH                                   ;mover byte alto (MSB) a AL
        OUT 42h,AL                                  ;enviar byte alto (MSB)

;       3. Encender el PC Speaker activando bits 0 y 1 del puerto 61h (PPI 8255)
        IN AL,61h                                   ;leer configuracion actual del puerto 61h
        OR AL,03h                                   ;encender bit 0 (gate PIT) y bit 1 (altavoz)
        OUT 61h,AL                                  ;activar salida de sonido

;       4. Mantener el tono encendido durante SOUND_DURATION ciclos de retardo
        MOV BX,SOUND_DURATION                       ;cargar duracion en contador externo
        TONE_DELAY_OUTER:
            MOV CX,2000                             ;retardo interno calibrado para DOSBox (3000 cycles)
        TONE_DELAY_INNER:
            LOOP TONE_DELAY_INNER                   ;decrementa CX y repite hasta llegar a 0
            DEC BX                                  ;decrementa contador externo
            JNZ TONE_DELAY_OUTER                    ;continuar mientras BX no sea 0

;       5. Apagar el PC Speaker limpiando bits 0 y 1 del puerto 61h
        IN AL,61h                                   ;leer estado actual del puerto 61h
        AND AL,0FCh                                 ;apagar bits 0 y 1 (11111100b) preservando los demas
        OUT 61h,AL                                  ;silenciar altavoz

        POP CX                                      ;restaurar registros en orden inverso (LIFO)
        POP BX
        POP AX
        RET

    PLAY_TONE ENDP

    PLAY_SOUND_MENU_MOVE PROC NEAR                  ;sonido corto al mover la flecha en los menus
        MOV SOUND_FREQ,1356                         ;~880 Hz (La 5 - tick agudo)
        MOV SOUND_DURATION,25                       ;duracion corta (~16 ms)
        CALL PLAY_TONE
        RET
    PLAY_SOUND_MENU_MOVE ENDP

    PLAY_SOUND_MENU_SELECT PROC NEAR                ;doble tono ascendente al confirmar con ENTER
        MOV SOUND_FREQ,1809                         ;~659 Hz (Mi 5)
        MOV SOUND_DURATION,35
        CALL PLAY_TONE
        MOV SOUND_FREQ,1140                         ;~1046 Hz (Do 6)
        MOV SOUND_DURATION,55
        CALL PLAY_TONE
        RET
    PLAY_SOUND_MENU_SELECT ENDP

    PLAY_SOUND_BOUNCE PROC NEAR                     ;sonido clasico de rebote (jugadores, red y bordes)
        MOV SOUND_FREQ,2280                         ;~523 Hz (Do 5)
        MOV SOUND_DURATION,28
        CALL PLAY_TONE
        RET
    PLAY_SOUND_BOUNCE ENDP

    PLAY_SOUND_SPIKE PROC NEAR                      ;sonido mas agudo al cabecear/rematar saltando
        MOV SOUND_FREQ,1521                         ;~784 Hz (Sol 5)
        MOV SOUND_DURATION,35
        CALL PLAY_TONE
        RET
    PLAY_SOUND_SPIKE ENDP

    PLAY_SOUND_SCORE PROC NEAR                      ;doble tono grave cuando el balon cae al suelo (punto)
        MOV SOUND_FREQ,3043                         ;~392 Hz (Sol 4)
        MOV SOUND_DURATION,70
        CALL PLAY_TONE
        MOV SOUND_FREQ,4560                         ;~262 Hz (Do 4)
        MOV SOUND_DURATION,110
        CALL PLAY_TONE
        RET
    PLAY_SOUND_SCORE ENDP

    PLAY_SOUND_GAME_OVER PROC NEAR                  ;fanfarria corta de 3 notas al ganar la partida
        MOV SOUND_FREQ,2280                         ;~523 Hz (Do 5)
        MOV SOUND_DURATION,65
        CALL PLAY_TONE
        MOV SOUND_FREQ,1809                         ;~659 Hz (Mi 5)
        MOV SOUND_DURATION,65
        CALL PLAY_TONE
        MOV SOUND_FREQ,1521                         ;~784 Hz (Sol 5)
        MOV SOUND_DURATION,120
        CALL PLAY_TONE
        RET
    PLAY_SOUND_GAME_OVER ENDP
	
CODE ENDS
END MAIN
    