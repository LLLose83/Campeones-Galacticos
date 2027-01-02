# Campeones Galácticos · remake en Godot

Port nativo no oficial del juego Flash de Ben 10 **Campeones Galácticos** (Purple Tree Studio para Cartoon Network Latinoamérica, 2014), rehecho en Godot 4 para jugarlo como un `.exe` de Windows, sin navegador ni Flash Player.


**Versión actual: 1.0.0.** Con ella se cerró la Fase 1: el juego original completo, comparado punto por punto con el original ([`docs/PARIDAD.md`](docs/PARIDAD.md)).

## El juego

Es un RPG por turnos. Formas un equipo de 1 a 4 aliens del Omnitrix y peleas 1 contra 1 con el alien activo de cada equipo. En tu turno puedes atacar, defenderte, usar un objeto o cambiar de alien.

- **Progreso:** con Ben, en el tutorial, eliges tu reloj y tu primer alien. Después juegas peleas rápidas y torneos, ganas XP y oro, entrenas la fuerza, la defensa y la agilidad de tus aliens y compras objetos. Así se abren torneos más difíciles y aliens nuevos.
- **Contenido:** 11 aliens jugables, 24 objetos, 8 torneos con su cuadro y sus premios, 3 escenarios, 8 relojes y 6 logros.
- **Pantallas:** el mapa, con la tienda, el entrenamiento, el reloj y las cartas de héroe; la selección de equipo, la pantalla VS, la pelea, la victoria y la derrota; la selección de torneo y su cuadro.
- **Guardado automático:** la partida se guarda sola en los mismos momentos que en el original, en `%APPDATA%\CampeonesGalacticos\saves\`.

Las reglas, las fórmulas y los tiempos son los del original. Las pocas diferencias, todas a propósito, están en [`docs/PARIDAD.md`](docs/PARIDAD.md) §6.

## Controles

El original solo se jugaba con el ratón. El remake deja el ratón igual y añade teclado, mando y pantalla completa:

| Acción | Ratón (como el original) | Teclado | Mando |
|---|---|---|---|
| Moverse entre botones | Apuntar | Flechas, o Tab y Shift+Tab | Cruceta o stick |
| Aceptar | Clic | Enter o Espacio | A |
| Cancelar o cerrar el menú abierto | Clic en cerrar o fuera del menú | Esc | B |
| Pantalla completa o ventana | — | Alt+Enter o F11 (en Mac, Control+Comando+F) | — |

- La primera tecla de dirección o de aceptar enfoca el botón principal de la pantalla (en el aviso de partida nueva, «Cancelar»). Con el ratón no se enfoca nada, así que todo se ve como en el original.
- Solo responde la pantalla de arriba: con una ventana abierta, lo de debajo no recibe ni el ratón ni el foco.
- En la pelea, la primera tecla enfoca el primer botón del menú que se ve, las flechas recorren sus opciones y cancelar cierra el menú abierto.
- La pantalla completa todavía no se guarda: el juego empieza siempre en ventana. Un segundo cambio en menos de medio segundo no cuenta.

**Solo al ejecutar desde el editor** (compilaciones de depuración): en el mapa, R da premios de ejemplo, y las teclas del 1 al 6 muestran el aviso de cada logro. F9 y F10 son de la barra de juego del editor de Godot (pausar y avanzar un fotograma), no del juego.

## Jugar

El `.exe` de la 1.0.0 está en [`releases/1.0.0/`](releases/1.0.0/), guardado con Git LFS (ocupa 1,5 GB), junto con su `LEEME.txt` y las licencias. No hace falta instalar nada: se abre y se juega.

O por mediafire con el siguiente enlace: https://www.mediafire.com/file/cgvlcw1uqwg0p4i/Campeones+Galácticos.exe/file

- El `.exe` no está firmado, así que el Control inteligente de aplicaciones de Windows 11 puede bloquearlo.
- Si algo falla, el registro del juego está en `%APPDATA%\CampeonesGalacticos\logs\godot.log`.

**Linux y Mac:** desde la 1.1.0 hay también port para Linux de 64 bits y para Mac (este, sin comprobar en una Mac de verdad). Se exportan con `exportar_linux_mac.bat` y cada uno lleva su LEEME.

## Desarrollo

- **Motor:** Godot 4.7.2, edición estándar. Abre `godot/project.godot` y pulsa F5.
- **Pruebas:** `res://tests/run_all_tests.tscn` con F6. GUT 9.7.1 va incluido.
- **Exportar el `.exe`:** `exportar_exe.bat` lo deja en `builds\`, fuera de Git, con el LEEME y las licencias. Para guardar una versión en el repositorio, se copia a `releases/<versión>/`.
- **Exportar para Linux y Mac:** `exportar_linux_mac.bat` los deja en `builds\`. La primera vez Godot prepara las texturas otra vez y puede tardar.
- **Documentación** (`docs/`): el diseño del original (`DISEÑO.md`), las decisiones (`DECISIONES.md`), el historial de cambios (`CHANGELOG.md`), el plan de la Fase 1 (`PLAN-FASE-1.md`) y la lista de paridad (`PARIDAD.md`).
- **Material del original:** `original/` (el juego original) y `extraccion/` (lo que se saca de él con JPEXS, con el código descompilado y las fuentes del original) se guardan aquí como copia del material de base. Las fuentes del original son comerciales y no entran en el proyecto de Godot. Por todo esto, el repositorio tiene que seguir privado.

## Licencias

Hecho con [Godot Engine](https://godotengine.org/) (licencia MIT). Las fuentes son libres, con licencia SIL Open Font License 1.1. Los textos de las licencias van en `releases/1.0.0/licencias/`.
