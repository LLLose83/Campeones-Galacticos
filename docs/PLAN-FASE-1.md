# PLAN — Fase 1 (paridad)

| | |
|---|---|
| Estado | Aprobado por el director el 2026-10-24. Hito 5 comprobado en tu equipo el 2026-11-15. Hito 6: plan aprobado por el director el 2026-11-15 (D-051 a D-054); parte 1 comprobada en tu equipo el 2026-11-20; parte 2 entregada y probada el 2026-11-20, y su arreglo de la tecla R comprobado; parte 3 entregada el 2026-11-21 y comprobada en tu equipo el 2026-11-24; parte 4 entregada el 2026-11-25 (versión 0.6.0) y comprobada en tu equipo el mismo día. Hito 7: plan aprobado por el director el 2026-11-25 (D-055 a D-057); parte 1 entregada el 2026-11-25 (versión 0.6.1) y comprobada en tu equipo el 2026-11-26; arreglo de la animación de los botones entregado el 2026-11-26 (versión 0.6.2) y comprobado el mismo día; parte 2 entregada el 2026-11-26 (`PARIDAD.md`) y revisada por ti el 2026-12-29; arreglo de los resplandores girados (cartel de Pyronite) entregado el 2026-12-27 (versión 0.6.3) y comprobado en tu equipo el 2026-12-28; parte 3: plan aprobado por el director el 2026-12-29, y arreglos de la pantalla VS y de la pantalla completa entregados y comprobados en tu equipo el mismo día (versión 0.6.4); versión 1.0.0 entregada el 2026-12-29: **Fase 1 cerrada**, con la aprobación del director |
| Objetivo | El juego original completo en Godot, con el mismo contenido, números y sensación, exportado a `.exe` de Windows |
| Referencias | `DISEÑO.md` v0.3 · `DECISIONES.md` (D-001 a D-060) · `PARIDAD.md` |

## Alcance

**Entra:** los 11 aliens jugables con sus animaciones y sonidos; pelea rápida; los 8 torneos con su cuadro y sus premios; tienda, entrenamiento, equipo, ficha del alien, cartas, medallas y relojes; tutorial; insignias como logros locales (D-020); música y efectos, con el botón de silencio del original; guardado automático en una ranura (D-024); exportación a `.exe`.

**No entra:** menú de opciones, varias ranuras y exportar o importar partidas (Fase 2); canje de códigos y los 15 aliens sin arte (Fase 3); torneos nuevos e IA que usa objetos (Fase 4); controles táctiles y Android (Fase 5); red (Fase 6).

## Hitos

Cada hito termina con algo que pruebas en tu equipo. No paso al siguiente hasta que el anterior funcione.

| Hito | Contenido | Cómo lo pruebas |
|---|---|---|
| **H1 · Esqueleto** | `project.godot` (1920 × 1080, `canvas_items`, `keep`), carpetas de D-021, autoloads (EventBus, GameState, SaveManager, AlienRegistry, AudioManager y NetworkManager vacío), utilidades (aritmética como AS3, aleatorio con semilla), `InputProvider` con su implementación local, escena principal con el encuadre 1669 × 1080 y un marco lateral provisional (D-022, D-028), GUT 9.7.1 incluido | Abres el proyecto, ejecutas la escena principal (F5) y las pruebas (`res://tests/run_all_tests.tscn` + F6) |
| **H2 · Datos** | Clases de los Resources, importador del editor (`config.json`, `config.xml`, `texts-eng.xml` → `.tres` y traducciones) y las opciones de datos de las decisiones (B1, B3, B4, B9…) | Ejecutas el importador una vez, revisas algunos `.tres` en el inspector y pasas las pruebas (recuentos y valores de DISEÑO §4 y §8–§10) |
| **H3 · Reglas sin gráficos** | Fórmulas (D-010); progresión: niveles, stats, entrenamiento, recompensas, rivales (D-016) y tienda; combate completo: E1–E4, acciones, los 24 efectos e IA (D-015), con eventos (D-025); simulador de peleas IA contra IA con semilla | Pruebas con los vectores de DISEÑO §17 y las reglas de §6 y §16; ejecutas el simulador y miras el registro |
| **H4 · Assets** | Herramienta de importación que llama a JPEXS y convierte las animaciones de los aliens en hojas de sprites y `SpriteFrames` con los fotogramas de impacto y fin (D-018, D-041, D-043); sonidos y música con sus nombres originales (D-042); hoja comparativa de fuentes (D-019). La conversión de fondos e interfaz pasa a H5 y H6 (D-044) | Revisas el visor de animaciones (todos los aliens y animaciones), escuchas los sonidos y eliges las fuentes |
| **H5 · Combate jugable** | Herramienta que convierte las líneas de tiempo de Flash en escenas (D-044), usada para los fondos de combate (D-022) y el HUD. Escena de combate: escenario, aliens, HUD completo (barras, paneles de stats, iconos de estado, menús de ataque, defensa, objetos y cambio), presentación de habilidades, textos emergentes, marcador de turno y sonidos, con los tiempos de DISEÑO §6.4; lanzador de depuración para elegir equipos | Juegas peleas y las comparas con el original |
| **H6 · Pantallas y progreso** | Pantallas convertidas con la herramienta de H5: carga, menú principal, mapa, tienda, entrenamiento, equipo, ficha, cartas y medallas, relojes, selección de pelea rápida y de torneo, cuadro, ventanas de premios, tutorial, logros y silencio; guardado automático (D-024) | Empiezas partida nueva y repites el recorrido del vídeo de pruebas hasta el Torneo 2, comparando números y pantallas |
| **H7 · Paridad y .exe** | Lista de comprobación de paridad (pantallas, números, tiempos y sonidos) contra el original y correcciones; exportación a Windows con icono, nombre y versión | Ejecutas el `.exe` en tu equipo sin Godot instalado |

## Cómo trabajamos

- Al empezar cada hito te digo qué archivos voy a crear. Los escribo directamente en `C:\GC_Remake\godot\` mientras tu equipo esté conectado a esta conversación (si no, te los envío) y te indico su ruta en `res://` y los pasos del editor.
- Al terminar cada hito me pasas la salida de las pruebas o lo que observes.
- Si algo falla, me pasas el mensaje completo del depurador y tu versión de Godot.
- `DECISIONES.md` y `CHANGELOG.md` se actualizan en cada hito.
- Control de versiones con Git (GitHub Desktop) en `C:\GC_Remake\` (D-031): después de cada entrega haces un commit con el resumen que te doy, así ves qué cambió y puedes deshacerlo.

## Antes de empezar (tú)

1. Instalar **Godot 4.7.2** estable, edición estándar (no .NET), desde godotengine.org. ✔
2. Opcional: instalar Git o GitHub Desktop. ✔ (GitHub Desktop)

GUT 9.7.1 va incluido en el proyecto (`res://addons/gut/`, D-026). La versión de Godot se ve en la pantalla de prueba del hito 1. Las plantillas de exportación se instalan en el hito 7.

## Decisiones aprobadas con este plan (2026-10-24)

| # | Decisión |
|---|---|
| D-023 (P-005) | Cuota de torneo con cobro único al entrar; opción en datos para replicar el cobro por pelea del original |
| D-024 (P-015) | Guardado automático en una ranura, con el formato definitivo, ya en la Fase 1 |
| D-025 (P-016) | Combate resuelto en la lógica, que produce eventos; la escena los reproduce con los tiempos del original |
| D-026 (P-017) | Godot 4.7.2 (solo parches 4.7.x durante la fase) y GUT 9.7.1 (corregido: la 9.6.1 es para Godot 4.6) |

## Hito 6 · plan aprobado (2026-11-15)

**Qué añade:** el juego entero jugable: pantalla de carga, menú principal y aviso de partida nueva; mapa con sus ventanas de premios; tienda y compra, entrenamiento, reloj y cartas; selección de equipo, selección de torneo y cuadro; pantalla VS, victoria, derrota y confirmación de salida; tutorial. Con guardado automático (D-052) y las 6 insignias como logros locales (D-054).

**Decisiones aprobadas con el plan:** D-051 (pantallas y flujo), D-052 (guardado automático), D-053 (cuadro del torneo en la lógica) y D-054 (logros locales).

**Diferencias a propósito con el original:**
- El botón «Código» queda desactivado hasta la Fase 3. En este build ningún código funciona (DISEÑO §11).
- Teclado y mando en todas las pantallas, como en el HUD (D-048).
- «Reintentar» una pelea rápida mantiene los mismos rivales, con una semilla nueva.

| Parte | Qué incluye | Cómo lo pruebas |
|---|---|---|
| 1 · Entrada y mapa | Paso «Pantallas» de la herramienta de importación, que convierte las 22 SWF con su arte por contenido. Base de pantallas y botones, botón de sonido, transiciones y desenfoque. Pantalla de carga, menú principal, aviso de partida nueva, partida nueva y continuar con guardado automático. Mapa con nivel, oro, medallas y reloj, y ventanas de premios | Con F5 vas del menú al mapa. Cierras el juego, eliges «Continuar» y el mapa sale como lo dejaste |
| 2 · Ventanas del mapa | Tienda, confirmación de compra, «no tienes oro», entrenamiento, selección de reloj y cartas | Compras, entrenas y cambias de reloj. Al continuar, todo sigue ahí |
| 3 · Peleas | Selección de equipo, pelea rápida, pantalla VS, la pelea del hito 5, victoria y derrota con reintentar, HUD de la pelea con su ventana de salir y la pausa. Selección de torneo con requisitos y cuota, cuadro, peleas seguidas, final y premios | Peleas rápidas y un torneo completo, comparando los números con el vídeo |
| 4 · Tutorial y cierre | Las 6 secciones del tutorial con Ben y sus voces, elección del primer alien, logros, versión 0.6.0 y una prueba automática que recorre el juego | Partida nueva y el recorrido del vídeo de pruebas hasta el Torneo 2 |

## Hito 7 · plan aprobado (2026-11-25)

**Qué añade:** cierra la Fase 1 con la versión 1.0.0: el juego completo, comparado punto por punto con el original, en un .exe que funciona sin Godot.

**Decisiones aprobadas con el plan:** D-055 (exportación a Windows), D-056 (icono, el logo del Omnitrix) y D-057 (pantalla completa con Alt+Enter o F11).

**Aclaraciones del director:** el .exe se llama «Campeones Galácticos». No se hace nada con las partidas guardadas desde el editor: eran solo de prueba.

| Parte | Qué incluye | Cómo lo pruebas |
|---|---|---|
| 1 · El .exe | Exportación a Windows (64 bits, versión final sin teclas de prueba, datos dentro del .exe, sin `tools/`, `tests/` ni GUT), icono, nombre, versión y descripción, `exportar_exe.bat`, LEEME y licencias, y pantalla completa. La exportación va primero porque un juego exportado no ve los archivos igual que el editor | Instalas las plantillas de exportación, ejecutas el `.bat` y juegas el .exe: partida nueva, una pelea, cerrar y continuar. Miras el icono y la versión en Propiedades |
| 2 · Lista de paridad | `docs/PARIDAD.md`: cada pantalla (también sus animaciones al pasar el ratón), número, tiempo y sonido del original con su estado (igual, diferencia aprobada o pendiente). Comprobaciones automáticas: sonidos que el original reproduce y el remake no, textos sin usar, los 8 torneos jugados por la IA contra las tablas de DISEÑO y los tiempos de DISEÑO §6.4 | Comparas con el original en Flashpoint lo que solo se ve a ojo, con la lista delante |
| 3 · Correcciones y 1.0.0 | Arreglos de lo que salga de la lista y de tus pruebas, versión 1.0.0 en el juego y en el .exe, y documentación al día | El .exe 1.0.0 en tu equipo. Con eso se cierra la Fase 1 |

## Estado de los hitos

| Hito | Versión | Estado |
|---|---|---|
| H1 · Esqueleto | 0.1.0 | Comprobado el 2026-10-24 en tu equipo: arranca y pasan las 54 pruebas |
| H2 · Datos | 0.2.0 | Comprobado el 2026-10-29 en tu equipo: versión 0.2.0, pasan las 112 pruebas y los datos se ven en el Inspector. Los `.tres` se entregaron ya generados por el importador (D-035) |
| H3 · Reglas sin gráficos | 0.3.0 | Comprobado el 2026-10-30 en tu equipo: versión 0.3.0, sin errores en el depurador y el simulador da el mismo resultado que en el entorno de desarrollo |
| H4 · Assets | 0.4.0 | Comprobado el 2026-11-02 en tu equipo: versión 0.4.0, pasan las 319 pruebas, el visor de animaciones y el tablero de sonidos funcionan, y fuentes elegidas (D-045). Las animaciones de los 11 aliens se comprobaron antes píxel a píxel contra los renders de JPEXS |
| H5 · Combate jugable | 0.5.0 | Comprobado el 2026-11-15 en tu equipo: peleas completas en el lanzador y el botón de ataque bloqueado se ve bien. Plan aprobado el 2026-11-02 (D-046, D-047). Se entregó en tres partes. 1) Conversor, visor y fondos: comprobada en tu equipo el 2026-11-02 (pasan las 341 pruebas y los 3 fondos van a 60 fps). 2) HUD (D-048): comprobada en tu equipo el 2026-11-03, tras arreglar los botones de acción y las fichas de los aliens en reserva. 3) Escena de combate y lanzador (D-049): entregada el 2026-11-03; el 2026-11-15 se arregló el botón de ataque bloqueado, que salía blanco (D-050), y se comprobó en tu equipo |
| H6 · Pantallas y progreso | 0.6.0 | Comprobado el 2026-11-25 en tu equipo: pasan las pruebas y el juego va bien. Plan aprobado el 2026-11-15 (D-051 a D-054), en cuatro partes (arriba). 1) Entrada y mapa: comprobada en tu equipo el 2026-11-20 (pasan las 425 pruebas; «Continuar» y el aviso de partida nueva funcionan). La tecla de premios de prueba pasó de F9 a R, porque F9 pausa el juego desde el editor (comprobado en tu equipo). 2) Ventanas del mapa: entregada el 2026-11-20 y probada en tu equipo el mismo día (pasan las 451 pruebas; comprar y entrenar funcionan). La tecla R no daba premios después de cerrar una ventana del mapa: arreglada el mismo día (452 pruebas con el renderizador) y comprobada en tu equipo. 3) Peleas: entregada el 2026-11-21 (482 pruebas con el renderizador) y comprobada en tu equipo el 2026-11-24: todo correcto. 4) Tutorial y cierre: entregada el 2026-11-25 con la versión 0.6.0 (520 pruebas con el renderizador, entre ellas el recorrido del vídeo de pruebas hasta el Torneo 2) y comprobada en tu equipo el mismo día |
| H7 · Paridad y .exe | 1.0.0 | Cerrado el 2026-12-29 con la versión 1.0.0, y con él la Fase 1 (lo aprobó el director). Plan aprobado el 2026-11-25 (D-055 a D-057), en tres partes (arriba). 1) El .exe: entregada el 2026-11-25 con la versión 0.6.1 (528 pruebas con el renderizador) y comprobada en tu equipo el 2026-11-26. En esa prueba viste que los botones no se animaban al pasar el ratón: arreglado el mismo día en la 0.6.2 (531 pruebas) y comprobado en tu equipo. 2) Lista de paridad: entregada el 2026-11-26 (`docs/PARIDAD.md`; las comprobaciones automáticas no encontraron pendientes; 532 pruebas) y revisada por ti el 2026-12-29 (abajo). En una pelea viste cuñas naranjas junto a la cara de Pyronite en su cartel de ataque: arreglo entregado el 2026-12-27 en la 0.6.3 (D-058) y comprobado en tu equipo el 2026-12-28. 3) Correcciones y 1.0.0: al probar el juego entero viste que juega igual, salvo dos fallos: la pantalla VS se trababa si pulsabas «Participar» muy rápido, y tras horas de juego la pantalla completa no se dejaba quitar. Plan aprobado el 2026-12-29: primero la 0.6.4 con los dos arreglos (D-059, D-060), entregada y comprobada en tu equipo el mismo día; después, la 1.0.0. Tu revisión a ojo de `PARIDAD.md` (pantallas y sonidos) terminó el 2026-12-29 sin diferencias, y la 1.0.0 se entregó ese mismo día |
