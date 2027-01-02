# DECISIONES

Registro de lo que se decidió en el proyecto y por qué. Las decisiones se numeran y no se borran: si una cambia, se añade otra que la sustituye y se indica en ambas.

## Decididas

| # | Fecha | Decisión | Motivo |
|---|---|---|---|
| D-001 | 2026-10-21 | Motor Godot 4 (última estable) con GDScript de tipado estático | Base del proyecto: exporta a Windows y Android, gratuito, buen soporte 2D |
| D-002 | 2026-10-21 | Reimplementar el juego en Godot. El ActionScript es la especificación; no se emula el SWF | Base del proyecto. Permite crecer (aliens, torneos, Android, LAN) sin depender de Flash |
| D-003 | 2026-10-21 | Respaldo opcional jugable: el juego original con Ruffle de escritorio, desde `C:\GC_Remake\original\` | Base del proyecto. Sirve también como referencia para comparar la sensación |
| D-004 | 2026-10-21 | El original es ActionScript 3 (SWF v10, 850 × 550, 30 fps), repartido en 39 SWF; toda la lógica está en `game.swf` | Confirmado al analizar los archivos |
| D-005 | 2026-10-21 | Referencia de paridad: la versión modificada por RafaSSJ/Mishi (curación de Flashpoint), no la original de Cartoon Network | Es la versión disponible. Confirmado por el director del proyecto; se puede revisar más adelante |
| D-006 | 2026-10-21 | Los 8 torneos del original forman parte de la Fase 1 (paridad). La Fase 4 pasa a ser "torneos nuevos y reglas ampliadas" | El original ya tiene torneos definidos en datos. Confirmado por el director del proyecto |
| D-007 | 2026-10-21 | Los 15 aliens definidos solo en datos (sin arte) quedan para la Fase 3 | Tienen stats y habilidades, pero no arte, nombres de habilidades ni sonidos. Confirmado por el director del proyecto |
| D-008 | 2026-10-21 | Extracción con JPEXS 26.4.0 por línea de comandos (`extraer_gc.bat`). Salida en `C:\GC_Remake\extraccion\`, fuera del proyecto Godot. A `res://assets/` solo se copia lo necesario | Repetible. Evita que Godot importe miles de archivos que no se usan |
| D-009 | 2026-10-21 | Copia consolidada del código y los datos originales en los archivos del proyecto (`referencia-as3/`, `referencia-datos/`). Se excluyen las librerías externas | Disponible en cualquier chat. Las librerías se sustituyen por equivalentes de Godot |
| D-010 | 2026-10-23 | **Fórmulas:** se replican exactamente (mismo orden de operaciones y mismo truncamiento a entero que el AS3) en un módulo propio de fórmulas. Las constantes salen de los datos (`balance`) y la fórmula se elige por datos, para poder ajustarla o sustituirla sin tocar el combate | Paridad con el original y, a la vez, escalable y modificable. Se valida con los vectores de DISEÑO §17 (sustituye a P-001) |
| D-011 | 2026-10-23 | **Datos:** una herramienta del editor importa `config.json`, `config.xml` y `texts-eng.xml` y genera Resources `.tres` y las traducciones. Tras la importación, los `.tres` son la fuente de verdad y se editan en el inspector | Datos tipados, editables y versionables; el contenido nuevo de la Fase 3 se crea igual (sustituye a P-002) |
| D-012 | 2026-10-23 | **Cambios de stats (B1):** se mantiene el comportamiento original como activo (Valor, Dureza, Adrenalina, Ceguera, Debilitar y Freno duran toda la pelea). La variante "se retiran al terminar el efecto" queda programada pero desactivada, con una opción en datos. Los efectos que no usa ningún contenido jugable (`Defense_Recharge`, y los de los objetos inaccesibles: Invulnerabilidad, Bonus de XP, Bonus de oro, Prototecnología, Galvan-Tec) también se programan y quedan sin uso, disponibles para la Fase 3 | Los cambios de stats sí están en el juego: los usan 36 habilidades de los 11 aliens jugables y 9 objetos de la tienda, así que desactivarlos rompería la paridad. El vídeo de pruebas confirma que no se retiran (DISEÑO §16). Confirmado por el director el 2026-10-23 (sustituye a P-003) |
| D-013 | 2026-10-23 | **Bonificación de oro (B2):** se corrige; el oro usa su propia bonificación | Fallo del original. Sin efecto visible en este build: ambos objetos son inaccesibles (sustituye a P-004) |
| D-014 | 2026-10-23 | **Daño mínimo (B4):** se replica: todo golpe que acierta hace al menos 1 de daño, también con Invulnerabilidad. Valor mínimo configurable en datos | Paridad (sustituye a P-006) |
| D-015 | 2026-10-23 | **IA sin acción válida (B5):** si la IA no puede atacar (Paralizada) ni defender (Indefensa), cambia de alien si puede; si no puede cambiar (Atrapada o sin otro alien vivo), usa Amber Ogía (Purify) sobre su alien activo, lo que le quita esos estados, y vuelve a elegir acción (usar un objeto no gasta el turno). La Amber Ogía de emergencia es ilimitada, solo se usa en ese caso y se define en los datos de la IA. Red de seguridad: si aun así no tuviera acción, pasa el turno | Evita el bucle infinito del original. Con los datos actuales no puede ocurrir (ninguna habilidad aplica Parálisis e Indefenso a la vez y cada uno impide al otro); protege a los aliens nuevos de la Fase 3. La red de seguridad cubre efectos futuros que Purify no quite (sustituye a P-007) |
| D-016 | 2026-10-23 | **Rivales aleatorios (B9):** se mantienen las reglas originales (sorteo ponderado, sin repetir dentro de un equipo mientras haya candidatos; en torneos, probabilidad dividida por 2 tras cada sorteo y exclusión de los aliens fijos del torneo). Solo cuando se agotan los candidatos se permite repetir. Opción en datos para permitir repetir siempre. En torneos se respetan las 9 posiciones fijas; el resto es aleatorio. Nivel y entrenamiento de cada posición vienen siempre fijados por los datos | Corrige la carga fallida sin cambiar la distribución original. Con los datos actuales solo puede agotarse en pelea rápida (4 aliens con nivel máximo 1–2: hay 3 candidatos); en torneos nunca (sustituye a P-008) |
| D-017 | 2026-10-23 | **Resolución:** base 1920 × 1080, estiramiento `canvas_items`, aspecto `keep`. El móvil se aborda en la Fase 5 | Decisión del director (sustituye a P-009 en lo que respecta a la resolución; el arte se decide en D-022) |
| D-018 | 2026-10-23 | **Animaciones:** PNG a escala 2 de los clips enlazados → una hoja de sprites por animación → recurso `SpriteFrames` para `AnimatedSprite2D`, generado por una herramienta. Los fotogramas de impacto y de fin (DISEÑO §14.2) se guardan como datos de cada animación | Formato nativo de Godot; mantiene los tiempos exactos del original (sustituye a P-010) |
| D-019 | 2026-10-23 | **Fuentes:** se sustituyen por fuentes libres (licencia OFL) parecidas. Se eligen con una hoja comparativa al exportar las fuentes originales en la Fase 1. Elegidas en D-045 | DIN Next y Helvetica son comerciales y las extraídas tienen glifos incompletos (sustituye a P-011) |
| D-020 | 2026-10-23 | **Sistemas secundarios:** las 6 insignias pasan a logros locales (aviso en pantalla y guardados en el perfil); el tutorial se mantiene como en el original; el canje de códigos se rediseña de forma escalable en la Fase 3 | Decisión del director (sustituye a P-012) |
| D-021 | 2026-10-23 | **Estructura de carpetas:** la de las instrucciones del proyecto con los ajustes descritos abajo (`logic/`, `tools/` y `addons/` nuevas; sin `data/enemies/`; documentación fuera de `res://`) | Aprobada por el director el 2026-10-23, revisable. Detalle y motivos abajo (sustituye a P-013) |
| D-022 | 2026-10-23 | **Arte a 1920 × 1080:** lo vectorial se exporta a escala 2; el encuadre original 850 × 550 se escala a 1669 × 1080 y se centra, con un marco decorativo en las franjas laterales; lo raster se usa tal cual, con reescalado ×2 opcional por IA; ensanchar los fondos queda para más adelante | Fiel al original sin inventar arte y nítido a 1080p. Aprobada por el director el 2026-10-23, revisable. Detalle abajo (sustituye a P-014) |
| D-023 | 2026-10-24 | **Cuota del torneo (B3):** se cobra una sola vez, al empezar la primera pelea del torneo; si pierdes y vuelves a entrar, se cobra otra vez. Opción en datos `fee_per_fight` (desactivada) para volver al cobro por pelea del original | El vídeo confirma que el original cobra en cada pelea (DISEÑO §16). La cuota se presenta como requisito de entrada y el código tiene una compra de entrada sin usar, lo que apunta a un cobro único. Cambia la economía: el Torneo 8 cuesta 1500 en vez de hasta 6000. Aprobada con el plan de la Fase 1 (sustituye a P-005) |
| D-024 | 2026-10-24 | **Guardado en la Fase 1:** una ranura con guardado automático en los mismos momentos que el original, con el formato definitivo (JSON con `save_version: 1`). La Fase 2 añade varias ranuras, exportar e importar y el menú de opciones, sobre el mismo formato | Sin guardado no hay paridad: el original guarda solo y permite continuar la partida. Aprobada con el plan (sustituye a P-015) |
| D-025 | 2026-10-24 | **Combate: lógica y presentación.** La lógica resuelve cada paso al instante y produce una lista ordenada de eventos que la escena reproduce con los tiempos de DISEÑO §6.4. Las decisiones llegan por `InputProvider` con un contrato de petición y respuesta (detalle abajo) | Principio 2: estado serializable y sin dependencias visuales. Permite simular peleas sin gráficos y prepara la Fase 6, donde el servidor resuelve y los clientes reproducen. Aprobada con el plan (sustituye a P-016) |
| D-026 | 2026-10-24 | **Versiones de las herramientas:** Godot 4.7.2 estable, edición estándar (sin .NET); durante la Fase 1 solo se instalan parches 4.7.x. **GUT 9.7.1**, incluido en el proyecto en `res://addons/gut/` | La GUT 9.6.1 de AssetLib que proponía P-017 está hecha para Godot 4.6; la versión para Godot 4.7 es la 9.7.1, que solo se publica en GitHub. Aprobada con el plan, con esta corrección (sustituye a P-017) |
| D-027 | 2026-10-24 | **Renderizador:** Compatibilidad (OpenGL 3), también en móvil | Juego 2D: funciona en más equipos, incluidos PCs antiguos y móviles modestos (Fase 5) |
| D-028 | 2026-10-24 | **Escenario:** todas las pantallas se construyen en un escenario de 1700 × 1100 unidades (el lienzo original × 2, la escala del arte exportado). `StageFrame` lo escala a 1669 × 1080, lo centra en la pantalla de 1920 × 1080, recorta lo que sale de él y pone el marco en las franjas laterales. Las coordenadas del original se usan multiplicadas por 2 | Aplica D-022: las posiciones de DISEÑO.md y los sprites exportados a escala 2 se usan sin más conversiones |
| D-029 | 2026-10-24 | **Carpeta de datos del usuario:** `user://` es `%APPDATA%\CampeonesGalacticos\` en Windows; las partidas van en `user://saves/` | Carpeta con el nombre del juego en lugar de `%APPDATA%\Godot\app_userdata\…`; no cambia si se renombra el proyecto |
| D-030 | 2026-10-24 | **Tipado estático obligatorio:** el aviso de GDScript "declaración sin tipo" se trata como error en todo el proyecto salvo `addons/` | Hace cumplir la decisión base de usar GDScript con tipado estático |
| D-031 | 2026-10-24 | **Control de versiones:** repositorio Git local en `C:\GC_Remake\` con la documentación, `extraer_gc.bat` y el proyecto de Godot; quedan fuera `original/`, `extraccion/` y la caché de Godot. Si se publica en GitHub, solo como repositorio privado | Permite ver y deshacer cada entrega. El juego original y los assets extraídos tienen derechos de autor de terceros y no deben publicarse. Sustituida en parte por D-062: desde el 2026-12-29, `original/` y `extraccion/` sí se versionan, en el repositorio privado |
| D-032 | 2026-10-24 | **Versión del juego:** cada hito de la Fase 1 sube la versión menor (H1 = 0.1.0 … H6 = 0.6.0) y el cierre de la Fase 1 (H7) será la 1.0.0 | Relaciona cada entrega con su hito en el CHANGELOG. Ampliada por D-055 (parches en H7). La 1.0.0 cerró la Fase 1 el 2026-12-29 |
| D-033 | 2026-10-24 | **Esquema de datos y catálogo:** un `.tres` por alien (con sus habilidades dentro), efecto, objeto, torneo, escenario e insignia, y uno para balance, reglas, partida nueva, tienda y configuración. El contenido se enlaza con referencias a Resources y cada pieza lleva el `id` del original. `AlienRegistry` es el catálogo de todo el contenido: lo carga de `res://data/`, lo valida y lo sirve por id. Detalle abajo | Principio 1: añadir contenido es añadir un archivo. Se edita y se revisa en el inspector, y las partidas y la red solo guardan ids |
| D-034 | 2026-10-24 | **Textos:** los de `texts-eng.xml` (en español) pasan a `res://data/texts/texts.csv` con las mismas claves; los nuevos del remake van en `texts_remake.csv`. `AlienRegistry` los registra al arrancar en español. B7 corregido: Drain se llama "Drenar". Detalle abajo | Sistema de traducción de Godot (`tr()`), claves del original y edición con una hoja de cálculo. Otro idioma es otra columna |
| D-035 | 2026-10-24 | **Importador de datos** en `res://tools/data_import/`, con copia de los 3 archivos del original. No sobrescribe sin permiso, no borra nada y da siempre el mismo resultado. Los `.tres` del hito 2 se entregan ya generados con él. Nueva carpeta `res://data/config/` (ajuste de D-021). Detalle abajo | Reproducible y seguro: regenerar el contenido del original no pisa lo añadido a mano |
| D-036 | 2026-10-29 | **Registro de errores:** el juego informa de errores y avisos con `GameLog` (`res://core/util/game_log.gd`) en lugar de `push_error()` y `push_warning()`. Las pruebas activan su captura: los mensajes se guardan para comprobarlos y no llegan al depurador. Los errores de carga del catálogo se agrupan en un solo mensaje | Tras correr las pruebas, la pestaña Errores del depurador queda vacía, así que cualquier mensaje rojo o amarillo indica un problema real. Corrige el ruido que se vio al comprobar el hito 2. Ampliada por D-060 (notas, `GameLog.info`) |
| D-037 | 2026-10-29 | **Módulo de fórmulas:** `GameFormulas` (clase abstracta) declara todas las fórmulas y `OriginalFormulas` implementa las del original con su aritmética exacta (D-010). El script se elige en `BalanceData.formulas_script`. Para cambiar una fórmula se crea un script que extienda `OriginalFormulas` y se indica en `balance.tres`. Si el script indicado no sirve, se usan las del original con un aviso | Aplica D-010: paridad exacta y fórmulas que se pueden sustituir sin tocar el combate ni la progresión. Comprobado contra una reimplementación independiente en Python hecha a partir de `config.json` (50 106 casos, sin diferencias) |
| D-038 | 2026-10-29 | **Perfil y progresión:** `PlayerProfile` solo guarda el estado de la partida y define su formato de guardado (`to_dict` y `from_dict`). Las reglas que lo cambian están en módulos sin estado: `Progression`, `Training`, `Shop`, `Rewards`, `RivalGenerator`, `QuickBattle`, `TournamentRules` y `TournamentRun`. Niveles y stats no se guardan: se calculan con la XP. Añadir un alien que ya se tiene no lo duplica. La pelea usa el inventario del perfil, así que lo gastado se gasta de verdad, como en el original | Principio 2: estado serializable y reglas que se prueban por separado. El formato queda listo para el guardado del hito 6 (D-024) |
| D-039 | 2026-10-30 | **Efectos:** cada `EffectData` indica su comportamiento por id, y el script de ese comportamiento está en `res://logic/effects/<id>.gd` (por convención, sin registrarlo en ninguna lista). Son 24 comportamientos, apoyados en tres bases comunes: cambio de stat, PV en cada turno y acción bloqueada. Una clase base aplica las reglas generales del original: efecto único, bloqueos entre efectos y probabilidad. El estado de cada efecto aplicado vive en `BattleEffect`. El catálogo comprueba al cargar que cada efecto tiene su script. Detalle abajo | Principio 1: un efecto nuevo que reutiliza un comportamiento es solo un `.tres`; uno con lógica nueva añade un script con la interfaz común. Reproduce el código de las clases `Effect_*` del original |
| D-040 | 2026-10-30 | **Motor de combate:** `BattleEngine` reproduce la máquina de estados del original (`Battle` y `BattleState_*`) y consume el azar en el mismo orden. `BattleRunner` lo conecta con un `InputProvider` por jugador y, si se le pide, espera a que la escena muestre cada tanda de eventos. La IA usa su propio generador aleatorio. Si un jugador no puede atacar, defender ni cambiar de alien, se le ofrece pasar el turno; a la IA, antes, el objeto de emergencia de D-015, una vez por turno. Detalle abajo | Aplica D-025. Con la misma semilla y las mismas decisiones, la pelea se repite igual: así se puede simular, probar y, en la Fase 6, sincronizar por red. Las 6 diferencias con el original las aprobó el director el 2026-10-30 |
| D-041 | 2026-10-30 | **Animaciones de los aliens:** para cada alien se genera una SWF con los 14 estados de su `AlienView` seguidos (sombra, cuerpo y efectos, con los clips anidados animados y sus `stop()` respetados) y JPEXS la renderiza a escala 2 en un lienzo común a todas sus animaciones. Cada animación va a hojas de sprites recortadas (`SpriteFrames` con `AtlasTexture`), comprimidas para la tarjeta gráfica (BPTC). Duración, repetición, impacto y fin salen del código de cada clip. Los fotogramas se renderizan sin el logo del Omnitrix y, de cada uno de los 8 relojes, se guarda solo lo que añade su logo, que `AlienView` dibuja encima. `AlienData.view_path` apunta al `AlienViewData`, que se carga al usarlo. Los aliens sin arte usan un marcador provisional. Detalle abajo | Aplica D-018 con el método concreto. Renderizar el estado completo conserva la sincronía entre sombra, cuerpo y efectos y la posición de los pies. Guardar las animaciones 8 veces costaría 8 veces más; los recortes del logo son pequeños. Por ruta, al arrancar no se cargan las texturas de todos los aliens |
| D-042 | 2026-10-30 | **Sonidos:** los 105 sonidos de `sounds.swf` se copian en MP3, sin recodificar y con su nombre original: 10 músicas y bucles en `res://assets/audio/music/` y 95 efectos en `sfx/`. `AudioManager` aplica el volumen como el original: el de `config.xml` (`Volume_<id>`) o el de la habilidad, por el volumen general. La música se repite con el bucle del propio archivo | Con los nombres del código y los datos del original no hace falta ninguna tabla de equivalencias, y sin recodificar no se pierde calidad |
| D-043 | 2026-10-30 | **Herramienta de importación de assets** (`res://tools/asset_import/asset_import.tscn`, se ejecuta con F6): llama a JPEXS, deja los archivos intermedios en `C:\GC_Remake\extraccion\assets\` (fuera del proyecto, D-008), reutiliza los renders hechos y da siempre el mismo resultado. El render completo (11 aliens × 8 relojes) tarda más de una hora, así que se hace en el entorno de desarrollo, con la misma versión de JPEXS (26.4.0), y se entrega el resultado; la herramienta queda en el proyecto para repetirlo. `extraer_gc.bat` pierde su modo `assets`. Las fuentes del original se extraen solo a la carpeta de trabajo, para la hoja comparativa (D-019): son comerciales y no entran en el proyecto. Detalle abajo | Repetible (D-008) sin que el director tenga que dedicar horas de su equipo. Solo entra en `res://assets/` lo que usa el juego |
| D-044 | 2026-10-30 | **Fondos e interfaz:** se convierten en escenas de Godot con una herramienta que traduce las líneas de tiempo de Flash (capas, movimientos, filtros y modos de fusión). Se construye en el hito 5 con los fondos de combate y el HUD, y se usa en el hito 6 para las pantallas. En el hito 4 no se copian a `res://assets/` | Los fondos tienen decenas de animaciones superpuestas con filtros y modos de fusión; renderizarlos enteros como vídeo no cabe en memoria y perdería la sensación. Cada pantalla se convierte cuando se construye (D-008: solo lo necesario). Avisado al director al empezar el hito 4 |
| D-045 | 2026-11-02 | **Fuentes elegidas:** el director eligió en la hoja comparativa una alternativa libre para cada una de las 15 fuentes del original: Barlow Condensed para las DIN Next condensadas, Barlow para las DIN Next normales, Russo One para THURSTON, Squada One para Aldo the Apache, Archivo Black para Arial Black y Liberation Sans para Arial, Helvetica y Stroke. Las 12 fuentes van a `res://assets/fonts/` con su licencia OFL, y `FontCatalog` (`res://data/config/fonts.tres`) indica cuál sustituye a cada fuente del original. Detalle abajo | Aplica D-019. Por datos: la herramienta que convierte las pantallas (D-044) y el código que crea textos piden la fuente por el nombre del original, y cambiar una elección solo cambia el catálogo |
| D-046 | 2026-11-02 | **Conversor y reproductor de líneas de tiempo:** un paso de la herramienta de importación (D-043) lee cada SWF con JPEXS (su XML y su código) y genera una escena de Godot por cada clip que usa el juego, con sus formas e imágenes, sus textos dinámicos (`Label` con las fuentes de D-045), sus subclips y su línea de tiempo (movimientos, colores, etiquetas, filtros, modos de fusión, máscaras y scripts de fotograma). `FlashClip` (`res://core/flash/`) la reproduce a 30 fps con las reglas de Flash y el código de la interfaz maneja los clips por su nombre, como el original. Las escenas generadas no se editan a mano: lo que haya que adaptar va en escenas propias que las contienen, y la conversión siempre da el mismo resultado. Detalle abajo | Aplica D-044. Aprobada por el director el 2026-11-02 con el plan del hito 5 |
| D-047 | 2026-11-02 | **Arte del HUD en los datos:** el arte que el original elige por fotograma según el alien, la habilidad, el efecto o el reloj (caras de los carteles de ataque y defensa, retratos, avatares, iconos y el reloj del marcador de turno) se separa al convertir en una pieza por cada uno, enlazada desde sus datos. Los relojes pasan a ser contenido (`WatchData`). Detalle abajo | Principio 1 (data-driven): un alien nuevo (Fase 3) trae su arte del HUD sin tocar el HUD. Aprobada por el director el 2026-11-02 con el plan del hito 5 |
| D-048 | 2026-11-03 | **HUD de combate:** `BattleHud` (`res://ui/battle/`) porta `BattleHUD` del original, con `EffectsHUD`, `EffectsDisplayer` y `SkillDisplayer`, sobre la escena convertida de `battlehud.swf` (D-046), con los mismos nombres de métodos en inglés. Lo que muestra de cada alien sale de una copia propia (`BattleHudAlien`) que la escena de combate actualiza con cada evento, no del estado de la pelea. Los menús se abren con las peticiones del proveedor del jugador 1 y solo dejan elegir las opciones de la petición. Se maneja con ratón, teclado o mando. Detalle abajo | Aplica D-025: cuando la escena muestra una tanda de eventos, la lógica ya va por delante. Principio 3: el HUD no conoce las reglas, las opciones vienen de la lógica. Teclado y mando no estaban en el original; se añaden sin cambiar su aspecto con el ratón |
| D-049 | 2026-11-03 | **Escena de combate:** `BattleScreen` (`res://ui/battle/battle_screen.tscn`) muestra la pelea en el escenario de 1700 × 1100: el fondo del escenario, la capa del juego (marcadores de turno y aliens) y el HUD. `BattlePresenter` reproduce cada tanda de eventos de `BattleRunner` con las secuencias y los tiempos del original (la parte visual de `Battle` y los `BattleState_*`, DISEÑO §6.4) y después deja seguir a la pelea. `BattleAlienActor` porta los estados de animación de cada alien (`AlienState_*`). Lanzador de depuración en `res://tools/battle_launcher/`. Detalle abajo | Aplica D-025 y D-048: la lógica no espera a la vista y la vista no decide nada. Un vigilante impide que la pelea se quede parada si una animación no avisa de su final |
| D-050 | 2026-11-15 | **Grupos de dibujo anidados:** Godot 4.7.2 no dibuja un grupo de dibujo (D-046) dentro de otro: en el renderizador Compatibilidad, el de dentro lee una imagen blanca y se ve un rectángulo blanco. Un clip cuyo efecto solo es una matriz de color que no toca la transparencia, y que puede tener grupos dentro, no se dibuja como grupo: reparte la matriz en la transformación de color de lo que contiene. En los demás casos, lo que está dentro de un grupo se dibuja sin sus filtros mientras el de fuera lo sea. Una prueba recorre el arte convertido y avisa de cualquier caso nuevo. Detalle abajo | Encontrado en tu equipo: el botón de ataque bloqueado (Paralizado) salía blanco. Repartir la matriz da el mismo resultado que el grupo. Dibujar el de dentro aparte (en otro viewport) costaría más y complicaría las escenas convertidas, y el único caso del segundo tipo es la luz del escenario 2 durante un instante |
| D-051 | 2026-11-15 | **Pantallas y flujo:** cada pantalla es su escena convertida (D-046) más un script que porta la clase del original (`UIMainMenu` → `MainMenuScreen`) con los mismos nombres de métodos en inglés (`OnPlayButtonClick` → `_on_play_button_click`). El script contiene la escena convertida sin modificarla. Las pantallas se crean la primera vez que se usan y se conservan, en el orden de capas del original. El paso de una pantalla a otra usa los mismos eventos y transiciones que el original (`MainApp.OnGameEvent`, `PlayTransition`) y lo maneja la escena principal, sin un autoload nuevo. Las ventanas emergentes desenfocan lo que hay detrás; la de derrota además lo pone en blanco y negro. Detalle abajo | Paridad y trazabilidad: cada función se compara con la del original. Principio 2: las reglas que el original tenía dentro de las pantallas están en `res://logic/` y las pantallas las llaman. Aprobada por el director el 2026-11-15 con el plan del hito 6 |
| D-052 | 2026-11-15 | **Guardado automático:** se guarda la partida entera después de cada cambio que guardaba el original: partida nueva, reloj, compra, entrenamiento, pelea terminada o abandonada, cuota del torneo, premios cobrados en el mapa y avance del tutorial. Una sola ranura (D-024). «Continuar» solo se activa si hay una partida guardada. Detalle abajo | El original guardaba cada valor en el momento (`Persistence.setValue`); guardar el perfil completo en esos mismos momentos da el mismo resultado con un archivo siempre coherente. Aprobada por el director el 2026-11-15 con el plan del hito 6 |
| D-053 | 2026-11-15 | **Cuadro del torneo en la lógica:** los equipos de relleno del cuadro, y quién gana entre ellos, se sortean en `res://logic/` con el azar del juego (`GameState.rng`), no en la pantalla como en el original (`UIFixture`) | Principio 2: el cuadro se puede comprobar en las pruebas y repetir con la misma semilla. Aprobada por el director el 2026-11-15 con el plan del hito 6 |
| D-054 | 2026-11-15 | **Logros locales (D-020):** las 6 insignias usan las condiciones del original (`EarnBadge`) y se guardan en el perfil. El aviso en pantalla lleva arte provisional, porque el original nunca lo tuvo: las insignias se veían en la web de Cartoon Network | Aplica D-020 sin depender de la API de Cartoon Network. Aprobada por el director el 2026-11-15 con el plan del hito 6 |
| D-055 | 2026-11-25 | **Exportación a Windows:** preset «Windows Desktop» (`export_presets.cfg`): «Campeones Galácticos.exe» de 64 bits, en versión final y con los datos dentro, sin `tools/`, `tests/` ni GUT. Se repite con `exportar_exe.bat`, que deja el juego en `C:\GC_Remake\builds\` (fuera de Git) con un LEEME y las licencias. Las entregas intermedias de H7 suben el parche (0.6.1, 0.6.2…) y el cierre será la 1.0.0 (amplía D-032). No se hace nada con las partidas. Solo para uso personal. Sin firma digital (lo decidió el director el 2026-12-27). Detalle abajo | Un solo archivo que funciona sin Godot y una exportación repetible. El .exe lleva el arte, los sonidos y los textos del original, así que no se publica (D-031). Aprobada por el director el 2026-11-25 con el plan del hito 7. La 1.0.0 cerró la Fase 1 el 2026-12-29. Ampliada por D-061 (versiones en `releases/`). Cambiada en parte por D-063: el director puede pasar el .exe a sus amigos |
| D-056 | 2026-11-25 | **Icono:** el logo del Omnitrix del reloj inicial (Watch1), del arte original, en el .exe, la ventana y la barra de tareas, y como icono del proyecto. Detalle abajo | Lo eligió el director entre el logo del Omnitrix y el del juego: se reconoce bien en tamaño pequeño. Aprobada el 2026-11-25 con el plan del hito 7 |
| D-057 | 2026-11-25 | **Pantalla completa:** Alt+Enter o F11 cambian entre ventana y pantalla completa, con una acción del InputMap (`toggle_fullscreen`). No se guarda hasta el menú de opciones de la Fase 2. Detalle abajo | Lo pidió el director para el .exe. El original no la tenía dentro del juego. Aprobada el 2026-11-25 con el plan del hito 7. Ampliada por D-060 |
| D-058 | 2026-12-27 | **Grupos de dibujo girados:** un clip o texto con filtros que está girado o sesgado en la pantalla dibuja su propio rectángulo de grupo, el de su contenido más el margen del efecto, en lugar del que ajusta Godot (`fit_empty`). Antes de cada fotograma se revisa si cada grupo está girado y se ajusta su rectángulo. Los grupos rectos siguen como antes. Detalle abajo | Encontrado en tu equipo el 2026-12-27: cuñas naranjas junto a la cara de Pyronite en su cartel de ataque, también fuera del escenario. Godot dibuja el rectángulo ajustado girado con el nodo y sus esquinas se salen de la zona que prepara para el grupo; allí los resplandores leían mipmaps viejos. Con el rectángulo propio, la zona preparada siempre cubre lo que se dibuja. Comprobada en tu equipo el 2026-12-28, en el lanzador de peleas y en el juego |
| D-059 | 2026-12-29 | **Saltos desde los avisos de los scripts de fotograma:** si el aviso de un script de fotograma (`dispatchEvent`) lleva a saltar a otro fotograma del mismo clip, el salto se pide con `FlashClip.call_after_scripts`, que lo hace cuando termina el script. Lo usa la pantalla VS para empezar su salida cuando «Participar» se pulsó mientras entraba. Los scripts siguen ejecutándose como en Flash. Detalle abajo | Lo encontraste tú al probar el juego entero: si pulsabas «Participar» muy rápido, la pantalla VS se quedaba trabada y había que cerrar el juego. El «stop» que va detrás del aviso del final de la entrada paraba la salida recién empezada. El original tiene el mismo fallo, pero casi nunca se veía porque la carga tardaba más que la animación. Aprobada por el director el 2026-12-29 y comprobada en tu equipo el mismo día |
| D-060 | 2026-12-29 | **Defensas de la pantalla completa:** `WindowMode` no hace un cambio que llegue menos de 0,5 s después del anterior; deja en el registro del juego cada cambio de modo con la hora, también los que no pide el juego; y si la ventana pasa sola a pantalla completa, el siguiente cambio sale a una ventana normal. `GameLog` tiene un tercer nivel, las notas (`info`), que van al registro sin contar como avisos. Amplía D-036 y D-057. Detalle abajo | Lo encontraste tú: tras horas de juego, la pantalla completa no se dejaba quitar, porque la ventana volvía casi enseguida a pantalla completa. No se repitió con tu prueba, así que no se sabe la causa: se cubren las dos más probables y, si vuelve a pasar, el registro dirá cuál fue. Aprobada por el director el 2026-12-29 y comprobada en tu equipo el mismo día; sigue por vigilar |
| D-061 | 2026-12-29 | **Versiones del .exe en el repositorio:** cada versión que se quiera guardar en Git va a `releases/<versión>/`: el .exe con Git LFS, y el LEEME y las licencias como archivos normales. `builds\` sigue fuera de Git, porque `exportar_exe.bat` lo cambia en cada exportación. La regla de LFS está en `.gitattributes` (`releases/**/*.exe`). Amplía D-055. Detalle abajo | Lo pidió el director el 2026-12-29, con la 1.0.0, para tener el juego en su repositorio privado de GitHub, que no admite archivos de más de 100 MB sin LFS. Con una carpeta por versión, exportar no cambia un archivo de 1,5 GB del repositorio cada vez |
| D-062 | 2026-12-29 | **Material de base en el repositorio:** `original/` (el juego original) y `extraccion/` (la salida de JPEXS, con el código descompilado y las fuentes del original) se versionan en el repositorio privado de GitHub, como copia del material de base. Sustituye en eso a D-031; la caché de Godot y `builds\` siguen fuera. El repositorio tiene que seguir privado. Detalle abajo | Lo decidió el director el 2026-12-29, con el commit «Version 1.0 material de base.»: quiere todo el material del proyecto en su repositorio, que es privado y solo él puede ver y modificar |
| D-063 | 2026-12-29 | **El .exe, también para los amigos del director:** el .exe de la 1.0.0 está en MediaFire y el README lleva el enlace, para que el director se lo pase a sus amigos. Sigue siendo para uso personal: no se publica ni se comparte el enlace en sitios abiertos. Cambia en eso a D-055. Detalle abajo | Lo autorizó el director el 2026-12-29: es la forma fácil de pasarles el juego, y no es para darlo a todo el mundo |
| D-064 | 2027-01-01 | **Port nativo y remake, por separado:** lo que hay hoy (carpeta, repositorio y versiones 1.x) es el port nativo del juego original, y solo recibe plataformas nuevas y arreglos. El remake (actualizaciones automáticas, ranuras de guardado, opciones y contenido nuevo) se creará después como copia, con carpeta, repositorio y partidas propias, desde la 2.0.0. El port a Android se adelanta a las fases 2, 3 y 4. Detalle abajo | Lo decidió el director el 2027-01-01: quiere el juego original en todas las plataformas antes de empezar a cambiarlo |
| D-065 | 2027-01-01 | **Port a Linux y Mac (1.1.0):** dos presets más, «Linux» (x86_64, un solo archivo) y «macOS» (un solo .zip para Intel y Apple Silicon), que se exportan desde Windows con `exportar_linux_mac.bat`. La versión de Mac lleva firma local, sin la certificación de pago de Apple, y se entrega como «sin comprobar» hasta que alguien la pruebe en una Mac. El juego anota al arrancar los datos del equipo. Detalle abajo | Aprobada por el director el 2027-01-01. El juego no dependía de Windows: cambian la exportación, un atajo y lo que se anota en el registro, no cómo se juega |

## Pendientes

| # | Tema | Estado / propuesta | Referencia |
|---|---|---|---|
| P-001 | Fórmulas | Resuelto → D-010 | |
| P-002 | Fuente de datos | Resuelto → D-011 | |
| P-003 | Cambios de stats permanentes (B1) | Resuelto → D-012 | |
| P-004 | Bonificación de oro (B2) | Resuelto → D-013 | |
| P-005 | Cuota del torneo en cada pelea (B3) | Resuelto → D-023 | DISEÑO §10, §15, §16 |
| P-006 | Daño mínimo (B4) | Resuelto → D-014 | |
| P-007 | Bucle infinito de la IA (B5) | Resuelto → D-015 | |
| P-008 | Rivales aleatorios (B9) | Resuelto → D-016 | |
| P-009 | Resolución | Resuelto → D-017 | |
| P-010 | Animaciones | Resuelto → D-018 | |
| P-011 | Fuentes | Resuelto → D-019 | |
| P-012 | Sistemas secundarios | Resuelto → D-020 | |
| P-013 | Estructura de carpetas | Resuelto → D-021 | |
| P-014 | Arte a 1920 × 1080 y proporción 16:9 | Resuelto → D-022 | DISEÑO §14.7 |
| P-015 | Guardado en la Fase 1 | Resuelto → D-024 | `PLAN-FASE-1.md` |
| P-016 | Combate: lógica y presentación | Resuelto → D-025 | `PLAN-FASE-1.md` |
| P-017 | Versión de Godot y de GUT | Resuelto → D-026 | `PLAN-FASE-1.md` |

## Detalle de decisiones

### D-021 · Estructura de carpetas

Parte de la "Estructura de carpetas propuesta" de las instrucciones del proyecto. `res://` es la carpeta del proyecto de Godot; `user://` es la carpeta de datos del usuario (en Windows, `%APPDATA%\CampeonesGalacticos\`, D-029), donde van las partidas.

```
C:\GC_Remake\
├─ docs\          DISEÑO.md, DECISIONES.md, CHANGELOG.md, planes de fase
├─ original\      juego original (referencia y Ruffle)
├─ extraccion\    salida de JPEXS (no entra en el proyecto)
└─ godot\         proyecto de Godot = res://
   ├─ project.godot
   ├─ main.tscn                 escena de arranque
   ├─ core\
   │  ├─ autoload\              GameState, SaveManager, AlienRegistry, EventBus, AudioManager, NetworkManager (vacío)
   │  └─ util\                  aritmética como AS3 (truncado), aleatorio con semilla, utilidades
   ├─ data\                     contenido en Resources .tres, sin lógica
   │  ├─ schema\                clases de los Resources: AlienData, SkillData, EffectData, ItemData, TournamentData…
   │  ├─ aliens\                un .tres por alien (26: 11 jugables + 15 sin arte)
   │  ├─ items\  effects\  tournaments\  stages\  shop\
   │  ├─ balance\               constantes generales, curva de stats, reducción y pesos de la IA
   │  ├─ tutorial\  badges\
   │  └─ texts\                 textos del juego (traducciones)
   ├─ logic\                    reglas del juego sin nodos
   │  ├─ battle\                modelo del combate y máquina de estados (E1–E4, acciones, fin)
   │  ├─ effects\               un script por tipo de efecto (24), con interfaz común
   │  ├─ ai\                    decisión de la IA (pesos del original + regla de emergencia D-015)
   │  └─ progression\           niveles, stats, entrenamiento, recompensas, rivales, torneos, tienda
   ├─ abilities\                scripts de habilidades únicas (interfaz común); vacía en la Fase 1
   ├─ input\                    InputProvider + implementación local (ratón, teclado, mando) + IA
   ├─ entities\                 escenas de presentación: vista del alien (AnimatedSprite2D) y escenario de combate
   ├─ ui\                       menú, mapa, tienda, entrenamiento, equipo, torneo, cuadro, HUD de combate, ventanas
   ├─ saves\                    formato de guardado y migraciones (los archivos van a user://saves/)
   ├─ assets\
   │  ├─ sprites\               aliens\<id>\, ui\, stages\
   │  ├─ audio\                 music\, sfx\
   │  └─ fonts\
   ├─ tests\                    pruebas GUT (vectores de DISEÑO §17, combate, importación)
   ├─ tools\                    importadores del editor (config.json → .tres, PNG → hojas de sprites); no se exporta
   └─ addons\                   plugins de Godot (GUT)
```

Ajustes respecto a la propuesta original, con su motivo:

1. **`logic/` (nueva).** La propuesta no tenía sitio para las reglas sin nodos que exige el principio 2. Aquí viven el combate, las fórmulas, los efectos, la IA y la progresión. Se prueban con GUT sin abrir escenas y su estado se puede guardar y, en la Fase 6, sincronizar.
2. **`data/enemies/` se quita.** Los rivales son los mismos aliens controlados por la IA. Lo que cambia en cada pelea está en `tournaments/` y en las reglas de rivales. Se añaden `items/`, `effects/`, `shop/`, `balance/`, `tutorial/`, `badges/`, `texts/` y `schema/`.
3. **`entities/` cambia de contenido.** En un juego por turnos no hay escenas de jugador, enemigos ni proyectiles: hay una sola vista de alien (la misma para ambos bandos, reflejada en el rival) y el escenario de combate.
4. **`abilities/` se mantiene** para habilidades con lógica única (Fase 3). Todas las habilidades del original son solo datos; los 24 tipos de efecto compartidos van en `logic/effects/`.
5. **`tools/` y `addons/` (nuevas).** Los importadores solo se usan en el editor y se excluyen de la exportación. Godot exige que los plugins (GUT) estén en `res://addons/`.
6. **La documentación queda fuera de `res://`**, en `C:\GC_Remake\docs\`, porque Godot no la necesita.

### D-022 · Arte a 1920 × 1080 y proporción 16:9

Hechos (DISEÑO §14.7): los aliens y la mayoría de elementos de interfaz son vectoriales; unas 830 imágenes son rasterizadas y solo existen a la resolución original (salvo el fondo 3, que ya viene al doble); y el arte de base de todas las pantallas mide 850 × 550 (proporción 1,55), así que ningún fondo cubre el 16:9.

Para la Fase 1:

1. **Vectorial** (aliens, botones, barras, efectos): exportar a escala 2. A 1080p se ve nítido sin redibujar nada.
2. **Encuadre:** el diseño original 850 × 550 escalado a la altura completa (1669 × 1080 px) y centrado. Las dos franjas laterales de unos 125 px se cubren con un marco decorativo en el estilo de la interfaz. Es fiel y no inventa arte.
3. **Raster:** se usa tal cual (a 1080p se ve algo más suave). Pase opcional: reescalar ×2 las imágenes grandes (fondos 1 y 2, mapa, menú, carga, marcos de ventanas, retratos) con una herramienta libre de reescalado por IA (por ejemplo Upscayl), en tu equipo, y sustituir los archivos sin tocar código.
4. **Más adelante (opcional):** ensanchar los fondos de combate y del mapa para ocupar el 16:9 completo, extendiendo sus bordes o con arte nuevo.

### D-025 · Combate: lógica, eventos y decisiones

- **Lógica** (`res://logic/battle/`): objetos sin nodos con todo el estado de la pelea (equipos, PV, MP, stats, efectos, turno, generador aleatorio con semilla). Cada paso se resuelve al instante.
- **Eventos:** cada paso produce una lista ordenada de eventos (habilidad anunciada; golpe, crítico o esquiva con su daño; cambios de PV, MP y stats; efecto aplicado o retirado; alien derrotado; cambio de alien; fin de la pelea). La escena de combate los reproduce con los tiempos del original y avisa a la lógica cuando termina. En las pruebas no hay escena: la pelea se juega entera en milisegundos.
- **Decisiones:** cuando le toca a un participante, la lógica crea un `ActionRequest` con la lista completa de acciones válidas y se lo pasa a su `InputProvider`. El proveedor (jugador local, IA y, más adelante, táctil o red) devuelve una de ellas como `PlayerAction`; la lógica la vuelve a validar. Ningún proveedor necesita conocer las reglas.
- **En pantalla no cambia nada:** el resultado de un golpe se calcula antes, pero se muestra en el mismo fotograma de impacto que en el original.

### D-033 · Esquema de datos y catálogo

- **Clases** en `res://data/schema/`: `AlienData` (con `SkillData`), `EffectData`, `EffectApplicationData` (efecto con potencia, probabilidad y turnos, para habilidades y objetos), `ItemData`, `TournamentData` (con `TournamentFightData` y `RivalSlotData`), `StageData`, `BadgeData`, `ShopData` (con `ShopEntryData`), `BalanceData` (con `RivalStatReductionData`), `GameRules`, `NewGameData`, `GameConfig` y `SoundCueData`. Las que se registran por id heredan de `ContentData` (`id` y `sort_order`).
- **Archivos:** `res://data/<tipo>/<id en snake_case>.tres`. Las habilidades van dentro del archivo de su alien, así un alien nuevo es un solo archivo.
- **Referencias:** entre archivos se usan referencias a Resources (por ejemplo, un torneo apunta al `.tres` de su alien de premio), que el inspector permite elegir y Godot mantiene al mover archivos. Excepción: los bloqueos entre efectos (Paralizado ↔ Indefenso) se guardan como ids, porque una referencia mutua entre dos archivos no se puede cargar.
- **Catálogo:** `AlienRegistry` carga cada carpeta, ordena por `sort_order` (el orden del original), avisa de ids repetidos y de referencias a contenido que no existe, y ofrece `get_alien(id)`, `get_items()`, etc. Su nombre viene de las instrucciones del proyecto, pero cataloga todo el contenido para no añadir más autoloads. Los Resources son de solo lectura: el estado de una partida o una pelea vive en otros objetos.
- **Efectos:** los 24 tipos no están en `config.json`, sino en el código del original (`Effect_*`). Sus datos (a quién afectan, en qué fase actúan y se consumen, turnos base, si se acumulan, qué los bloquea, si ignoran la probabilidad) se transcriben tal cual. El cálculo irá en un script por comportamiento (`behavior`, hito 3), que varios efectos pueden compartir.
- **Opciones de las decisiones** en `GameRules` (`res://data/balance/rules.tres`): B1/D-012 `stat_changes_revert_on_expire` (desactivada), B3/D-023 `tournament_fee_per_fight` (desactivada: cobro único), B4/D-014 `min_damage` (1), B5/D-015 `ai_emergency_item` (Amber Ogía) y B9/D-016 `rivals_always_allow_repeats` (desactivada).
- **Del código del original** también salen el reloj y el alien iniciales, el máximo de 99 unidades por objeto, los objetos especiales (Omnitrix y Prototecnología) y los límites de uso por turno o por pelea.

### D-034 · Textos

- `texts-eng.xml` está en español pese a su nombre: se importa como idioma `es` a `res://data/texts/texts.csv` (columnas `keys` y `es`) con las mismas claves (DISEÑO §2). El marcado de Flash `<P>…</P>` se convierte en saltos de línea.
- Se excluyen las listas de códigos (`codes-*`, que se rediseñan en la Fase 3) y dos opciones de Flash (`ContextMenuItems`, `frame_label_default`). Quedan 251 textos.
- B7: el efecto Drain se llama "Drenar" (en el original, "Limpieza", igual que Wipe). Se corrigió porque dos efectos distintos compartían nombre. Las demás erratas del original se mantienen, por ejemplo «GOLPE MULTRIPLE» (decidido por el director el 2026-10-30).
- Los textos nuevos del remake van en `texts_remake.csv`, que el importador no toca. Por ahora, el nombre y la descripción de las 6 insignias.
- `AlienRegistry` registra todos los `.translation` de `res://data/texts/` al arrancar y fija el idioma de `GameConfig.default_locale` (`es`). Así no hay que tocar los ajustes del proyecto, y un idioma nuevo (otra columna en los CSV) se registra solo. La elección de idioma en el menú de opciones es de la Fase 2.
- Godot genera los `.translation` al importar los CSV, por eso no se versionan (`.gitignore`).

### D-035 · Importador de datos

- `res://tools/data_import/data_importer.gd` (`DataImporter`) hace la conversión y devuelve un informe con recuentos, avisos y errores. `run_data_import.gd` lo ejecuta desde el editor (abrir el script y Archivo → Ejecutar). `source/` guarda una copia de `config.json`, `config.xml` y `texts-eng.xml`; su `.gdignore` evita que Godot los importe.
- **Seguro:** si `res://data/` ya tiene datos importados no escribe nada, salvo que se active `OVERWRITE` en `run_data_import.gd`. Nunca borra archivos, así que el contenido añadido a mano se conserva. Después de importar, los `.tres` son la fuente de verdad (D-011).
- **Determinista:** fija los ids internos de cada archivo, así que repetir la importación da los mismos archivos byte a byte y el control de versiones no muestra cambios falsos.
- Los `.tres` del hito 2 se generaron con este importador dentro del editor de Godot 4.7.2: son los mismos que obtendría el director al ejecutarlo.
- **Ajuste de D-021:** nueva carpeta `res://data/config/` para `GameConfig` (lo que se usa de `config.xml`). Las reglas y la partida nueva van en `res://data/balance/` junto al balance.

### D-039 · Efectos

- **Archivos:** `res://logic/effects/effect_behavior.gd` es la base (`EffectBehavior`) y `effect_behaviors.gd` carga cada comportamiento por su id y lo guarda en caché. Las bases comunes son `stat_change_behavior.gd` (Valor, Dureza, Adrenalina, Ceguera, Debilitar y Freno), `periodic_hp_behavior.gd` (Veneno, Quemar y Regeneración) y `disable_behavior.gd` (Paralizado, Indefenso y Atrapado). El resto de comportamientos tiene su propio script.
- **Interfaz común:** al crear el efecto (Indefenso, Paralizado y Atrapado sortean aquí sus turnos, como el original), si llega a aplicarse, cálculo de la potencia y los turnos, actuar en su momento, deshacer al terminar o al anularse, qué acción impide y sobre qué alien se puede usar como objeto.
- **Reglas en los datos:** a quién afecta, en qué momento actúa y se descuenta, si actúa al instante, sus turnos base, si es único, qué efectos lo bloquean y si ignora la probabilidad están en el `.tres` de cada efecto (D-033).
- **Cambios de stats (B1, D-012):** como en el original, se quedan aunque el efecto termine o se anule. Con `stat_changes_revert_on_expire` se devuelven.
- **Si falta el script:** el catálogo lo señala al cargar y el efecto no hace nada, sin bloquear la pelea.

### D-040 · Motor de combate

- **Archivos** en `res://logic/battle/`:
  - `BattleEngine`: las reglas;
  - `BattleState`, `BattleSide` y `BattleAlien`: el estado de la pelea, sin nodos;
  - `BattleEffect`: un efecto aplicado;
  - `BattleEvent`: lo que hay que mostrar;
  - `BattleResult`: el resultado;
  - `BattleRunner`: la conexión con quien decide.

  La IA está en `res://logic/ai/ai_decider.gd` y en `res://input/ai_input_provider.gd`.
- **Peticiones:** cuando alguien tiene que decidir, la pelea crea un `ActionRequest` con todas las acciones válidas, las mismas que permitían los menús del original:
  - habilidades desbloqueadas que se pueden pagar, salvo las que impide un efecto;
  - objetos con unidades que cumplen sus límites, y sobre qué alien se puede usar cada uno;
  - cambios a aliens vivos, salvo si está Atrapado.

  La respuesta se valida otra vez.
- **Eventos:** la pelea los produce en el orden en que el original los muestra:
  - inicio y fin de turno;
  - momento de efectos (E1–E4 u objeto);
  - habilidad usada, golpe (con daño y crítico) o esquiva;
  - objeto usado;
  - efecto aplicado, que vuelve a actuar o que termina;
  - cambios de PV y MP y de stats;
  - alien derrotado, cambio de alien, turno pasado y fin de la pelea.

  La escena del hito 5 los reproduce con los tiempos de DISEÑO §6.4.
- **Diferencias deliberadas con el original.** Ninguna se nota con el contenido actual:
  1. **Pasar el turno.** En el original, sin ninguna acción posible el juego se quedaba bloqueado, también para el jugador. Ahora se ofrece pasar, y la IA usa antes el objeto de emergencia (D-015).
  2. **Sorteo de la IA.** Solo sortea si algo de lo que puede salir es posible. Si no, cambia de alien, defiende, ataca, usa el objeto de emergencia o pasa, en ese orden. El objeto de emergencia se ofrece una vez por turno.
  3. **Generador aleatorio de la IA.** La IA tiene el suyo; en el original todo salía de `Math.random()`. La distribución es la misma, pero la pelea se puede repetir con la misma semilla.
  4. **Anular dos veces un efecto** no deshace dos veces su cambio.
  5. **Objetos de una vez por pelea.** Se cuentan por bando. El original miraba la bonificación de la pelea, que en la práctica solo cambia el jugador, porque la IA no usa objetos.
  6. **Aliens por posición.** Se identifican por su posición en el equipo, no por su id. El original confundía dos aliens iguales de un mismo equipo al mostrar los cambios de stats.
- **Rarezas del original que se replican:**
  - los efectos "al rival" de un objeto afectan al alien elegido;
  - al final de un momento de efectos se comprueba si al rival le quedan aliens;
  - un alien derrotado conserva sus efectos;
  - el alien que entra tras una derrota actúa sin pasar por E1 ni E2.
- **Herramienta:** el simulador de peleas IA contra IA está en `res://tools/battle_simulator/` y no se exporta (D-021).

### D-041 · Animaciones de los aliens

- **Qué se renderiza.** Los 14 estados de `AlienView`: enter, out, idle, idlePoison, attack1–attack4, hitted, killed, miss, defenseIdle, defend y poisonHitted. Cada estado coloca una sombra y el cuerpo del alien, dos clips que se animan solos. La herramienta crea una SWF con todos los estados seguidos en la línea de tiempo principal, sin color de fondo, y JPEXS la exporta fotograma a fotograma. Así la sombra, el cuerpo y los efectos (fuego, rayos, la entrada del Omnitrix) salen juntos y sincronizados.
- **Duración y eventos.** Salen del código de cada clip, que JPEXS exporta:
  - un estado dura hasta el `stop()` del cuerpo, o todo el clip si se repite (reposo, reposo afectado y guardia);
  - `attackImpact` marca el impacto, y `enterEnd`, `attackEnd`, `hitEnd`, `missEnd`, `outEnd` o `killEnd`, el fin;
  - los clips que se paran antes que el cuerpo (algunas sombras) se mantienen parados, como en el original.

  El resultado coincide con la tabla de DISEÑO §14.2, y las pruebas lo comprueban.
- **Estados repetidos.** Si dos etiquetas colocan los mismos clips (por ejemplo attack3 y attack1), se renderiza uno solo y `labels` lleva las dos al mismo. En Aracnochimpance y Nosedeenian algún ataque repetido usa otra copia de la sombra: se renderiza aparte, pero sus fotogramas son idénticos y se guardan una sola vez.
- **Escala y lienzo.** Escala 2: un píxel por unidad del escenario de 1700 × 1100 (D-028). Una pasada a escala 0,5 mide lo que ocupan todas las animaciones del alien. Ese lienzo, con un margen, es común a todas, y `origin` marca el punto que va en los pies del alien.
- **Hojas.** Cada fotograma se recorta a su zona visible y va a hojas de hasta 4096 × 4096, una o varias por animación. La `AtlasTexture` de cada fotograma guarda el margen hasta el lienzo, así todos se dibujan con el mismo desplazamiento. Los fotogramas idénticos, también entre animaciones, se guardan una vez. Las hojas se importan comprimidas para la tarjeta gráfica (BPTC en equipos de escritorio): ocupan un byte por píxel en vez de cuatro y no hay diferencias visibles (40,6 dB de PSNR medidos en una hoja de Pyronite).
- **Logo del Omnitrix.** El original lo pintaba con el fotograma del reloj del jugador o del rival. La herramienta renderiza los fotogramas sin logo y, aparte, con cada uno de los 8 relojes. De cada reloj guarda, en cada fotograma, tres capas sin pérdida que `AlienView` dibuja encima del fotograma sin logo:
  - una con mezcla normal, donde el logo cubre lo que había detrás;
  - dos con mezcla aditiva y sustractiva, con la diferencia de color (premultiplicado) donde la cobertura no cambia, y con lo que la capa normal no alcanza en los bordes casi opacos.

  Las capas solo pueden añadir cobertura. En unos pocos píxeles del borde del logo (en Insectoid y en un fotograma de Pyronite), JPEXS dibuja algún reloj cubriendo menos que sin logo; ahí el fotograma toma el píxel del reloj que menos cubre. Así el resultado es exacto con todos los relojes, también en las estelas y los fundidos semitransparentes. Si algún píxel no lo fuera, la herramienta lo cuenta y avisa. Antes de entregar se descartaron dos versiones: con un único recorte encima del fotograma de Watch1 quedaba un rectángulo visible en los fotogramas semitransparentes, y con las capas encima de Watch1 quedaban píxeles inexactos en el borde del logo donde otro reloj cubre menos que Watch1.
- **Archivos** en `res://assets/sprites/aliens/<alien>/`:
  - `<alien>_<animación>_<n>.png`: hojas de fotogramas;
  - `<alien>_frames.tres`: los `SpriteFrames`;
  - `<alien>_logo_watch<N>.tres` y sus hojas: las capas del logo de cada reloj (animaciones `<estado>`, `<estado>+` y `<estado>-`);
  - `<alien>_view.tres`: el `AlienViewData`.

  `AlienData.view_path` apunta a este último. El importador de datos lo conserva si se sobrescriben los datos.
- **Carga.** Por ruta: el catálogo solo comprueba que el archivo existe. Un `AlienViewData` es ligero (duraciones, eventos y rutas) y se puede leer sin cargar imágenes; `AlienView` carga los fotogramas y el logo del reloj al prepararse.
- **Presentación.** `AlienView` (`res://entities/alien_view/`):
  - reproduce un estado por su etiqueta del original;
  - emite `impact` y `finished`, con el evento del original;
  - se refleja para el rival;
  - cambia el logo con `set_watch`.

  Sin animaciones dibuja un marcador provisional (una forma de color con el nombre) con duraciones fijas, para que el combate funcione igual con los aliens de la Fase 3.

### D-043 · Herramienta de importación de assets

- **Uso.** Abrir `res://tools/asset_import/asset_import.tscn` y pulsar F6. En el Inspector (nodo raíz) se elige qué importar (aliens, sonidos y fuentes), se puede limitar a algunos aliens y se indican, si hace falta, las carpetas y la ruta de JPEXS. Por defecto busca JPEXS en Archivos de programa y usa `C:\GC_Remake\original\` y `C:\GC_Remake\extraccion\assets\`.
- **Archivos intermedios**, en `extraccion\assets\`:
  - `aliens\<alien>\`: el XML de la SWF, su código, la SWF generada por reloj y sus fotogramas renderizados;
  - `sonidos\` y `sonidos_clases\`: lo que exporta JPEXS antes de copiarlo y la tabla de clases de `sounds.swf`, de donde salen los nombres (los nombres de archivo de JPEXS pierden la ñ en sistemas sin UTF-8);
  - `fuentes\`: una fuente por familia, la de más caracteres.

  Si los renders ya existen con el tamaño esperado, no se repiten.
- **Resultado:** las hojas, los `SpriteFrames` y los `AlienViewData` de los aliens, la línea `view_path` de cada alien en `res://data/aliens/`, y los sonidos en `res://assets/audio/`. Repetirla con las mismas SWF da los mismos archivos.
- **Tiempo:** entre 4 y 16 minutos por alien en un equipo de 2 núcleos, más de una hora los 11 (renderizar 8 relojes es lo más lento); sonidos y fuentes, segundos. Godot comprime las hojas la primera vez que las importa, con unos minutos más.

### D-045 · Fuentes elegidas

Elección del director en la hoja comparativa (`res://tools/font_compare/`), el 2026-11-02. La hoja marca ahora en verde la elegida.

| Fuente del original | Uso en el juego | Sustituta |
|---|---|---|
| DIN Next LT Pro Black Condensed | Menús, botones del mapa y números (64 textos) | Barlow Condensed ExtraBold |
| DIN Next LT Pro Heavy Condensed | Nombres y niveles de los aliens (24) | Barlow Condensed Bold |
| DIN Next LT Pro Bold Condensed | Stats y valores (16) | Barlow Condensed SemiBold |
| DIN Next LT Pro Medium Condensed | Mensajes de las ventanas (7) | Barlow Condensed Medium |
| DIN Next LT Pro Condensed | Textos del HUD de combate (2) | Barlow Condensed Regular |
| DIN Next LT Pro Black | Cifras de premios y cartas (16) | Barlow ExtraBold |
| DIN Next LT Pro Heavy | Oro, XP y precios (15) | Barlow Bold |
| DIN Next LT Pro Bold | Textos del tutorial (8) | Barlow Bold |
| DIN Next LT Pro Italic | Descripciones pequeñas (5) | Barlow Italic |
| THURSTON_erc | Títulos y avisos («¡ESQUIVADO!», nombres en grande; 59) | Russo One |
| Aldo the Apache | Botones de las ventanas (26) | Squada One |
| Arial | Pausa y textos de prueba (3) | Liberation Sans |
| Arial Black | Menú principal (1) | Archivo Black |
| Helvetica | Pantalla de códigos (1) | Liberation Sans |
| Stroke Regular | Botón ENVIAR de los códigos (2) | Liberation Sans |

- **Archivos:** `res://assets/fonts/`, con las 12 fuentes y la licencia OFL de cada familia. Las alternativas descartadas solo quedan en la hoja comparativa.
- **Catálogo:** `FontCatalog` (`res://data/schema/font_catalog.gd`), guardado en `res://data/config/fonts.tres`, relaciona el nombre de cada fuente en el original con la que la sustituye. Una fuente que no está en el catálogo usa Liberation Sans.
- **Tamaño** (añadido con el HUD, 2026-11-03). Las sustitutas no miden lo mismo que las originales: al mismo tamaño, Russo One ocupa 1,7 veces lo que THURSTON. El catálogo guarda, por fuente del original, un factor para su tamaño (`size_scales`): la media geométrica entre la relación de anchos de las mayúsculas y la de su altura, medidas con las fuentes extraídas (que siguen solo en la carpeta de trabajo) y las sustitutas. Va de 0,6 (THURSTON) a 1,08 (Aldo the Apache); DIN Next LT Pro Black y Helvetica se quedan en 1.
- **Línea base e interlineado:** los textos se colocan con la línea base de la fuente original (su ascendente, guardado en la SWF) y con su interlineado, para que no suban ni bajen al cambiar de fuente.
- **Pruebas:** comprueban que el catálogo tiene la elegida para cada fuente de la hoja y que cada fuente lleva su licencia.

### D-046 · Conversor y reproductor de líneas de tiempo

Aprobada por el director con el plan del hito 5 (2026-11-02).

**Conversión** (`res://tools/asset_import/flash/`, paso de la herramienta de importación de assets; los archivos intermedios van a `C:\GC_Remake\extraccion\assets\flash\<swf>\`):

- **Entrada.** JPEXS exporta cada SWF:
  - a XML (`-swf2xml`): personajes, clips y su lista de visualización fotograma a fotograma;
  - su código (`-export script`).
- **Scripts de fotograma.** Se leen de las clases `*_fla` (`addFrameScript`). Se traducen `stop()`, `play()`, `gotoAndStop` y `gotoAndPlay` (con número o etiqueta), `dispatchEvent(new Event("…"))` y `visible = …`, en el propio clip o en su padre. Lo demás queda como aviso de la conversión.
- **Compilación** (`FlashTimelineCompiler`). Simula la lista de visualización como Flash.
  - Cada profundidad con un personaje es un hueco (un nodo).
  - Sus estados seguidos forman tramos: instancia, matriz, color, efecto (modo de fusión y filtros) y variante.
  - Colocar sin «move» crea una instancia nueva.
  - Las traslaciones, los desenfoques y las distancias de los filtros pasan a unidades del escenario (× 2, D-028).
- **Formas.**
  - JPEXS las renderiza (`-export shape`) a escala 2, o a 3 o 4 si algún clip las amplía.
  - Se recortan y las repetidas se juntan.
  - Se colocan en hojas de hasta 4096 px, comprimidas como las de los aliens.
  - Los mapas de bits van dentro de sus formas, a la resolución del original (D-022).
- **Textos dinámicos.** Un `Label` con la fuente de D-045 y el tamaño, color y alineación del original, dentro del margen de 2 px de los campos de Flash.
- **Escenas.**
  - Una por clase que usa el juego y otra por cada clip que aparece en varios sitios; el resto va dentro de la escena que lo contiene.
  - Lo enmascarado cuelga de la máscara (`clip_children`).
  - Los ids de los nodos son fijos: convertir dos veces da los mismos archivos.

**Reproducción** (`FlashClip` y sus piezas en `res://core/flash/`):

- **Línea de tiempo.**
  - Un reloj común a 30 fps.
  - Un subclip nuevo empieza en su fotograma 1; uno que sigue colocado sigue su animación, también cuando el padre da la vuelta al bucle.
  - Los scripts se ejecutan al entrar en el fotograma; `dispatchEvent` llega como la señal `flash_event`.
  - Si el código mueve un hijo, la línea de tiempo deja de moverlo (como en Flash).
  - La API imita la de MovieClip para portar el código del original: fotogramas desde 1, destinos por número o etiqueta, `get_child_by_name`.
- **Color.**
  - Las transformaciones de Flash (multiplicación y suma) se combinan desde cada forma o texto hasta el primer clip dibujado como grupo, y el grupo aplica la suya. Si un clip de por medio reparte una matriz de color (D-050), se combinan como matrices de 4 × 5.
  - No se usa el modulate heredado de Godot: en un grupo aplicaría la transparencia dos veces.
  - El sombreador de las formas y textos con suma de color o con modo de fusión parte de `COLOR`, que en Godot ya trae el color de la imagen. Hasta el 2026-11-15 lo volvía a multiplicar por la imagen y esas formas se veían más oscuras.
- **Filtros y modos de fusión.**
  - Un clip con filtros, o con un modo de fusión que lo necesita, se dibuja como grupo: el mecanismo de CanvasGroup, activado en el propio nodo. Nunca hay un grupo dentro de otro (D-050).
  - Un sombreador generado aplica desenfoque, resplandor, sombra, bisel o matriz de color. Los desenfoques son gaussianos con la misma varianza que el desenfoque de caja de Flash, y se miden en la pantalla, como en Flash.
  - Multiplicar, sumar y restar se hacen en el grupo.
  - Los modos que leen lo que hay detrás (pantalla, superponer…) pasan a la forma si el clip solo contiene una, con una copia de la pantalla justo antes. La copia de un rectángulo no funciona en el renderizador Compatibilidad, así que se copia la pantalla entera.
- **Las escenas generadas no se editan a mano.** Lo que haya que adaptar (por ejemplo, para Android en la Fase 5) va en escenas propias que las contienen.

**Verificación.**

- En el entorno de desarrollo, las escenas se capturan en Godot y se comparan con los fotogramas que renderiza JPEXS (`CHANGELOG`).
- Los 3 fondos coinciden salvo en bordes (dibujo a posiciones de subpíxel) y en el contorno de los resplandores.
- Los escenarios enlazan su fondo en `StageData.scene_path`.

**Añadido al convertir el HUD** (2026-11-03):

- **Máscaras.**
  - Una máscara hecha con un clip de una sola forma quieta usa esa forma.
  - En el renderizador Compatibilidad, `clip_children` no recorta cuando la máscara está dentro de otra máscara o de un clip dibujado como grupo (pinta la máscara en blanco). En esos casos, y con las máscaras rectangulares, se recorta con un rectángulo de tijera, que sí funciona.
  - Godot borra ese recorte cada vez que vuelve a dibujar el nodo: al mostrar otra vez el clip que lo contiene o al cambiar de variante. La máscara lo vuelve a poner cada vez que se dibuja, como hace `Control` con `clip_contents` (2026-11-03, tras ver la vida de los aliens en reserva fuera de su ficha).
  - Un hueco que pasa de una máscara a otra a lo largo de la línea de tiempo se divide en un nodo por máscara.
- **Formas que se transforman (*morph*) y textos estáticos.** JPEXS los renderiza en una SWF generada con un fotograma por paso (`FlashSyntheticRender`). Los pasos de un morph van en una tira, a menos escala si no caben en 2048 × 2048 píxeles.
- **Textos.**
  - Tamaño con el factor de D-045 y línea base del original.
  - Los textos de los clips de la clase `ContenedorTextosDinamicos` empiezan con el texto del juego cuya clave es su nombre (`FlashText.text_key`), como hacía el constructor de esa clase: el cartel de habilidad dice «ATAQUECK» en la SWF y «ATAQUE» en el juego.
  - Los `Label` no se traducen solos: el código pone el texto que toca.
- **Avance de varios fotogramas de golpe.** Los hijos que un clip coloca a mitad del salto empiezan en el fotograma en que aparecen, como en Flash (antes empezaban en el último).
- **Botones** (`FlashButton`). Un botón transparente del tamaño de las formas del `hitArea_mc`. El foco hace de «ratón encima» y aceptar de clic, así que se manejan también con teclado y mando.
- **Arte por contenido:** D-047.
- **Verificación del HUD.**
  - Capturas sin scripts de fotograma contra JPEXS en 7 fotogramas (del 1 al 60): error medio de 12,3 niveles de color, con un 7,2 % de píxeles con más de 48 de diferencia.
  - Las diferencias son la fase de los efectos en bucle de los contenedores de arte (que ahora van vacíos) y los textos de ejemplo de la SWF.
  - El menú de ataque solo: 2,8.
- Los modos que leen lo que hay detrás en clips de varias formas no aparecen en el HUD.

### D-047 · Arte del HUD en los datos

Aprobada por el director con el plan del hito 5 (2026-11-02).

- **Qué se separa.** El original elige parte del arte del HUD con `gotoAndStop(<id>)` en un clip que tiene un fotograma por alien, habilidad, objeto, efecto o reloj. En `battlehud.swf` son 10 clips (`AssetImporter.HUD_SELECTORS`):
  - retrato de la ficha y caras del menú de aliens, del botón de cambio y de los carteles de ataque y defensa;
  - icono de habilidad, de objeto y de efecto, y el efecto que se ve sobre el alien;
  - reloj del marcador de turno.
- **Conversión.** Cada fotograma con etiqueta se guarda como una pieza: `res://assets/sprites/ui/battlehud/art/<papel>/<etiqueta>.tscn`.
  - Las etiquetas que comparten fotograma comparten pieza. Los fotogramas vacíos no tienen pieza.
  - En la escena del HUD el clip queda como un contenedor vacío.
- **Datos.**
  - `ContentData.art` relaciona un papel (`ArtRoles`: `hud_avatar`, `hud_icon`…) con la escena de su pieza.
  - Los relojes pasan a ser contenido: `WatchData`, uno por reloj en `res://data/watches/` (8), creados por el importador de datos con su nombre del original.
- **Enlace.**
  - El paso del HUD de la herramienta de assets escribe el bloque `art` en 76 archivos de datos (26 aliens, 24 objetos, 18 efectos y 8 relojes).
  - Edita su texto (`AssetImporter.with_art`) con el mismo formato con que los guarda el editor, sin regenerarlos (D-035): los ids de los archivos no cambian.
  - El importador de datos conserva el bloque si se sobrescriben los datos.
- **Uso.** `FlashArt.set_piece(contenedor, escena)` hace lo que el `gotoAndStop` del original: si la pieza ya está puesta, la deja como está (salvo que se pida volver a empezarla).
- **Validación.** `AlienRegistry` comprueba que existe la escena de cada pieza que indican los datos.
- **Piezas sin datos.** El hueco vacío de los iconos de estado y el de las habilidades (fotograma «none») los usa el HUD directamente.

### D-048 · HUD de combate

**Piezas** (`res://ui/battle/`). Los métodos tienen el nombre del original en inglés (`ShowAliensMenuForItem` → `show_aliens_menu_for_item`):

- `BattleHud`: fichas, barras, paneles de stats, botones de cambio, menús y marcadores de turno.
- `EffectsHud`: iconos de estado bajo las barras de cada alien, con su nombre al pasar el ratón.
- `EffectsDisplayer`: avisos sobre los aliens («-12», «¡ESQUIVADO!», «VENENO»…) y efecto sobre el alien.
- `SkillDisplayer`: cartel de la habilidad.
- `BattleHudAlien`: lo que el HUD muestra de cada alien.

**Conexión con la pelea.**

- `setup(estado, proveedor)` recibe el estado de la pelea y el `LocalInputProvider` del jugador 1.
- Al pedir una decisión se abre el menú de acciones (lo que hacía `BattleState_ActionMenu` al entrar) o, si su alien cayó, el menú para elegir el siguiente.
- Cada opción se habilita si está en la petición. La elección se entrega al proveedor como una `PlayerAction`.
- Después el HUD queda bloqueado y sin los botones de cambio (lo que hacía el estado al salir).
- Si la petición se retira, también se bloquea.

**Valores.** `BattleHudAlien` guarda vida, MP, stats, estados y si está atrapado.

- La escena de combate los cambia con los datos de cada evento antes de pedir la animación (`animate_hp_bar`, `primary_stats_change`…).
- Al llegar una petición ya no quedan eventos pendientes, así que se copian del estado.

**Controles.**

- Ratón: como en el original.
- Teclado y mando: la primera tecla enfoca el primer botón del menú que se ve. Las flechas o la cruceta mueven el foco y aceptar elige. Cancelar cierra el menú abierto, como el clic fuera del menú.
- Con el ratón no se enfoca nada, así los botones se ven como en el original.

**Pasar turno** (D-040): botón provisional con la fuente del juego (texto `BattlePassTurn` en `texts_remake.csv`) hasta tener su arte.

**Diferencias con el original, a propósito:**

1. Las opciones se habilitan con la petición; el original solo miraba los MP y `CanItemBeUsed`. Con las reglas del original el resultado es el mismo.
2. Cada aviso de `EffectsDisplayer` y cada entrada de un icono de estado llevan su propia cuenta y avisan una sola vez. En el original, dos avisos seguidos compartían una sola función de aviso y la pelea podía quedarse esperando.
3. Si se cierra el menú de objetos mientras sale, ya no se abre el de elegir a quién se da.
4. Peticiones que llegan antes de que acabe de salir un menú (2026-11-03). En el original, las animaciones de la pelea daban tiempo a que saliera; en la herramienta de prueba, o en un turno sin animaciones, la petición siguiente llega antes.
   - Al terminar de salir, se esconde el menú que sale, no el activo (el original escondía el activo).
   - Una petición de acción nueva cancela el desvanecimiento pendiente de los botones de acción.

**Se conservan del original:**

- Las flechas de stats de un objeto no salen en el menú de aliens: el original comprobaba un menú que no existe («aliensItems»).
- Quemar suena también como Veneno (falta un `break`).
- El nivel sale como «6» al elegir a quién se da un objeto y como «LVL 6» al elegir quién entra.

**Herramienta de prueba** (`res://tools/battle_hud_preview/`, F6). Una pelea contra la IA con el HUD, sin escena de combate: los eventos se aplican al HUD de golpe y se escriben en un registro. Tiene botones para ver las animaciones del HUD. Para jugar peleas completas está el lanzador de D-049.

### D-049 · Escena de combate

**Piezas** (`res://ui/battle/`):

- `BattleScreen` (`battle_screen.tscn`): la pantalla. Se muestra en el encuadre del juego (`StageFrame.show_screen`).
  - `start(setup, música, proveedor_1, proveedor_2)` crea la pelea (`BattleEngine`), la conecta con quien decide en cada bando (`BattleRunner` con `hold_after_events`) y la muestra con el presentador.
  - Por defecto el jugador 1 juega con el HUD (`LocalInputProvider`) y el 2 es la IA, con un generador propio que sale de la semilla de la pelea: la misma semilla y las mismas decisiones repiten la pelea.
  - Avisa con `battle_finished(result)` cuando ya se vio el final. Las pantallas de victoria y derrota llegan en el hito 6.
  - Capas, de abajo arriba: el fondo del escenario (un color liso si no tiene fondo convertido), la capa del juego (los marcadores de turno al fondo y los aliens; el que ataca pasa delante) y el HUD (sus carteles van bajo sus menús).
- `BattlePresenter`: reproduce cada tanda de eventos y después pide la siguiente decisión.
- `BattleAlienActor`: los estados de animación de cada alien sobre su `AlienView`, con sus sonidos. Al terminar una animación pasa solo al estado que toca y luego avisa a quien espera ese final:
  - entra en (240, 393) px (el rival en (610, 393), reflejado) y queda en reposo;
  - reposo `idle`, o `idlePoison` si sufre un estado negativo del rival;
  - ataque `attack1`…`attack4` con los sonidos de la habilidad: avisa del primer impacto y vuelve al estado anterior;
  - golpe: en guardia bloquea (`defend`, `AttackHitDefense`); si no, `hitted` con `AttackHit` y su sonido de daño. Vuelve al estado anterior, o cae si se quedó sin PV;
  - golpe de un efecto (`poisonHitted`), esquiva (`miss`, `AttackMissed`), defensa (`defenseIdle`);
  - caída (`killed`, `AlienDefeated`) y salida (`out`, `AlienExit`): al terminar, sale de la escena.

**Cada tanda** (los tiempos son los de DISEÑO §6.4):

| Eventos | Lo que se ve | Original |
|---|---|---|
| `BATTLE_STARTED` | Suena la música, el HUD presenta los aliens y los dos entran | `BattleState_Intro` |
| `TURN_STARTED` | Entra el marcador del jugador (`AlienMarkerSnd`) y su alien deja la defensa. La IA espera además 1 s | `BattleState_BeginTurn` |
| `EFFECTS_PHASE` (E1–E4) y sus eventos | Efectos nuevos, efectos que actúan, PV y MP (con el golpe del veneno y la caída), efectos que se van y stats. Si cambió algún stat, 1 s | `BattleState_UpdateEffects` |
| `SKILL_USED` de ataque y su resultado | Cartel, animación de ataque y, en su impacto, golpe o esquiva con su cartel y la barra de PV; 0,2 s | `BattleState_Attack` |
| `SKILL_USED` de defensa | Cartel, pose de defensa y barra de MP; 0,2 s | `BattleState_Defense` |
| `ITEM_USED` y sus efectos | Sobre el alien en combate, o en su opción del menú de aliens si está en el banquillo; 1 s y sale el menú de aliens | `BattleState_UpdateItemEffects` |
| `ALIEN_SWAPPED` | Sale el alien que estaba (si sigue vivo) y entra el nuevo; el HUD cambia su ficha, sus botones de cambio y sus iconos | `BattleState_Swap` |
| `TURN_ENDED` | Sale el marcador y pasa 1 s | `BattleState_EndTurn` |
| `BATTLE_ENDED` | Se apaga la música y se oculta el HUD. Si gana el jugador, suena `MusicScreens` | `Battle.BattleIsOver` |
| `TURN_PASSED` (D-040) | 0,2 s | — |

**Valores.** Lo que muestra el HUD de cada alien se cambia con los datos de los eventos. En los momentos de efectos se cambia todo al empezar, como el original (`ApplyAffects`), y el daño de un ataque en su impacto. Al acabar cada tanda se copia del estado de la pelea (no cambia nada si se mostró todo).

**Lo que hacían los efectos en la vista.** En el original, Atrapado cambiaba los botones de cambio de alien al actuar y al irse, y Revivir los actualizaba. Aquí lo hace el presentador.

**Vigilante.** Cada espera tiene un límite de 15 s de tiempo real. Si algo no avisa de su final (una animación sin su evento), la pelea sigue y queda un aviso en el registro con el estado de los aliens. Si después la animación termina, ya no avisa a la espera que el vigilante dio por terminada (2026-11-25: antes salía un error y los demás que esperaban ese final no se enteraban).

**Diferencias con el original, a propósito:**

1. El objeto de emergencia de la IA (D-015) se ve como un objeto del jugador sobre su alien en combate. La IA del original nunca usaba objetos.
2. Si una animación de ataque no tiene fotograma de impacto, el golpe llega al terminarla.
3. El vigilante.

**Lanzador** (`res://tools/battle_launcher/`, F6):

- Eliges el equipo de cada lado (hasta 3 de los aliens con arte, con su nivel), los relojes, el escenario (o al azar), la música (pelea rápida, torneo o final de torneo), si llevas objetos de prueba y la semilla.
- La pelea se juega en el encuadre real del juego. Es de exhibición: no da recompensas ni gasta nada de una partida.
- Al terminar puedes repetirla con la misma semilla, jugar otra o volver. «Abandonar» la corta.
- Recuerda la última elección en `user://battle_launcher.cfg`.

### D-050 · Grupos de dibujo anidados

Encontrado en tu equipo el 2026-11-15: con tu alien Paralizado, el botón de ataque se veía como un rectángulo blanco.

**El problema.**

- El original pone gris el botón bloqueado (ataque con Paralizado, defensa con Indefenso) con un filtro de matriz de color en el clip de su texto. El texto ya tiene su bisel y su resplandor, así que aquí eran dos grupos de dibujo, uno dentro del otro.
- En el renderizador Compatibilidad, Godot 4.7.2 llena la imagen del grupo de fuera y, mientras tanto, dibuja el de dentro como una forma más. Esa forma lee una imagen blanca en lugar de su contenido.
- Lo mismo pasaba en la luz del escenario 2: tiene desenfoque y resplandor, y entre los fotogramas 40 y 50 de su bucle de 195 contiene chispas con resplandor propio.

**La solución** (`FlashGroup`, `FlashClip`, `FlashText`). Nunca hay un grupo dentro de otro:

- **Matriz repartida.** Un clip no se dibuja como grupo si cumple tres cosas: su efecto solo tiene matrices de color que no tocan la transparencia (fila del alfa 0, 0, 0, 1, 0 y colores que no dependen del alfa; todas las del original lo son), no tiene modo de fusión y puede tener grupos dentro (lo dicen los efectos de las líneas de tiempo de su contenido). En su lugar, su matriz entra en la transformación de color de lo que contiene:
  - las transformaciones de color se combinan como matrices afines de 4 × 5; las de Flash (multiplicación y suma) son el caso diagonal, que sigue por el camino rápido de antes;
  - las formas y los textos con una matriz que mezcla canales la aplican en su sombreador, y los grupos de dentro al final del suyo;
  - da el mismo resultado que el grupo, salvo con el clip semitransparente donde sus partes se solapan;
  - un clip con matriz de color y sin grupos posibles dentro sigue dibujándose como grupo, como antes.
- **Grupo suspendido.** En los demás casos, un clip o texto dentro de un grupo se dibuja sin sus filtros mientras el de fuera lo sea, y los recupera cuando deja de serlo. Pasa en estos sitios:
  - la luz del escenario 2: las chispas se ven con el desenfoque y el resplandor de la luz;
  - desde el hito 6, la animación de la pantalla de carga: el contorno negro del alien que se transforma (un resplandor) contiene sombras con fusión «multiplicar», y un brillo con «capa» está dentro de un clip con «multiplicar». Se ven sin esas fusiones; comparado con JPEXS, la diferencia apenas se nota.
  - desde la parte 2 del hito 6, los retratos animados del entrenamiento: el contorno del alien (dos resplandores) contiene sus sombras y brillos, con fusión «multiplicar», «trama» o «capa». Se ven sin esas fusiones; comparado con JPEXS, solo cambia un poco el tono de algunas sombras.
  - desde la parte 3 del hito 6, los mismos retratos en la selección de equipo, la pantalla VS y la victoria, y los jefes de la selección de torneo: su contorno (resplandores) contiene partes con «capa», «multiplicar» o su propio resplandor. Comparados con JPEXS, los ocho jefes se ven casi iguales.
  - también desde la parte 3, los seis rayos junto al «VS» de la pantalla VS: un resplandor amarillo que contiene un rayo blanco con su propio resplandor. El blanco se ve sin el suyo; son pequeños y duran un instante.
  - desde la parte 4, los mismos retratos animados en la elección y en la confirmación del primer alien del tutorial.
- **Control.** `test_flash_nested_groups.gd` recorre las escenas convertidas y busca clips que pueden dibujarse como grupo con otro posible grupo dentro. Cada uno tiene que repartir su matriz o estar en la lista de casos conocidos (los de arriba; los retratos y los jefes de los torneos, por su carpeta). Un arte nuevo con otro caso hace fallar la prueba. `FlashGroup.find_nested_groups()` comprueba lo mismo en un árbol en marcha.

**Descartado.** Dibujar el grupo de dentro en otro viewport: funcionaría en todos los casos, pero cada uno costaría una imagen más y obligaría a sacar nodos de las escenas convertidas, que no se editan a mano (D-046).

### D-051 · Pantallas y flujo

Parte 1 del hito 6 (2026-11-20): arranque, pantalla de carga, menú principal, aviso de partida nueva, transición, mapa y ventana de premio. Parte 2 (2026-11-20): tienda, confirmación de compra, aviso «Necesitas más oro», entrenamiento, selección de reloj y cartas. Parte 3 (2026-11-21): selección de equipo, pantalla VS, HUD de la pelea con su ventana de salir, victoria, derrota, selección de torneo y cuadro. Parte 4 (2026-11-25): el tutorial, con la elección y la confirmación del primer alien.

**Cómo está hecho.**

- **Vista y clase.** Cada pantalla es la escena convertida de su SWF (`res://assets/sprites/ui/screens/<swf>/`, D-046) y una clase en `res://ui/screens/` que hereda de `ScreenWidget` (port de `UIWidget`) y porta la del original con los mismos métodos: `UIMainMenu` → `MainMenuScreen`, `UINewGameWarning` → `NewGameWarningScreen`, `UISimpleTransition` → `SimpleTransitionScreen`, `UIMap` → `MapScreen`, `UIMapReward` → `MapRewardScreen` y, en la parte 2, `UIShop` → `ShopScreen`, `UIBuyConfirmation` → `BuyConfirmationScreen`, `UINoGoldScreen` → `NoGoldScreen`, `UIAlienTraining` → `AlienTrainingScreen`, `UIWatchSelectionScreen` → `WatchSelectionScreen` y `UICardsScreen` → `CardsScreen` y, en la parte 3, `UITeamSelection` → `TeamSelectionScreen`, `UILevelLoadingTransition` (con su base `UIPreloaderTransition`) → `LevelLoadingTransitionScreen`, `HUDManager` → `HudManager`, `UIExit` → `ExitScreen`, `UIGameWon` → `GameWonScreen`, `UIGameLost` → `GameLostScreen`, `UITournamentSelection` → `TournamentSelectionScreen` y `UIFixture` → `FixtureScreen` y, en la parte 4, `UIFirstAlienSelection` → `FirstAlienSelectionScreen` y `UIFirstAlienConfirmation` → `FirstAlienConfirmationScreen`. El tutorial no es una pantalla: `TutorialManager` y `TutorialStep` (`res://ui/tutorial/`) portan las clases del mismo nombre. La clase maneja la vista por los nombres de instancia de sus clips, como el original. La escena no se toca.
- **Fábrica.** `ScreenFactory` (port de `UIFactory`) crea cada pantalla la primera vez que se pide y la deja en la pila en el orden de capas del original. Conoce las 21 pantallas, también las que faltan, para que el orden no cambie cuando lleguen.
- **Flujo.** `GameFlow` (port de `MainApp` y de la parte de `GameManager` que crea y continúa la partida y, desde la parte 3, lleva las peleas) es lo que muestra la escena principal: las capas del juego, la pantalla de carga, los eventos entre pantallas (`on_game_event`, con los nombres del original: «NewGameClicked», «ContinueClicked»…) y las transiciones (`play_transition`). No hay autoload nuevo. Capas, de abajo arriba, como el original (LayerFactory): la pelea, su HUD, las pantallas, el tutorial y, nuevas del remake, la de los avisos de logros (D-054) y la de la pantalla de carga.
- **Pantalla de carga.** Carga en segundo plano las escenas de las pantallas, con el porcentaje del original (de 1 a 99 mientras carga y 100 al terminar), y después reproduce su salida.
- **Botones.** La herramienta pone en los clips de las clases `RollOutBtn` y `SoundButton` sus ports, `FlashRolloutButton` y `FlashSoundButton`: estados normal, por encima, pulsado, saliendo y desactivado, sus sonidos y el silencio. Se construyen como en Flash, antes de los scripts del primer fotograma (`FlashClip._flash_init`).
- **Eventos de los clips.** `FlashClip.add_event_listener`, `remove_event_listener` y `dispatch_event`, como en Flash. Los scripts de fotograma (`parent.dispatchEvent(new Event("updateXP"))`) llegan a quien escucha. Las constantes de evento del original (`new Event(UIWidget.FADE_IN)`) se leen de sus clases al convertir. Los clips de idioma (`MovieClipConFramePorIdioma`) quedan en el fotograma «esp».
- **Desenfoque.** Las ventanas emergentes ponen detrás una imagen fija de lo que se veía, desenfocada como en el original (3 px de Flash, calidad 3; `ScreenModifier`). En modo headless no hay imagen.
- **Mapa.** Nivel, barra de XP, oro, cartas, reloj, botón de sonido y premios pendientes. Los premios se entregan uno a uno al abrir el mapa (`Rewards.deliver_next`); cada uno vuela hasta su sitio y el mapa lo actualiza al llegar.
- **Ventanas del mapa (parte 2).** Lo que cambia la partida lo hace la lógica, y después se guarda (D-052): la compra, `Shop.buy`; el entrenamiento, `Training.train`; el reloj, `Progression.set_watch`. Las pantallas muestran y piden.
  - Las listas se llenan en el orden de los datos: las opciones de la tienda (`ShopData`), los huecos del entrenamiento por el orden de los menús (`AlienData.menu_order`, AlienMenuOption de config.xml), y los relojes y las cartas por su orden.
  - Arte por contenido (D-047), con papeles nuevos: caras de la tienda, de la compra y del entrenamiento, retrato animado del entrenamiento, iconos de objeto de la tienda y de la compra, relojes de la selección de reloj (lista y muñeca) y cartas de la pantalla de cartas. Enlazado en 66 archivos de datos.
  - Retrato del entrenamiento: el original guardaba el reloj del jugador en el retrato (AlienViewScreen) y cada logo del Omnitrix de dentro se ponía en ese reloj al crearse (OmnitrixAsset). Aquí la pantalla pone el reloj en el contenedor del retrato, y la herramienta pone en los clips del logo su port, `FlashOmnitrixLogo`.
  - La ficha de un objeto en la tienda sale junto a su opción, con el desplazamiento de config.xml (ItemInfoOffsetX e ItemInfoOffsetY, ahora `GameConfig.shop_item_info_offset`).
  - Las barras de XP y de stats y las zonas activas de las listas, que el original repetía en varias pantallas, están una vez en `ScreenWidget` (`update_xp_bar`, `update_stat_bar` y `set_area_active`).
- **Peleas (parte 3).** Lo que decide la partida lo hace la lógica; las pantallas muestran y piden.
  - La partida de peleas en curso es un `BattleGame` (`res://logic/progression/`): una pelea rápida o un torneo, con su avance (`TournamentRun`) y su cuadro (`TournamentBracket`, D-053). Prepara cada pelea (`BattleSetup`), dice su música (pelea rápida, torneo y final del torneo) y calcula sus recompensas. `GameFlow` lo crea al elegir equipo y lo quita al volver al mapa.
  - La pantalla VS tapa el juego mientras se cargan en segundo plano los recursos de la pelea (`ResourceBatch`, port de ExternalLoader): el HUD de combate, el escenario y las animaciones de los aliens con el logo de su reloj. Al terminar aparece «Participar»; al pulsarlo, la pantalla se destapa y empieza la pelea (`BattleScreen.prepare` y `begin`). «Volver» cancela la carga y vuelve al mapa.
  - La cuota del torneo (D-023) se cobra al destaparse la pantalla VS, como en el original (`UILevelLoadingTransition.FadeOut`): solo la primera vez en cada torneo, y no se cobra si se vuelve atrás desde la pantalla VS.
  - Pausa (`toggle_pause`, port de `TogglePause`): con la ventana de salir, la victoria o la derrota encima, la pantalla de combate no se procesa. Al abrir la ventana de salir, el HUD sale de golpe con el cartel de pausa.
  - Las recompensas de una pelea ganada las calcula la lógica al ganarla (`BattleGame.get_battle_rewards` y `Rewards.apply_battle_win`): la XP del jugador y el oro quedan pendientes para el mapa, y la XP de aliens se reparte entre el equipo. La victoria solo lo muestra, alien por alien, con sus barras (1 s, como en el original). Los premios de ganar el torneo se suman a los pendientes al mostrarse el cuadro con el campeón.
  - La derrota pone lo de detrás en blanco y negro con el contraste del original (`ScreenModifier`, contraste 1,21 sobre la luminancia).
  - Arte por contenido (D-047), con papeles nuevos: caras y retrato animado de la selección de equipo, retrato y caras de la pantalla VS, retrato de la victoria, caras, icono de objeto, fondo y jefe de la selección de torneo, y caras y relojes del cuadro. Enlazado en 66 archivos de datos: 26 aliens, 24 objetos, 8 relojes y 8 torneos.
  - Los clips que el conversor separa en varios nodos porque cambian de máscara (`base`, `base_2`…) se encuentran todos con `FlashClip.get_children_by_name`: el fondo de la selección de torneo es uno.
- **Tutorial (parte 4).** Se activa en las partidas nuevas si los datos lo dicen (`GameConfig.tutorial_enabled`, tutorial_active de config.xml, que está activo).
  - En qué paso está lo decide la lógica: `TutorialProgress` (`res://logic/progression/`) porta las 6 secciones y los 14 pasos de TutorialManager (CreateSections y StepComplete), que siguen en el código como en el original, porque cada paso abre una pantalla o activa un botón concretos. Apunta en el perfil la sección en curso y si terminó.
  - Lo que se ve: la escena convertida de tutorial.swf (TutorialAsset) tiene un hijo por paso, en el orden de los pasos (getChildAt); los cinco «empty» no tienen vista. `TutorialManager` (`res://ui/tutorial/`) la pone en la capa del tutorial y muestra el paso que toca; `TutorialStep` reproduce su «fadeIn», espera a que pulses aceptar, reproduce «fadeOut» y, si la vista avisa de que terminó (fadeOutOver), da el paso por hecho. Los pasos con flecha (pelea rápida, entrenamiento y torneo) no avisan: se quedan señalando hasta que pulsas lo que señalan.
  - Sonidos de los eventos de cada vista: Ben entra y sale, cambia el texto, aparece una flecha, y la voz de Ben de cada introducción, que sale de los datos (`GameConfig.tutorial_voices`, Tutorial*BenVoice).
  - Cada paso abre o activa lo suyo (ShowTutorial): la selección de reloj, la elección del primer alien o solo el botón del mapa que toca. Las pantallas preguntan al tutorial en los mismos sitios que el original: ocultan su botón de cerrar o de volver, la selección de equipo deja un solo alien, la derrota no deja volver al mapa, la selección de torneo solo muestra el primero que no has ganado, el cuadro no deja abandonar y el entrenamiento se cierra solo tras entrenar.
  - `GameFlow` le dice cuándo se ganó la pelea rápida o la última pelea del torneo (GameManager.CheckTutorial) y cuándo se perdió una pelea del torneo, que también lo termina (Battle.BattleIsOver).
  - Al continuar una partida, el tutorial vuelve al primer paso de la sección guardada. Al terminar, se guarda como terminado, Ben se va y el mapa entrega los premios pendientes.
  - Primer alien: los de `NewGameData.first_alien_choices` (firstAliensForSelection: Insectoid, Nosedeenian y Splixson), con su retrato animado y el logo de tu reloj, su nombre y sus stats a nivel 1. La confirmación te lo da (`Progression.add_alien`) y no se puede volver atrás, como en el original.
  - Arte por contenido (D-047), con dos papeles nuevos: los retratos de la elección y de la confirmación del primer alien, enlazados en los 26 aliens.

**Diferencias con el original, a propósito.**

- Una pantalla visible tapa el ratón en todo el escenario para las de debajo. En el original, solo donde su arte las cubría.
- Teclado y mando en todas las pantallas. Solo los botones de la pantalla de arriba reciben el foco, y la primera tecla de dirección o de aceptar enfoca su primer botón (en el aviso de partida nueva, «Cancelar»). Con el ratón no se enfoca nada, como en el HUD (D-048).
- `ScreenWidget` es un nodo sin dibujo y su vista cuelga de la capa de pantallas. Así `hide()`, `show()`, `play()` y `stop()` conservan los nombres del original.
- `BlurBack`, `UnBlurBack` y `RemoveBlur`, que el original repetía en casi todas las pantallas, están una sola vez, en `ScreenWidget`.
- «Código» se ve desactivado hasta la fase 3.
- Partes 1 a 3: sin el tutorial portado, la partida nueva empezaba sin él, con el primer alien por defecto (Insectoid), y quedaba marcada como sin tutorial pendiente. Desde la parte 4 empieza con el tutorial, como en el original. Una partida empezada sin tutorial no lo recibe al continuarla.
- Teclado y mando en las ventanas del mapa (parte 2): empiezan en lo principal de cada una. En la tienda, la primera opción que se puede comprar; en la compra, «aceptar» si alcanza el oro (si no, cerrar); en el entrenamiento, el primer «entrenar» activo; en el reloj, el tuyo; en las cartas y en el aviso de oro, «aceptar». Las cartas solo reaccionan al ratón, como en el original.
- La confirmación de compra no porta SetUpBuyTournamentEntry: nadie la llamaba y su SWF no tiene el clip «tournament» que usa, así que habría fallado. La cuota de los torneos la cobra la lógica al empezar la primera pelea (D-023, parte 3). El título de la compra de un alien sale del texto buyConfirmationTitleShop («COMPRAR»); el original lo escribía en el código.
- El aviso «Necesitas más oro» está portado, pero, como en el original, no llega a salir: la confirmación desactiva «aceptar» cuando no alcanza el oro.
- Al abrir el entrenamiento queda elegido tu primer alien sin marcar su hueco, como en el original.
- Las insignias «Entrenador» (10 puntos entrenados en un alien) y «Equipo completo» (todos los objetos de la tienda) las da la lógica del entrenamiento y de la compra (D-054).
- Tecla R, solo en compilaciones de depuración, como las teclas de prueba de `MainApp`: da premios de ejemplo en el mapa para probarlo antes de que haya peleas. Al principio era F9, pero al ejecutar el juego desde el editor, la barra de juego de Godot (desde la 4.4) usa F9 para pausar el juego y F10 para avanzar un fotograma, aunque el juego tenga el foco (cambiada el 2026-11-20).
- En las peleas (parte 3):
  - «Reintentar» una pelea rápida perdida repite los mismos rivales, escenario y reloj rival, como el original, pero con una semilla nueva (aprobado con el plan).
  - En pausa se queda quieta toda la pelea, también las animaciones de los aliens. En el original se paraba la lógica de la pelea y las animaciones de Flash seguían.
  - Al ocultarse, el HUD de la pelea (salir y sonido) también deja de responder al ratón. En el original solo se volvía transparente.
  - En la selección de equipo, los huecos que no caben en la pelea salen apagados y no responden. En el original seguían respondiendo si antes se había abierto la pantalla con más huecos, y se podía armar un equipo mayor que el máximo del torneo.
  - La cuota no se cobra en la selección de torneo, sino al empezar la pelea y una sola vez (D-023). La selección de torneo solo comprueba que alcance el oro.
  - Los premios de ganar un torneo se suman una sola vez aunque el cuadro se vuelva a mostrar.
  - En el cuadro, los líderes de relleno no repiten el tuyo ni el de ningún rival (D-053).
  - La victoria prepara las fichas con lo que ganó cada alien en la lógica, no con una copia de sus datos de antes y después.
  - El logo del Omnitrix de los retratos de la selección de equipo, de la pantalla VS, de la victoria y del jefe del torneo se queda en Watch1, como en el original: allí solo el retrato del entrenamiento tenía el reloj del jugador.
  - Teclado y mando en las pantallas de las peleas, empezando en lo principal: en la selección de equipo, el primer alien que se puede elegir; en la pantalla VS, «Participar» cuando ya se puede pulsar; en la ventana de salir, «No»; en la selección de torneo, «Aceptar» si se puede (si no, una flecha); en el cuadro, «Jugar».
  - Las insignias de las peleas las da la lógica (D-054).
- En el tutorial (parte 4):
  - Mientras Ben espera a que pulses aceptar, nada de debajo responde al ratón y el teclado y el mando solo llegan a su botón. En el original lo tapaba la capa transparente del paso, y el teclado no existía.
  - Mientras una flecha señala un botón del mapa, las cartas y el reloj del mapa no responden: en el original los tapaba la capa transparente del paso, que solo tenía un hueco sobre ese botón.
  - La vista del tutorial está en su capa desde que empieza la partida, con todos los pasos ocultos; el original la añadía al mostrar el primero.
  - En la elección del primer alien, si los datos tienen menos aliens que huecos, los que sobran no se ven. Con los datos del original no pasa.
  - Teclado y mando: en la elección del primer alien empiezan en el primero; en la confirmación, en su botón.
- El arte de cada pantalla se convierte y se entrega con la parte que la usa. La herramienta ya admite las 22 SWF de pantallas.

**Arreglos del conversor encontrados al probar.** Afectan a las escenas que se vuelvan a convertir:

- Un rectángulo de un solo color que algún clip amplía 6 veces o más se dibuja con su rectángulo exacto. Antes, el borde suavizado de su imagen, ampliado, dejaba una franja medio transparente: el fundido a negro de la transición (una forma de 69 × 3 px ampliada hasta tapar el escenario) dejaba ver el fondo arriba y abajo.
- `FlashClip.flash_set_alpha()`: la opacidad que pone el código (`clip.alpha = 1`). En el archivo, el contenedor de los efectos de vuelo de los premios es transparente y el original lo hace opaco al construirse.

**Arreglos encontrados al probar la parte 3.**

- Lo que recorta una máscara no seguía el color de los clips de encima: se quedaba con el que tenían al crearse (`FlashGroup.refresh_subtree` no entraba en lo enmascarado). Las caras pequeñas de la pantalla VS se ponen mientras la pantalla aparece desde transparente, y las que llevan máscara no se veían. Arreglado para todo el arte convertido.
- Logo del Omnitrix sin reloj encima (`FlashOmnitrixLogo`): se queda en su primer fotograma, Watch1, como en el original. Antes saltaba a un reloj por defecto.
- Una carga cancelada (o soltada a medias) dejaba peticiones vivas en Godot hasta salir del juego, que entonces avisaba de objetos perdidos. `ResourceBatch` las sigue mirando y las recoge al terminar.
- Al encadenar transiciones, la función guardada de una transición se olvida antes de llamarla: si esa función empieza otra transición, las funciones de la nueva ya no se pierden.

**Arreglos encontrados al probar la parte 4.**

- «TU SELECCION ES», el título de la confirmación del primer alien, partía el «ES» en otra línea: con la fuente sustituta (D-045) sale un poco más ancho que en el original. La pantalla baja su tamaño hasta que cabe en una línea (`FlashText.fit_on_one_line`), como se ve en el original.

**Arreglo encontrado en el hito 7** (2026-11-26, en tu equipo, comparando con el original). Los botones (`FlashRolloutButton`) no reproducían su animación al pasar el ratón la primera vez, ni después de pulsarlos. El port ajustaba el fotograma pedido (0) a 1 antes de compararlo con el actual, y el clip «over», parado en el 1, no volvía a empezar. Ahora compara como `RollOutBtn.ShowState`. Una prueba recorre los 78 botones de las pantallas convertidas.

### D-052 · Guardado automático

- `GameState.new_game(con_tutorial)` crea el perfil (`Progression.new_profile`) y lo guarda. `continue_game()` lo lee de la ranura y `save_game()` guarda el perfil entero (`SaveManager`, una ranura, D-024).
- Parte 1 del hito 6: se guarda al empezar la partida y cada vez que el mapa entrega un premio, que es cuando el original lo cobraba. Parte 2: también al comprar, al entrenar y al aceptar un reloj. Parte 3: al terminar una pelea (lo gastado en ella y, si se gana, sus premios), al cobrar la cuota del torneo, al sumar los premios de un torneo ganado y al volver al mapa, también si se abandona la pelea. Parte 4: al elegir el primer alien, al empezar cada sección del tutorial y al terminarlo. Los logros (D-054) se guardan con el cambio que los da.
- «Continuar» solo se activa si hay una partida guardada. «Nuevo juego» con una partida guardada muestra antes el aviso del original; «Cancelar» vuelve al menú sin tocar nada.
- Si la partida guardada no se puede leer, «Continuar» no hace nada y el error queda en el registro (`GameLog`).

### D-053 · Cuadro del torneo en la lógica

Parte 3 del hito 6 (2026-11-21). `TournamentBracket` (`res://logic/progression/`) porta lo que hacía la pantalla del cuadro del original (`UIFixture`: CreateTeams, RandomizeTeamLocations, CreateRandomAliensList, CreateRandomWatchList y CreateProgression) y `FixtureScreen` solo lo dibuja.

- **Equipos.** Hay 2^peleas equipos en la primera ronda. Tú vas en la posición 1, con tu líder (el alien de más nivel de tu equipo, `Progression.team_leader_id`) y tu reloj. El rival de la pelea k va en la posición 2^k, con su líder (su último alien) y el reloj de esa pelea. Los demás son de relleno: un líder sorteado entre los aliens que pueden salir como rivales (cada vez que sale uno, su peso se divide por 2) y un reloj que no es el tuyo.
- **Posiciones.** Se barajan sin romper el cuadro: para cada tamaño de rama, cada pareja de ramas hermanas se intercambia con probabilidad 1/2. Así siempre te toca el rival de cada pelea en su ronda.
- **Quién pasa.** Se decide al crear el cuadro: tú y los rivales de las peleas pasan; entre dos de relleno, uno al azar. El cuadro muestra las rondas jugadas con quién siguió (encendido) y quién cayó (apagado).
- **Azar.** El de la partida (`GameState.rng`): con la misma semilla sale el mismo cuadro, y las pruebas lo comprueban.

**Diferencia con el original, a propósito.** Los líderes de relleno no repiten el tuyo ni el de ningún rival. El original quería excluirlos, pero por un fallo solo excluía al de la última pelea: en CreateRandomAliensList, cada líder sustituía al anterior en la lista de excluidos.

### D-054 · Logros locales

Parte 4 del hito 6 (2026-11-25). Las 6 insignias del original se enviaban a la web de Cartoon Network (`MainApp.EarnBadge`), y en este build ni eso: `use_badges` está apagado en config.xml. En el remake son logros locales (D-020).

**Condiciones.** Las del original, en el mismo momento. `Badges` (`res://logic/progression/`) las comprueba y la regla que cambia la partida la llama:

| Logro | Condición | En el original | En el remake |
|---|---|---|---|
| Primer paso | Ganar el primer torneo | `UIFixture.CheckAchievement`, al sumar los premios del torneo | `Rewards.add_tournament_completion`, con una carta nueva |
| Entrenador | 10 puntos entrenados entre los tres stats de un alien | `UIAlienTraining.TrainingConfirmed` | `Training.train` |
| Equipo completo | Tener todos los objetos de la tienda, también los gastados | `Inventory.CheckAchievement`, al comprar o recibir un objeto | `Shop.buy` y `Rewards.deliver_next` |
| Maestro | Ganar con un alien contra tres o más | `Battle.BattleIsOver` | `GameFlow`, al terminar la pelea |
| Coleccionista | Tener todos los aliens que se pueden conseguir | `Player.AddNewAlien` | `Progression.add_alien` |
| Campeón supremo | Ganar los 8 torneos | `UIFixture.CheckAchievement` | `Rewards.add_tournament_completion` |

- **Guardado.** Cada logro se consigue una vez y se apunta en el perfil (`PlayerProfile.badges`, que ya estaba en el formato de guardado: no cambia `save_version`). Se guarda con el cambio que lo da (D-052).
- **Aviso.** La lógica avisa por `EventBus.badge_earned` y lo muestra `BadgeNotice` (`res://ui/badges/`), en una capa propia encima del tutorial. Arte provisional, porque el original no tenía aviso: un panel azul oscuro con borde verde que baja por arriba del escenario con una estrella, «¡LOGRO CONSEGUIDO!» (texto `BadgeNoticeTitle` de texts_remake.csv), el nombre y la descripción del logro (si alguno no cabe en su línea, baja de tamaño), y vuelve a subir a los 4 segundos. Si llegan varios, salen de uno en uno. No tapa el ratón ni recibe el foco. Suena `Rewardfadein`, el sonido de las ventanas de premio.
- **Teclas de prueba**, solo en compilaciones de depuración, como las del original con test_badges: del 1 al 6 muestran el aviso de cada logro, en el orden de los datos, sin darlo ni guardarlo.
- **Dónde verlos.** Por ahora solo en el aviso y en la partida guardada; el original no tenía lista. Una pantalla para verlos encaja con el menú de opciones (Fase 2).

**Diferencias con el original, a propósito.**

- «Equipo completo» mira que tengas todos los objetos de la tienda. El original comparaba cuántos objetos distintos tenías con cuántos vende la tienda; con los datos del original da lo mismo, porque todos los objetos que se consiguen se venden en la tienda.
- «Primer paso» y «Campeón supremo» cuentan también las cartas que todavía esperan en el mapa. El original solo contaba las ya entregadas, que en una partida normal son las mismas.

### D-055 · Exportación a Windows

Parte 1 del hito 7 (2026-11-25).

- **Preset** «Windows Desktop» en `res://export_presets.cfg`, que se versiona:
  - 64 bits (x86_64) y texturas para escritorio (S3TC/BPTC);
  - versión final: las teclas de prueba (R y 1–6) solo funcionan en compilaciones de depuración, así que en el .exe no;
  - los datos van dentro del .exe (PCK embebido). Ocupan 1,4 GB, sobre todo las animaciones de los aliens; Godot lo admite hasta unos 3,9 GB entre programa y datos;
  - deja fuera `tools/`, `tests/` y `addons/gut/` (D-021). Una prueba comprueba que el código del juego no carga nada de ahí;
  - añade el `.ico` (no es un recurso de Godot, así que va en el filtro de archivos que no son recursos).
- **Nombre y datos del archivo:** «Campeones Galácticos.exe». En Propiedades → Detalles salen el nombre del producto y la descripción («Campeones Galácticos»), la versión del juego (0.6.1.0 al entregarlo, 1.0.0.0 desde el cierre de la Fase 1) y «Remake no oficial para uso personal». Godot 4.7 los escribe en el .exe sin herramientas externas.
- **`exportar_exe.bat`** (en `C:\GC_Remake\`):
  - busca Godot 4.7.2: la variable `GODOT`, las carpetas habituales (Descargas, Escritorio, Documentos, `C:\Godot` y Archivos de programa) o la ruta que le pegues o arrastres;
  - comprueba las plantillas de exportación y explica cómo instalarlas si faltan;
  - exporta a `builds\`, que Git ya ignoraba desde H1;
  - copia `exportar\LEEME.txt` y las licencias: la de Godot (MIT, de `Engine.get_license_text()`) y las de las 6 familias de fuentes (OFL).
  - El .bat solo tiene caracteres ASCII, porque cmd lee mal los acentos de un .bat en UTF-8. Godot exporta con un nombre sin tilde y PowerShell le pone la tilde.
- **Partidas:** no se hace nada con ellas. El .exe usa la misma carpeta de datos que el editor (`%APPDATA%\CampeonesGalacticos\`, D-029). El director aclaró que las partidas guardadas desde el editor eran solo de prueba.
- **Sin firma digital** (lo decidió el director el 2026-12-27): el .exe no se firma (`codesign/enable=false`).
  - En Windows 11, el Control inteligente de aplicaciones bloquea los programas sin firma que Microsoft no conoce, y no admite excepciones por programa. Solo deja pasar los firmados con un certificado de pago de una autoridad reconocida; el servicio barato de Microsoft no lo ofrece a personas de Ecuador. Las plantillas oficiales de Godot 4.7.2 tampoco vienen firmadas.
  - Un certificado propio no evita el bloqueo: solo cambiaría lo que se ve en Propiedades en tu PC. Si Windows bloquea el .exe, la salida es apagar el Control inteligente.
- **Versiones** (amplía D-032): cada entrega intermedia del hito 7 sube el parche (0.6.1, 0.6.2…). La versión del juego (`application/config/version`) y la del .exe van iguales, y una prueba lo comprueba. El cierre de la Fase 1 es la 1.0.0, del 2026-12-29. Una entrega que no cambia el juego (solo documentos o pruebas, como la lista de paridad) no sube la versión.

### D-056 · Icono

- **Origen:** el clip del logo del Omnitrix de los retratos (`OmnitrixLogo2`, en `trainaliensscreen.swf`), en el fotograma del reloj inicial (Watch1, `NewGameData.starting_watch`). Es el escudo negro con la uve roja y el borde gris azulado.
- **Archivos** en `res://assets/icon/`:
  - `campeones_galacticos.ico`: el clip renderizado con JPEXS a escala 32, recortado, centrado en un cuadrado y reducido a 16, 20, 24, 32, 40, 48, 64, 96, 128 y 256 px;
  - `campeones_galacticos.png`: el mismo icono a 256 px.
- **Usos:** el icono del .exe (preset), el de la ventana y la barra de tareas en Windows (`application/config/windows_native_icon`) y el del proyecto en Godot (`application/config/icon`, en lugar del de Godot).
- Los otros 7 relojes tienen su logo en el mismo clip: cambiar de icono es generarlo con otro fotograma.

### D-057 · Pantalla completa

- **Teclas:** la acción `toggle_fullscreen` del InputMap (project.godot) tiene Alt+Enter y F11, como teclas físicas y para todos los dispositivos. Cuentan las combinaciones exactas: Enter solo sigue siendo aceptar, y Ctrl+F11 no hace nada.
- **Quién la lee:** `WindowMode` (`res://core/util/window_mode.gd`), que la escena principal añade como su último hijo. En Godot, `_input` llega primero al último nodo del árbol, así que funciona en cualquier pantalla, también con Ben esperando o con una ventana abierta. Lee una acción y no teclas sueltas (principio 3), así que el menú de opciones podrá cambiarla.
- **Modo:** la pantalla completa de Godot, sin bordes, que deja cambiar de programa con Alt+Tab sin parpadeos. Al volver, la ventana queda como estaba, maximizada o no.
- **No se guarda:** el juego empieza siempre en ventana hasta que el menú de opciones de la Fase 2 la recuerde.
- **Diferencia con el original:** no la tenía dentro del juego; en Flash dependía del navegador.
- **Ampliada por D-060** (2026-12-29): no hace un cambio repetido enseguida, deja cada cambio en el registro y sale a una ventana normal si la ventana pasó sola a pantalla completa.

### D-058 · Grupos de dibujo girados

Encontrado en tu equipo el 2026-12-27: al pelear contra Pyronite, su cartel de ataque dejaba cuñas naranjas a los lados de su cara, una de ellas fuera del escenario.

**El problema.**

- El fuego de la cara de Pyronite (dos clips con un resplandor naranja) está girado 34° y 11°. Un clip con filtros se dibuja como grupo (D-046): Godot dibuja primero su contenido en una imagen aparte y el sombreador del efecto la lee.
- Con `fit_empty`, Godot calcula el rectángulo del grupo en la pantalla (lo que ocupa su contenido más `fit_margin`), lo pasa a las coordenadas del nodo y lo dibuja con la transformación del nodo. Si el nodo está girado, ese rectángulo sale girado y más grande, y sus esquinas se salen de la zona que Godot limpia y de la que genera los mipmaps (el rectángulo de la pantalla más `clear_margin`).
- Los desenfoques y resplandores leen los mipmaps. En esas esquinas quedaban los de dibujos anteriores, opacos, y el resplandor pintaba su color. Por eso las cuñas tenían un borde recto inclinado (la esquina del rectángulo girado) y otro borroso, vertical u horizontal (el borde de la zona preparada).
- Pasa en cualquier grupo girado o sesgado. En el arte convertido hay unos 100 casos: las caras de los carteles de Pyronite, Conductoid y Transylian, retratos, jefes de torneo, la pantalla de carga y textos del HUD y de las pantallas girados unos pocos grados. Que se vea depende de lo que haya en los mipmaps en ese momento.

**La solución** (`FlashGroup`, `FlashClip`, `FlashText`).

- Un clip o texto de Flash que está girado o sesgado en la pantalla dibuja su propio rectángulo, en sus coordenadas: lo que dibuja ahora su contenido (formas y textos visibles) más el margen del efecto, pasado a sus unidades. Sin `fit_empty`, Godot usa ese rectángulo y prepara la zona que ocupa en la pantalla, más `clear_margin`, así que todo lo que se dibuja lee datos del propio grupo.
- Antes de cada fotograma (`RenderingServer.frame_pre_draw`, cuando ya han avanzado todos los clips), `FlashGroup.update_group_geometry()` revisa los grupos activos: si uno empieza o deja de estar girado cambia de modo, y los girados ajustan su rectángulo a su contenido. Godot borra lo que dibuja un nodo cuando lo vuelve a dibujar (al mostrarlo otra vez): el `_draw` de `FlashClip` y `FlashText` repone el rectángulo.
- Los grupos rectos, que son la mayoría, siguen con el rectángulo de Godot, como antes. Otros grupos (la imagen desenfocada de detrás de las ventanas) también.

**Comprobado** en tu equipo el 2026-12-28, en el lanzador de peleas y en el juego.

**Control.** `test_flash_rotated_groups.gd` comprueba los cálculos, el cambio de modo y que los dos clips del fuego de la cara de Pyronite dibujan su rectángulo. `test_flash_group_render.gd` dibuja un resplandor girado delante de un fondo desenfocado y mira que no queden cuñas en las esquinas del rectángulo de antes.

**Descartado.** Leer solo la imagen sin mipmaps en los grupos girados: evita las cuñas de los mipmaps, pero las esquinas seguirían leyendo una zona que Godot no prepara para el grupo.

### D-059 · Saltos desde los avisos de los scripts de fotograma

Lo encontraste tú al probar el juego entero: en una pelea rápida, si pulsabas «Participar» muy rápido, la pantalla VS se quedaba quieta. Ni «Participar» ni «Volver» respondían (el botón del sonido sí) y había que cerrar el juego. Si esperabas un momento antes de pulsar, no pasaba.

**El problema.**

- La pantalla VS tapa la pantalla con su animación de entrada (unos 0,9 s, del fotograma Start al FadedIn) mientras se carga la pelea. «Participar» aparece cuando termina la carga. La salida empieza cuando están las dos cosas: la carga terminada y la pantalla ya entrada.
- Si pulsas «Participar» antes de que termine la entrada, la salida empieza al llegar al fotograma FadedIn. Su script avisa del final de la entrada y después se para: `dispatchEvent(OnFadeInOver); stop()`. La salida empezaba dentro de ese aviso (salto a End) y el `stop()` de detrás la paraba en su primer fotograma. Sin salida no empieza la pelea, y al pulsar «Participar» los dos botones ya habían dejado de atender los clics.
- En Flash pasa lo mismo, así que el original (`UIPreloaderTransition.OnFadeInOver`) tiene el mismo fallo. Allí casi nunca se veía porque la carga de las SWF solía tardar más que la animación. Aquí la carga va en segundo plano desde que confirmas el equipo y puede terminar antes.
- Es el único caso: en las demás pantallas, el aviso del final de la entrada solo activa los botones. Su salida empieza con un clic, fuera de los scripts. La cortina de las transiciones no se para en FadedIn.

**La solución** (`FlashClip`, `LevelLoadingTransitionScreen`).

- `FlashClip.call_after_scripts(función)`: si el clip está ejecutando los scripts de un fotograma, guarda la función y la llama cuando terminan; si no, la llama enseguida.
- La pantalla VS empieza su salida con `view.call_after_scripts(fade_out)` cuando «Participar» se pulsó antes de terminar la entrada. Si pulsas con la pantalla ya entrada, todo sigue igual.
- Los scripts de fotograma siguen como en Flash: un salto hecho en el momento desde un aviso lo para el `stop()` de detrás. Así el arte convertido se comporta igual que el original.

**Comprobado** en tu equipo el 2026-12-29.

**Control.** `test_fights.gd` pulsa «Participar» mientras la pantalla VS todavía entra y comprueba que empieza la pelea; sin el arreglo, la pantalla se queda trabada. `test_flash_clip.gd` comprueba los dos saltos: el pedido con `call_after_scripts` sigue adelante y el hecho en el momento se para.

### D-060 · Defensas de la pantalla completa

Lo encontraste tú: tras horas de juego, la pantalla completa no se dejaba quitar. La ventana volvía a su tamaño y casi enseguida otra vez a pantalla completa, hasta que cerraste el juego. Usaste F11, la ventana estaba maximizada antes de pasar a pantalla completa, el equipo no se bloqueó ni se suspendió y tienes otro monitor. Tu prueba de maximizar, pulsar F11 dos veces y después Alt+Enter no lo repitió, y el registro de esas partidas no tenía errores.

**Causas posibles.** No se sabe cuál fue. Las dos más probables:
- un cambio doble: dos cambios seguidos, por ejemplo por una tecla repetida, dejan la ventana como estaba;
- Godot o Windows vuelven a poner la pantalla completa al salir de ella. Otros usuarios de Godot lo cuentan con ventanas maximizadas o del tamaño de la pantalla, y tu ventana estaba maximizada.

**Las defensas** (`WindowMode`).

- Un cambio que llega menos de medio segundo después del anterior no se hace. Queda un aviso en el registro con el tiempo entre los dos.
- Cada cambio de modo queda en el registro con la hora: los que pide el juego (de qué modo a qué modo) y los que no (maximizar con la barra de título, minimizar y volver, o un cambio de Windows). `WindowMode` mira el modo de la ventana en cada fotograma.
- Si la ventana pasa sola a pantalla completa, queda un aviso y el siguiente F11 o Alt+Enter sale a una ventana normal en lugar de maximizada. Minimizar y volver no cuenta como pasar sola.
- **Registro:** `%APPDATA%\CampeonesGalacticos\logs\godot.log`. El de cada partida anterior queda al lado, con la fecha en el nombre: Godot guarda los cinco últimos. Si vuelve a pasar, ese archivo dirá cuál de las dos causas fue.

**Notas en el registro** (amplía D-036). `GameLog.info` deja una nota: va a la salida de Godot y al registro del juego, sin contar como aviso ni salir en amarillo en el depurador. En las pruebas se captura como los avisos, con el nivel `INFO`.

**Comprobado** en tu equipo el 2026-12-29: todo funciona. Como el fallo no se repetía a voluntad, sigue por vigilar (`PARIDAD.md` §7).

**Control.** `test_window_mode.gd` comprueba el cambio repetido, la ventana que pasa sola a pantalla completa (con una ventana de mentira), el cambio siguiente a una ventana normal y que minimizar no cuente. `test_game_log.gd` comprueba que las notas se capturan aparte de los avisos.

### D-061 · Versiones del .exe en el repositorio

Lo pidió el director el 2026-12-29, al cerrar la Fase 1, para tener la 1.0.0 en su repositorio privado de GitHub.

- **Dónde:** `releases/<versión>/`, con «Campeones Galácticos.exe», `LEEME.txt` y `licencias/`, copiados de `builds\` cuando se cierra una versión. La primera es la 1.0.0. `builds\` sigue fuera de Git (D-055): cada exportación lo cambia, y así un .exe de 1,5 GB no aparece como cambio cada vez.
- **Git LFS:** `.gitattributes` manda a LFS los `.exe` de `releases/`. En Git queda un puntero pequeño y el archivo va al almacenamiento de LFS de GitHub, que lo baja al clonar.
- **GitHub Desktop** trae Git LFS, pero el repositorio tiene que tenerlo inicializado antes del commit del .exe. Si no, el .exe entraría en Git tal cual y GitHub rechazaría la subida, porque pasa de 100 MB.
- **Cuotas del plan gratuito** (consultadas el 2026-12-29): 10 GiB de almacenamiento de LFS y 10 GiB de descargas al mes, con un máximo de 2 GB por archivo. El .exe de la 1.0.0 ocupa 1,44 GiB. Cada versión que se suba suma lo suyo, y lo subido a LFS sigue contando aunque se quite del repositorio: solo se libera borrando el repositorio entero o pidiéndolo al soporte de GitHub. Cada descarga del .exe, por ejemplo al clonar en otro equipo, gasta 1,44 GiB de los 10 del mes.
- **Alternativa:** adjuntar el .exe a una release de GitHub, con la etiqueta de su versión. No gasta la cuota de LFS y no tiene límite de descargas, con hasta 2 GiB por archivo. Se eligió LFS porque así lo pidió el director.

### D-062 · Material de base en el repositorio

Lo decidió el director el 2026-12-29, con el commit «Version 1.0 material de base.», que quitó `original/` y `extraccion/` del `.gitignore`. Lo confirmó el mismo día.

- **Qué entra:** `original/`, con las SWF del juego original, sus datos y sus textos (42 archivos, 32 MB), y `extraccion/`, con el código descompilado con JPEXS y las 15 fuentes extraídas del original (7 MB).
- **Qué sigue fuera:** la caché de Godot (`godot/.godot/`), las traducciones que genera Godot y `builds\`.
- **Para qué:** tener en un solo sitio, con su historial, todo lo que hace falta para rehacer el proyecto, también si se pierde el equipo.
- **El repositorio tiene que seguir privado.** Ya no lleva solo el arte convertido: también el juego original, su código y fuentes comerciales (DIN Next, Helvetica, Arial, THURSTON…), que no se pueden repartir. El 2026-12-29 solo tenía acceso el director: sin colaboradores, claves de despliegue, webhooks ni apps, y con GitHub Actions desactivadas.
- **Las fuentes del original siguen fuera del proyecto de Godot** (D-043): están en `extraccion/`, no en `res://`, y el juego usa las libres de D-045.
- **Si algún día se quiere compartir el código,** tiene que ser en un repositorio aparte, sin `original/`, sin `extraccion/` y sin los assets convertidos: aunque se quiten de la carpeta, siguen en el historial de este.

### D-063 · El .exe, también para los amigos del director

Lo autorizó el director el 2026-12-29, después de añadir al README un enlace de MediaFire con el .exe de la 1.0.0.

- **Qué cambia:** D-055 decía que el .exe era solo para uso personal y no se publicaba. Sigue sin publicarse, pero el director puede pasárselo a sus amigos con ese enlace.
- **Qué no cambia:** el repositorio sigue privado (D-062) y sus amigos no necesitan acceso a él: basta con pasarles el enlace. El .exe lleva el arte, los sonidos y los textos del original, que son de terceros.
- **Límite del enlace:** que el repositorio sea privado no protege el archivo de MediaFire. Quien reciba el enlace puede descargarlo y reenviarlo, así que no se pone en redes, foros ni páginas públicas. Si se difunde más de la cuenta, se borra el archivo en MediaFire y se quita el enlace del README.

### D-064 · Port nativo y remake, por separado

Lo decidió el director el 2027-01-01.

| Línea | Qué es | Versiones |
|---|---|---|
| Port nativo | El juego original en Godot, sin contenido nuevo. Es la carpeta `C:\GC_Remake` y su repositorio | 1.0.0 Windows · 1.1.0 Linux y Mac · 1.2.0 Android |
| Remake | Copia del port con novedades. Lo primero, el sistema de actualizaciones | Desde la 2.0.0 |

- **Orden de las fases:** el port a Android (Fase 5 del plan original) se hace ahora, antes que las fases 2, 3 y 4, que pasan al remake. Los controles táctiles que se hagan para el port sirven después para el remake.
- **Partidas:** el remake usará otra carpeta de datos, para que los dos puedan estar en el mismo equipo sin pisarse la partida.
- **Arreglos:** un fallo del juego original que aparezca después de la copia hay que arreglarlo en los dos.

### D-065 · Port a Linux y Mac

**Presets** (`export_presets.cfg`), con los mismos filtros que el de Windows:
- **Linux:** x86_64, con los datos dentro del ejecutable. Ocupa 1,4 GiB y, comprimido en `.tar.gz`, 355 MB.
- **macOS:** una app universal (Intel y Apple Silicon) en un `.zip` de 387 MB. Pide macOS 13 en Apple Silicon y macOS 11 en Intel, los mínimos de las plantillas de Godot 4.7.2.

**Mac sin Mac:**
- **Firma:** la firma local de Godot (*ad hoc*), que Apple Silicon exige para abrir un programa. Sin la certificación de Apple (*notarization*), que es de pago, macOS avisa la primera vez y hay que autorizarlo en Ajustes del Sistema > Privacidad y seguridad. Lo explica `LEEME-Mac.txt`.
- **Gráficos:** ANGLE, que dibuja con Metal (`gl_compatibility/driver.macos="opengl3_angle"`), en lugar del OpenGL del sistema. El OpenGL de Mac no admite las texturas BPTC, y sin ellas las hojas de los aliens ocuparían cuatro veces más memoria. Si ANGLE no funciona, Godot pasa solo al OpenGL del sistema.
- **Texturas ETC2/ASTC** (`import_etc2_astc`): Godot exige importarlas para exportar a Mac, aunque el paquete solo lleva las BPTC. Cambian los 186 `.import` de las hojas y Godot tiene que prepararlas otra vez, una sola vez; `.godot` pasa de 1,4 a 2,5 GB. Harán falta para Android.
- **Pantalla completa:** Control+Comando+F, el atajo habitual de Mac, se suma a Alt+Enter y F11. Vale en todas las plataformas.

**`exportar_linux_mac.bat`:** aparte de `exportar_exe.bat`, que no cambia. Windows no guarda el permiso de ejecución que necesita Linux, así que el `.tar.gz` lo toma de `exportar\linux.mtree`, que debe tener finales de línea LF.

**Datos del equipo** (`SystemReport`): una línea en el registro al arrancar con la versión, el sistema, los gráficos y las texturas que admite. Desde ahora el registro se escribe al momento (`flush_stdout_on_print`): antes, si el juego se cerraba de golpe, se perdían las últimas notas.

**Carpeta de datos:** `~/.local/share/CampeonesGalacticos/` en Linux y `~/Library/Application Support/CampeonesGalacticos/` en Mac. Las partidas tienen el mismo formato que en Windows.

**Comprobado:** la versión de Linux, descomprimida del `.tar.gz` y jugada en un Linux sin tarjeta gráfica ni sonido. Falta probar el sonido y la pantalla completa. De la de Mac solo se comprobó el paquete: los dos procesadores, la firma, los datos y las texturas.
