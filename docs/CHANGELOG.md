# CHANGELOG

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Las fechas son AAAA-MM-DD. Cada hito de la Fase 1 sube la versión menor del juego (D-032).

## [Sin publicar]

Hito 5 (combate jugable), en curso. Primera entrega: conversor de Flash, visor y fondos de combate.

### Añadido
- Conversor de líneas de tiempo de Flash (D-046), como paso «Fondos de combate» de la herramienta de importación de assets (`res://tools/asset_import/flash/`):
  - lee el XML y el código de cada SWF que exporta JPEXS;
  - compila la línea de tiempo de cada clip en huecos y tramos: movimientos, color, modos de fusión, filtros, máscaras y etiquetas;
  - traduce los scripts de fotograma (`stop`, `gotoAndPlay`, `dispatchEvent`, `visible`);
  - renderiza las formas con JPEXS a la escala que necesitan, en hojas comprimidas;
  - guarda una escena por clip que usa el juego. Convertir dos veces da los mismos archivos.
- Reproductor `FlashClip` y sus piezas en `res://core/flash/`: línea de tiempo a 30 fps con las reglas de Flash, API como MovieClip, eventos como señales, color de Flash combinado sin el modulate de Godot, y filtros (desenfoque, resplandor, sombra, bisel, matriz de color) y modos de fusión con sombreadores.
- Los 3 fondos de combate convertidos en `res://assets/sprites/stages/` y enlazados desde su escenario (`StageData.scene_path`).
- Visor de clips convertidos (`res://tools/flash_viewer/`, F6): elige escena, salta a sus etiquetas, avanza fotograma a fotograma, muestra los eventos y los fotogramas por segundo.
- La ventana de pruebas (`res://tests/run_all_tests.tscn`) muestra arriba el resultado: en verde cuántas pruebas pasan o en rojo cuántas fallan.
- Pruebas nuevas: reproductor (fotogramas, bucles, scripts, subclips, eventos, color, grupos y fusiones), conversor (XML, compilación, máscaras, filtros, textos y scripts), los 3 fondos y la conservación de los fondos al reimportar los datos.

### Cambiado
- El importador de datos conserva `scene_path` de los escenarios si se sobrescriben.

### Decisiones
- D-046 (conversor y reproductor de líneas de tiempo) y D-047 (arte del HUD en los datos), aprobadas con el plan del hito 5.

### Comprobado antes de entregar
- Los 3 fondos, en 16 fotogramas de su bucle (del 1 al 709), comparados con los renders de JPEXS. Error medio por píxel de 0,75, 1,63 y 2,86 niveles de color (de 255); los píxeles con más de 48 niveles de diferencia son el 0,00 %, el 0,04 % y el 0,40 %, en bordes y en el contorno de los resplandores.
- Al comparar aparecieron tres errores del reproductor, ya corregidos:
  - los filtros no se aplicaban;
  - Godot aplicaba dos veces la transparencia a un grupo dentro de un clip semitransparente;
  - la copia parcial de pantalla para «superponer» no funciona en el renderizador Compatibilidad (ahora se copia la pantalla entera).
- Pasan las 341 pruebas sin errores ni avisos, y los 175 scripts del proyecto cargan sin errores.

## [0.4.0] - 2026-11-02 · Fase 1, hito 4: assets

### Añadido
- Herramienta de importación de assets en `res://tools/asset_import/` (D-043): se ejecuta con F6, llama a JPEXS y deja los archivos intermedios en `C:\GC_Remake\extraccion\assets\`.
- Animaciones de combate de los 11 aliens con arte en `res://assets/sprites/aliens/` (D-041):
  - los 14 estados del original (entrada, reposo, ataques, golpes, guardia, derrota…), con su sombra y sus efectos;
  - escala 2, en hojas de sprites comprimidas para la tarjeta gráfica;
  - fotogramas de impacto y de fin leídos del código de cada clip;
  - el logo del Omnitrix de los 8 relojes, en tres capas por reloj que se dibujan encima del fotograma (renderizado sin logo).
- `AlienViewData` y `AlienAnimationData` (`res://data/schema/`) y el campo `view_path` de cada alien.
- `AlienView` (`res://entities/alien_view/`): el alien en pantalla, con avisos de impacto y fin, logo según el reloj, reflejo para el rival y un marcador provisional para los aliens sin arte.
- Los 105 sonidos del original con su nombre (D-042): 10 músicas y bucles en `res://assets/audio/music/` y 95 efectos en `sfx/`.
- Visor de animaciones (`res://tools/alien_viewer/`), tablero de sonidos (`res://tools/sound_board/`) y hoja comparativa de fuentes (`res://tools/font_compare/`), los tres con F6.
- Liberation Sans (licencia OFL) entre las fuentes candidatas.
- Las fuentes elegidas por el director (D-045): 12 fuentes libres en `res://assets/fonts/`, con su licencia, y el catálogo `FontCatalog` (`res://data/config/fonts.tres`), que indica cuál sustituye a cada fuente del original. La hoja comparativa marca la elegida.
- Pruebas nuevas: lectura del XML de JPEXS y del código de los clips, SWF de render, empaquetado, capas del logo, `AlienView`, las animaciones de los 11 aliens contra la tabla de DISEÑO §14.2, los sonidos que nombran los datos y el catálogo de fuentes.

### Cambiado
- Versión del juego 0.4.0.
- `AudioManager` aplica el volumen del original: el de `config.xml` o el de la habilidad, por el volumen general; la música se repite con el bucle del archivo. Nuevo `play_cue()` para los sonidos de los datos.
- `AlienRegistry` comprueba que existen las animaciones que indica cada alien (sin cargarlas).
- El importador de datos conserva `view_path` si se sobrescriben los aliens.
- `extraer_gc.bat`: sin el modo `assets` (lo sustituye la herramienta de Godot) y con un modo `copiar`.

### Decisiones
- D-041 (animaciones de los aliens), D-042 (sonidos), D-043 (herramienta de importación de assets), D-044 (fondos e interfaz pasan a los hitos 5 y 6) y D-045 (fuentes elegidas).

### Comprobado antes de entregar
- Los 5 238 fotogramas de los 11 aliens, reconstruidos desde las hojas, son idénticos píxel a píxel a los renders de JPEXS.
- Con las capas del logo, los 5 238 fotogramas coinciden con el render de JPEXS de cada uno de los 8 relojes, sobre tres fondos distintos (como mucho 1 nivel de color de diferencia, por redondeo).
- En Godot (renderizador Compatibilidad), Pyronite con Watch1 y Watch5 y Aracnochimpance con Watch7 en plena estela se dibujan alineados al píxel con el render de JPEXS; la compresión BPTC deja un error medio de 0,1 niveles de color, sin diferencias visibles.
- Duraciones, impactos y eventos de fin de las 11 × 14 animaciones coinciden con la tabla de DISEÑO §14.2.
- Revisión visual de todos los estados de los 11 aliens. Encontró y corrigió tres problemas de la herramienta antes de entregar: faltaba la sombra en el bloqueo de Gourmand, Insectoid y Splixson y en el golpe por efecto de los dos últimos (su sombra se coloca sin matriz en el original); el logo de otro reloj dejaba un recuadro visible en las estelas semitransparentes (ahora va en tres capas, D-041); y quedaban píxeles inexactos en el borde del logo de algunos relojes (ahora los fotogramas se renderizan sin logo y cada reloj lo añade).
- Pasan las 319 pruebas, sin errores ni avisos, y la comprobación estricta de los 156 scripts.

## [0.3.0] - 2026-10-30 · Fase 1, hito 3: reglas sin gráficos

### Añadido
- Fórmulas del juego en `res://logic/formulas/` (D-037): niveles, stats, ataque, entrenamiento, recompensas y niveles de los rivales, con la aritmética exacta del original (D-010).
- Progresión en `res://logic/progression/` (D-038):
  - perfil del jugador con su formato de guardado;
  - aliens, entrenamiento e inventario;
  - tienda, recompensas y premios pendientes;
  - rivales aleatorios (D-016);
  - pelea rápida y torneos, con su cuota (D-023).
- Combate en `res://logic/battle/` (D-040): la máquina de estados del original con:
  - los momentos de efectos E1–E4;
  - ataque, defensa, objetos y cambios de alien;
  - derrotas y fin de la pelea.

  Produce los eventos en el orden en que se muestran y pide cada decisión con todas las acciones válidas.
- Los 24 efectos en `res://logic/effects/` (D-039).
- La IA del original con la regla de emergencia de D-015 (`res://logic/ai/` y `AIInputProvider`).
- `BattleRunner`: conecta la pelea con quien decide en cada bando y puede esperar a que la escena muestre los eventos.
- Acción "pasar el turno" (`PlayerAction.Kind.PASS`), que solo se ofrece cuando no hay ninguna otra (D-040).
- Simulador de peleas IA contra IA en `res://tools/battle_simulator/battle_simulator.tscn` (se ejecuta con F6):
  - equipos con nivel y semilla;
  - rivales de pelea rápida con su recompensa;
  - varias peleas con resumen;
  - registro en español que se guarda en `user://simulaciones/`.
- `GameLog` (D-036).
- `AlienRegistry` comprueba al cargar que cada efecto tiene el script de su comportamiento.
- 168 pruebas nuevas (280 en total):
  - vectores de DISEÑO §17;
  - reglas de §6, §7 y §16;
  - efectos, IA, ejecutor y simulador;
  - 150 peleas al azar, con un jugador que usa todos los objetos, que comprueban la coherencia del estado en cada paso.

### Cambiado
- Versión del juego 0.3.0.
- Las pruebas ya no envían errores ni avisos al depurador (D-036): después de correrlas, la pestaña Errores queda vacía.
- `AlienRegistry` crea las fórmulas que indica el balance (`AlienRegistry.formulas`), y `GameState` guarda el perfil de la partida en curso.
- `BalanceData`:
  - nuevo campo `formulas_script`;
  - `get_rival_stat_reduction` devuelve el último tramo si ninguno cubre el nivel, como el original.
- `SeededRng`: `ceil_roll`, `pick_index` y `next_seed`, para los sorteos del original.

### Decisiones
- D-036 (registro de errores), D-037 (módulo de fórmulas), D-038 (perfil y progresión), D-039 (efectos) y D-040 (motor de combate).

### Comprobado antes de entregar
- **Fórmulas:** reimplementación independiente en Python a partir del `config.json` del original. Son 50 106 comparaciones y ninguna da diferencias:
  - stats de los 26 aliens en los 99 niveles, como jugador y como rival;
  - curvas de XP;
  - 32 256 casos de daño;
  - probabilidades de esquiva y crítico (idénticas bit a bit);
  - recompensas.
- **Pruebas:** pasan las 280, sin ningún error ni aviso.
- **Tipado:** comprobación estricta de los 136 scripts, con los avisos de GDScript tratados como errores.

### Comprobado
- En el equipo del director (Windows, Godot 4.7.2, 2026-10-30): versión 0.3.0 y la pestaña Errores queda vacía tras las pruebas.
- El simulador con la semilla 1 da allí el mismo resultado que en el entorno de desarrollo (gana el jugador 2 en 12 turnos y Tetramand acaba con 18/90 PV): la pelea se reproduce igual en otro equipo.
- El director aprobó las 6 diferencias deliberadas de D-040 y decidió mantener «GOLPE MULTRIPLE» como en el original.

## [0.2.0] - 2026-10-24 · Fase 1, hito 2: datos

### Añadido
- Clases de datos en `res://data/schema/` (D-033): alien con sus habilidades, efecto, objeto, torneo con sus peleas y rivales, escenario, insignia, tienda, balance, reglas, partida nueva y configuración.
- Importador de datos en `res://tools/data_import/` (D-035): convierte `config.json`, `config.xml` y `texts-eng.xml` en los `.tres` de `res://data/` y en los textos. Se ejecuta desde el editor con `run_data_import.gd`. No sobrescribe sin permiso y repetirlo da los mismos archivos.
- Contenido del original en `res://data/`: 26 aliens (11 jugables y 15 sin arte) con sus 171 habilidades, 24 efectos, 24 objetos, 8 torneos, 3 escenarios, 6 insignias, la tienda (19 objetos y 6 aliens), el balance, la partida nueva y la configuración (volúmenes de 69 sonidos y voces del tutorial).
- `GameRules` (`res://data/balance/rules.tres`) con las opciones de las decisiones: B1/D-012 `stat_changes_revert_on_expire` (desactivada, como el original), B3/D-023 `tournament_fee_per_fight` (desactivada: cuota única), B4/D-014 `min_damage` = 1, B5/D-015 `ai_emergency_item` = Amber Ogía y B9/D-016 `rivals_always_allow_repeats` (desactivada).
- Textos en español (D-034): `res://data/texts/texts.csv` con los 251 textos del original y `texts_remake.csv` con el nombre y la descripción de las insignias.
- `AlienRegistry` carga y valida todo el contenido, lo sirve por id (`get_alien`, `get_items`, `get_tournament`…) y registra los textos al arrancar.
- 58 pruebas nuevas (112 en total): el contenido importado contra las tablas de DISEÑO §4, §7, §8, §9, §10, §11 y el Anexo A, los textos, el importador y el catálogo.

### Cambiado
- Versión del juego 0.2.0.
- `.gitignore`: no se versionan los `.translation` que Godot genera al importar los textos.

### Corregido
- B7: el efecto Drain se llama "Drenar"; el original lo llamaba "Limpieza", igual que Wipe.
- B8: los aliens disponibles se comparan por id exacto, no como subcadena.

### Decisiones
- D-033 (esquema de datos y catálogo), D-034 (textos) y D-035 (importador de datos y carpeta `res://data/config/`).

### Comprobado
- En el equipo del director (Windows, Godot 4.7.2, 2026-10-29): versión 0.2.0, pasan las 112 pruebas y los datos se ven en el Inspector.
- La primera copia de `alien_registry.gd` y `test_alien_registry.gd` que llegó al equipo era una versión anterior, que avisaba de cada error de carga por separado. Se reenvió la versión que los agrupa en un solo mensaje.

## [0.1.0] - 2026-10-24 · Fase 1, hito 1: esqueleto

### Añadido
- Proyecto de Godot 4.7 en `C:\GC_Remake\godot\`: pantalla base de 1920 × 1080 con estiramiento `canvas_items` y aspecto `keep`, ventana inicial de 1280 × 720, renderizador Compatibilidad y carpeta de datos `%APPDATA%\CampeonesGalacticos\`.
- Estructura de carpetas de D-021, con las carpetas aún vacías marcadas con `.gitkeep`.
- Autoloads: `EventBus` (eventos de pantalla, silencio y guardado), `GameState` (generador aleatorio de la sesión), `SaveManager` (guardado JSON versionado con escritura segura y copia de seguridad), `AudioManager` (buses Music y SFX, música en bucle, 8 voces de efectos, silencio), y `AlienRegistry` y `NetworkManager`, vacíos hasta los hitos y fases que los llenan.
- Utilidades: `As3Math` (conversión `int()` y `Math.round` como en AS3) y `SeededRng` (equivalente a `Math.random()` con semilla y estado guardables).
- Contrato del combate con quien decide: `PlayerAction`, `ActionRequest`, `InputProvider` y `LocalInputProvider` (D-025).
- Formato de partida: `SaveFormat`, `SaveMigrations` y `SaveLoadResult`.
- `StageFrame`: escenario de 1700 × 1100 unidades escalado y centrado, con marco lateral provisional (D-028).
- Pantalla de prueba del hito 1 con la cuadrícula del escenario, las posiciones de los aliens y datos de diagnóstico (versión de Godot, escala, ventana, carpeta de datos).
- GUT 9.7.1 en `res://addons/gut/` y 54 pruebas en `res://tests/unit/`.
- `res://tests/run_all_tests.tscn`: ejecuta todas las pruebas con F6, sin configurar el panel GUT.
- Repositorio Git: `.gitignore` y `.gitattributes` en `C:\GC_Remake\` (D-031).

### Decisiones
- D-023 a D-026: decisiones aprobadas con el plan de la Fase 1 (cuota de torneo, guardado en la Fase 1, combate por eventos, versiones). GUT pasa de la 9.6.1 propuesta a la 9.7.1, la versión para Godot 4.7.
- D-027 a D-032: renderizador, escenario, carpeta de datos, tipado estático obligatorio, control de versiones y numeración de versiones.

### Comprobado
- En el equipo del director (Windows, Godot 4.7.2, 2026-10-24): el proyecto arranca, la pantalla de prueba se ve bien y pasan las 54 pruebas.

### Documentación
- `PLAN-FASE-1.md`: plan aprobado y tabla de estado de los hitos.

## Fase 0 · Documentación (2026-10-21 a 2026-10-23)

### Cierre (2026-10-23)

#### Añadido
- `DISEÑO.md` §16: resultados de las pruebas en el juego original (vídeo de pruebas en dos partes), con los tiempos del vídeo donde se ve cada resultado.
- `DISEÑO.md` §6.4: tiempos de la interfaz de combate (presentación de habilidades, textos emergentes, barras, iconos de estado, marcador de turno), medidos en el código y el SWF y comprobados en el vídeo.
- `DECISIONES.md`: D-021 (estructura de carpetas) y D-022 (arte a 1920 × 1080), aprobadas por el director.
- `DECISIONES.md`: propuestas P-015 (guardado en la Fase 1), P-016 (combate: lógica y presentación) y P-017 (versión de Godot y de GUT).
- `PLAN-FASE-1.md`: plan de la Fase 1 en 7 hitos.

#### Cambiado
- `DISEÑO.md` pasa a la versión 0.3 (Fase 0 cerrada).
- `DECISIONES.md`: D-012 confirmada por el director.
- `DISEÑO.md` §10 y §15 y `DECISIONES.md` P-005: el cobro de la cuota en cada pelea queda confirmado en el vídeo; se propone un cobro único con opción para replicar el original.

### Decisiones (2026-10-23)

#### Añadido
- `DECISIONES.md`: decisiones D-010 a D-020 (fórmulas, importación de datos, cambios de stats, bonificación de oro, daño mínimo, IA sin acción válida, rivales aleatorios, resolución, animaciones, fuentes y sistemas secundarios).
- `DECISIONES.md`: propuestas en revisión P-013 (estructura de carpetas) y P-014 (arte a 1920 × 1080 y proporción 16:9).
- `DISEÑO.md` §14.7: resolución del arte (vectorial y raster, tamaños) y cobertura del 16:9.

#### Cambiado
- `DISEÑO.md` §15: la columna de propuestas pasa a indicar la decisión tomada.

### Análisis (2026-10-21)

#### Añadido
- `DISEÑO.md`: mecánicas, flujo de pantallas, fórmulas, máquina de estados del combate, efectos, IA, objetos, aliens, torneos, guardado, controles, inventario de assets, comportamientos dudosos y vectores de prueba.
- `DECISIONES.md` con las decisiones D-001 a D-009 y los temas pendientes P-001 a P-013 para el plan de la Fase 1.
- `CHANGELOG.md`.
- `extraer_gc.bat`: extracción de código y assets con JPEXS por línea de comandos.
- Referencia del original en los archivos del proyecto: `referencia-as3/` (129 archivos de código AS3 consolidados en 8 documentos) y `referencia-datos/` (`config.json`, `config.xml`, `texts-eng.xml`).
