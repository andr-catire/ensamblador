# Buscador en Sopa de Letras (Ensamblador 8086)

Proyecto de **Organización del Computador** desarrollado en ensamblador x86 de 16 bits
para el emulador **EMU8086**.

El programa busca una palabra dentro de una sopa de letras de 10×10, pero solamente
dentro de la submatriz activa de tamaño `N`. Las búsquedas se realizan en línea recta:

* Horizontal de izquierda a derecha.
* Horizontal de derecha a izquierda.
* Vertical de arriba hacia abajo.
* Vertical de abajo hacia arriba.

Al finalizar muestra el total de apariciones (`VECES`) y las coordenadas de la primera
letra de cada aparición, indicando `H` para horizontal y `V` para vertical. Después queda
esperando a que se presione una tecla.

---

## 1. Contrato de Variables Compartidas

Todas las variables están declaradas al inicio de `proyecto.asm`, antes del programa
principal. Deben respetarse exactamente con estos nombres y tamaños:

| Variable | Tipo / Tamaño | Descripción |
| :--- | :--- | :--- |
| `SOPA` | `DB` (100 bytes) | Matriz fija de 10×10 almacenada de forma lineal por filas (índices `0..99`). Fórmula de acceso: `(FILA * 10) + COL`. |
| `N` | `DB` (1 byte) | Dimensión activa de la submatriz (`1 <= N <= 10`). Ninguna búsqueda debe leer filas o columnas `>= N`. |
| `PAL` | `DB` (cadena) | Palabra objetivo a buscar dentro de `SOPA` (en mayúsculas). |
| `LONG_PAL` | `DB` (1 byte) | Longitud de `PAL`, calculada automáticamente con `$ - PAL`. Se recalcula al cambiar la palabra. |
| `FILA_ACT` | `DB` (1 byte) | Fila actual (`0..N-1`) donde el recorrido principal encontró coincidencia con `PAL[0]`. |
| `COL_ACT` | `DB` (1 byte) | Columna actual (`0..N-1`) donde el recorrido principal encontró coincidencia con `PAL[0]`. |
| `CONTADOR` | `DB` (1 byte) | Acumulador total de apariciones encontradas (`VECES`). Inicializado en `0`. |
| `RES_FILA` | `DB` (50 bytes) | Arreglo con la fila inicial de cada coincidencia encontrada. |
| `RES_COL` | `DB` (50 bytes) | Arreglo con la columna inicial de cada coincidencia encontrada. |
| `RES_DIR` | `DB` (50 bytes) | Arreglo con la dirección de cada coincidencia: `'H'` (Horizontal) o `'V'` (Vertical). |

---

## 2. Integración de Módulos del Equipo

El bucle principal de `proyecto.asm` recorre la submatriz de `N×N`. Cuando la letra actual
coincide con `PAL[0]`, llama a las cuatro rutinas de búsqueda:

* **P1 (Completado):** Segmento de datos, recorrido principal (`BUCLE_FILA` / `BUCLE_COL`)
  y búsqueda horizontal izquierda → derecha (`BUSCAR_HOR_DER`).
* **P2 (Completado):** Búsqueda horizontal derecha → izquierda (`BUSCAR_HOR_IZQ`) y
  registro de aciertos (`GUARDAR_ACIERTO`).
* **P3 (Completado):** Búsquedas verticales (`BUSCAR_VER_ABAJO` y `BUSCAR_VER_ARRIBA`).
* **P4 (Completado):** Salida por pantalla con `INT 21h` (`IMPRIMIR_RESULTADOS`), impresión
  de números (`IMPRIMIR_NUMERO`) y pausa final.

Cada acierto se guarda en `RES_FILA`, `RES_COL` y `RES_DIR` usando `CONTADOR` como índice.
`GUARDAR_ACIERTO` evita escribir más de 50 resultados.

---

## 3. Salida por Pantalla

Para la matriz y la palabra que vienen por defecto (`HOLA` con `N = 10`), la salida es:

```text
VECES : 3

1, 3 H
2, 2 V
5, 9 H

PRESIONE UNA TECLA...
```

Formato de cada línea de resultado:

```text
<fila>, <columna> <H|V>
```

* La fila y la columna empiezan a contar desde `0`.
* `H` indica que la palabra está horizontal (sin importar el sentido).
* `V` indica que la palabra está vertical (sin importar el sentido).
* El programa no termina hasta que se presiona una tecla (`INT 21h`, `AH = 07h`).

---

## 4. Cómo Compilar y Ejecutar

La opción principal es **EMU8086**, el emulador usado en clase. El código también
funciona sin cambios en **NASM + DOSBox**.

### Opción A: EMU8086 (principal)

1. Abrir `Emu8086.exe`.
2. En el menú **file → open**, seleccionar `proyecto.asm`.
3. Presionar **ASSEMBLE** (o `F5`) y verificar que el ensamblado termine sin errores.
4. Presionar **RUN** (o `F9`).
5. Presionar la tecla **screen** dentro del emulador para ver la salida del programa.

También se puede ensamblar por lote desde la línea de comandos de EMU8086:

```bat
emu8086.exe /a C:\ruta\de\la\carpeta\del\proyecto
```

El ejecutable generado queda en `MyBuild\proyecto.com_` (la extensión con guion bajo es
normal en EMU8086). Para ejecutarlo, abrirlo desde el emulador o renombrarlo a `.com`.

### Opción B: NASM + DOSBox (Linux / Windows)

```bash
nasm -f bin proyecto.asm -o proyecto.com
dosbox proyecto.com
```

El resultado del ensamblado con NASM 2.16 es un `.COM` de 827 bytes que se ejecuta
correctamente en DOSBox. El binario generado (`proyecto.com`) está ignorado por Git
según `.gitignore`, por lo que debe reconstruirse con el comando anterior.

> **Compatibilidad con EMU8086:** la sintaxis se validó con **JWasm 2.21 en modo MASM**
> (la misma familia de sintaxis que usa EMU8086), compilando y ejecutando los 4 casos
> de prueba sin errores. No se usan directivas exclusivas de NASM.

---

## 5. Cómo Cambiar la Palabra o la Matriz

El programa es flexible: no hay que modificar la lógica de búsqueda.

* Cambiar solamente la palabra:

  ```asm
  PAL         DB 'CASA'
  LONG_PAL    DB $ - PAL
  ```

  `LONG_PAL` se recalcula automáticamente, incluso si la palabra cambia de longitud.

* Cambiar letras de la matriz: editar las filas de `SOPA` manteniendo exactamente
  10 caracteres por fila.

* Cambiar el área de búsqueda: modificar `N`. Si `N = 5`, solamente se busca en la
  submatriz de `5×5` de la esquina superior izquierda.

Después de cualquier cambio, volver a ensamblar y ejecutar.

---

## 6. Batería de Pruebas

La batería de pruebas, los valores esperados y los resultados verificados en EMU8086
están documentados en [`PRUEBAS.md`](PRUEBAS.md).
