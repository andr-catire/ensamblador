.MODEL SMALL
.STACK 100h

.DATA

; =========================================================================
; CONTRATO DE DATOS COMPARTIDOS (P1)
; =========================================================================

; 1. Matriz SOPA: 10 filas x 10 columnas = 100 bytes consecutivos (0..99)
SOPA        DB 'ABCDEFGHIJ'     ; Fila 0 (indices 0..9)
            DB 'KLMHOLARST'     ; Fila 1 (indices 10..19) -> 'HOLA' en (1,3) H
            DB 'UVHXYZABCD'     ; Fila 2 (indices 20..29) -> empieza 'HOLA' en (2,2) V
            DB 'EFOHIJKLMN'     ; Fila 3 (indices 30..39)
            DB 'OPLRSTUVWX'     ; Fila 4 (indices 40..49)
            DB 'YZABCDALOH'     ; Fila 5 (indices 50..59) -> 'HOLA' al reves en (5,9) H
            DB 'IJKLMNOPQR'     ; Fila 6 (indices 60..69)
            DB 'STUVWXYZAB'     ; Fila 7 (indices 70..79)
            DB 'CDEFGHIJKL'     ; Fila 8 (indices 80..89)
            DB 'MNOPQRSTUV'     ; Fila 9 (indices 90..99)

; 2. Tamano activo N (0 < N <= 10)
N           DB 10

; 3. Palabra a buscar y su longitud
PAL         DB 'HOLA'
LONG_PAL    DB $ - PAL          ; Longitud automatica (se recalcula al cambiar PAL)

; 4. Variables de resultados (para P2, P3 y P4)
CONTADOR    DW 0                ; Total de ocurrencias encontradas (VECES)
RES_FILA    DB 400 DUP(0)      ; Fila inicial de cada acierto (0..9)
RES_COL     DB 400 DUP(0)      ; Columna inicial de cada acierto (0..9)
RES_DIR     DB 400 DUP(0)      ; Caracter 'H' (Horizontal) o 'V' (Vertical)

; 5. Variables auxiliares de recorrido para P1
FILA_ACT    DB 0
COL_ACT     DB 0

; 6. Mensajes de salida (P4)
MSG_VECES   DB 13, 10, 'VECES : $'
MSG_POS     DB 13, 10, 13, 10, 'POSICIONES:', 13, 10, 13, 10, '$'
MSG_MAS     DB 'MAS... PRESIONE UNA TECLA', 13, 10, '$'
MSG_TECLA   DB 13, 10, 'PRESIONE UNA TECLA...$'

.CODE

; =========================================================================
; PROGRAMA PRINCIPAL
; =========================================================================
MAIN PROC
    ; En un EXE con .MODEL SMALL, DS no apunta al segmento de datos:
    ; es obligatorio inicializarlo con la direccion del grupo de datos.
    MOV AX, @DATA
    MOV DS, AX

    MOV AL, 0
    MOV [FILA_ACT], AL

BUCLE_FILA:
    MOV AL, [FILA_ACT]
    CMP AL, [N]
    JAE FIN_RECORRIDO               ; Si FILA_ACT >= N, termina toda la matriz

    MOV AL, 0
    MOV [COL_ACT], AL

BUCLE_COL:
    MOV AL, [COL_ACT]
    CMP AL, [N]
    JAE SIGUIENTE_FILA              ; Si COL_ACT >= N, pasa a la siguiente fila

    ; Calcular desplazamiento lineal: SI = (FILA_ACT * 10) + COL_ACT
    MOV AL, [FILA_ACT]
    MOV BL, 10                      ; Ancho fisico fijo de la matriz en memoria (10)
    MUL BL                          ; AX = FILA_ACT * 10
    MOV BL, [COL_ACT]
    MOV BH, 0
    ADD AX, BX                      ; AX = (FILA_ACT * 10) + COL_ACT
    MOV SI, AX                      ; SI apunta a SOPA[FILA_ACT][COL_ACT]

    ; Comparar letra actual de SOPA con la primera letra de PAL (PAL[0])
    MOV AL, [SOPA + SI]
    CMP AL, [PAL]
    JNE SIGUIENTE_COL               ; Si no coincide la 1ra letra, avanzar columna

    ; Si coincide PAL[0], llamar a las busquedas activas:
    CALL BUSCAR_HOR_DER             ; (P1) Horizontal izquierda -> derecha
    MOV AL, [LONG_PAL]
    CMP AL, 1                       ; Palabra de 1 letra: contar cada casilla
    JE SIGUIENTE_COL                ; una sola vez, no en las 4 direcciones
    CALL BUSCAR_HOR_IZQ             ; (P2) Horizontal derecha -> izquierda
    CALL BUSCAR_VER_ABAJO           ; (P3) Vertical arriba -> abajo
    CALL BUSCAR_VER_ARRIBA          ; (P3) Vertical abajo -> arriba

SIGUIENTE_COL:
    MOV AL, [COL_ACT]
    INC AL
    MOV [COL_ACT], AL
    JMP BUCLE_COL

SIGUIENTE_FILA:
    MOV AL, [FILA_ACT]
    INC AL
    MOV [FILA_ACT], AL
    JMP BUCLE_FILA

FIN_RECORRIDO:
    CALL IMPRIMIR_RESULTADOS        ; (P4) Muestra VECES y las coordenadas

    ; Pausa final: esperar a que se presione cualquier tecla
    MOV AH, 07h                     ; Esperar pulsacion de tecla sin eco
    INT 21h

    ; Finalizar programa y volver a DOS
    MOV AX, 4C00h
    INT 21h
MAIN ENDP

; =============================================================================
; PROCEDIMIENTO P1: BUSQUEDA HORIZONTAL AL DERECHO (Izquierda -> Derecha)
; =============================================================================
BUSCAR_HOR_DER PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH SI
    PUSH DI

    ; 1. Validar borde derecho: COL_ACT + LONG_PAL <= N
    MOV AL, [COL_ACT]
    ADD AL, [LONG_PAL]
    CMP AL, [N]
    JA FIN_HOR_DER                  ; Si se sale de N por la derecha, abortar

    ; 2. Calcular posicion inicial en SOPA: SI = (FILA_ACT * 10) + COL_ACT
    MOV AL, [FILA_ACT]
    MOV BL, 10
    MUL BL
    MOV BL, [COL_ACT]
    MOV BH, 0
    ADD AX, BX
    MOV SI, AX

    ; 3. Comparar desde la segunda letra (DI = 1) hasta LONG_PAL - 1
    MOV DI, 1
    MOV CL, [LONG_PAL]
    MOV CH, 0
    DEC CX                          ; Ya validamos la letra 0, quedan LONG_PAL - 1
    JCXZ ACIERTO_HOR_DER            ; Si la palabra tiene 1 sola letra, ya acerto

COMP_HOR_DER:
    INC SI                          ; Avanzar 1 columna a la derecha en SOPA
    MOV AL, [SOPA + SI]
    CMP AL, [PAL + DI]
    JNE FIN_HOR_DER                 ; Si una letra falla, salir
    INC DI                          ; Siguiente letra de PAL
    LOOP COMP_HOR_DER

ACIERTO_HOR_DER:
    MOV DL, 'H'
    CALL GUARDAR_ACIERTO

FIN_HOR_DER:
    POP DI
    POP SI
    POP CX
    POP BX
    POP AX
    RET
BUSCAR_HOR_DER ENDP

; =============================================================================
; PROCEDIMIENTO P2: BUSQUEDA HORIZONTAL AL REVES (Derecha -> Izquierda)
; =============================================================================
BUSCAR_HOR_IZQ PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; 1. Validar borde izquierdo: COL_ACT >= LONG_PAL - 1
    MOV BL, [LONG_PAL]
    DEC BL                          ; BL = LONG_PAL - 1
    MOV AL, [COL_ACT]
    CMP AL, BL
    JB FIN_HOR_IZQ                  ; Si COL_ACT < LONG_PAL - 1, se sale por la izquierda

    ; 2. Calcular posicion inicial en SOPA: SI = (FILA_ACT * 10) + COL_ACT
    MOV AL, [FILA_ACT]
    MOV BL, 10
    MUL BL                          ; AX = FILA_ACT * 10
    MOV BL, [COL_ACT]
    MOV BH, 0
    ADD AX, BX                      ; AX = (FILA_ACT * 10) + COL_ACT
    MOV SI, AX

    ; 3. Comparar desde la segunda letra (DI = 1) retrocediendo en SOPA
    MOV DI, 1
    MOV CL, [LONG_PAL]
    MOV CH, 0
    DEC CX                          ; Quedan LONG_PAL - 1 letras por verificar
    JCXZ ACIERTO_HOR_IZQ            ; Si LONG_PAL == 1, ya esta encontrada

COMP_HOR_IZQ:
    DEC SI                          ; Avanzar 1 columna a la izquierda en SOPA
    MOV AL, [SOPA + SI]
    CMP AL, [PAL + DI]
    JNE FIN_HOR_IZQ                 ; Si alguna letra no coincide, abortar
    INC DI                          ; Siguiente letra de PAL
    LOOP COMP_HOR_IZQ

ACIERTO_HOR_IZQ:
    MOV DL, 'H'
    CALL GUARDAR_ACIERTO

FIN_HOR_IZQ:
    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
BUSCAR_HOR_IZQ ENDP

; =============================================================================
; PROCEDIMIENTO P2: REGISTRO DE ACIERTO EN ARREGLOS DE RESULTADOS
; Entrada:
;   DL = direccion ('H' o 'V')
;   Usa FILA_ACT, COL_ACT y CONTADOR
; =============================================================================
GUARDAR_ACIERTO PROC
    PUSH AX
    PUSH BX
    PUSH SI

    MOV BX, [CONTADOR]
    CMP BX, 400
    JAE FIN_GUARDAR                 ; Evita desbordar los arreglos de tamano 400

    MOV SI, BX                      ; SI = indice del acierto actual

    MOV AL, [FILA_ACT]
    MOV [RES_FILA + SI], AL

    MOV AL, [COL_ACT]
    MOV [RES_COL + SI], AL

    MOV [RES_DIR + SI], DL

    MOV AX, [CONTADOR]
    INC AX
    MOV [CONTADOR], AX

FIN_GUARDAR:
    POP SI
    POP BX
    POP AX
    RET
GUARDAR_ACIERTO ENDP

; =============================================================================
; PROCEDIMIENTO P3: BUSQUEDAS VERTICALES (Arriba -> Abajo y Abajo -> Arriba)
; =============================================================================
BUSCAR_VER_ABAJO PROC
    PUSH AX
    PUSH BX
    MOV AL, [FILA_ACT]
    ADD AL, [LONG_PAL]
    CMP AL, [N]
    JA FIN_VER_ABAJO            ; Se sale de N por abajo
    MOV BX, 10                  ; Paso: +10 (bajar 1 fila)
    CALL VER_COMUN
FIN_VER_ABAJO:
    POP BX
    POP AX
    RET
BUSCAR_VER_ABAJO ENDP

BUSCAR_VER_ARRIBA PROC
    PUSH AX
    PUSH BX
    MOV AL, [LONG_PAL]
    DEC AL
    CMP [FILA_ACT], AL
    JB FIN_VER_ARRIBA           ; Se sale por arriba
    MOV BX, -10                 ; Paso: -10 (subir 1 fila)
    CALL VER_COMUN
FIN_VER_ARRIBA:
    POP BX
    POP AX
    RET
BUSCAR_VER_ARRIBA ENDP

; Subrutina comun: BX = +10 (abajo) o -10 (arriba), SI ya calculado en MAIN
VER_COMUN PROC
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI
    MOV DI, 1
    MOV CL, [LONG_PAL]
    MOV CH, 0
    DEC CX
    JCXZ ACIERTO_VER

COMP_VER:
    ADD SI, BX                  ; Avanzar +10 (abajo) o -10 (arriba)
    MOV AL, [SOPA + SI]
    CMP AL, [PAL + DI]
    JNE FIN_VER
    INC DI
    LOOP COMP_VER

ACIERTO_VER:
    MOV DL, 'V'
    CALL GUARDAR_ACIERTO

FIN_VER:
    POP DI
    POP SI
    POP DX
    POP CX
    RET
VER_COMUN ENDP

; =============================================================================
; PROCEDIMIENTO P4: IMPRIMIR RESULTADOS POR PANTALLA (INT 21h)
; Lee CONTADOR, RES_FILA, RES_COL y RES_DIR.
; Formato de salida:
;   VECES : <total>
;   <fila>, <columna> <H|V>
; =============================================================================
IMPRIMIR_RESULTADOS PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI
    PUSH DI

    ; 1. Imprimir el texto "VECES : "
    LEA DX, [MSG_VECES]
    MOV AH, 09h                     ; INT 21h/AH=09h: imprimir cadena terminada en '$'
    INT 21h

    ; 2. Imprimir el contador total en decimal
    MOV AX, [CONTADOR]
    CALL IMPRIMIR_NUMERO

    ; 3. Imprimir el encabezado "POSICIONES:"
    LEA DX, [MSG_POS]
    MOV AH, 09h
    INT 21h

    ; 4. Recorrer los arreglos de resultados
    MOV SI, 0                       ; SI = indice del resultado actual
    MOV CX, 0                       ; CX = lineas mostradas en esta pantalla
    MOV AX, [CONTADOR]
    CMP AX, 0
    JE FIN_IMPRIMIR_RESULTADOS

BUCLE_IMPRIMIR:
    ; Pausa cada 18 lineas para que los resultados no se pierdan
    CMP CX, 18
    JB IMPRIMIR_LINEA
    LEA DX, [MSG_MAS]
    MOV AH, 09h
    INT 21h
    MOV AH, 07h
    INT 21h
    MOV CX, 0

IMPRIMIR_LINEA:
    INC CX

    ; 5. Imprimir fila
    MOV AL, [RES_FILA + SI]
    MOV AH, 0
    CALL IMPRIMIR_NUMERO

    ; 6. Imprimir ", "
    MOV DL, ','
    MOV AH, 02h                     ; INT 21h/AH=02h: imprimir un caracter
    INT 21h
    MOV DL, ' '
    INT 21h

    ; 7. Imprimir columna
    MOV AL, [RES_COL + SI]
    MOV AH, 0
    CALL IMPRIMIR_NUMERO

    ; 8. Imprimir un espacio y la direccion ('H' o 'V')
    MOV DL, ' '
    MOV AH, 02h
    INT 21h
    MOV DL, [RES_DIR + SI]
    INT 21h

    ; 9. Imprimir fin de linea (CR + LF)
    MOV DL, 13
    INT 21h
    MOV DL, 10
    INT 21h

    INC SI
    CMP SI, [CONTADOR]
    JB BUCLE_IMPRIMIR

FIN_IMPRIMIR_RESULTADOS:
    ; 10. Aviso de pausa final (la cadena comienza con CR + LF)
    LEA DX, [MSG_TECLA]
    MOV AH, 09h
    INT 21h

    POP DI
    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
IMPRIMIR_RESULTADOS ENDP

; =============================================================================
; PROCEDIMIENTO P4: IMPRIMIR UN NUMERO DECIMAL
; Entrada: AX = numero
; =============================================================================
IMPRIMIR_NUMERO PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV BX, 10
    MOV CX, 0                       ; CX = cantidad de digitos

SACAR_DIGITO:
    MOV DX, 0
    DIV BX                          ; AX = cociente, DX = digito
    PUSH DX
    INC CX
    CMP AX, 0
    JNE SACAR_DIGITO

MOSTRAR_DIGITO:
    POP DX
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    LOOP MOSTRAR_DIGITO

    POP DX
    POP CX
    POP BX
    POP AX
    RET
IMPRIMIR_NUMERO ENDP

END MAIN
