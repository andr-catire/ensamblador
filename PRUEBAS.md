# Batería de Pruebas (P4)

Todas las pruebas se realizaron con **EMU8086 4.08** usando `proyecto.asm`.
Los mismos resultados fueron reproducidos con **NASM 2.16 + DOSBox 0.74-3** y con
**JWasm 2.21 en modo MASM + DOSBox 0.74-3** (sintaxis compatible con EMU8086).

## Cómo ejecutar una prueba

1. Abrir `proyecto.asm` en EMU8086.
2. Aplicar los cambios de datos indicados en cada caso.
3. Presionar **ASSEMBLE** y verificar que no haya errores.
4. Presionar **RUN** y luego el botón **screen** para ver la salida.
5. Comprobar el texto mostrado y que el programa quede esperando una tecla.

El ensamblado del caso base termina en 3 pasadas y genera
`proyecto.com_` de 808 bytes sin errores.

---

## Caso 1: Matriz original, `N = 10`

Datos del proyecto sin cambios:

```asm
N           DB 10
PAL         DB 'HOLA'
LONG_PAL    DB $ - PAL
```

Resultado esperado y verificado:

```text
VECES : 3

1, 3 H
2, 2 V
5, 9 H

PRESIONE UNA TECLA...
```

Comprueba:

* Búsqueda horizontal a la derecha en `(1, 3)`.
* Búsqueda vertical hacia abajo en `(2, 2)`.
* Búsqueda horizontal a la izquierda en `(5, 9)`.
* Conteo total y formato de coordenadas.

---

## Caso 2: Límite de la submatriz con `N = 5`

Cambiar solamente:

```asm
N           DB 5
```

Resultado esperado y verificado:

```text
VECES : 0

PRESIONE UNA TECLA...
```

Las tres apariciones del caso base usan filas o columnas fuera de la submatriz
`5×5` de la esquina superior izquierda, por lo que no deben contarse.
Comprueba que las búsquedas respetan `N` y no leen fuera del área activa.

---

## Caso 3: Las cuatro direcciones con la palabra `CASA`

Cambiar la matriz por esta:

```asm
SOPA        DB 'CASAXXXXXX'     ; CASA horizontal derecha en (0,0)
            DB 'XXXXASACXX'     ; CASA horizontal izquierda en (1,7)
            DB 'XXCAXXXXXX'
            DB 'XXASXXXXXX'
            DB 'XXSAXXXXXX'
            DB 'XXACXXXXXX'
            DB 'XXXXXXXXXX'
            DB 'XXXXXXXXXX'
            DB 'XXXXXXXXXX'
            DB 'XXXXXXXXXX'
```

Y cambiar la palabra:

```asm
PAL         DB 'CASA'
LONG_PAL    DB $ - PAL
```

Resultado esperado y verificado:

```text
VECES : 4

0, 0 H
1, 7 H
2, 2 V
5, 3 V

PRESIONE UNA TECLA...
```

Comprueba las cuatro direcciones:

* `(0, 0) H`: horizontal a la derecha.
* `(1, 7) H`: horizontal a la izquierda.
* `(2, 2) V`: vertical hacia abajo.
* `(5, 3) V`: vertical hacia arriba.

También comprueba que el programa funciona al cambiar la palabra `HOLA` por `CASA`
sin tocar la lógica de búsqueda.

---

## Caso 4: Palabra de distinta longitud `HOLAR`

Mantener la matriz original y cambiar solamente la palabra:

```asm
PAL         DB 'HOLAR'
LONG_PAL    DB $ - PAL
```

Resultado esperado y verificado:

```text
VECES : 1

1, 3 H

PRESIONE UNA TECLA...
```

Comprueba que `LONG_PAL` se recalcula automáticamente a 5 y que no se cuenta
la subcadena `HOLA` como si fuera la palabra completa.

---

## Caso 5: Pausa final

En todos los casos anteriores, después de imprimir los resultados el programa
muestra `PRESIONE UNA TECLA...` y queda detenido en la instrucción de espera
(`INT 21h`, `AH = 07h`). El emulador indica `waiting for input`.

Esto comprueba el requisito de que el programa no debe cerrarse solo antes de
que el profesor pueda leer la salida.
