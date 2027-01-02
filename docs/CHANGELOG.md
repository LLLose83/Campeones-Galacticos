# CHANGELOG

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/). Las fechas son AAAA-MM-DD. Cada hito de la Fase 1 sube la versión menor del juego (D-032).

## [1.1.0] - 2027-01-01 · Port nativo para Linux y Mac

El mismo juego de la 1.0.0 en dos sistemas más. Desde esta versión, las 1.x son el port nativo y el remake irá aparte (D-064). Plan en `PLAN-PORTS.md`.

**Estado:** Linux, pendiente de que lo pruebes en tu máquina virtual. Mac, **sin comprobar**: todavía no se ha abierto en una Mac de verdad.

### Añadido
- Port a Linux de 64 bits y port a Mac, un solo archivo para Intel y Apple Silicon (D-065).
- `exportar_linux_mac.bat`: los exporta desde Windows y los deja en `builds\`, con `LEEME-Linux.txt`, `LEEME-Mac.txt` y las licencias.
- Control+Comando+F para la pantalla completa, el atajo habitual de Mac.
- El juego anota al arrancar una línea «Equipo» en el registro: versión, sistema, gráficos y texturas que admite (`SystemReport`).
- Pruebas nuevas (5): los presets de Linux y de Mac (2) y la línea del equipo (3). La del atajo amplía las que ya había.

### Cambiado
- Versión 1.1.0, también en el preset de Windows. En Windows el juego es el mismo.
- El registro del juego se escribe al momento, así no se pierde nada si el juego se cierra de golpe.
- El proyecto importa también las texturas ETC2/ASTC, que Godot exige para exportar a Mac. La primera vez que abras o exportes el proyecto, Godot prepara otra vez las hojas de dibujos: puede tardar 20 minutos o más.

### Comprobado antes de entregar
- Pasan las 554 pruebas con el renderizador (549 + 5 nuevas), en Linux.
- El juego de Linux exportado, sacado del `.tar.gz`: conserva el permiso de ejecución, arranca, partida nueva, tutorial hasta la primera pelea, menús de la pelea, cerrar y «Continuar». Sin errores del juego en el registro. Allí no había tarjeta de sonido, así que el sonido queda por probar.
- El paquete de Mac: lleva los dos procesadores, la firma local, los datos completos y nada de `tools/` ni `tests/`.
- La exportación de Windows sigue funcionando. `exportar_linux_mac.bat` no se pudo ejecutar aquí, porque hace falta Windows.

## [Sin publicar] · README y la 1.0.0 en el repositorio

Entregado el 2026-12-29. No cambia el juego, así que sigue la versión 1.0.0.

### Añadido
- `README.md`: qué es el juego y qué tiene, sus controles (los del original y los que añade el remake: teclado, mando y pantalla completa), cómo jugar y cómo trabajar en el proyecto.
- `releases/1.0.0/`: el .exe de la 1.0.0, con Git LFS, y su LEEME y sus licencias (D-061).
- `.gitattributes`: los .exe de `releases/` van con Git LFS.
- Enlace de MediaFire en el `README.md` con el .exe de la 1.0.0, para que el director se lo pase a sus amigos (D-063).

### Cambiado
- `original/` y `extraccion/` se versionan en el repositorio privado, como copia del material de base (D-062). Los subiste tú con el commit «Version 1.0 material de base.»; el comentario del `.gitignore` ahora lo explica.

### Seguridad
- Repositorio de GitHub: privado, sin colaboradores, claves de despliegue, webhooks ni apps. Desde el 2026-12-29, GitHub Actions están desactivadas y se revocó la autorización de «Copilot SWE Agent», que no se usaba.

### Decisiones
- D-061 (versiones del .exe en el repositorio), nueva. Amplía D-055.
- D-062 (material de base en el repositorio), nueva. Sustituye en parte a D-031.
- D-063 (el .exe, también para los amigos del director), nueva. Cambia en parte a D-055.

## [1.0.0] - 2026-12-29 · Fase 1 cerrada: paridad con el original

Cierre de la Fase 1, aprobado por el director el 2026-12-29. Es el juego original completo en Godot, en un .exe de Windows que funciona sin navegador ni Flash Player. Con la 0.6.4 comprobada y tu revisión a ojo hecha, no queda nada pendiente de la lista de paridad (`PARIDAD.md`).

Lo que tiene la 1.0.0:
- el contenido del original: los 11 aliens jugables, los 24 objetos, los 8 torneos, los 3 escenarios, los 8 relojes, y sus sonidos y su música;
- todas sus pantallas: carga, menú, mapa y sus ventanas (tienda, entrenamiento, reloj y cartas), pelea rápida, torneos con su cuadro, pantalla VS, pelea, victoria, derrota, tutorial y logros;
- las reglas, las fórmulas y los tiempos del original, comprobados contra su código y contra el vídeo de pruebas (`PARIDAD.md` §1, §3 y §4);
- guardado automático, teclado y mando, pantalla completa con Alt+Enter o F11, y el icono del Omnitrix;
- las diferencias con el original, todas aprobadas, en `PARIDAD.md` §6. Por ejemplo, «Código» llega en la Fase 3.

### Cambiado
- Versión 1.0.0 en el juego y en el .exe (D-055).
- `PARIDAD.md`: tu revisión de las pantallas (sección 2) y de los sonidos (sección 5), sin diferencias, y la pantalla VS de la 0.6.4, comprobada. Sigue por vigilar la pantalla completa (D-060).
- `PLAN-FASE-1.md`: hito 7 y Fase 1 cerrados.
- `DECISIONES.md`: D-059 y D-060, comprobadas en tu equipo.

### Comprobado antes de entregar
- Respecto a la 0.6.4, que comprobaste en tu equipo el 2026-12-29, solo cambia la versión. Las pruebas son las mismas: deberían pasar 549 con el renderizador y 541 sin él, y cargar 256 scripts.

## [0.6.4] - 2026-12-29 · Fase 1, hito 7, parte 3: la pantalla VS y la pantalla completa

Comprobado en tu equipo el 2026-12-29: los dos arreglos funcionan.

Lo que viste en tu equipo al probar el juego entero, que en lo demás juega igual que el original:
- en una pelea rápida, si pulsabas «Participar» muy rápido, la pantalla VS se quedaba quieta: ni «Participar» ni «Volver» respondían (el botón del sonido sí) y había que cerrar el juego;
- tras horas de juego, la pantalla completa no se dejaba quitar: la ventana volvía casi enseguida a pantalla completa, hasta que cerraste el juego.

### Corregido
- La pantalla VS ya no se traba si pulsas «Participar» mientras entra (D-059, `LevelLoadingTransitionScreen`):
  - aquí la pelea puede terminar de cargarse antes que la animación de entrada (unos 0,9 s). Si pulsabas «Participar» en ese rato, la salida empezaba al final de la entrada, dentro del script de su fotograma FadedIn, que avisa y después se para. Ese «stop» paraba la salida recién empezada, y los botones ya habían dejado de atender los clics;
  - el original tiene el mismo fallo, pero allí la carga solía tardar más que la animación, así que casi nunca se veía;
  - ahora la salida empieza justo cuando termina ese script (`FlashClip.call_after_scripts`). Si pulsas con la pantalla ya entrada, todo sigue igual.

### Añadido
- Defensas para la pantalla completa (D-060, `WindowMode`). No se sabe la causa, porque tu prueba no lo repitió, así que el juego se protege de las dos más probables y deja rastro:
  - un cambio que llega menos de medio segundo después del anterior no se hace, por si eran dos cambios seguidos;
  - si la ventana pasa sola a pantalla completa (Godot o Windows a veces lo hacen al salir de una ventana maximizada), el siguiente F11 o Alt+Enter sale a una ventana normal en lugar de maximizada;
  - cada cambio de modo queda en el registro del juego con la hora, también los que no pide el juego. Los cambios repetidos y los que pasan solos quedan como avisos.
- Notas en el registro del juego (`GameLog.info`, amplía D-036): van a `%APPDATA%\CampeonesGalacticos\logs\godot.log` sin contar como avisos.
- Pruebas nuevas (7):
  - `test_fights.gd` (1): pulsar «Participar» mientras la pantalla VS todavía entra y que empiece la pelea. Sin el arreglo, la pantalla se queda trabada y la prueba falla;
  - `test_flash_clip.gd` (1): un salto pedido con `call_after_scripts` desde el aviso de un script sigue adelante, y uno hecho en el momento lo para el «stop», como en Flash;
  - `test_window_mode.gd` (4): el cambio repetido enseguida, los cálculos nuevos, la ventana que pasa sola a pantalla completa (queda en el registro y el siguiente cambio sale a una ventana normal) y que minimizar y volver no cuente;
  - `test_game_log.gd` (1): las notas se capturan aparte de los avisos.
- LEEME: dónde está el registro del juego.

### Cambiado
- Versión 0.6.4.

### Comprobado antes de entregar
- Sin Godot: el entorno de trabajo de esta sesión tampoco tenía Godot, así que no pude pasar las pruebas ni jugar. La causa de la pantalla VS sale de tu vídeo y del código: el script de su fotograma FadedIn (el mismo en el original) y el orden en que se ejecuta. Si todo va bien deberían pasar 549 pruebas con el renderizador (542 + 7 nuevas) y 541 sin él, y cargar 256 scripts.

## [0.6.3] - 2026-12-27 · Fase 1, hito 7: arreglo de los resplandores girados

Comprobado en tu equipo el 2026-12-28, en el lanzador de peleas y en el juego: ya no salen las cuñas, y pasaron todas las pruebas.

Lo que viste en tu equipo: al pelear contra Pyronite, su cartel de ataque dejaba cuñas naranjas a los lados de su cara, una de ellas fuera del escenario. El fuego animado de su cabeza sí se veía bien.

### Corregido
- Resplandores y desenfoques de los clips girados (D-058, `FlashGroup`):
  - el fuego de la cara de Pyronite son dos clips con un resplandor naranja, girados 34° y 11°. Un clip con filtros se dibuja como grupo, y Godot dibujaba el rectángulo de ese grupo girado con el clip, así que sus esquinas se salían de la zona que prepara para el grupo;
  - en esas esquinas, el resplandor leía restos opacos de otros dibujos y pintaba su color. Por eso las cuñas tenían un borde recto inclinado y otro borroso;
  - ahora un clip o texto girado o sesgado dibuja su propio rectángulo, el de su contenido más el margen del efecto, y lo ajusta antes de cada fotograma. Los clips rectos siguen igual;
  - podía pasar en cualquier clip girado con resplandor o desenfoque. Por ejemplo, en los carteles de Conductoid y Transylian, en retratos, en los jefes de los torneos, en la pantalla de carga y en textos girados unos pocos grados.

### Añadido
- Prueba nueva `test_flash_rotated_groups.gd` (9): los cálculos del rectángulo y del margen, el cambio de modo cuando un clip se gira o se endereza (también si lo gira un clip padre), un texto girado con resplandor, y los dos clips del fuego de la cara de Pyronite.
- Prueba nueva en `test_flash_group_render.gd` (1, solo con el renderizador): dibuja un resplandor girado 34° delante de un fondo desenfocado y mira que no queden cuñas en las esquinas del rectángulo de antes.

### Cambiado
- Versión 0.6.3.

### Comprobado antes de entregar
- Sin Godot: el entorno de trabajo de esta sesión no tenía Godot, así que no pude pasar las pruebas ni dibujar el cartel. La causa sale de la forma de las cuñas en tu captura, de los giros del fuego en la escena convertida y de cómo arma Godot el rectángulo del grupo (su código fuente). Si todo va bien deberían pasar 542 pruebas con el renderizador (532 + 10 nuevas) y 534 sin él, y cargar 256 scripts.

## [Sin publicar] · Fase 1, hito 7, parte 2: lista de paridad

Entregada el 2026-11-26. No cambia el juego, así que sigue la versión 0.6.2 y no hace falta exportar otro .exe. Tu revisión a ojo terminó el 2026-12-29, sin diferencias (ver la 1.0.0).

### Añadido
- `docs/PARIDAD.md`: todo lo que tiene el original (pantallas, números, tiempos y sonidos) con su estado: igual, diferencia aprobada (con su decisión), a revisar a ojo o pendiente. Tiene las casillas de tu revisión pantalla por pantalla.
- Comprobaciones automáticas, sin pendientes:
  - **sonidos:** el remake usa 104 de los 105, cada uno en el port de la clase que lo usa en el original. El que falta (`MusicSilence`) tampoco suena nunca en el original;
  - **textos:** el remake usa 247 de los 251. Los otros 4 no se ven en el original (un texto de biblioteca que ninguna pantalla coloca y dos de la ventana de salir) o son de la pantalla de códigos (Fase 3);
  - **tiempos de la pelea:** las esperas de DISEÑO §6.4 coinciden, y el resto son los clips convertidos con sus fotogramas.
- Prueba nueva `test_all_tournaments.gd` (1): la IA juega los 8 torneos de principio a fin. Comprueba sus peleas (2, 2, 2, 3, 3, 3, 4 y 4), la cuota cobrada una sola vez, la carta, el objeto y el alien de cada uno, y los logros Primer paso y Campeón supremo. Coincide con DISEÑO §10.

### Comprobado antes de entregar
- Pasan las 532 pruebas con el renderizador (531 + 1 nueva) y las 525 sin él. Los 255 scripts cargan sin errores ni avisos.

## [0.6.2] - 2026-11-26 · Fase 1, hito 7: arreglo de los botones

Comprobado en tu equipo el mismo día: los botones se animan como en el original.

Lo que viste en tu equipo, comparando con el original en Flash Player: al pasar el ratón por un botón, el original hace una animación (el botón destella en blanco y su cartel aparece creciendo) y el remake mostraba el cartel de golpe. Pasaba en todos los botones.

### Corregido
- La animación de los botones al pasar el ratón por encima (`FlashRolloutButton`, port de RollOutBtn):
  - el original pide el fotograma 0 del clip «over» cuando el clip «out» está en su último fotograma. Como el «over» está parado en el 1, vuelve a empezar y reproduce su animación;
  - el port ajustaba el 0 a 1 antes de compararlo con el fotograma actual, así que el «over» se quedaba parado en su primer fotograma;
  - pasaba la primera vez que se pasaba por encima de cada botón y después de pulsarlo. Ahora compara como el original.

### Añadido
- Pruebas nuevas (3) en `test_flash_rollout_button.gd`: el primer paso por encima reproduce la animación desde el principio; también después de pulsar el botón; y cada uno de los 78 botones de las pantallas convertidas se anima al pasar por encima. Las tres fallan sin el arreglo.

### Cambiado
- Versión 0.6.2.

### Comprobado antes de entregar
- Capturas de «Pelea rápida» en el mapa: el recinto destella en blanco, el cartel aparece creciendo y el recinto se queda con el naranja más vivo, como el original en tu vídeo.
- Pasan las 531 pruebas con el renderizador (528 + 3 nuevas) y las 524 sin él. Los 254 scripts cargan sin errores ni avisos.

### Por qué no lo vieron las pruebas
- La prueba de los botones miraba qué estado se ve (normal, por encima, pulsado…), no que su animación se reproduzca. Las comparaciones con JPEXS eran de pantallas quietas, en su fotograma «FadedIn». La lista de paridad de la parte 2 incluye las animaciones al pasar el ratón.

## [0.6.1] - 2026-11-25 · Fase 1, hito 7, parte 1: el .exe

El hito 7 se entrega en tres partes (PLAN-FASE-1, plan aprobado el 2026-11-25): el .exe, la lista de paridad, y las correcciones con la versión 1.0.0. Cada entrega intermedia sube el parche de la versión (D-055).

1. El .exe. Entregada el 2026-11-25 y comprobada en tu equipo el 2026-11-26: el .exe funciona y muestra su icono, su nombre y su versión en Propiedades. En la misma prueba viste que los botones no se animaban al pasar el ratón: arreglado en la 0.6.2.

### Añadido
- Exportación a Windows (D-055): preset «Windows Desktop» en `export_presets.cfg`. Da «Campeones Galácticos.exe», de 64 bits, en versión final (sin las teclas de prueba R y 1–6) y con los datos dentro. Deja fuera `tools/`, `tests/` y GUT. Lleva nombre, versión y descripción en sus propiedades.
- `exportar_exe.bat` en `C:\GC_Remake`: busca Godot 4.7.2 y sus plantillas de exportación, exporta a `builds\` y añade el LEEME y las licencias. Carpeta nueva `exportar\` con el LEEME del juego y la licencia de Godot.
- Icono (D-056): el logo del Omnitrix del reloj inicial, del arte original, en el .exe, la ventana y la barra de tareas (`res://assets/icon/`).
- Pantalla completa con Alt+Enter o F11 (D-057): `WindowMode` (`res://core/util/`) y la acción `toggle_fullscreen` del InputMap.
- Pruebas nuevas (8):
  - `test_window_mode.gd` (4): la acción y sus teclas, solo las teclas exactas, el modo siguiente y que recibe las teclas antes que los demás nodos;
  - `test_export.gd` (3): el preset, los iconos y que el juego no use nada de `tools/`, `tests/` ni GUT;
  - `test_audio_manager.gd` (1): al cerrar el juego se sueltan los sonidos.

### Cambiado
- Versión 0.6.1.
- Icono del proyecto: el del Omnitrix en lugar del de Godot.
- `test_resource_batch.gd`: las pruebas que necesitan peticiones pendientes esperan a que los escenarios salgan de la caché de recursos. Falló una vez con todas las pruebas seguidas: otra prueba los había dejado un momento en memoria y la carga terminaba al instante.

### Corregido
- Al cerrar el juego con música sonando, el depurador avisaba de 2 instancias y 1 recurso sin liberar. Ahora `AudioManager` para y suelta los sonidos al cerrar. Visto al probar el juego exportado; desde el editor pasaba lo mismo.

### Comprobado antes de entregar
- Paquete de datos exportado con el preset (aquí no hay plantillas de Windows, así que solo los datos) y ejecutado como juego exportado:
  - no lleva `tools/`, `tests/` ni GUT;
  - el catálogo carga sin errores: 26 aliens, 24 objetos, 24 efectos, 8 torneos, 3 escenarios, 6 logros y 8 relojes;
  - los textos se traducen;
  - cargan todas las pantallas, el tutorial, la pelea, los fondos, las vistas de los aliens, los 95 efectos de sonido, las 10 músicas y las 12 fuentes, y existen los 4 059 recursos del paquete;
  - el juego corre 2 400 fotogramas sin errores ni avisos.
- Los datos ocupan 1,4 GB (las animaciones de los aliens, 1,1 GB), así que el .exe pesará eso. Godot admite los datos dentro del .exe hasta unos 3,9 GB.
- Pasan las 528 pruebas con el renderizador (520 + 8 nuevas) y las 521 sin él (más 2 archivos que solo se ejecutan con el renderizador). Los 254 scripts cargan sin errores ni avisos.

### Decisiones
- D-055 (exportación a Windows), D-056 (icono) y D-057 (pantalla completa), nuevas, aprobadas con el plan del hito 7.

## [0.6.0] - 2026-11-25 · Fase 1, hito 6: pantallas y progreso

Se entregó en cuatro partes (PLAN-FASE-1, plan aprobado el 2026-11-15); la cuarta sube la versión a 0.6.0.

1. Entrada y mapa. Entregada el 2026-11-20 y comprobada en tu equipo el mismo día: pasan las 425 pruebas, y «Continuar» y el aviso de partida nueva funcionan. La tecla de premios de prueba pasó de F9 a R (abajo), comprobado en tu equipo el mismo día.
2. Ventanas del mapa. Entregada el 2026-11-20 y probada en tu equipo el mismo día: pasan las 451 pruebas, y comprar y entrenar funcionan. La tecla de premios de prueba dejaba de responder después de abrir una ventana del mapa; arreglada el mismo día (abajo) y comprobada en tu equipo antes de empezar la parte 3.
3. Peleas. Entregada el 2026-11-21 y comprobada en tu equipo el 2026-11-24: todo correcto.
4. Tutorial, logros y cierre. Entregada el 2026-11-25 y comprobada en tu equipo el mismo día: pasan las pruebas y el juego va bien.

### Cuarta entrega · Tutorial, logros y cierre

#### Añadido
- Tutorial (DISEÑO §3.1, D-051): una partida nueva empieza con Ben en el mapa, como en el original, y sus 6 secciones.
  - Bienvenida y reloj: Ben saluda y pide elegir el Omnitrix; el reloj y el nivel del mapa aparecen al elegirlo.
  - Primer alien: Ben lo presenta y se elige entre Insectoid, Nosedeenian y Splixson (abajo).
  - Pelea rápida: la flecha señala la pelea rápida; se juega con un solo alien, sin cerrar, volver ni salir, y perder obliga a reintentar.
  - Entrenamiento: las flechas señalan los botones de entrenar; tras entrenar, la pantalla se cierra sola.
  - Torneo: solo el Torneo 1, sin abandonar el cuadro. Perderlo también termina la sección, como en el original.
  - Felicitaciones: dos mensajes de Ben; el mapa entrega los premios pendientes y queda entero.
  - Ben con sus sonidos (entra, sale, cambia el texto, aparece una flecha) y su voz en cada introducción, la de los datos (Tutorial*BenVoice).
  - Solo responde lo que pide cada paso. Mientras Ben espera a que aceptes, nada de debajo responde al ratón y el teclado y el mando van a su botón.
  - Se guarda al empezar cada sección; al continuar la partida, vuelve al principio de la sección guardada.
- Elección del primer alien: los tres aliens con su retrato animado y el logo de tu reloj, su nombre y sus stats a nivel 1. La confirmación «TU SELECCION ES» te lo da y se guarda la partida. Como en el original, no se puede volver atrás.
- Logros locales (D-054): las 6 insignias del original con sus condiciones, guardadas en la partida. Al conseguir uno, un aviso con arte provisional baja por arriba con su nombre y su descripción, sin parar el juego. Teclas de prueba del 1 al 6 (solo en compilaciones de depuración): muestran el aviso de cada logro sin darlo.
- Teclado y mando en el tutorial y en las pantallas del primer alien.
- Lógica: `TutorialProgress` (las secciones y los pasos del tutorial) y `Badges` (los logros). `EventBus.badge_earned`.
- `FlashClip.has_instance_name` (los pasos «empty» del tutorial se llaman «empty», «empty_2»…), `FlashText.fit_on_one_line` y `ScreenFactory.overlay` (el tutorial se queda con el teclado mientras Ben espera).
- Herramienta de importación: 3 SWF más en `ScreenSources` (tutorial, firstalienscreen y firstalienconfirmation) y 2 papeles nuevos de arte por contenido (`ArtRoles`).
- Arte convertido de esas pantallas en `res://assets/sprites/ui/screens/` (102 archivos: tutorial, firstalienscreen y firstalienconfirmation), con sus piezas enlazadas en los 26 aliens.
- Texto nuevo del remake: `BadgeNoticeTitle` («¡LOGRO CONSEGUIDO!»).
- Pruebas nuevas (38):
  - `test_tutorial.gd` (10): cada sección con sus pantallas, sus botones y su guardado, perder en el tutorial, el teclado con Ben, las voces, continuar a mitad y un tutorial terminado que no vuelve;
  - `test_walkthrough.gd` (1): el recorrido del vídeo de pruebas, desde una partida nueva hasta ganar el Torneo 2, con sus números (abajo);
  - `test_badges.gd` (11): las condiciones de los 6 logros, una sola vez, guardados y anunciados;
  - `test_tutorial_progress.gd` (7): secciones, pasos y lo que se apunta en el perfil;
  - `test_badge_notice.gd` (4): el aviso, uno detrás de otro, que todos los logros caben en él, su capa y las teclas de prueba;
  - `test_game_state.gd` (1), `test_screens.gd` (1) y `test_screen_sources.gd` (2): partida nueva con y sin tutorial, y SWF y arte de la parte 4;
  - `test_battle_alien_actor.gd` (1): una espera que ya no existe no se llama al acabar la animación.

#### Cambiado
- Versión 0.6.0.
- Partida nueva: con el tutorial, como en el original (tutorial_active activo en los datos). Una partida empezada sin él no lo recibe al continuarla.
- Mapa: mientras una flecha del tutorial señala un botón, las cartas y el reloj no responden; en el original los tapaba la capa transparente del paso, con un hueco solo sobre ese botón.
- Las ayudas de las pruebas de las pantallas están en una base común (`tests/unit/ui/flow_test_case.gd`) que usan las pruebas de las peleas, del tutorial y del recorrido.
- Quitada `Progression.team_leader`: era igual que `team_leader_id` (parte 3).
- `test_screens.gd`: el orden de capas incluye las pantallas del primer alien, y la partida nueva empieza con el tutorial. `test_flash_nested_groups.gd`: los retratos del primer alien son casos conocidos de grupo suspendido (D-050).
- `test_fights.gd`: la pelea de verdad (a velocidad x20) espera en tiempo real. Las animaciones de Flash avanzan como mucho 4 fotogramas por fotograma del motor, así que con el equipo cargado la pelea dura más tiempo de juego, y aquí falló una vez con todas las pruebas seguidas.

#### Corregido
- «TU SELECCION ES», el título de la confirmación del primer alien, partía el «ES» en otra línea: con la fuente sustituta sale algo más ancho que en el original. Ahora baja su tamaño hasta caber en una línea, como se ve en el original.
- Pelea: si el vigilante daba por terminada una espera (una animación que tarda más de 15 s, por ejemplo con el equipo muy cargado), al acabar la animación salía un error en el depurador y los demás que esperaban ese final no se enteraban. Ahora no se llama a una espera que ya no existe (D-049). Encontrado al capturar el tutorial con el dibujo por software, que es muy lento.

#### Comprobado antes de entregar
- El recorrido automático da los números del vídeo de pruebas: pelea rápida del tutorial, 6 de XP y 8 de oro; Torneo 1, 58 de XP y 136 de oro, y nivel 3 con 64 de XP («LVL 3 · 1/90»); Torneo 2 sin más peleas rápidas, 223 de XP y 345 de oro, con la cuota cobrada una vez. Con 5 semillas distintas sale lo mismo: los rivales al azar de esas peleas dan los mismos premios.
- Recorrido del tutorial entero con capturas, comparado con JPEXS: Ben y sus textos en cada paso, las flechas, la elección y la confirmación del primer alien y el aviso de logro.
- Pasan las 520 pruebas con el renderizador (482 + 38 nuevas) y las 513 sin él (más 2 archivos que solo se ejecutan con el renderizador). Los 251 scripts cargan sin errores ni avisos.

#### Decisiones
- D-054 tiene ahora su detalle. Ampliadas D-051 (tutorial y primer alien, y sus diferencias), D-052 (guardado del tutorial), D-050 (retratos del primer alien) y D-049 (el vigilante de la pelea).

### Tercera entrega · Peleas

#### Añadido
- Selección de equipo (D-051): tus aliens en los 26 huecos del original y, abajo, los huecos del equipo con la ficha del alien que miras, animado y con el logo de su reloj. Al pulsar un alien entra en el hueco marcado; la cruz lo quita y los de detrás se adelantan. «Participar» se activa con el mínimo de aliens.
- Pelea rápida desde el mapa: de 1 a 4 aliens contra un equipo del mismo tamaño, con la pelea del hito 5.
- Pantalla VS: tu primer alien frente al rival (en un torneo, su líder), los demás en pequeño, el nombre del torneo o «PELEA RÁPIDA» y el número de pelea. Mientras se ve, se cargan en segundo plano el escenario, el HUD y las animaciones de los aliens con su barra de carga; al terminar aparece «Participar». «Volver» cancela y vuelve al mapa.
- HUD de la pelea: los botones de salir y de sonido encima de la pelea. «Salir» la pausa (se queda quieta) y abre la ventana «¿Estás seguro de que quieres dejar la pelea?»: «No» sigue la pelea; «Sí» vuelve al mapa sin premios.
- Victoria: «GANASTE LA PELEA» con la ficha de cada alien del equipo, la XP que ganó y, si sube de nivel, sus barras llenándose y el aviso de mejora. «Continuar» lleva al mapa o, en un torneo, al cuadro.
- Derrota: «HAS PERDIDO» con la pelea detrás en blanco y negro. En pelea rápida, «Reintentar» (los mismos rivales, escenario y reloj, con otra semilla) o «Ir al mapa»; en un torneo, solo volver al mapa.
- Selección de torneo: los 8 torneos con sus flechas, su nombre, su fondo, su jefe, si ya lo ganaste, sus requisitos (nivel, alien y cuota) y sus premios (oro, objeto y alien). «Aceptar» se activa con el nivel y el alien; si falta oro para la cuota, sale «Necesitas más oro». Al aceptar se elige el equipo para ese torneo, con su mínimo, su máximo y el alien que pide fijo en el primer hueco.
- Cuadro del torneo de 2, 3 o 4 rondas (D-053): las rondas jugadas con quién siguió y quién cayó, la ronda actual con tu equipo marcado y, al ganar la final, el campeón. «Jugar» lleva a la pelea siguiente; «Mapa» abandona el torneo.
- Peleas seguidas del torneo, con la música de torneo y la de la final. La cuota se cobra una sola vez, al empezar la primera pelea (D-023). Al ganar el torneo, su oro, su XP, su carta, su objeto y su alien quedan pendientes y el mapa los entrega uno a uno.
- Guardado automático (D-052) al terminar una pelea, al cobrar la cuota, al sumar los premios del torneo y al volver al mapa, también si se abandona.
- Teclado y mando en las pantallas nuevas, empezando en lo principal de cada una (D-051).
- Lógica: `BattleGame` (la pelea rápida o el torneo en curso, su música y sus recompensas), `TournamentBracket` (el cuadro, D-053) y `Progression.team_leader_id`.
- `ResourceBatch`: carga en segundo plano un grupo de recursos y dice cuánto lleva.
- `BattleScreen.prepare` y `begin`: la pelea se prepara tapada por la pantalla VS y empieza al destaparla.
- `ScreenModifier`: blanco y negro con el contraste del original, para la derrota. `ScreenWidget`: barras con duración propia.
- `FlashClip.get_children_by_name` (los clips que el conversor separa porque cambian de máscara) y `FlashClip.skip_missed_ticks` (al reanudar la pelea, sus animaciones no recuperan de golpe lo que pasó en pausa).
- Herramienta de importación: 7 SWF más en `ScreenSources` (teamselectionscreen, hud, exit, battlewonscreen, battlelostscreen, tournamentselection y tournamentfixture), la pantalla VS en transitions, y 12 papeles nuevos de arte por contenido (`ArtRoles`).
- Arte convertido de esas pantallas en `res://assets/sprites/ui/screens/` (391 archivos), y sus piezas enlazadas en 66 archivos de datos: 26 aliens, 24 objetos, 8 relojes y 8 torneos.
- Pruebas nuevas (30):
  - `test_fights.gd` (12): selección de equipo (huecos, cruz, cambio, límites y alien fijo del torneo), pantalla VS y su carga, victoria con premios y guardado, derrota con reintentar, salir (pausa, «No» y «Sí»), «Volver» en la pantalla VS, requisitos y oro de la selección de torneo, un torneo entero hasta el campeón con la cuota una vez, el cuadro tras cada ronda, perder en un torneo y una pelea entera jugada por la IA;
  - `test_tournament_bracket.gd` (10): rondas, rivales de cada pelea, quién pasa, líderes y relojes de relleno, misma semilla, reintentar, música, cuota y premios una vez, recompensas y líder del equipo;
  - `test_resource_batch.gd` (5): carga, rutas que faltan y peticiones canceladas o soltadas que se recogen;
  - `test_screen_sources.gd` (2): SWF de la parte 3 y arte enlazado en los datos;
  - `test_flash_clip.gd` (1): lo enmascarado sigue el color de sus clips.

#### Cambiado
- Mapa: «Pelea rápida» y «Torneos» abren sus pantallas.
- Transiciones: convertidas otra vez con la pantalla VS (la escena de la cortina y su hoja cambian, sin diferencia a la vista).
- `FlashOmnitrixLogo`: sin reloj encima, el logo se queda en Watch1, como en el original.
- `test_screens.gd`: el orden de capas incluye las pantallas nuevas. `test_flash_nested_groups.gd`: los retratos de las peleas, los jefes de los torneos y los rayos de la pantalla VS son casos conocidos de grupo suspendido (D-050).

#### Corregido
- Lo que recorta una máscara no seguía el color de los clips de encima: se quedaba con el que tenían al crearse. Las caras pequeñas de la pantalla VS que llevan máscara no se veían. Afectaba a todo el arte convertido (D-051).
- Una carga cancelada dejaba peticiones vivas en Godot hasta salir del juego, que entonces avisaba de objetos perdidos.

#### Comprobado antes de entregar
- Recorrido completo con capturas: elegir equipo, pantalla VS, pelea, salir con «No», victoria y premios en el mapa; derrota y reintentar; salir con «Sí»; los torneos 1, 2, 3 y 8 en la selección; el Torneo 2 entero (cuadro, dos peleas, campeón y premios en el mapa).
- Recorridos con la IA jugando por ti: una pelea rápida ganada (XP repartida y premios en el mapa) y el Torneo 2 ganado con peleas de verdad: la cuota de 50 se cobró una vez, la final sonó con su música y llegaron al mapa el oro, la XP, la carta 2 y el objeto.
- Comparado con JPEXS: las 8 pantallas nuevas en su fotograma «FadedIn», los 8 jefes de los torneos y los rayos de la pantalla VS.
- Pasan las 482 pruebas con el renderizador (452 + 30 nuevas). En modo headless pasan 475 y se saltan los 2 archivos que necesitan el renderizador.
- Los 239 scripts del proyecto cargan sin errores ni avisos.

#### Decisiones
- Ampliadas D-051 (pantallas de las peleas y sus diferencias), D-052 (guardado en las peleas y los torneos) y D-050 (casos nuevos de grupo suspendido). D-053 tiene ahora su detalle.

### Arreglo de la segunda entrega

Lo que viste en tu equipo: al pulsar R en el mapa no llegaban los premios, aunque se podía comprar y entrenar.

#### Corregido
- La tecla R vuelve a dar premios después de cerrar la tienda, el entrenamiento, el reloj o las cartas.
  - Al cerrarse una ventana, el mapa reproduce su animación PopUpOUT y se para al final de ella, no en FadedIn. La tecla solo aceptaba el mapa en FadedIn, así que, después de abrir cualquier ventana, no hacía nada y no avisaba de nada.
  - Ahora vale el mapa en FadedIn o en PopUpOUT, también mientras se recoloca (`MapScreen.is_open`). Solo afectaba a esta tecla de prueba: nada más del juego usa esa comprobación.

#### Añadido
- Prueba nueva en `test_map_windows.gd`: R da premios después de cerrar cada una de las cuatro ventanas, y no con una abierta. Sin el arreglo, falla.

#### Comprobado antes de entregar
- Con la tecla pulsada de verdad (por el viewport): da los 5 premios con el mapa recién abierto, otra vez después de cobrarlos y después de cerrar cada ventana.
- Pasan las 452 pruebas con el renderizador (451 + 1 nueva). En modo headless pasan 445 y se saltan los 2 archivos que necesitan el renderizador.
- Los 225 scripts del proyecto cargan sin errores ni avisos.

### Segunda entrega · Ventanas del mapa

#### Añadido
- Tienda (D-051): la lista de compra de seis en seis con sus flechas, «MIS ITEMS» con lo que tienes y, al pasar por un objeto, su ficha con los stats que cambia. Lo que pide más nivel sale bloqueado con su nivel; un alien que ya tienes, o un objeto con 99 unidades, sale como lleno.
- Confirmación de compra y de entrenamiento: el coste, + y − para elegir cuántas unidades o puntos, y «aceptar» desactivado si no alcanza el oro. Al comprar, el objeto destella en «MIS ITEMS» (el alien, en su opción) y el oro baja en la tienda y en el mapa.
- Aviso «Necesitas más oro», portado como en el original: no llega a salir, porque «aceptar» está desactivado si no alcanza el oro.
- Entrenamiento: tus aliens en los 26 huecos del original y el elegido, animado y con el logo de tu reloj, con su nivel, su XP y sus stats. «Entrenar» sube fuerza, defensa o agilidad hasta el máximo de su nivel, a 25 de oro el punto.
- Selección de reloj: los 8 relojes con su nombre, el tuyo marcado y en la muñeca el que miras. Al aceptar, el mapa muestra el reloj nuevo.
- Cartas de héroe: las de los torneos ganados, con su nombre; las demás, bloqueadas con su número.
- Guardado automático (D-052) al comprar, al entrenar y al aceptar un reloj.
- Teclado y mando en las seis ventanas, empezando en lo principal de cada una (D-051).
- `FlashOmnitrixLogo` (port de OmnitrixAsset): el logo del Omnitrix de los retratos toma el reloj del jugador. La herramienta lo pone en los clips de esa clase.
- `Progression.set_watch`, y `GameConfig.shop_item_info_offset` (ItemInfoOffsetX e ItemInfoOffsetY de config.xml) con su importación.
- `ScreenWidget`: `update_xp_bar`, `update_stat_bar` y `set_area_active`, que usan el mapa y las ventanas.
- Herramienta de importación: 6 SWF más en `ScreenSources` (shopscreen, buyscreen, nogoldscreen, trainaliensscreen, watchselectionscreen y tournamentcardsscreen) y 9 papeles nuevos de arte por contenido (`ArtRoles`).
- Arte convertido de esas 6 SWF en `res://assets/sprites/ui/screens/` (231 archivos), y sus piezas enlazadas en 66 archivos de datos: 26 aliens, 24 objetos, 8 relojes y 8 torneos.
- Pruebas nuevas (25):
  - `test_map_windows.gd` (20): tienda (ofertas, «MIS ITEMS», flechas, compra de objetos y de un alien, cantidades, oro insuficiente, aviso de oro, ficha de los objetos y cerrar), entrenamiento (tus aliens y su ficha, logo del reloj, pasar y elegir, entrenar con guardado, stat al máximo y cerrar), reloj (lista, elegir con guardado y cerrar sin cambiar), cartas, y el foco inicial del teclado en cada ventana;
  - `test_screen_sources.gd` (4): SWF de la parte 2, arte enlazado en los datos, logos de los retratos y reloj del contenedor;
  - `test_profile.gd` (1): solo se cambia a un reloj de los datos.

#### Cambiado
- Mapa: la tienda, «Aliens» (entrenamiento), el reloj y las cartas abren sus ventanas.
- `test_screens.gd`: el orden de capas incluye las ventanas nuevas.
- `test_flash_nested_groups.gd`: los retratos del entrenamiento son casos conocidos de grupo suspendido (D-050).
- `test_content_catalog.gd`: comprueba el desplazamiento de la ficha de la tienda.

#### Comprobado antes de entregar
- Recorrido completo con capturas: comprar 4 Fuerza Tiranopede y a Nosedeenian, entrenar la fuerza de Nosedeenian (+2), cambiar al reloj 5 (el mapa lo muestra), ver las cartas con 2 ganadas y el aviso de oro.
- Comparado con JPEXS: las 6 ventanas en su fotograma «FadedIn», y los retratos de Insectoid, Nosedeenian y Splixson. Por el grupo suspendido solo cambia un poco el tono de algunas sombras.
- Pasan las 451 pruebas con el renderizador (426 + 25 nuevas). En modo headless pasan 444 y se saltan los 2 archivos que necesitan el renderizador.
- Los 225 scripts del proyecto cargan sin errores ni avisos.

#### Decisiones
- Ampliadas D-051 (ventanas del mapa), D-052 (guardado al comprar, al entrenar y al cambiar de reloj) y D-050 (los retratos del entrenamiento, tercer caso de grupo suspendido).

### Arreglo de la primera entrega

Lo que viste en tu equipo (sin mensajes en el depurador): al pulsar F9 en el mapa se paraba la música, y había que pulsarla otra vez para que llegaran los premios.

#### Corregido
- La tecla de premios de prueba pasa de F9 a R.
  - Al ejecutar el juego desde el editor, la barra de juego de Godot (desde la 4.4) usa F9 para pausar el juego y F10 para avanzar un fotograma, aunque el juego tenga el foco.
  - Tu vídeo lo muestra: con la primera pulsación se activa el botón de pausa de esa barra, y el juego se queda quieto, sin música y con la ventana del premio a medio abrir. La segunda pulsación lo reanuda.
  - El juego también recibía la tecla, por eso los premios llegaban bien y sin duplicarse.

#### Añadido
- Prueba nueva en `test_screens.gd`: F9 y F10 no dan premios y R sí.

#### Comprobado antes de entregar
- Pasan las 426 pruebas con el renderizador (425 + 1 nueva). En modo headless pasan 419 y se saltan los 2 archivos que necesitan el renderizador.
- Los 217 scripts del proyecto cargan sin errores ni avisos.

### Primera entrega · Entrada y mapa

#### Añadido
- El juego arranca con su entrada (F5): pantalla de carga con su porcentaje, menú principal con su música, «Nuevo juego», «Continuar», aviso de partida nueva con el fondo desenfocado, transición y mapa (D-051).
- Mapa: nivel y barra de XP, oro, cartas conseguidas de 8, reloj del jugador y botón de sonido. Los premios pendientes se entregan uno a uno, cada uno con su ventana; al aceptarlo vuela hasta su sitio y el mapa se actualiza.
- Guardado automático (D-052): al empezar la partida y al entregar cada premio. «Continuar» solo se activa si hay una partida guardada. «Nuevo juego» con una partida guardada pide confirmación antes de borrarla.
- Pantallas portadas de las clases del original, con los mismos métodos (D-051), en `res://ui/screens/`: `ScreenWidget` (UIWidget), `ScreenFactory` (UIFactory), `GameFlow` (MainApp y GameManager), `PreloaderScreen`, `TransitionScreen`, `SimpleTransitionScreen`, `MainMenuScreen`, `NewGameWarningScreen`, `MapScreen`, `MapRewardScreen` y `ScreenModifier` (desenfoque).
- `TutorialManager` (`res://ui/tutorial/`): de momento, inactivo. El tutorial llega en la parte 4.
- Botones del original: `FlashRolloutButton` (RollOutBtn) y `FlashSoundButton` (SoundButton), que la herramienta pone en los clips de esas clases.
- `FlashClip`: eventos como en Flash (`add_event_listener`, `remove_event_listener` y `dispatch_event`), construcción de los clips con clase (`_flash_init`) y opacidad desde el código (`flash_set_alpha`).
- `FlashButton`: foco por pantallas. Solo los botones de la pantalla de arriba reciben el foco del teclado y del mando.
- `AudioManager`: `stop_sfx`, `is_sfx_playing`, `fade_music`, `is_music_playing` y `play_sfx` sin reiniciar un sonido que ya suena.
- `GameState`: `new_game`, `continue_game` y `save_game`. `AlienRegistry.get_tournament_by_card`.
- Herramienta de importación: paso «Pantallas» (`--steps=…p`, `--screens=swf,swf`) con su lista de SWF (`ScreenSources`). Admite las 22 SWF de pantallas; el arte se convierte y se entrega con la parte que lo usa.
  - Pone en los clips de las clases `RollOutBtn` y `SoundButton` sus botones portados.
  - Lee de sus clases las constantes de evento del original (`new Event(UIWidget.FADE_IN)` → «OnFadeIn»).
  - Deja los clips de idioma (`MovieClipConFramePorIdioma`) en el fotograma «esp».
- Arte convertido de 6 SWF en `res://assets/sprites/ui/screens/` (game, splash, transitions, newgamewarningscreen, map y mapreward; 94 archivos), y sus piezas enlazadas en 51 archivos de datos: 8 relojes (reloj del mapa), 11 aliens (cara en la ventana de premio), 24 objetos (icono en la ventana de premio) y 8 torneos (carta en la ventana de premio).
- Tecla F9, solo en compilaciones de depuración: con el mapa abierto, da premios de ejemplo (XP para subir un nivel, 250 de oro, una carta, un alien y un objeto) para probar el mapa antes de que haya peleas.
- Pruebas nuevas (30):
  - `test_screens.gd`: orden de capas, «Continuar» según haya partida, partida nueva hasta el mapa, aviso de partida nueva (cancelar y aceptar), continuar, premios uno a uno con el mapa y el guardado, y F9 solo con el mapa abierto;
  - `test_game_state.gd`: partida nueva, continuar con y sin partida guardada, y guardar sin partida;
  - `test_flash_rollout_button.gd`: clases de los botones convertidos, estados normal, por encima, pulsado, saliendo y desactivado, y botón de sonido;
  - `test_flash_clip_events.gd`: eventos de los clips, también desde los scripts de fotograma, y opacidad desde el código;
  - `test_screen_sources.gd`: arte y clases de las pantallas, piezas enlazadas en los datos y constantes de evento de los scripts;
  - `test_audio_manager.gd`: apagar la música poco a poco y parar un sonido por su nombre.

#### Cambiado
- `main.gd` muestra el flujo del juego (`res://ui/screens/game_flow.tscn`). La pantalla de arranque del hito 1 sigue en `res://ui/boot/`.
- HUD de combate: los botones ocultos no reciben el foco (usa el foco por pantallas de `FlashButton`).
- `test_flash_nested_groups.gd`: la animación de la pantalla de carga es un caso conocido de grupo suspendido (D-050).

#### Corregido (conversor)
- Un rectángulo de un solo color muy ampliado se dibuja con su rectángulo exacto. El fundido a negro de la transición dejaba ver el fondo en una franja arriba y abajo (D-051).

#### Comprobado antes de entregar
- Recorrido completo con capturas, dos veces. Partida nueva: carga, menú, transición, mapa y los 5 premios de F9 con su vuelo; el mapa termina en nivel 2, con 350 de oro y 1 carta de 8. Continuar: el aviso de partida nueva aparece con el fondo desenfocado y el foco del teclado en «Cancelar»; cancelar vuelve al menú y «Continuar» abre el mapa como se dejó.
- Comparado con JPEXS: el mapa durante su entrada, los efectos de vuelo de los premios (son siluetas de color, como en el original) y la animación de la pantalla de carga, donde la diferencia por el grupo suspendido apenas se nota.
- Pasan las 425 pruebas con el renderizador (395 + 30 nuevas). En modo headless pasan 418 y se saltan los 2 archivos que necesitan el renderizador.
- Los 217 scripts del proyecto cargan sin errores ni avisos, también con el depurador activo.

#### Decisiones
- Detalle de D-051 (pantallas y flujo) y D-052 (guardado automático). Ampliada D-050 (la pantalla de carga, segundo caso de grupo suspendido).

## [0.5.0] - 2026-11-03 · Fase 1, hito 5: combate jugable

Se entregó en tres partes:

1. Conversor de Flash, visor y fondos de combate. Entregada el 2026-11-02 y comprobada en tu equipo: pasan las 341 pruebas y los 3 fondos van a 60 fps.
2. HUD de combate. Entregada el 2026-11-03. En tu equipo pasaron las 371 pruebas y la herramienta de prueba del HUD mostró dos fallos. Comprobada el mismo día tras el arreglo de abajo.
3. Escena de combate y lanzador. Entregada el 2026-11-03. En tu equipo, con tu alien Paralizado, el botón de ataque se veía como un rectángulo blanco. Arreglado el 2026-11-15 (abajo) y comprobado en tu equipo el mismo día: el botón bloqueado se ve bien.

### Arreglo de la tercera entrega

Lo que viste al jugar en el lanzador (Godot 4.7.2): con tu alien Paralizado, el botón de ataque se veía como un rectángulo blanco. El depurador mostraba 4 avisos de GDScript, sin relación con el fallo.

#### Corregido
- Botones de ataque bloqueado (Paralizado) y de defensa bloqueada (Indefenso): se veía un rectángulo blanco en vez del botón en gris.
  - El original pone gris el botón con un filtro de matriz de color sobre el clip de su texto, y el texto ya tiene su bisel y su resplandor. Aquí eran dos grupos de dibujo, uno dentro de otro.
  - Godot 4.7.2 no dibuja un grupo dentro de otro: en el renderizador Compatibilidad, el de dentro lee una imagen blanca.
  - Ahora un clip con solo una matriz de color, si puede tener grupos dentro, la reparte en lo que contiene (formas, textos y grupos de dentro) y no se dibuja como grupo (D-050). Se ve igual que en el original.
  - No poder atacar es lo correcto: Paralizado bloquea el ataque mientras dura, como en el original (DISEÑO §7). Puedes defender, usar un objeto (Amber Ogía lo quita) o cambiar de alien.
- La luz del escenario 2 dejaba rectángulos blancos borrosos un instante cada 6,5 s: dentro de la luz, que está desenfocada, aparecen chispas con su propio resplandor. Ahora, mientras la luz se dibuja como grupo, las chispas se dibujan sin su resplandor y se ven con el de la luz (D-050).
- Las formas y textos con suma de color o con un modo de fusión (multiplicar, trama, superponer…) se veían más oscuros: su sombreador multiplicaba dos veces el color de la imagen. Se nota un poco en las pantallas del escenario 3.
- Los 9 avisos de GDScript del proyecto, los 4 que viste y otros 5 en las herramientas: variables que tapaban nombres de Godot, un operador ternario con tipos distintos, una división entera, un entero usado como enumerado y dos parámetros sin usar. No cambia ningún comportamiento.

#### Añadido
- `FlashGroup`: las transformaciones de color también como matrices de 4 × 5 (para repartir las matrices), y `find_nested_groups()` para las pruebas.
- Pruebas nuevas (10):
  - `test_flash_clip.gd`: matrices de color; clip gris con un grupo dentro (reparte el gris); clip gris sin grupos dentro (sigue siendo grupo); grupo dentro de otro (espera a que acabe el de fuera) y grupo de fuera que empieza después;
  - `test_flash_nested_groups.gd`: recorre las 574 escenas convertidas y comprueba que cada clip con otro grupo dentro está resuelto. Si un arte nuevo trae otro caso, falla;
  - `test_flash_group_render.gd`, con el renderizador: sin rectángulo blanco con un gris o un desenfoque sobre un resplandor; la suma de color no oscurece la forma; los botones de ataque y defensa bloqueados del HUD se ven grises. En modo headless el archivo se salta.

#### Comprobado antes de entregar
- Reproducido aquí con un alien Paralizado: el rectángulo blanco cubría el 90 % del botón. Con el arreglo, el botón se ve gris (capturas con el ataque bloqueado y con ataque y defensa bloqueados).
- Las pruebas de render fallan con el código anterior (rectángulos blancos y el gris al 25 % en vez del 50 %) y pasan con el arreglo.
- Capturas antes y después de los 3 fondos (3 momentos de cada uno) y de 11 estados del HUD. El HUD y el escenario 1 no cambian. En el escenario 2 desaparecen los rectángulos blancos. En el 3, las pantallas se ven un poco más claras.
- Recalcular el color de todo el HUD (663 formas) tarda lo mismo que antes, dentro del ruido de la medida.
- Pasan las 395 pruebas con el renderizador, como en la ventana de pruebas (385 + 10 nuevas). En modo headless pasan 388 y se saltan los 2 archivos que necesitan el renderizador.
- Los 197 scripts del proyecto cargan sin errores ni avisos, también con el depurador activo (así salen los avisos de GDScript).

#### Decisiones
- D-050 (grupos de dibujo anidados), nueva. Ampliada D-046 (color de las formas con suma o modo de fusión).

### Tercera entrega · Escena de combate y lanzador

#### Añadido
- Pantalla de combate `res://ui/battle/battle_screen.tscn` (D-049): el fondo del escenario, los aliens con los marcadores de turno y el HUD, en el encuadre del juego.
  - Crea la pelea y la conecta con el jugador (el HUD) y con la IA.
  - Avisa cuando se ha visto el final. Las pantallas de victoria y derrota llegan en el hito 6.
- `BattlePresenter`: reproduce cada tanda de eventos de la pelea con las secuencias y los tiempos del original (DISEÑO §6.4):
  - entrada de los aliens, marcador de turno y la pausa de 1 s de la IA;
  - cartel de la habilidad, animación de ataque y, en su impacto, golpe o esquiva con su cartel y la barra de PV;
  - defensa, momentos de efectos E1–E4, objetos (también sobre aliens del banquillo, en el menú de aliens), cambios de alien y fin de turno;
  - música de la pelea y, al ganar, la de las pantallas.
- `BattleAlienActor`: los estados de animación de cada alien (entrar, reposo, atacar, golpe, bloqueo, golpe de veneno, esquiva, defensa, caída y salida), con sus sonidos.
- Lanzador de peleas `res://tools/battle_launcher/` (F6):
  - eliges los dos equipos (aliens con arte y nivel), los relojes, el escenario, la música, los objetos de prueba y la semilla;
  - juegas contra la IA en la pantalla de combate y al terminar repites la pelea, juegas otra o vuelves;
  - recuerda la última elección.
- Pruebas nuevas: estados de animación de un alien; una pelea entera de la IA contra la IA en la pantalla de combate; un turno del jugador con el HUD (objeto sobre el alien en combate y sobre uno del banquillo, Omnitrix y ataque).

#### Cambiado
- Versión 0.5.0.
- La herramienta de prueba del HUD remite al lanzador para jugar peleas completas.

#### Decisiones
- D-049 (escena de combate), nueva.

#### Comprobado antes de entregar
- Capturas de una pelea a velocidad real con el renderizador: entrada de los aliens, cartel de defensa del jugador y su pose, panel de stats con la subida de agilidad, marcador de turno de cada jugador, cartel de ataque del rival y golpe bloqueado con su cartel y la barra de PV.
- Peleas de la IA contra la IA en la pantalla de combate, aceleradas x10, con 4 semillas (5 peleas): todas terminan. En la primera, justo después de importar el proyecto, la entrada de los aliens no avisó de su final y el vigilante siguió a los 15 s; no se repitió en las demás ni en las pruebas. Si lo ves, el aviso dice en qué estado estaba cada alien.
- Pasan las 385 pruebas con el renderizador, como en la ventana de pruebas (377 + 8 nuevas). En modo headless pasan 382 y se salta el archivo de las máscaras. Sin errores, avisos ni nodos huérfanos.
- Los 195 scripts del proyecto cargan sin errores.

### Arreglo de la segunda entrega

Los dos fallos que viste en la herramienta de prueba del HUD (Godot 4.7.2, sin errores en el depurador).

#### Corregido
- Los botones de ataque, defensa y objetos desaparecían después de usarlos una vez, aunque seguían funcionando.
  - Al elegir un ataque o una defensa, el HUD deja pendiente desvanecer los botones cuando acabe de salir el menú, como el original.
  - En la herramienta de prueba la pelea vuelve a pedir una acción antes de eso, y el desvanecimiento llegaba con el turno ya abierto.
  - Ahora la petición nueva cancela ese desvanecimiento (`BattleHud.show_actions_buttons`).
- Al acabar de salir un menú se escondía el menú activo en ese momento, no el que salía. Con una petición rápida pasaban dos cosas:
  - si tu alien caía en ese turno, se escondía el menú para elegir el siguiente;
  - si abrías otro menú antes de que saliera el anterior, desaparecía, y elegir una opción daba un error.
  - Ahora se esconde el menú que sale.
- La vida y la energía de los aliens en reserva se veían enteras, fuera de su ficha, después de que la ficha se escondiera una vez.
  - Godot borra el recorte de un nodo cada vez que lo vuelve a dibujar, y las máscaras de rectángulo solo lo ponían al empezar.
  - Ahora lo vuelven a poner cada vez que se dibujan (`FlashShape`), como hace `Control` con `clip_contents`.
  - El arreglo vale para todas las máscaras de rectángulo, también las de los fondos.

#### Añadido
- `AudioManager.stop_all_sfx()`: para todos los efectos de sonido. Las pruebas del HUD lo usan al terminar cada prueba, porque un sonido que sigue sonando al cerrar Godot queda sin liberar y Godot lo avisa.
- Pruebas nuevas:
  - HUD: una petición que llega mientras sale el menú de ataque (los botones se quedan), un reemplazo en ese momento (el menú de aliens se queda) y un menú abierto antes de que salga el anterior;
  - máscaras de rectángulo dibujadas de verdad (`test_flash_shape_mask.gd`): recortan, siguen recortando después de esconder y mostrar su clip, y siguen a su variante. Necesitan el renderizador: la ventana de pruebas las pasa y en modo headless el archivo se salta.

#### Comprobado antes de entregar
- Las pruebas nuevas fallan con el código anterior y pasan con el arreglo.
- En la herramienta de prueba del HUD, con el renderizador: después de atacar, los botones siguen a la vista, y las fichas de los aliens en reserva quedan dentro de su recorte después de varios turnos.
- Pasan las 377 pruebas con el renderizador, como en la ventana de pruebas (371 + 6 nuevas). En modo headless pasan 374 y se salta el archivo de las máscaras.
- Sin errores, avisos ni nodos huérfanos, y los 189 scripts del proyecto cargan sin errores.

#### Decisiones
- Ampliadas D-046 (las máscaras de rectángulo vuelven a poner su recorte al dibujarse) y D-048 (diferencia 4 con el original: menús que salen y peticiones rápidas).

### Segunda entrega · HUD de combate

#### Añadido
- HUD de combate en `res://ui/battle/` (D-048), portado de `BattleHUD` del original:
  - fichas de los dos aliens, barras de PV y MP, y paneles de stats que entran y salen;
  - botones de ataque, defensa y objetos con sus menús, el menú de aliens (para elegir a quién se da un objeto o quién entra tras una derrota) y los botones de cambio con su ficha;
  - iconos de estado (`EffectsHud`), avisos sobre los aliens (`EffectsDisplayer`) y cartel de habilidad (`SkillDisplayer`).
- Los menús se abren con las peticiones de la pelea y solo dejan elegir las opciones válidas. La elección llega a la pelea por el `LocalInputProvider`. Se maneja con ratón, teclado o mando: cancelar cierra el menú abierto.
- Botón provisional «PASAR TURNO» cuando no hay otra acción (D-040).
- El HUD convertido de `battlehud.swf` en `res://assets/sprites/ui/battlehud/`: 164 escenas en 3 hojas.
- Arte del HUD por contenido (D-047): 397 piezas en `art/` (retratos, caras, iconos, efectos y relojes), enlazadas desde los datos de 26 aliens, 24 objetos, 18 efectos y los 8 relojes.
- Relojes como contenido: `WatchData`, con los 8 relojes en `res://data/watches/`.
- `ContentData.art`, `ArtRoles`, `FlashArt` (poner una pieza en su contenedor) y `FlashButton` (botón sobre un `hitArea_mc`).
- Herramienta de prueba del HUD (`res://tools/battle_hud_preview/`, F6): una pelea contra la IA con el HUD, un registro de lo que pasa y botones para ver las animaciones.
- Texto `BattlePassTurn` en `texts_remake.csv`.
- Pruebas nuevas:
  - HUD: menús según la petición, elecciones entregadas, objetivo de objetos, reemplazo, botones de cambio, atrapado, paralizado, pasar turno, iconos de estado, avisos, cartel y barras;
  - `FlashArt`, `FlashButton` y textos con clave;
  - conversor: textos con clave, clase base de un clip y fotograma suelto;
  - formato del bloque de arte, relojes y validación del arte en el catálogo.

#### Cambiado
- Conversor (D-046):
  - máscaras dentro de otras máscaras o de grupos;
  - formas que se transforman y textos estáticos;
  - tamaño y línea base de los textos con la escala de cada fuente sustituta (D-045, `size_scales` en `fonts.tres`);
  - textos que empiezan con un texto del juego;
  - un contenedor vacío en lugar de los clips que eligen arte por contenido.
- `FlashClip` coloca bien a los hijos que aparecen a mitad de un avance de varios fotogramas. Nuevo `get_timeline_children()`.
- El importador de datos crea los relojes y conserva el bloque `art` si se sobrescriben los datos. `GameConfig` lee `StatsDeltaX` y `SwapsDeltaX`.
- `AlienRegistry` carga los relojes (`get_watch`, `get_watches`) y comprueba que existen las piezas de arte de cada contenido.
- La herramienta de assets tiene un paso nuevo, «HUD de combate» (letra `h` en `--steps`), que convierte `battlehud.swf` y enlaza las piezas en los datos.

#### Corregido
- Textos demasiado grandes: Russo One ocupa 1,7 veces lo que THURSTON al mismo tamaño.
- Faltaban la barra «/» de los valores y las sombras hechas con formas que se transforman.
- Contenido que se veía sin su máscara, o máscaras pintadas en blanco, en el renderizador Compatibilidad.
- Recuadros blancos al dejar de dibujar un clip como grupo.

#### Decisiones
- D-048 (HUD de combate), nueva. Ampliados los detalles de D-045 (tamaño y línea base de los textos), D-046 (lo que necesitó el HUD) y D-047.

#### Comprobado antes de entregar
- El HUD convertido contra los renders de JPEXS en 7 fotogramas: error medio de 12,3 niveles de color. Las diferencias son la fase de efectos en bucle que ahora van en piezas y los textos de ejemplo. El menú de ataque solo: 2,8.
- Capturas del HUD en uso: turno, menú de ataque, objetos, elegir objetivo, fichas de cambio, cartel de habilidad, golpe crítico, veneno y subida de fuerza.
- Una pelea entera contra la IA jugada con los botones del HUD, sin avisos ni errores.
- Convertir el HUD dos veces da los mismos archivos.
- Pasan las 371 pruebas sin errores, avisos ni nodos huérfanos (341 + 30 nuevas), y los 188 scripts del proyecto cargan sin errores.

### Primera entrega · Conversor, visor y fondos

#### Añadido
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

#### Cambiado
- El importador de datos conserva `scene_path` de los escenarios si se sobrescriben.

#### Decisiones
- D-046 (conversor y reproductor de líneas de tiempo) y D-047 (arte del HUD en los datos), aprobadas con el plan del hito 5.

#### Comprobado antes de entregar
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
