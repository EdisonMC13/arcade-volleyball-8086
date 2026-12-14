# Arcade Volleyball - 8086 Assembly (MASM 5.00)

Implementación completa del clásico **Arcade Volleyball** en lenguaje ensamblador **Intel 8086**, diseñado para ensamblarse con **MASM 5.00** y ejecutarse en **DOSBox 0.74-3** utilizando únicamente servicios de la BIOS (`INT 10h` / `INT 21h`) y acceso directo a hardware de E/S (teclado, PIC 8259A, PIT 8253/8254 y PPI 8255).

## Jugar ahora en el navegador (sin instalar DOSBox)

Haz clic en el siguiente enlace para ejecutar el juego directamente online con sonido:
**[Jugar Arcade Volleyball en línea](https://edisonmc13.github.io/arcade-volleyball-8086/)**

## Características Principales

- **Gráficos CGA 320×200 (4 colores, Modo `04h`):** Renderizado píxel a píxel mediante `INT 10h / AH=0Ch`, sprites detallados con transparencia (`SI`) y texto a color en menús y marcadores (`INT 10h / AH=0Eh`).
- **Renderizado sin parpadeo:** Escenario estático dibujado una sola vez, actualización atómica por objeto (borrado selectivo + redibujado inmediato) y sincronización con el retrazo vertical CGA (`VSync`, puerto `03DAh`).
- **Control simultáneo en tiempo real (`INT 09h`):** Reemplazo temporal del vector de interrupción del teclado para leer *Make/Break codes* directamente del puerto `60h` en una tabla de estados (`KEY_STATE`), enviando `EOI` al PIC 8259A (`20h`) y restaurando el vector original de la BIOS al salir.
- **Máquina de Estados Finitos (FSM):** Navegación uniforme con flechas y `Enter` a través de cuatro escenas: Menú Principal, Submenú de Dificultad de IA, Partida Activa y Pantalla de *Game Over* con ganador y marcador final.
- **Modos de juego:**
  - **2 Jugadores** en el mismo teclado con movimiento y salto simultáneos.
  - **1 Jugador vs. IA** con tres niveles configurables en tiempo de ejecución (**Fácil**, **Medio** y **Difícil**).
- **Física en aritmética entera y colisiones AABB:** Gravedad parabólica sin punto flotante, rebote direccional según el punto de impacto, remates en salto y desvío pseudoaleatorio anti-bucle leyendo el Canal 0 del PIT 8253 (`43h`/`40h`).
- **Efectos de sonido por PC Speaker:** Generación de ondas cuadradas programando el Canal 2 del PIT 8253 (`43h`/`42h`) y el Puerto B del PPI 8255 (`61h`) para navegación en menús, confirmación, rebotes, remates, puntos y fanfarria de victoria.

## Controles

| Acción | Jugador 1 (Cian) | Jugador 2 (Magenta) | Menús |
| :--- | :---: | :---: | :---: |
| Mover izquierda | `Z` | `←` | — |
| Mover derecha | `C` | `→` | — |
| Saltar / Rematar | `X` | `↑` | — |
| Navegar opciones | — | — | `↑` / `↓` |
| Confirmar | — | — | `Enter` |
| Volver al menú | `ESC` | `ESC` | `ESC` (Submenú IA) |

## Compilación y Ejecución (DOSBox 0.74-3)

1. Monta la carpeta del proyecto en DOSBox (donde se encuentren `MASM.EXE`, `LINK.EXE` y `Pong.asm`):
   ```bat
   mount c C:\ruta\a\tu\carpeta
   c:
   ```
2. Ensambla, enlaza y ejecuta (o ejecuta directamente `pong` usando el `PONG.EXE` incluido):
   ```bat
   masm /a pong.asm;
   link pong.obj;
   pong
   ```
   *(Recomendación en DOSBox: presiona `Ctrl + F12` hasta ~8000–10000 cycles para un dibujado fluido; la velocidad del juego se mantiene constante gracias a `INT 21h / 2Ch`).*

## Video de Demostración

- **[Ver video de demostración en YouTube](https://www.youtube.com/watch?v=_ihlk727bXU)**