# Buscador en Sopa de Letras (Ensamblador 8086)

Proyecto de **Organización del Computador** desarrollado en ensamblador x86 (16 bits).

---

## 1. Contrato de Variables Compartidas (Módulo P1)

Todas las variables están declaradas en `SECTION .DATA` de `proyecto.asm` y deben respetarse exactamente con estos nombres y tamaños:

| Variable | Tipo / Tamaño | Descripción |
| :--- | :--- | :--- |
| `SOPA` | `DB` (100 bytes) | Matriz fija de 10×10 almacenada de forma lineal por filas (índices `0..99`). Fórmula de acceso: `(FILA * 10) + COL`. |
| `N` | `DB` (1 byte) | Dimensión activa de la submatriz ($1 \le N \le 10$). Ninguna búsqueda debe leer filas o columnas $\ge N$. |
| `PAL` | `DB` (cadena) | Palabra objetivo a buscar dentro de `SOPA` (en mayúsculas). |
| `LONG_PAL` | `DB` (1 byte) | Longitud de `PAL` calculada automáticamente (`$ - PAL`). |
| `FILA_ACT` | `DB` (1 byte) | Fila actual (`0..N-1`) donde el recorrido principal encontró coincidencia con `PAL[0]`. |
| `COL_ACT` | `DB` (1 byte) | Columna actual (`0..N-1`) donde el recorrido principal encontró coincidencia con `PAL[0]`. |
| `CONTADOR` | `DB` (1 byte) | Acumulador total de apariciones encontradas (`VECES`). Inicializado en `0`. |
| `RES_FILA` | `DB` (50 bytes) | Arreglo con la fila inicial de cada coincidencia encontrada. |
| `RES_COL` | `DB` (50 bytes) | Arreglo con la columna inicial de cada coincidencia encontrada. |
| `RES_DIR` | `DB` (50 bytes) | Arreglo con la dirección de cada coincidencia: `'H'` (Horizontal) o `'V'` (Vertical). |

---

## 2. Integración de Módulos del Equipo

En el bucle principal de `proyecto.asm` ya están preparadas las llamadas para integrar las demás partes:

* **P1 (Completado):** Definición del segmento de datos, recorrido principal (`BUCLE_FILA` / `BUCLE_COL`) y búsqueda horizontal izquierda → derecha (`BUSCAR_HOR_DER`).
* **P2:** Implementar `GUARDAR_ACIERTO` (guarda `FILA_ACT`, `COL_ACT` y `DL` (`'H'`/`'V'`) en la posición `CONTADOR` e incrementa `CONTADOR`) y `BUSCAR_HOR_IZQ`.
* **P3:** Implementar `BUSCAR_VER_ABAJO` y `BUSCAR_VER_ARRIBA`.
* **P4:** Implementar `IMPRIMIR_RESULTADOS` leyendo `CONTADOR`, `RES_FILA`, `RES_COL` y `RES_DIR`.

---

## 3. Cómo Compilar y Ejecutar (NASM + DOSBox)

1. Ensamblar el código fuente a ejecutable de 16 bits:
   ```bash
   nasm -f bin proyecto.asm -o proyecto.com









