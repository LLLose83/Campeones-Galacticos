# CHANGELOG

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Las fechas son AAAA-MM-DD. Cada hito de la Fase 1 sube la versión menor del juego (D-032).

## [Sin publicar]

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
