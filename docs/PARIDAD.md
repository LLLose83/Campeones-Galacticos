# PARIDAD — Fase 1

| | |
|---|---|
| Estado | Cerrada el 2026-12-29 con la versión 1.0.0. Hechas las comprobaciones automáticas y tu revisión a ojo de las pantallas y los sonidos, sin diferencias. Lista del hito 7, parte 2 (2026-11-26), con los arreglos hasta la 0.6.4 |
| Para qué sirve | Repasar todo lo que tiene el original antes de la versión 1.0.0. Lo que quede pendiente se arregla en la parte 3 |
| Referencias | `DISEÑO.md` · `DECISIONES.md` · `PLAN-FASE-1.md` |

**Estados:**
- ✔ **Igual:** comprobado igual que el original (se dice cómo).
- ≈ **Diferencia aprobada:** distinto a propósito, con su decisión.
- ☐ **A revisar a ojo:** lo compruebas tú con el original delante.
- ✘ **Pendiente:** no coincide. Se arregla en la parte 3.

**Cómo revisar:** abre el original en Flash Player (como en tu vídeo de los botones) y el remake a la vez. Recorre la sección 2 pantalla por pantalla y la 5 a oído, y marca lo que coincida. Si algo no coincide, apunta la pantalla y el momento; un vídeo corto ayuda mucho.

## 1. Comprobaciones automáticas

| Qué | Estado | Cómo se comprobó |
|---|---|---|
| Fórmulas (daño, esquiva, crítico, XP, oro, stats y niveles) | ✔ | 50 106 casos contra una reimplementación independiente hecha desde `config.json` (H3) |
| Animaciones de combate de los 11 aliens | ✔ | Los 5 238 fotogramas, píxel a píxel contra JPEXS, con los 8 relojes (H4) |
| Fondos de combate | ✔ | 16 fotogramas de cada fondo contra JPEXS (H5) |
| Pantallas convertidas | ✔ | Cada pantalla en su fotograma «FadedIn» contra JPEXS, al entregar su parte (H6) |
| Números del vídeo de pruebas hasta el Torneo 2 | ✔ | Prueba del recorrido: partida nueva, tutorial, pelea rápida (6 XP y 8 de oro), Torneo 1 (58 XP y 136 de oro, LVL 3 · 1/90) y Torneo 2 (223 XP y 345 de oro) |
| Los 8 torneos | ✔ | Prueba nueva: la IA los juega todos. Peleas, cuota una sola vez, carta, objeto y alien de cada uno, y los logros Primer paso y Campeón supremo (sección 3) |
| Sonidos | ✔ | Los 105 sonidos: el remake usa 104, cada uno en el port de la clase que lo usa en el original. El que falta, `MusicSilence`, tampoco suena nunca en el original (`PlayTransition` lo pide solo si se le pasa `true`, y nadie lo hace) |
| Textos | ✔ | El remake usa 247 de los 251 textos. Los otros 4: `game_title` (un texto de biblioteca que ninguna pantalla coloca, así que no se ve), `input_code` (pantalla de códigos, Fase 3) y `exit_yes` y `exit_no` (tampoco los usa el original) |
| Tiempos de la pelea (DISEÑO §6.4) | ✔ | Sección 4 |
| Animación de los botones al pasar el ratón | ✔ | Desde la 0.6.2, una prueba recorre los 78 botones de las pantallas. Lo encontraste tú comparando con el original |
| Resplandores de los clips girados (cartel de ataque de Pyronite) | ✔ | Arreglado en la 0.6.3 (D-058) y comprobado en tu equipo el 2026-12-28, en el lanzador de peleas y en el juego. Una prueba dibuja un resplandor girado delante de un fondo desenfocado y mira que no deje cuñas, y otra comprueba el fuego de la cara de Pyronite. Lo encontraste tú en una pelea |
| Pulsar «Participar» mientras entra la pantalla VS | ✔ | Arreglado en la 0.6.4 (D-059) y comprobado en tu equipo el 2026-12-29. Una prueba pulsa «Participar» mientras la pantalla todavía entra y mira que empiece la pelea. Lo encontraste tú al darle rápido |

## 2. Pantallas: revisión a ojo

En cada pantalla, compara:
- la **entrada** y la **salida** (animación y sonido);
- **pasar el ratón** por cada botón y cada zona activa;
- los **sonidos** al pulsar;
- los **textos** y los **números**.

Las diferencias aprobadas se ven en la columna de la derecha; no hace falta apuntarlas.

**Revisada** por ti el 2026-12-29: juega igual que el original y todo funciona correctamente.

### Arranque

| Pantalla | A revisar | Diferencias aprobadas |
|---|---|---|
| Carga | ✔ Animación del alien que se transforma y porcentaje | Contorno del alien sin dos fusiones: apenas se nota (D-050) |
| Menú principal | ✔ Entrada, música, «Nuevo juego» y «Continuar» | «Código» desactivado hasta la Fase 3 |
| Aviso de partida nueva | ✔ Fondo desenfocado, «Cancelar» y «Aceptar» | |
| Transiciones | ✔ Fundido entre pantallas | |

### Mapa y sus ventanas

| Pantalla | A revisar | Diferencias aprobadas |
|---|---|---|
| Mapa | ✔ Entrada con su música, nivel, XP, oro, cartas, reloj; zonas al pasar el ratón (tienda, pelea rápida, torneos, aliens, cartas y reloj) | |
| Premios del mapa | ✔ Ventana de cada premio, vuelo hasta su sitio y sonidos | |
| Tienda | ✔ Lista de seis en seis, flechas, «MIS ITEMS», ficha del objeto | |
| Compra | ✔ Coste, + y −, destello del objeto comprado | |
| Entrenamiento | ✔ Huecos de los aliens, retrato animado con el logo de tu reloj, barras y «Entrenar» | Algunas sombras del retrato con otro tono (D-050) |
| Reloj | ✔ Los 8 relojes, el de la muñeca al pasar el ratón | |
| Cartas | ✔ Cartas ganadas y bloqueadas | |
| «Necesitas más oro» | ≈ | No llega a salir, como en el original: «aceptar» se desactiva si no alcanza el oro |

### Peleas

| Pantalla | A revisar | Diferencias aprobadas |
|---|---|---|
| Selección de equipo | ✔ Huecos, cruz, ficha del alien | Los huecos que no caben en la pelea salen apagados (D-051) |
| Pantalla VS | ✔ Caras, rayos, barra de carga, música, «Participar» | Rayos pequeños sin su brillo propio (D-050). Pulsar «Participar» mientras entra ya no la traba (D-059) |
| Pelea | ✔ Fondos 1, 2 y 3, entrada de los aliens, marcador de turno, menús, carteles, números emergentes, barras, iconos de estado, efectos y sonidos | Teclado y mando (D-048); el objeto de emergencia de la IA se ve como un objeto (D-049) |
| Salir de la pelea | ✔ Pausa y ventana «¿Estás seguro…?» | En pausa se para toda la pelea, también las animaciones (D-051) |
| Victoria | ✔ Fichas, XP y subida de nivel | |
| Derrota | ✔ Blanco y negro, «Reintentar» e «Ir al mapa» | «Reintentar» usa otra semilla (D-051) |
| Selección de torneo | ✔ Los 8 torneos con jefe, requisitos y premios | La cuota no se cobra aquí, sino al empezar la primera pelea (D-023) |
| Cuadro | ✔ Rondas, quién sigue, campeón | Los líderes de relleno no repiten ninguno (D-053) |

### Tutorial y logros

| Pantalla | A revisar | Diferencias aprobadas |
|---|---|---|
| Tutorial | ✔ Ben, sus voces, flechas y textos de las 6 secciones | Mientras Ben espera, nada de debajo responde; durante las flechas, las cartas y el reloj tampoco (D-051) |
| Primer alien | ✔ Selección y confirmación «TU SELECCION ES» | |
| Logros | ≈ | El aviso es nuevo, con arte provisional: el original los mandaba a la web de Cartoon Network (D-054) |

## 3. Números

| Qué | Estado | Notas |
|---|---|---|
| Stats de los aliens por nivel, XP para subir y daño | ✔ | Fórmulas, sección 1 |
| Precios de la tienda, entrenamiento a 25 de oro el punto | ✔ | Datos del original (H2) y pruebas de la tienda y el entrenamiento |
| XP y oro de cada pelea | ✔ | Fórmulas y vídeo de pruebas |
| Cuota del torneo | ≈ | Se cobra una sola vez por torneo, no en cada pelea (D-023) |
| Bonificación de oro | ≈ | Usa la suya y no la de XP (D-013); no se nota, porque sus objetos no se pueden conseguir |
| Daño mínimo de 1 | ✔ | Como el original (D-014) |

**Los 8 torneos** (prueba nueva, contra DISEÑO §10):

| Torneo | Peleas | Cuota | Premios además del oro y la XP |
|---|---:|---:|---|
| 1 · Peptos XI | 2 | 0 | Carta 1 y Gourmand |
| 2 · Aracna | 2 | 50 | Carta 2 y Heal_2 |
| 3 · Transyl | 2 | 0 | Carta 3, Switch y Transylian |
| 4 · Methanos | 3 | 250 | Carta 4 y Elixir |
| 5 · Mykdl'dy | 3 | 350 | Carta 5 y Necrofriggiano |
| 6 · Terminus III | 3 | 700 | Carta 6, Elixir y Tetramand |
| 7 · Anodyne | 4 | 900 | Carta 7, Revive y Conductoid |
| 8 · Vilgaxia | 4 | 1500 | Carta 8 |

Todo ✔. El oro y la XP del torneo llegan al mapa junto con los de sus peleas.

## 4. Tiempos de la pelea

| Momento (DISEÑO §6.4) | Original | Remake | Estado |
|---|---|---|---|
| Pausa de la IA al empezar su turno | 1 s | 1 s | ✔ |
| Espera tras un ataque o una defensa | 0,2 s | 0,2 s | ✔ |
| Espera tras cambios de stats o tras un objeto | 1 s | 1 s | ✔ |
| Fin de turno | 1 s y la salida del marcador | igual | ✔ |
| Barras de PV y MP | 0,5 s | 0,5 s | ✔ |
| Paneles de stats y de cambio | 0,5 s | 0,5 s | ✔ |
| Marcador de turno, cartel de habilidad, números emergentes, iconos de estado, efectos sobre el alien y animaciones de los aliens | fotogramas de sus clips | los mismos clips convertidos, a 30 fps | ✔ |

## 5. Sonidos y música

✔ Cada sonido suena desde el mismo sitio que en el original (sección 1). Revisa a oído:
- [x] Música de cada pantalla: menú, mapa, pelea rápida, torneo, final del torneo, cuadro y pantallas tras la pelea.
- [x] Sonidos de los botones y de las zonas del mapa.
- [x] Sonidos de la pelea: entradas, golpes, esquivas, caídas, barras y carteles.
- [x] Voces de Ben en el tutorial.
- [x] Botón de silencio en el menú, el mapa y la pelea.

**Revisado** a oído por ti el 2026-12-29: todo correcto.

## 6. Diferencias aprobadas

| Decisión | Qué cambia |
|---|---|
| D-013 | La bonificación de oro usa la suya |
| D-015, D-040 | La IA nunca se queda sin acción (objeto de emergencia o pasar el turno). Cinco detalles internos del combate que no se notan |
| D-022, D-028 | Pantalla 16:9 con un marco en los lados. Las imágenes del original van a su resolución |
| D-023 | Cuota del torneo una sola vez |
| D-034 | El efecto Drain se llama «Drenar». Las demás erratas del original se mantienen («GOLPE MULTRIPLE») |
| D-045 | Fuentes libres parecidas a las del original |
| D-048, D-051 | Teclado y mando en todas las pantallas. Una pantalla tapa el ratón en todo el escenario |
| D-049 | Si una animación no avisa de su final, la pelea sigue a los 15 s |
| D-050 | Algunos brillos y sombras con otro tono: carga, retratos, jefes, rayos de la pantalla VS y luz del escenario 2 |
| D-051 | «Código» desactivado (Fase 3); pausa total; «Reintentar» con otra semilla; huecos apagados en la selección de equipo |
| D-052 | Guardado automático de la partida entera |
| D-053 | Cuadro del torneo sorteado en la lógica; los líderes de relleno no repiten |
| D-054 | Logros guardados en la partida, con un aviso nuevo |
| D-055, D-056, D-057, D-060 | Juego en un .exe con el icono del Omnitrix; pantalla completa con Alt+Enter o F11 |
| D-059 | Pulsar «Participar» mientras entra la pantalla VS ya no la traba. El original sí, aunque casi nunca se veía |

## 7. Pendientes

Ninguno: ni de las comprobaciones automáticas ni de tu revisión a ojo (2026-12-29).

**Ya arreglado en este hito:**
- Animación de los botones al pasar el ratón (0.6.2).
- Cuñas naranjas junto a la cara de Pyronite en su cartel de ataque, también fuera del escenario (0.6.3, D-058). Podían salir en cualquier clip girado con resplandor o desenfoque: también en los carteles de Conductoid y Transylian.
- La pantalla VS trabada al pulsar «Participar» muy rápido (0.6.4, D-059). Lo viste en una pelea rápida; en los torneos podía pasar igual.

**Por vigilar:** la pantalla completa que volvía sola tras horas de juego (0.6.4, D-060). No ha vuelto a pasar en tus pruebas de la 0.6.4, pero no se sabe la causa: el juego ya se defiende de las dos más probables y deja cada cambio de modo en el registro. Si vuelve a pasar, mándame `%APPDATA%\CampeonesGalacticos\logs\godot.log` antes de abrir otra vez el juego. Si ya lo abriste, el de esa partida es el más reciente de los que llevan la fecha en el nombre, en la misma carpeta.
