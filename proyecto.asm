ORG 100h

JMP MAIN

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
LONG_PAL    DB 4

; 4. Variables de resultados (para P2, P3 y P4)
CONTADOR    DB 0                ; Total de ocurrencias encontradas (VECES)
RES_FILA    DB 50 DUP(0)      ; Fila inicial de cada acierto (0..9)
RES_COL     DB 50 DUP(0)      ; Columna inicial de cada acierto (0..9)
RES_DIR     DB 50 DUP(0)      ; Caracter 'H' (Horizontal) o 'V' (Vertical)

; 5. Variables auxiliares de recorrido para P1
FILA_ACT    DB 0
COL_ACT     DB 0

; =========================================================================
; PROGRAMA PRINCIPAL
; =========================================================================
MAIN:
    MOV [FILA_ACT], 0

BUCLE_FILA:
    MOV AL, [FILA_ACT]
    CMP AL, [N]
    JAE FIN_RECORRIDO               ; Si FILA_ACT >= N, termina toda la matriz

    MOV [COL_ACT], 0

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
    CALL BUSCAR_HOR_IZQ             ; (P2) Horizontal derecha -> izquierda
    ; CALL BUSCAR_VER_ABAJO         ; (P3) Descomentar cuando P3 entregue su rutina
    ; CALL BUSCAR_VER_ARRIBA        ; (P3) Descomentar cuando P3 entregue su rutina

SIGUIENTE_COL:
    INC [COL_ACT]
    JMP BUCLE_COL

SIGUIENTE_FILA:
    INC [FILA_ACT]
    JMP BUCLE_FILA

FIN_RECORRIDO:
    ; CALL IMPRIMIR_RESULTADOS      ; (P4) Descomentar cuando P4 entregue su rutina

    ; Pausa temporal para probar tu avance antes de que P4 haga su parte:
    MOV AH, 07h                     ; Esperar pulsacion de tecla sin eco
    INT 21h

    ; Finalizar programa y volver a DOS
    MOV AX, 4C00h
    INT 21h

; =============================================================================
; PROCEDIMIENTO P1: BUSQUEDA HORIZONTAL AL DERECHO (Izquierda -> Derecha)
; =============================================================================
BUSCAR_HOR_DER:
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

; =============================================================================
; PROCEDIMIENTO P2: BUSQUEDA HORIZONTAL AL REVES (Derecha -> Izquierda)
; =============================================================================
BUSCAR_HOR_IZQ:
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

; =============================================================================
; PROCEDIMIENTO P2: REGISTRO DE ACIERTO EN ARREGLOS DE RESULTADOS
; Entrada:
;   DL = direccion ('H' o 'V')
;   Usa FILA_ACT, COL_ACT y CONTADOR
; =============================================================================
GUARDAR_ACIERTO:
    PUSH AX
    PUSH BX
    PUSH SI

    MOV BL, [CONTADOR]
    CMP BL, 50
    JAE FIN_GUARDAR                 ; Evita desbordar los arreglos de tamano 50

    MOV BH, 0
    MOV SI, BX                      ; SI = indice del acierto actual (0..49)

    MOV AL, [FILA_ACT]
    MOV [RES_FILA + SI], AL

    MOV AL, [COL_ACT]
    MOV [RES_COL + SI], AL

    MOV [RES_DIR + SI], DL

    INC [CONTADOR]

FIN_GUARDAR:
    POP SI
    POP BX
    POP AX
    RET

; =============================================================================
; PROCEDIMIENTO P3: BUSQUEDAS VERTICALES (Arriba -> Abajo y Abajo -> Arriba)
; =============================================================================
BUSCAR_VER_ABAJO:
    PUSH AX
    PUSH BX
    MOV AL, [FILA_ACT]
    ADD AL, [LONG_PAL]
    CMP AL, [N]
    JA FIN_VER_CORTO            ; Se sale de N por abajo
    MOV BX, 10                  ; Paso: +10 (bajar 1 fila)
    JMP VER_COMUN

BUSCAR_VER_ARRIBA:
    PUSH AX
    PUSH BX
    MOV AL, [LONG_PAL]
    DEC AL
    CMP [FILA_ACT], AL
    JB FIN_VER_CORTO            ; Se sale por arriba
    MOV BX, -10                 ; Paso: -10 (subir 1 fila)

VER_COMUN:
    PUSH CX
    PUSH DX
    PUSH SI                     ; SI ya viene calculado desde MAIN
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
FIN_VER_CORTO:
    POP BX
    POP AX
    RET