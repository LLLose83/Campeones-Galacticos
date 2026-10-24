# DISEÑO — Campeones Galácticos (remake en Godot 4)

| | |
|---|---|
| Versión del documento | 0.3 · Fase 0 (análisis, cerrada) · 2026-10-23 |
| Juego de referencia | *Campeones Galácticos* (Ben 10), versión modificada por RafaSSJ/Mishi sobre el original de Purple Tree Studio para Cartoon Network Latinoamérica |
| Fuente | Curación de Flashpoint `2238c5fb…`, copia en `C:\GC_Remake\original\` |
| Código | ActionScript 3, SWF versión 10, descompilado con JPEXS 26.4.0 (`referencia-as3/` en el proyecto) |
| Datos | `config.json`, `config.xml`, `texts-eng.xml` (`referencia-datos/` en el proyecto) |

**Cómo leer este documento.** Cada regla indica de dónde sale: `[código: Clase]`, `[config.json: sección]` o `[SWF]`. Lo que describe es el **comportamiento original**, incluidos sus fallos. Los puntos dudosos llevan ⚠️ y están reunidos en la sección 15; cada uno se decide en `DECISIONES.md` antes de programar la Fase 1. Los nombres en inglés son los del código original y se conservan en el remake.

---

## 1. Resumen

- **Género:** RPG por turnos. Combates 1 contra 1 entre el alien activo de cada equipo; cada equipo tiene de 1 a 4 aliens y se pueden cambiar durante la pelea.
- **Bucle de juego:** elegir reloj (cosmético) y primer alien → pelear (pelea rápida o torneo) → ganar XP y oro → entrenar stats y comprar objetos → desbloquear torneos más difíciles y nuevos aliens.
- **Pantalla:** 850 × 550 px, 30 fps. Arte vectorial (Flash).
- **Control:** solo ratón. El teclado se usa únicamente para escribir códigos y para atajos de depuración. `ActionInputMapper`/`GameInput` existen (plantilla genérica del estudio) pero ninguna pantalla los consulta.
- **Contenido:** 11 aliens jugables con arte, 15 aliens más definidos solo en datos (Anexo A), 24 objetos, 8 torneos, 3 escenarios, 8 relojes, 105 sonidos.
- **Estructura original:** `game.swf` contiene toda la lógica (124 clases propias) y carga en tiempo de ejecución 38 SWF de assets, `config.xml`, `config.json` y `texts-<idioma>.xml`. Casi todo el contenido ya está definido en datos (`config.json`), lo que encaja con el principio *data-driven* del remake.

---

## 2. Arquitectura original y destino en Godot

Correspondencia propuesta. Se confirma en el plan de la Fase 1.

| Original (AS3) | Responsabilidad | Destino en el remake |
|---|---|---|
| `MainApp` | Arranque, precarga, eventos de flujo entre pantallas (`OnGameEvent`) | Escena `Main` + enrutador de pantallas + `EventBus` |
| `GameManager` | Crea jugador, peleas rápidas, torneos; bucle de combate | `GameState` (autoload) + controlador de combate |
| `Config`, `ConfigLoader` (`config.xml`) | Opciones, volúmenes, flags de depuración | Resource `GameConfig` + ajustes del proyecto |
| `JasonConfigLoader` (`config.json`) | Aliens, objetos, torneos, tienda, constantes | `AlienRegistry` + Resources de datos (alien, habilidad, objeto, torneo, tienda, balance) |
| `TextLoader` (`texts-*.xml`) | Textos por clave | `TranslationServer` (se conservan las mismas claves) |
| `Persistence` (SharedObject) | Guardado | `SaveManager` (JSON versionado) |
| `Sfx` + `com.reintroducing.sound` | Música y efectos, volúmenes por id | `AudioManager` |
| `Battle` + `BattleState_*` | Reglas y máquina de estados del combate | Modelo de combate sin nodos (serializable) + máquina de estados |
| `Alien`, `AlienInfo`, `AlienInfoFactory`, `LevelCalculator` | Estado del alien, cálculo de stats y niveles | Instancia de alien (estado), calculadora de stats, fábrica |
| `Effect_*`, `EffectsFactory` | 24 efectos | Datos del efecto + un script por tipo con interfaz común |
| `Skill`, `Item`, `Inventory`, `BonusStats` | Habilidades, objetos, inventario, bonificaciones | Resources + lógica en el modelo |
| `AIPlayer` | IA del rival | `AIInputProvider` (implementación de `InputProvider`) |
| `Player` | Perfil: oro, XP, aliens, medallas, reloj | Perfil serializable dentro de `GameState` |
| `QuickBattle`, `Tournament`, `BattleGame` | Modos de juego y recompensas | Modos definidos por datos |
| `AlienState_*` + `AlienView` (SWF) | Animación de cada alien | Escena de vista del alien (`AnimatedSprite2D`/`AnimationPlayer`), solo presentación |
| `UI*`, `BattleHUD`, `HUDManager` | Pantallas y HUD | Escenas en `res://ui/` |
| `TutorialManager`, `TutorialStep` | Tutorial por pasos | Controlador de tutorial con pasos en datos |
| `CheatsManager`, `UICodeScreen` | Canje de códigos | Canje de códigos (datos) |
| `com.greensock.*` | Tweens | `Tween` de Godot |
| `com.adobe.serialization.json` | JSON | `JSON` de Godot |
| `com.turner.cnla.games.CNLAGames` | Insignias y tracking de Cartoon Network | Se elimina. Las insignias pueden pasar a logros locales vía `EventBus` |

---

## 3. Flujo de pantallas

```mermaid
flowchart TD
  Pre[Precarga] --> Menu[Menú principal]
  Menu -->|Nuevo juego| Aviso{¿Hay partida?}
  Aviso -->|sí| Warn[Aviso: se borrará tu avance] --> Nuevo
  Aviso -->|no| Nuevo[Crear jugador]
  Menu -->|Continuar| Mapa
  Menu -->|Código| Codigo[Pantalla de código]
  Nuevo --> Mapa
  Mapa -->|Pelea rápida| EqQ[Armar equipo 1–4] --> Carga[Carga / VS] --> Batalla
  Mapa -->|Torneo| SelT[Elegir torneo] --> EqT[Armar equipo min–max] --> Fixture[Cuadro del torneo] --> Carga
  Mapa -->|Entrenar| Train[Entrenamiento] --> Buy[Confirmar] --> Train
  Mapa -->|Tienda| Shop[Tienda] --> Buy2[Confirmar] --> Shop
  Mapa -->|Reloj| Watch[Elegir reloj]
  Mapa -->|Medallas| Cards[Cartas de héroe]
  Batalla -->|Gana| Won[Victoria + XP]
  Batalla -->|Pierde| Lost[Derrota]
  Won -->|pelea rápida| Mapa
  Won -->|torneo, quedan peleas| Fixture
  Won -->|torneo, última pelea| Fixture2[Cuadro: ¡Ganador!] --> Mapa
  Lost -->|pelea rápida: Reintentar| Batalla
  Lost -->|Mapa| Mapa
```

Reglas del flujo:

- **Continuar** solo se habilita si existe la clave guardada `tutorialSection` [código: UIMainMenu]. **Nuevo juego** con partida existente muestra el aviso y, si se acepta, borra todo el guardado. Los códigos canjeados que aún no se habían aplicado pasan a la nueva partida [código: GameManager.CreateNewPlayer].
- **Jugador nuevo:** reloj `Watch1`, XP `starting_xp` (0), oro `starting_gold` (100), objetos `starting_items` (2 × `Heal_1`), sin medallas. Si el tutorial está desactivado recibe `Insectoid`; si está activo, elige el primer alien en el tutorial [código: GameManager.CreateNewPlayer].
- **Al entrar al mapa** se entregan los premios pendientes (`newRewards`) uno por uno, en este orden: XP del jugador → oro → medallas → aliens → objetos. Cada uno con su ventana [código: UIMap.CheckNewRewards].
- **Pelea rápida perdida:** se puede reintentar contra el mismo rival o volver al mapa. **Pelea de torneo perdida:** "Estás fuera del torneo", solo se puede volver al mapa [código: UIGameLost].
- **Salir de una pelea** (botón del HUD) pide confirmación y vuelve al mapa sin premios [código: MainApp].
- **Pantalla de carga/VS:** se muestra antes de cada pelea mientras se cargan el fondo, el HUD de combate y las SWF de los aliens que intervienen. En el remake no hay carga diferida, pero se conserva la pantalla por la sensación.

### 3.1 Tutorial

Activo si `config.xml: tutorial_active = true` y el guardado no tiene `tutorialFinished`. Avanza por secciones; la sección actual se guarda en `tutorialSection` [código: TutorialManager].

| Sección | Pasos | Qué ocurre |
|---|---|---|
| 0 | Introducción → intro reloj → elegir reloj | Ben da la bienvenida; se abre la selección de reloj |
| 1 | Intro alien → elegir primer alien | Se elige entre Insectoid, Nosedeenian y Splixson (`firstAliensForSelection`) |
| 2 | Intro pelea → pelea rápida | Solo se habilita "Pelea rápida"; equipo de 1 alien |
| 3 | Intro entrenamiento → entrenar → entrenamiento vacío | Solo se habilita "Entrenar" |
| 4 | Intro torneo → torneo | Solo se habilita "Torneo". Perder el torneo también completa el paso |
| 5 | Felicitaciones (2 pantallas) | Fin del tutorial; se entregan premios pendientes |

Mientras dura el tutorial se ocultan los botones de cerrar en varias pantallas y "Volver al mapa" tras perder está deshabilitado. Cada intro tiene una voz de Ben configurable (`Tutorial*BenVoice` en `config.xml`).

---

## 4. Datos (`config.json`)

| Sección | Contenido |
|---|---|
| `general` | `critical_multiplier` 1.55, `critical_base_damage` 2, `critical_base_chance` 0.1, `critical_max_chance` 0.3, `evasion_base_chance` 0.05, `evasion_max_chance` 1, `stat_training_cost` 25, `starting_gold` 100, `starting_items` [Heal_1, Heal_1], `starting_xp` 0 |
| `firstAliensForSelection.ids` | Insectoid, Nosedeenian, Splixson |
| `alienStats` | Curva base de stats (sección 5.2) |
| `aliens` | 26 aliens: `ratios` (porcentaje de cada stat, valor en oro y XP, probabilidad de aparecer, nivel mínimo para aparecer), sonido al recibir golpe y `skills` |
| `items` | 24 objetos con sus efectos (sección 8) |
| `ai_alien_stats_reduction` | Reducción de stats de los rivales según su nivel (sección 5.2) |
| `tournaments` | 8 torneos (sección 10) |
| `shop` | Orden del inventario y opciones de compra con precio y nivel de jugador requerido |
| `playeraliensoffset` | XP y entrenamiento con que llega cada alien al obtenerlo |
| `availablealienslist` | Aliens que pueden aparecer como rivales y cuentan para "coleccionarlos todos": los 11 con arte |
| `test` | Datos de prueba (`config.xml: testing_fight`, `load_*_from_so`) |

Formato de una habilidad: `id` (Attack1–4 / Defense1–4), `type` (1 ataque, 2 defensa), `level` (nivel del alien para tenerla), `power`, `mpcost`, `soundinfo` (lista de sonidos con volumen) y `effects` (lista de `{id, power, chance, minturns, maxturns}`). El nombre visible sale de `texts: <AlienId><SkillId>`, por ejemplo `PyroniteAttack2` = "BOLA DE FUEGO".

---

## 5. Fórmulas

> **Truncamiento.** El original guarda casi todo en variables `int`, así que cada asignación trunca hacia cero. Para que el remake dé los mismos números hay que respetar **el mismo orden de operaciones y los mismos puntos de truncamiento**. GDScript usa `float` de 64 bits igual que AS3, así que el resultado es reproducible. La sección 17 trae vectores de prueba.

### 5.1 Niveles [código: LevelCalculator]

- **Alien:** el nivel es el menor `L` (1…98) tal que `xp < int(0.8 × (L+1)³)`. Máximo 99.
- **Jugador:** igual, pero el umbral se multiplica por 3: `xp < int(0.8 × (L+1)³) × 3`.

| Nivel | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| XP para dejar el nivel (alien) | 6 | 21 | 51 | 100 | 172 | 274 | 409 | 583 | 800 | 1064 |
| XP para dejar el nivel (jugador) | 18 | 63 | 153 | 300 | 516 | 822 | 1227 | 1749 | 2400 | 3192 |

El **nivel del jugador** se usa para los requisitos de torneos y de la tienda. El **nivel máximo entre tus aliens** se usa para decidir qué aliens pueden aparecer como rivales.

### 5.2 Stats por nivel [código: AlienInfoFactory.SetUpAlienDefaultInfo]

Con `S = alienStats` (baseHP 30, deltaHP 8, baseMP 30, deltaMP 7, baseSTR/DEF/AGL 22, deltaSTR/DEF/AGL 5, trainingDeltaSTR/DEF/AGL 4) y `r = ratios` del alien:

```
base_X  = int(S.baseX + (L − 1) × S.deltaX + L / 2)            # X = HP, MP, STR, DEF, AGL
maxPV   = int(base_HP × (r.hp / 100))
maxMP   = int(base_MP × (r.mp / 100))
FUE     = int(base_STR × (r.str / 100) × m.str)
DEF     = int(base_DEF × (r.def / 100) × m.def)
AGI     = int(base_AGL × (r.ag  / 100) × m.agl)
maxEntrenado_X = int(int(L × S.trainingDeltaX + L / 2) × (r.x / 100) × m.x)
```

- `m` vale 1 para los aliens del jugador. Para los rivales sale de `ai_alien_stats_reduction` según su nivel: N1 → FUE 0.5, DEF 1, AGI 0.6; N2–5 → 0.8 / 0.9 / 1; N6–7 → 0.85 / 0.9 / 1; N8+ → 1 / 1 / 1.
- **Stat total** = stat base + entrenado + bonificación de combate. En combate, si el total queda ≤ 0 se usa 1 [código: Alien.totalStrength].
- **PV y MP se restauran al máximo al empezar cada pelea**, también entre peleas de un torneo [código: Battle.SetUpPlayer1].
- `money_value = r.mv` y `xp_value = r.xv` se usan para las recompensas.

### 5.3 Entrenamiento [código: UIAlienTraining]

- Se entrena FUE, DEF o AGI de un alien, punto a punto, hasta `maxEntrenado` de su nivel actual. El máximo crece al subir de nivel.
- Coste: `stat_training_cost × puntos` = 25 oro por punto. La pantalla de confirmación permite elegir cuántos puntos.
- Al llegar a 10 puntos entrenados en total en un alien se otorga la insignia "Entrenador".

### 5.4 Ataque: acierto, crítico y daño [código: BattleState_Attack]

```
prob_esquivar = min( max(0, (AGI_víctima − AGI_atacante) / 2 / 100) + 0.05 , 1.0 )
acierta       = random() > prob_esquivar
prob_crítico  = min( max(0, (AGI_atacante − AGI_víctima) / 2 / 100) + 0.1 , 0.3 )
crítico       = random() < prob_crítico

daño = int( FUE_atacante × ((1 + (Nivel_atacante − 1) × 0.1) / DEF_víctima) × poder )
si crítico:  daño = int( daño × 1.55 + 2 )
daño = int( daño × ((100 − reducción_víctima) / 100) )
si daño ≤ 0: daño = 1
```

- FUE y DEF son totales (incluyen entrenamiento y bonificaciones de efectos).
- `reducción_víctima` es la suma de las reducciones activas: defensa usada en su turno anterior e Invulnerabilidad (sección 7).
- Los efectos de un ataque **solo se intentan si el ataque acierta**, y los que apuntan al rival solo si el rival sigue vivo tras el golpe.
- Si el ataque falla, el rival hace la animación de esquivar y se muestra "¡ESQUIVADO!".

### 5.5 Recompensas [código: QuickBattle, Tournament, Battle.GetRewards, UIGameWon]

Por pelea ganada, sumando sobre los aliens rivales:

| | Oro | XP del jugador (PXP) | XP de aliens (AXP) |
|---|---|---|---|
| Pelea rápida | Σ `int(mv × nivel)` | Σ `int(xv × nivel / 7)` | igual que PXP |
| Pelea de torneo | Σ `int(mv × nivel × 1.5)` | Σ `int(xv × nivel × 1.5 / 7)` | igual que PXP |

- Las tres cifras se multiplican por `xpRewardBonus / 100` (100 por defecto). ⚠️ El oro usa la bonificación de XP, no la de oro (sección 15).
- **AXP se reparte a partes iguales** entre todos los aliens que llevaste a la pelea, incluidos los derrotados: `int(AXP / tamaño_del_equipo)` cada uno.
- La XP de aliens se aplica en la pantalla de victoria. La XP del jugador y el oro se guardan como premio pendiente y se entregan al volver al mapa.
- Perder no da nada.
- **Al terminar un torneo** se suman como pendientes: `reward_gold`, `reward_xp` (solo jugador), la carta/medalla, el objeto y el alien de premio. La medalla y el alien se omiten si ya los tienes; el oro, la XP y el objeto se vuelven a dar cada vez que se gana el torneo.

### 5.6 Generación de rivales [código: AlienInfoFactory]

**Candidatos:** aliens de `availablealienslist` con `alienlevelreq ≤ nivel máximo de tus aliens`, excluyendo los que el torneo ya fija por nombre. Se elige por sorteo ponderado con `creationchance`, sin repetir dentro del mismo equipo.

**Pelea rápida:** un rival por cada alien de tu equipo. Para cada uno de tus aliens de nivel `L` se genera un rival de nivel:

| Tu nivel | Nivel del rival |
|---|---|
| L ≤ 5 | L − (0…2) |
| 6 ≤ L ≤ 10 | 50 %: L + (0…1); 50 %: L − (0…2) |
| L > 10 | 50 %: L + (0…2); 50 %: L − (0…1) |

Mínimo 1, máximo 99. Los rivales de pelea rápida no tienen entrenamiento ni objetos. El orden del equipo rival se baraja.

**Torneo:** cada pelea define nivel y entrenamiento de cada rival (`fightsInfos`). Los `Random` se sortean como arriba y, además, cada alien sorteado ve su probabilidad dividida por 2 para las peleas siguientes del mismo torneo. Entrenamiento del rival = `maxEntrenado × fracción` de los datos.

**Reloj del rival:** aleatorio entre los 8 relojes, distinto del tuyo. Es cosmético.

---

## 6. Combate

### 6.1 Reglas generales

- El **jugador siempre empieza**. Los turnos alternan; no hay iniciativa por agilidad [código: Battle.PrepareBattle].
- En cada turno el alien activo hace **una acción**: atacar, defender o cambiar de alien. **Usar un objeto no gasta la acción**: después se vuelve al menú [código: BattleState_UpdateItemEffects]. El objeto Galvan-Tec da una acción extra.
- **Atacar:** solo habilidades de tipo ataque desbloqueadas (`level ≤ nivel del alien`) y con MP suficiente. El MP se descuenta al elegirla [código: Battle.AlienUsedSkill].
- **Defender:** habilidad de tipo defensa. Su `power` es un **porcentaje de reducción de daño** que dura hasta el inicio de tu siguiente turno, más los efectos de la habilidad. Todas las `Defense1` cuestan 0 MP y recuperan MP (Recargar 30–45 % del máximo), así que defender es la forma normal de recuperar MP.
- **Cambiar de alien** gasta la acción. No se puede si el alien activo está Atrapado.
- **No hay regeneración pasiva** de PV ni MP.
- **Alien derrotado:** al empezar el turno de su dueño se elige el siguiente (el jugador en un menú; la IA toma el primero vivo). El nuevo alien entra y su dueño actúa en ese mismo turno, sin pasar por E1 ni E2.
- **Fin:** cuando un equipo no tiene aliens vivos. Gana el jugador si le queda al menos uno.
- Insignia "Maestro": ganar con 1 alien contra un equipo de 3 o más.

### 6.2 Máquina de estados [código: Battle, BattleState_*]

```mermaid
stateDiagram-v2
  [*] --> Intro
  Intro --> BeginTurn: ambos aliens entraron
  BeginTurn --> DefeatedAlien: alien activo con PV 0
  BeginTurn --> E1: alien vivo
  DefeatedAlien --> Swap: quedan aliens
  DefeatedAlien --> Fin: no quedan
  E1 --> E2
  E2 --> ActionMenu
  ActionMenu --> Attack
  ActionMenu --> Defense
  ActionMenu --> Item
  ActionMenu --> Swap: cambio voluntario
  Item --> ItemEffects: con efectos
  Item --> Swap: Omnitrix / Prototecnología
  ItemEffects --> ActionMenu
  Attack --> E3
  Attack --> Fin: rival sin aliens
  Defense --> E3
  Swap --> ActionMenu: tras derrota o tras objeto
  Swap --> E3: cambio voluntario
  Swap --> EndTurn: reemplazo al final del turno
  E3 --> E2: quedan acciones y rival vivo
  E3 --> E4
  E4 --> EndTurn
  EndTurn --> DefeatedAlien2: tu alien cayó por efectos
  DefeatedAlien2 --> Swap
  EndTurn --> BeginTurn: cambia el jugador activo
```

`E1`…`E4` son los cuatro momentos de efectos (`STATE_UPDATE_EFFECTS_1…4`). En cada uno solo se procesan los efectos **del alien activo del jugador en turno**, de modo que un efecto puesto sobre el rival avanza durante los turnos del rival.

| Momento | Cuándo | Qué se aplica | Qué se descuenta (duración) |
|---|---|---|---|
| E1 | Inicio del turno | Regeneración | Regeneración, Paralizado, Indefenso, Atrapado, Adrenalina de objeto |
| E2 | Antes del menú (y antes de una acción extra) | — | Reducción de daño de la defensa, Invulnerabilidad, Dureza, Debilitar |
| E3 | Después de la acción (resta 1 acción) | Efectos nuevos de la acción: curas, recargas, cambios de stats, estados | Valor, Adrenalina, Ceguera, Freno |
| E4 | Fin del turno | Veneno, Quemar | Veneno, Quemar |

Si un efecto derrota al alien activo durante su propio turno, el reemplazo se elige al final del turno (`EndTurn` → `DefeatedAlien2` → `Swap`). Si no le quedan aliens, la pelea termina.

### 6.3 Inteligencia artificial [código: AIPlayer.ChooseAction]

Al empezar su turno la IA espera 1 s. Luego calcula `vida_propia = PV/maxPV`, `MP_propio = MP/maxMP` y `vida_rival`, y elige con un número aleatorio `x`:

| Situación | Ataca si `x <` | Defiende si `x <` | Si no |
|---|---|---|---|
| Paralizada | nunca | 0.6 | cambia de alien |
| Rival con vida < 30 % | 1.0 | — | — |
| Vida propia > 75 % | 0.8 | 1.0 | — |
| Vida propia > 40 % y MP < 20 % | 0.3 | 1.0 | — |
| Vida propia > 40 % | 0.7 | 0.9 | cambia de alien |
| Vida propia ≤ 40 % | 0.8 | — | cambia de alien |

- Si la opción elegida no es posible (paralizada para atacar, Indefensa para defender, Atrapada o sin otro alien para cambiar), vuelve a sortear.
- La habilidad se elige al azar entre las de ese tipo que puede pagar con su MP.
- Al cambiar, elige el primer alien vivo distinto del activo.
- **La IA nunca usa objetos**, aunque el torneo le asigne algunos (`fightsInfos.items`). En este build todas las listas están vacías.
- ⚠️ Si quedara paralizada e Indefensa a la vez y sin poder cambiar, el bucle no termina (sección 15).

### 6.4 Tiempos y animación

Las esperas fijas salen del código del combate. Las duraciones de los clips se cuentan en fotogramas a 30 fps desde el fotograma en que empiezan hasta el que lanza su evento de fin [código: BattleHUD, SkillDisplayer, EffectsDisplayer, EffectsHUD; SWF: battlehud.swf].

| Momento | Duración | Bloquea el turno |
|---|---|---|
| Pausa de la IA al empezar su turno | 1000 ms | sí |
| Espera tras resolver un ataque o una defensa | 200 ms | sí |
| Espera tras mostrar cambios de stats en E1–E4 o tras un objeto | 1000 ms | sí |
| Fin de turno | 1000 ms + salida del marcador de turno | sí |
| Marcador de turno (Omnitrix): entrada / salida | jugador 0,40 s / 0,30 s (fotogramas 2→14 / 15→24); rival 0,30 s / 0,27 s (2→11 / 12→20) | sí |
| Presentación de la habilidad (cartel "ATAQUE" o "DEFENSA" con la cara del alien y el nombre) | 1,40–1,43 s (fotogramas 2→44 o 2→45; evento `skillFinished`). Suena `SkillAnnouncement` al empezar. En el vídeo se ven 1,3–1,4 s | sí |
| Texto emergente: daño, crítico, esquivado, cambio de PV o MP, stat ↑/↓, nombre de efecto nuevo | 1,43 s cada uno (fotogramas 2→45, evento `fxEnd`). Van en cola: el siguiente empieza a los 1,10 s (fotograma 35, evento `showNextFx`). Con *n* textos: 1,10 × (*n* − 1) + 1,43 s. Posición (240, 300) jugador y (610, 300) rival | sí |
| Barras de PV y MP | 0,5 s, lineal, sea cual sea la cantidad. Suena `BarUpSnd` o `BarDownSnd` | sí, en paralelo con el texto |
| Barras de FUE, DEF y AGI | 1,5 s por cada 100 % de barra recorrido, lineal, con los mismos sonidos. Si el stat supera su máximo, la barra se queda llena | sí, en paralelo con el texto |
| Paneles de stats y de cambio de alien (entran y salen deslizándose) | 0,5 s | no |
| Icono de estado en el HUD: entrada / impacto / salida | 0,37 s (2→13) / 0,70 s (14→35) / 0,23 s (36→43) | sí |
| Efecto visual sobre el alien al aplicarse un efecto (por ejemplo Curar, Purify y Provocar comparten clip; Valor y Veneno tienen el suyo) | 0,83–1,13 s según el clip (fotogramas 1→26, 1→29 o 1→35); se oculta solo | no |
| Efecto de uso de objeto sobre el alien | 0,97 s (2→31, evento `itemFxEnd`) | sí |
| Animaciones de los aliens | Lo que duren sus clips (sección 14.2) | sí |

**Secuencia de un ataque** (comprobada en el vídeo, parte 2, 4:03–4:07): el menú se cierra → presentación de la habilidad (1,4 s) → animación de ataque del alien → en `attackImpact`, texto emergente de daño o "esquivado" y barra de PV a la vez → al terminar todo, 200 ms → E3.

- Los aliens se colocan en (240, 393) el del jugador y (610, 393) el rival, este último reflejado en horizontal. El marcador de turno va en (240, 400).
- El daño se aplica en el fotograma `attackImpact` de la animación de ataque. Si la animación tiene dos impactos, solo cuenta el primero.
- Si el alien estaba en guardia al recibir el golpe, se reproduce "bloqueo" y el sonido `AttackHitDefense`; si no, "golpe", `AttackHit` y el sonido de daño del alien.
- Reposo: `idle`, o `idlePoison` si el alien sufre un estado negativo (Veneno, Quemar, Paralizado, Indefenso, Atrapado).

---

## 7. Efectos [código: players/effects]

**Duración.** Con datos `minturns`/`maxturns`: `N = base + minturns + ceil(random() × (maxturns − minturns))`. El término aleatorio vale 1…(max − min), o 0 si min = max. `base` es 1 en Ceguera, Freno, Debilitar, Paralizado, Indefenso y Atrapado, y 0 en el resto. `N` se descuenta en el momento indicado de los turnos del alien afectado; al llegar a 0 el efecto desaparece. Los efectos que vienen de objetos duran `base + 1`. Paralizado, Indefenso y Atrapado bloquean `N − 1` turnos del afectado, porque el primer descuento ocurre en E1, antes de su menú; por ejemplo, Paralizado 1–2 de Ciclón de fuego dura 2 turnos.

**Potencia.** Si el efecto viene de una habilidad, `power` suele ser un porcentaje. Si viene de un objeto, casi siempre es un valor fijo. En la tabla, `FUE_base`, `DEF_base` y `AGI_base` son stat base + entrenado, sin bonificaciones de combate.

| Efecto (`id`) | Texto en el juego | Afecta a | Desde habilidad | Desde objeto | Notas |
|---|---|---|---|---|---|
| `Heal` | CURAR | sí mismo | +`maxPV × power %` (inmediato) | +`power/2 + maxPV × power %` | |
| `HP_regeneration` | Regeneración | sí mismo | +`maxPV × power %` en cada E1, `N` veces | igual, 1 vez | No se acumula: no entra si ya tiene uno |
| `Recharge` | Recargar | sí mismo | +`maxMP × power %` (inmediato) | +`power` MP | Siempre ocurre (ignora `chance`) |
| `Defense_Recharge` | — | sí mismo | +`maxMP × power %` | igual | Definido pero no se usa en los datos |
| `Courage` | — (+FUE) | sí mismo | +`FUE_base × power %` | +`power` | ⚠️ El bonus no se retira al expirar |
| `Hardness` | — (+DEF) | sí mismo | +`DEF_base × power %` | +`power` | ⚠️ Ídem |
| `Adrenalin` | — (+AGI) | sí mismo | +`AGI_base × power %` | +`power` | ⚠️ Ídem |
| `Blind` | — (−FUE) | rival | −`FUE_base del atacante × power %` | −`power` | ⚠️ Ídem. Usa la FUE de quien lo lanza |
| `Weakening` | — (−DEF) | rival | −`DEF_base del atacante × power %` | −`power` | ⚠️ Ídem |
| `Brake` | — (−AGI) | rival | −`AGI_base del atacante × power %` | −`power` | ⚠️ Ídem |
| `Poison` | VENENO | rival | −`maxPV de la víctima × power %` en cada E4, `N` veces | igual | Estado negativo. No se acumula |
| `Burn` | Quemar | rival | ídem Veneno | igual | Estado negativo. No se acumula |
| `Paralyze` | Paralizado | rival | No puede atacar mientras dure | — | Estado negativo. No entra si ya está Indefenso |
| `Taunt` | Indefenso | rival | No puede defender mientras dure | — | Estado negativo. No entra si ya está Paralizado |
| `Trapped` | Atrapado | rival | No puede cambiar de alien mientras dure | — | Estado negativo |
| `Drain` | Limpieza | rival | −`maxMP de la víctima × power %` (inmediato) | −`power` | El texto del juego parece un error de traducción |
| `Wipe` | Limpieza | rival | Anula las mejoras propias del rival (salvo la reducción de daño de su defensa) | igual | Solo entra si el rival tiene alguna |
| `Purify` | Purificación | sí mismo | Solo entra si sufre un estado negativo; entonces quita todos los efectos que le puso el rival | igual, sobre el alien elegido | ⚠️ No devuelve los stats perdidos |
| `Damage_Reduction` | — | sí mismo | `power` de la defensa como % de reducción; dura hasta tu siguiente E2 | — | Lo crea automáticamente cada habilidad de defensa |
| `Invulnerability` | — | sí mismo | +100 % de reducción hasta tu siguiente E2 | igual | ⚠️ Aun así recibe 1 de daño |
| `Revive` | — | alien elegido | — | Revive con `maxPV × power %` y le quita todos los efectos | |
| `Doubleaction` | — | — | — | +1 acción este turno | Una vez por turno |
| `Bonusxp` | — | — | — | +`power` % a la bonificación de XP, que por B2 también multiplica el oro | Una vez por pelea |
| `Bonusgold` | — | — | — | +`power` % a la bonificación de oro | ⚠️ Sin efecto real (sección 15) |

- La probabilidad (`chance`) se tira una vez al crear el efecto. Los objetos aplican siempre.
- "Estado negativo" (`isStateEffect`) cambia la animación de reposo y es lo que Purify detecta.
- ⚠️ **Los cambios de stats son permanentes durante la pelea.** `Affect()` suma o resta y `Unaffect()` no deshace nada, así que al expirar, purificar o anular solo desaparece el icono [código: Effect_Courage y similares]. Al terminar la pelea se descartan, porque los bonus viven en la instancia de combate.

---

## 8. Objetos [config.json: items, shop]

| ID | Nombre en el juego | Efecto (datos) | Elegir alien | Tienda |
|---|---|---|---|---|
| Heal_1 | SMOTHIES SIMPLE | Heal 20 | sí | 40 oro, nivel 1 |
| Heal_2 | SMOTHIES ESPECIALE | Heal 30 | sí | 70 oro, nivel 6 |
| Heal_3 | SMOTHIES DORADO | Heal 50 | sí | 130 oro, nivel 10 |
| Courage_1 | FUERZA TIRANOPEDE | Courage 5 | sí | 50 oro, nivel 1 |
| Courage_2 | FUERZA SLAMWORM | Courage 10 | sí | 90 oro, nivel 6 |
| Courage_3 | FUERZA CRABDOZER | Courage 25 | sí | 180 oro, nivel 10 |
| Hardness_1 | EXO-TRAJE SIMPLE | Hardness 5 | sí | 50 oro, nivel 1 |
| Hardness_2 | EXO-TRAJE PLATA | Hardness 10 | sí | 90 oro, nivel 6 |
| Hardness_3 | EXO-TRAJE DORADO | Hardness 25 | sí | 180 oro, nivel 10 |
| Adrenalin_1 | AGILIDAD RANCHULA | Adrenalin 5 | sí | 50 oro, nivel 1 |
| Adrenalin_2 | AGILIDAD BUGLIZARD | Adrenalin 10 | sí | 90 oro, nivel 6 |
| Adrenalin_3 | AGILIDAD PANUNCIAN | Adrenalin 25 | sí | 180 oro, nivel 10 |
| Recharge_1 | CORRODIUM SIMPLE | Recharge 25 | sí | 40 oro, nivel 1 |
| Recharge_2 | CORRODIUM DOBLE | Recharge 60 | sí | 70 oro, nivel 6 |
| Recharge_3 | CORRODIUM TRIPLE | Recharge 100 | sí | 140 oro, nivel 10 |
| Purify | AMBER OGÍA | Purify 0 | sí | 50 oro, nivel 4 |
| Elixir | HELIXIR HOKESTAR | Heal 100; Recharge 100 | sí | 300 oro, nivel 10 |
| Invulnerability | INVULNERABILIDAD | Invulnerability 100 | no | no se vende |
| Bonusxp | XP adicional | Bonusxp 50 | no | no se vende |
| Bonusgold | Bono de oro | Bonusgold 50 | no | no se vende |
| Switch | OMNITRIX | (sin efecto: lógica especial) | sí | 200 oro, nivel 8 |
| SwitchE | Prototecnología | (sin efecto: lógica especial) | no | no se vende |
| Revive | FLOR DE ENERGÍA | Revive 50 | sí | 500 oro, nivel 12 |
| Doubleaction | GALVAN-TEC | Doubleaction 0 | no | no se vende |

Reglas de uso [código: Battle.CanItemBeUsed, BattleState_Item, BattleHUD]:

- Los objetos con "Elegir alien = sí" se aplican a cualquier alien de tu equipo, también a los que están en el banquillo.
- **Purify** (Amber Ogía): solo si algún alien tuyo sufre un estado negativo (Veneno, Quemar, Paralizado, Indefenso o Atrapado). **Revive** (Flor de energía): solo si tienes algún alien derrotado. **Switch** (Omnitrix): cambia al alien elegido sin gastar la acción; requiere más de un alien vivo. **SwitchE** (Prototecnología): cambia al azar el alien del rival, si tiene más de uno vivo. **Invulnerability** y **Doubleaction**: una vez por turno. **Bonusxp** y **Bonusgold**: una vez por pelea.
- Máximo 99 unidades de cada objeto.
- `Invulnerability`, `Bonusxp`, `Bonusgold`, `SwitchE` y `Doubleaction` no se venden ni se dan como premio en este build: solo se pueden conseguir con códigos, y la lista de códigos está vacía.
- Comprar o recibir alguna vez los 19 tipos de objeto de la tienda otorga la insignia "Equipo completo".

---

## 9. Aliens jugables [config.json: aliens, texts]

Los 11 aliens con arte. "Nivel mínimo para aparecer como rival" se compara con el nivel máximo de tus aliens. En la columna Efectos: `power`, probabilidad (si no es 100 %) y `minturns–maxturns` tal como vienen en los datos; la sección 7 explica cómo se convierten en turnos.

#### Insectoid (`Insectoid`)
Ratios: PV 70 · MP 57 · FUE 60 · DEF 70 · AGI 60 · valor oro 8 · valor XP 45 · prob. de aparecer 15 · nivel mínimo para aparecer como rival 1.
Cómo se obtiene: alien inicial, tienda 200 oro (nivel 1). XP al obtenerlo: 0 (nivel 1). Sonido al recibir golpe: `Insectoiddaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | ARAÑAR | Ataque | 1 | 7.4 | 0 | — |
| Attack2 | BOLA DE PLASMA | Ataque | 1 | 10 | 12 | Blind 10 (35%), 2–4 t |
| Attack3 | GARRAS VENENOSAS | Ataque | 5 | 12 | 20 | Poison 10 (35%), 2–4 t |
| Defense1 | BLOQUEO | Defensa | 1 | 30 | 0 | Recharge 35 |
| Defense2 | ESCUDO DE PLASMA | Defensa | 3 | 35 | 12 | Hardness 15, 2 t |

#### Nosedeenian (`Nosedeenian`)
Ratios: PV 66 · MP 60 · FUE 70 · DEF 60 · AGI 60 · valor oro 8 · valor XP 45 · prob. de aparecer 15 · nivel mínimo para aparecer como rival 1.
Cómo se obtiene: alien inicial, tienda 200 oro (nivel 1). XP al obtenerlo: 0 (nivel 1). Sonido al recibir golpe: `Nodaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 7.4 | 0 | — |
| Attack2 | RAYO ELECTRICO | Ataque | 1 | 10 | 12 | Weakening 8 (50%), 1–2 t |
| Attack3 | GOLPE SONICO | Ataque | 3 | 12.8 | 20 | Weakening 10 (25%), 1–2 t |
| Defense1 | BLOQUEO | Defensa | 1 | 30 | 0 | Recharge 35 |
| Defense2 | REGENERACION | Defensa | 5 | 40 | 12 | HP_regeneration 10, 2–3 t |

#### Splixson (`Splixson`)
Ratios: PV 65 · MP 60 · FUE 60 · DEF 60 · AGI 70 · valor oro 8 · valor XP 45 · prob. de aparecer 15 · nivel mínimo para aparecer como rival 1.
Cómo se obtiene: alien inicial, tienda 200 oro (nivel 1). XP al obtenerlo: 0 (nivel 1). Sonido al recibir golpe: `Splixdaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | ARAÑAZO | Ataque | 1 | 7.4 | 0 | — |
| Attack2 | CLONACION | Ataque | 1 | 10 | 12 | Brake 10 (25%), 1–3 t |
| Attack3 | RED SENSORIAL | Ataque | 5 | 12.5 | 20 | Trapped 100 (70%), 1–3 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | ACELERACION | Defensa | 3 | 40 | 12 | Adrenalin 15, 1–3 t |

#### Pyronite (`Pyronite`)
Ratios: PV 60 · MP 56 · FUE 75 · DEF 70 · AGI 80 · valor oro 10 · valor XP 70 · prob. de aparecer 15 · nivel mínimo para aparecer como rival 9.
Cómo se obtiene: tienda 900 oro (nivel 10). XP al obtenerlo: 583 (nivel 9). Sonido al recibir golpe: `pirodaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 7.2 | 0 | — |
| Attack2 | BOLA DE FUEGO | Ataque | 3 | 9.2 | 16 | Burn 15 (25%), 3–4 t |
| Attack3 | SURF ARDIENTE | Ataque | 10 | 11.4 | 25 | Weakening 20 (50%), 2–3 t |
| Attack4 | CICLON DE FUEGO | Ataque | 13 | 12.8 | 40 | Burn 15, 2–3 t; Paralyze 15 (30%), 1–2 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | ADRENALINA | Defensa | 5 | 45 | 12 | Adrenalin 15, 1–3 t |
| Defense3 | MURO DE LLAMAS | Defensa | 11 | 45 | 27 | Hardness 20, 1–3 t; Heal 25 |

#### Aracnochimpance (`Aracnochimpance`)
Ratios: PV 70 · MP 55 · FUE 71 · DEF 65 · AGI 80 · valor oro 10 · valor XP 65 · prob. de aparecer 20 · nivel mínimo para aparecer como rival 5.
Cómo se obtiene: tienda 300 oro (nivel 5). XP al obtenerlo: 51 (nivel 4). Sonido al recibir golpe: `Spiderdaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | TELA DE ARAÑA | Ataque | 4 | 11.5 | 13 | Brake 15 (40%), 1 t |
| Attack3 | PUÑOS DE ACERO | Ataque | 6 | 15 | 25 | Taunt 20 (30%), 1 t; Wipe 20 |
| Defense1 | BLOQUEO | Defensa | 1 | 30 | 0 | Recharge 30 |
| Defense2 | MANTO DE SEDA | Defensa | 5 | 45 | 17 | Hardness 25, 1–2 t |
| Defense3 | GRITO DE GUERRA | Defensa | 9 | 30 | 23 | Adrenalin 20, 1 t; Courage 20, 1 t |

#### Gourmand (`Gourmand`)
Ratios: PV 60 · MP 60 · FUE 65 · DEF 65 · AGI 65 · valor oro 8 · valor XP 45 · prob. de aparecer 20 · nivel mínimo para aparecer como rival 3.
Cómo se obtiene: premio Tournament1. XP al obtenerlo: 0 (nivel 1). Sonido al recibir golpe: `Goudaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 7.5 | 0 | — |
| Attack2 | LENGUETAZO | Ataque | 1 | 9 | 12 | Brake 25 (45%), 1–3 t |
| Attack3 | ABSORCION | Ataque | 5 | 11 | 21 | Drain 35 |
| Attack4 | BOLA EXPLOSIVA | Ataque | 9 | 13.5 | 33 | Weakening 30 (50%), 1 t; Blind 30 (50%), 1–3 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 40 |
| Defense2 | DIGESTION | Defensa | 3 | 35 | 14 | Adrenalin 10, 1–3 t; Hardness 10, 1–3 t; Courage 10, 1–3 t |
| Defense3 | RECUPERACION | Defensa | 7 | 40 | 30 | Heal 30; HP_regeneration 10, 2–3 t |

#### Tetramand (`Tetramand`)
Ratios: PV 85 · MP 65 · FUE 90 · DEF 80 · AGI 60 · valor oro 15 · valor XP 90 · prob. de aparecer 12 · nivel mínimo para aparecer como rival 14.
Cómo se obtiene: premio Tournament6. XP al obtenerlo: 2195 (nivel 14). Sonido al recibir golpe: `Tetrallora`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 8 | 0 | — |
| Attack2 | GOLPE MULTRIPLE | Ataque | 5 | 10.5 | 20 | Weakening 10 (25%), 1–2 t |
| Attack3 | INMOVILIZAR | Ataque | 15 | 12.5 | 30 | Brake 20 (45%), 1–2 t |
| Attack4 | ATAQUE FINAL | Ataque | 17 | 14 | 45 | Trapped 25 (45%), 1–3 t; Brake 15 (40%), 1–2 t; Weakening 15 (40%), 1–2 t; Blind 15 (40%), 1–2 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | FURIA | Defensa | 8 | 35 | 17 | Courage 15, 1–3 t |
| Defense3 | ACAPARACION | Defensa | 16 | 45 | 28 | Hardness 25, 1–3 t; Purify 25 |

#### Conductoid (`Conductoid`)
Ratios: PV 80 · MP 70 · FUE 80 · DEF 70 · AGI 80 · valor oro 15 · valor XP 90 · prob. de aparecer 12 · nivel mínimo para aparecer como rival 16.
Cómo se obtiene: premio Tournament7. XP al obtenerlo: 3930 (nivel 17). Sonido al recibir golpe: `Feedllora`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 8 | 0 | — |
| Attack2 | ABSORCION | Ataque | 5 | 9.2 | 16 | Drain 20; Wipe 20 (30%) |
| Attack3 | DISPARO ELECTRICO | Ataque | 18 | 11.5 | 27 | Blind 15 (50%), 2–4 t; Burn 10 (20%), 1–3 t |
| Attack4 | DESCARGA DE ENERGIA | Ataque | 19 | 19 | 39 | Drain 35; Paralyze 20 (15%), 1–2 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | RECARGAR | Defensa | 8 | 35 | 24 | Adrenalin 15, 1–3 t; Purify 100 |
| Defense3 | MANTA ELECTRICA | Defensa | 19 | 40 | 40 | Heal 20; Courage 20, 1 t; Hardness 20, 1 t; HP_regeneration 8, 1 t |

#### Transylian (`Transylian`)
Ratios: PV 86 · MP 50 · FUE 85 · DEF 80 · AGI 40 · valor oro 10 · valor XP 70 · prob. de aparecer 10 · nivel mínimo para aparecer como rival 6.
Cómo se obtiene: premio Tournament3. XP al obtenerlo: 0 (nivel 1). Sonido al recibir golpe: `Frankillora`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 7.7 | 0 | — |
| Attack2 | PUÑOS ELECTRICOS | Ataque | 1 | 10 | 15 | Weakening 10 (25%), 2–4 t; Wipe 10; Poison 8 (20%), 1–3 t |
| Attack3 | TECNOQUINESIS | Ataque | 10 | 13.5 | 30 | Taunt 15 (25%), 1–3 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | FURIA | Defensa | 6 | 35 | 14 | Courage 20, 1 t |
| Defense3 | MAGNETISMO | Defensa | 12 | 40 | 30 | Purify 15; Heal 25 |

#### Vaxasaurio (`Vaxasauriano`)
Ratios: PV 100 · MP 75 · FUE 100 · DEF 90 · AGI 75 · valor oro 20 · valor XP 90 · prob. de aparecer 15 · nivel mínimo para aparecer como rival 19.
Cómo se obtiene: tienda 5000 oro (nivel 22). XP al obtenerlo: 4665 (nivel 18). Sonido al recibir golpe: `dañovax`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | ONDA DE CHOQUE | Ataque | 5 | 10 | 15 | Weakening 10 (30%), 2–4 t |
| Attack3 | TERREMOTO | Ataque | 18 | 12.5 | 27 | Blind 15 (35%), 2–4 t |
| Attack4 | FUERZA AUMENTADA | Ataque | 20 | 15 | 40 | Paralyze 100, 1–2 t; Weakening 20 (45%), 2–4 t; Blind 20 (45%), 2–4 t; Brake 20 (45%), 2–4 t |
| Defense1 | BLOQUEO | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | RUGIDO | Defensa | 7 | 35 | 17 | Courage 15, 1 t; Purify 100 |
| Defense3 | CRECIMIENTO | Defensa | 18 | 40 | 40 | Courage 20, 1 t; Hardness 20, 1 t; Adrenalin 20, 1 t |

#### Necrofriggiano (`Necrofriggiano`)
Ratios: PV 87 · MP 56 · FUE 87 · DEF 73 · AGI 77 · valor oro 15 · valor XP 90 · prob. de aparecer 12 · nivel mínimo para aparecer como rival 14.
Cómo se obtiene: premio Tournament5. XP al obtenerlo: 1757 (nivel 13). Sonido al recibir golpe: `Necrodaño`.

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | PUÑETAZO | Ataque | 1 | 8 | 0 | — |
| Attack2 | EMBESTIDA | Ataque | 5 | 10 | 13 | Blind 10 (30%), 1–3 t |
| Attack3 | SUSPIRO DE HIELO | Ataque | 14 | 12 | 24 | Brake 15 (45%), 2–4 t |
| Attack4 | LLAMAS DE HIELO | Ataque | 16 | 14 | 35 | Brake 20 (60%), 1–2 t; Burn 10 (60%), 1–2 t; Taunt 10 (50%), 2–4 t |
| Defense1 | BLOQUEO | Defensa | 1 | 25 | 0 | Recharge 35 |
| Defense2 | IMPULSO | Defensa | 5 | 35 | 15 | Courage 10, 1 t |
| Defense3 | INVISIBILIDAD | Defensa | 17 | 30 | 24 | Purify 100; Hardness 10, 1 t |
| Defense4 | MURO DE HIELO | Defensa | 12 | 30 | 35 | Heal 30; Hardness 20, 1 t |

---

## 10. Torneos [config.json: tournaments]

| Torneo | Nombre | Requisitos | Equipo | Peleas | Premio final |
|---|---|---|---|---:|---|
| Tournament1 | TORNEO DE PEPTOS XI | nivel 1 | 1–1 | 2 | 100 oro, 30 XP, carta Card1, alien Gourmand |
| Tournament2 | TORNEO DE ARACNA | nivel 3, cuota 50 oro | 1–2 | 2 | 150 oro, 60 XP, carta Card2, ítem Heal_2 |
| Tournament3 | TORNEO DE TRANSYL | nivel 5, tener Aracnochimpance | 1–3 | 2 | 250 oro, 100 XP, carta Card3, ítem Switch, alien Transylian |
| Tournament4 | TORNEO DE METHANOS | nivel 7, cuota 250 oro | 1–3 | 3 | 500 oro, 140 XP, carta Card4, ítem Elixir |
| Tournament5 | TORNEO DE MYKDL'DY | nivel 10, cuota 350 oro, tener Pyronite | 1–3 | 3 | 700 oro, 800 XP, carta Card5, alien Necrofriggiano |
| Tournament6 | TORNEO DE TERMINUS III | nivel 13, cuota 700 oro | 1–3 | 3 | 1400 oro, 1000 XP, carta Card6, ítem Elixir, alien Tetramand |
| Tournament7 | TORNEO DE ANODYNE | nivel 16, cuota 900 oro, tener Tetramand | 1–4 | 4 | 2000 oro, 1500 XP, carta Card7, ítem Revive, alien Conductoid |
| Tournament8 | TORNEO DE VILGAXIA | nivel 20, cuota 1500 oro, tener Conductoid | 1–4 | 4 | 5000 oro, 4000 XP, carta Card8 |

Rivales por pelea (`Random` = alien aleatorio; entre paréntesis, fracción de entrenamiento FUE/DEF/AGI respecto al máximo):

- **Tournament1** — P1 [background1]: Random N1 · P2 [background1]: Gourmand N2
- **Tournament2** — P1 [background1]: Random N3, Random N3 · P2 [background1]: Random N4, Aracnochimpance N5
- **Tournament3** — P1 [background3]: Random N5 (0.1/0.1/0.1), Random N5 (0.1/0.1/0.1) · P2 [background3]: Random N5 (0.1/0.1/0.1), Random N6 (0.1/0.1/0.1), Transylian N7
- **Tournament4** — P1 [background3]: Random N7 (0.15/0.15/0.15), Random N7 (0.15/0.15/0.15), Random N7 (0.15/0.15/0.15) · P2 [background3]: Transylian N7 (0.2/0.2/0.2), Random N8, Random N8 (0.15/0.15/0.15) · P3 [background3]: Random N9 (0.25/0.3/0.25), Random N9 (0.3/0.25/0.3), Pyronite N10 (0.3/0.5/0.7)
- **Tournament5** — P1 [background2]: Random N9 (0.25/0.3/0.25), Random N10 (0.25/0.25/0.25), Random N10 (0.25/0.25/0.25) · P2 [background2]: Random N10 (0.35/0.35/0.35), Random N11 (0.35/0.35/0.35), Random N11 (0.35/0.35/0.35) · P3 [background2]: Random N12 (0.4/0.4/0.35), Random N12 (0.4/0.4/0.4), Necrofriggiano N13 (0.6/0.6/0.6)
- **Tournament6** — P1 [background2]: Random N13 (0.5/0.5/0.5), Random N13 (0.5/0.5/0.35), Random N14 (0.5/0.5/0.5) · P2 [background2]: Random N14 (0.5/0.5/0.5), Random N14 (0.5/0.5/0.5), Random N15 (0.5/0.6/0.5) · P3 [background2]: Random N15 (0.6/0.6/0.6), Random N15 (0.5/0.6/0.5), Tetramand N16 (0.7/0.7/0.7)
- **Tournament7** — P1 [background1]: Random N16 (0.65/0.65/0.65), Random N16 (0.65/0.65/0.65), Random N16 (0.65/0.65/0.65) · P2 [background1]: Random N17 (0.7/0.7/0.7), Random N17 (0.7/0.7/0.7), Random N17 (0.7/0.7/0.7) · P3 [background1]: Random N17 (0.8/0.8/0.8), Random N17 (0.8/0.8/0.8), Random N18 (0.8/0.8/0.8) · P4 [background1]: Random N18 (0.8/0.8/0.8), Random N18 (0.8/0.8/0.8), Random N18 (0.8/0.8/0.8), Conductoid N19 (0.85/0.85/0.85)
- **Tournament8** — P1 [background2]: Random N19 (0.8/0.8/0.8), Random N19 (0.8/0.8/0.8), Random N19 (0.8/0.8/0.8) · P2 [background2]: Random N19 (0.8/0.8/0.8), Random N20 (0.8/0.8/0.8), Random N20 (0.8/0.8/0.8), Random N20 (0.8/0.8/0.8) · P3 [background2]: Random N20 (0.8/0.8/0.8), Random N21 (0.8/0.85/0.85), Random N21 (0.85/0.85/0.85), Random N21 (0.85/0.85/0.85) · P4 [background2]: Random N21 (0.9/0.9/0.9), Random N22 (0.9/0.9/0.9), Random N23 (1/1/1), Vaxasauriano N25 (1.1/1.1/1.1)

Reglas [código: UITournamentSelection, UITeamSelection, UIFixture, Tournament]:

- **Requisitos:** nivel de jugador ≥ `level_req`; tener `alien_req`; oro ≥ `gold_req`. El aviso "Necesitas más oro" aparece si no alcanza.
- ⚠️ **Cuota:** `gold_req` se cobra al terminar la carga de **cada** pelea del torneo, no una sola vez, y el oro no baja de 0 [código: UILevelLoadingTransition.FadeOut → UITournamentSelection.ChargeFee; Player.gold]. Confirmado en el vídeo de pruebas (sección 16). El código incluye una ventana de compra de la entrada (`UIBuyConfirmation.SetUpBuyTournamentEntry`) que nunca se llama, lo que apunta a un cobro único como diseño previsto (sección 15).
- **Equipo:** entre `min_team_aliens` y `max_team_aliens`. Si hay `alien_req`, va fijo en la primera posición.
- **Cuadro:** hay `2^peleas` equipos. Los rivales reales son las peleas definidas; el resto del cuadro (líderes y relojes de los demás equipos, resultados entre ellos) es decorativo y aleatorio. El líder de cada equipo rival es su último alien; el tuyo es tu alien de mayor nivel.
- **Música:** `MusicTournament`; en la última pelea, `MusicTournamentFinal`.
- Insignias: ganar el primer torneo ("Primer paso") y ganar los 8 ("Campeón supremo").

---

## 11. Economía y otros sistemas

- **Tienda** [código: UIShop]: objetos y aliens con nivel de jugador requerido. Aliens a la venta: Insectoid, Nosedeenian y Splixson (200 oro, nivel 1), Aracnochimpance (300, nivel 5), Pyronite (900, nivel 10) y Vaxasauriano (5000, nivel 22). Un alien que ya tienes no se puede comprar.
- **Aliens obtenidos** llegan con la XP de `playeraliensoffset`: por ejemplo Pyronite con 583 XP (nivel 9). Los que no figuran ahí llegan con 0.
- **Medallas y cartas de héroe:** una por torneo ganado (Card1…Card8), visibles en el mapa y en la pantalla de cartas.
- **Relojes:** 8 (rojo, púrpura, amarillo y azul, cada uno en versión "maligno"). Solo cambian el color del Omnitrix que aparece en las animaciones.
- **Códigos** [código: CheatsManager]: cada clave `codes-<premio>` de `texts` lista códigos separados por comas, y el premio se codifica en el nombre de la clave (`codes-gold-500`, `codes-item-Heal_3-10`, `codes-alien-Transylian`, `codes-xp-2500`…). Cada código se canjea una sola vez y el premio se aplica al crear o continuar la partida. **En este build todas las listas están vacías**, así que ningún código funciona.
- **Insignias:** 6 definidas (Primer paso, Entrenador, Equipo completo, Maestro, Coleccionista, Campeón supremo). Se enviaban a la API de Cartoon Network y están desactivadas (`use_badges = false`).

---

## 12. Guardado original [código: Persistence y llamadas]

SharedObject local `galacticchampions`, una sola partida.

| Clave | Contenido |
|---|---|
| `playerWatch` | Reloj elegido (`Watch1`…`Watch8`) |
| `playerXP`, `playerGold` | XP y oro del jugador |
| `playerMedals` | Lista de cartas ganadas (`Card1`…) |
| `aliens` | Lista de ids de aliens del jugador, en orden de obtención |
| `alien<Id>info` | `{name, xp, tstr, tdef, tagl}` de cada alien |
| `inventory` | Lista `{id, amount}` |
| `tutorialFinished`, `tutorialSection` | Estado del tutorial |
| `newRewards` | Premios pendientes `{PXP, PGold, AXP, Medals, Alien, Item}` (listas separadas por comas o `"none"`) |
| `usedcodes`, `pendingcodes`, `pendingrewards` | Códigos canjeados y premios por aplicar |

Para el remake, el guardado `save_version: 1` debería contener exactamente esta información en JSON. Opcional: importar una partida de Flash (`.sol`) más adelante.

---

## 13. Controles

| Acción | Control original |
|---|---|
| Todo el juego (menús, mapa, combate, tienda) | Ratón: clic y *hover* (con sonidos de *rollover*) |
| Escribir un código | Teclado + Enter |
| Depuración (solo con flags) | Teclas 1–6 otorgan insignias de prueba; Q vuelve al menú |

En el remake se definen acciones de interfaz (aceptar, cancelar, navegar) en el mapa de entrada, para poder jugar con ratón, teclado/mando y, más adelante, táctil, sin cambiar la lógica.

---

## 14. Inventario de assets

### 14.1 SWF

| SWF | KB | Uso | Sprites | Imágenes | Textos |
|---|---:|---|---:|---:|---:|
| background1.swf | 767 | Fondo de combate 1 | 7 | 6 | 0 |
| background2.swf | 1740 | Fondo de combate 2 | 35 | 5 | 0 |
| background3.swf | 2851 | Fondo de combate 3 | 19 | 27 | 0 |
| battlehud.swf | 1657 | HUD de combate, menús, marcadores, FX | 291 | 151 | 45 |
| battlelostscreen.swf | 437 | Derrota (UIGameLost) | 23 | 9 | 5 |
| battlewonscreen.swf | 1105 | Victoria y XP (UIGameWon) | 295 | 23 | 17 |
| buyscreen.swf | 458 | Confirmar compra/entrenamiento (UIBuyConfirmation) | 48 | 38 | 10 |
| codescreen.swf | 374 | Pantalla de códigos (UICodeScreen) | 34 | 7 | 7 |
| exit.swf | 321 | Confirmar salida (UIExit) | 16 | 5 | 2 |
| firstalienconfirmation.swf | 573 | Confirmar primer alien | 126 | 16 | 9 |
| firstalienscreen.swf | 617 | Elegir primer alien | 127 | 17 | 10 |
| game.swf | 207 | Código + precargador | 62 | 4 | 2 |
| hud.swf | 50 | HUD general: pausa, sonido, ayuda, salir (HUDManager) | 32 | 4 | 2 |
| map.swf | 2050 | Mapa (UIMap) | 84 | 77 | 15 |
| mapreward.swf | 810 | Premios en el mapa (UIMapReward) | 42 | 45 | 18 |
| newgamewarningscreen.swf | 363 | Aviso de nueva partida | 20 | 5 | 5 |
| nogoldscreen.swf | 357 | Aviso sin oro (UINoGoldScreen) | 21 | 4 | 4 |
| shopscreen.swf | 522 | Tienda (UIShop) | 82 | 55 | 16 |
| sounds.swf | 1981 | 105 sonidos (MP3 22 kHz mono) | 0 | 0 | 0 |
| splash.swf | 2009 | Menú principal (UIMainMenu) | 45 | 40 | 7 |
| teamselectionscreen.swf | 1052 | Armar equipo (UITeamSelection) | 318 | 45 | 19 |
| tournamentcardsscreen.swf | 887 | Cartas de héroe (medallas) | 37 | 21 | 12 |
| tournamentfixture.swf | 1595 | Cuadro del torneo (UIFixture) | 54 | 36 | 9 |
| tournamentselection.swf | 1823 | Selección de torneo | 237 | 58 | 13 |
| trainaliensscreen.swf | 1059 | Entrenamiento (UIAlienTraining) | 312 | 36 | 18 |
| transitions.swf | 1245 | Transiciones y pantalla de carga/VS | 310 | 29 | 14 |
| tutorial.swf | 386 | Tutorial (pasos y Ben) | 36 | 18 | 9 |
| watchselectionscreen.swf | 894 | Selección de reloj | 40 | 29 | 5 |
| aliens/*.swf (11) | 3379 | Animaciones de cada alien (`AlienView`) | 951 | 21 | 0 |

Las animaciones son vectoriales, con muchos clips anidados. Exportadas como PNG a escala 2 son unos 38.000 fotogramas en total, incluidos clips internos. Solo se necesitan los clips enlazados (unos 16.000 fotogramas).

### 14.2 Animaciones de los aliens [SWF: AlienView]

Cada `aliens/<id>.swf` contiene la clase `players.aliens.AlienView`, con 14 fotogramas etiquetados. Cada uno muestra un clip, y el código salta a la etiqueta del estado (sección 6.4). Los clips internos se llaman `buzzshock*` en todos los aliens porque usaron a Buzzshock como plantilla. Solo hay **dos animaciones de ataque por alien** (A y B), compartidas entre las cuatro habilidades de ataque.

Número de fotogramas a 30 fps. Entre paréntesis, el fotograma en que se dispara `attackImpact`. Todas las animaciones lanzan su evento de fin (`enterEnd`, `outEnd`, `attackEnd`, `hitEnd`, `missEnd`, `killEnd`) en el último fotograma, salvo esquivar de Vaxasauriano (fotograma 47 de 52).

| Alien | Entrada | Salida | Reposo | Reposo afectado | Ataque A | Ataque B | Guardia | Bloqueo | Golpe | Golpe por efecto | Esquivar | Derrota | Ataques A / B |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| aracnochimpance | 45 | 17 | 55 | 38 | 62 (impacto 38, 56) | 45 (impacto 16, 37) | 55 | 16 | 18 | 18 | 35 | 57 | A = Attack1 y 3 · B = Attack2 y 4 |
| conductoid | 49 | 17 | 70 | 36 | 73 (impacto 33) | 27 (impacto 13) | 27 | 18 | 20 | 18 | 36 | 51 | A = Attack1 y 2 · B = Attack3 y 4 |
| gourmand | 49 | 17 | 70 | 36 | 73 (impacto 33) | 27 (impacto 13) | 27 | 17 | 20 | 18 | 36 | 51 | A = Attack1 y 3 · B = Attack2 y 4 |
| insectoid | 49 | 17 | 70 | 36 | 73 (impacto 33) | 37 (impacto 22) | 27 | 17 | 20 | 18 | 36 | 51 | A = Attack1 y 3 · B = Attack2 y 4 |
| necrofriggiano | 49 | 20 | 70 | 36 | 78 (impacto 38) | 47 (impacto 25) | 27 | 17 | 20 | 18 | 36 | 51 | A = Attack1 y 2 · B = Attack3 y 4 |
| nosedeenian | 49 | 17 | 70 | 36 | 73 (impacto 33) | 27 (impacto 13) | 27 | 17 | 20 | 18 | 36 | 51 | A = Attack1 y 3 · B = Attack2 y 4 |
| pyronite | 49 | 21 | 70 | 47 | 58 (impacto 21) | 45 (impacto 20) | 29 | 17 | 21 | 18 | 36 | 51 | A = Attack1 y 3 · B = Attack2 y 4 |
| splixson | 49 | 17 | 70 | 36 | 73 (impacto 33) | 43 (impacto 24) | 27 | 17 | 20 | 18 | 36 | 51 | A = Attack1 y 3 · B = Attack2 y 4 |
| tetramand | 49 | 17 | 101 | 40 | 73 (impacto 33) | 40 (impacto 18) | 35 | 17 | 20 | 18 | 36 | 55 | A = Attack1 y 3 · B = Attack2 y 4 |
| transylian | 49 | 24 | 69 | 39 | 86 (impacto 37) | 45 (impacto 22) | 32 | 17 | 18 | 18 | 36 | 51 | A = Attack1 y 2 · B = Attack3 y 4 |
| vaxasauriano | 48 | 19 | 70 | 60 | 70 (impacto 26) | 48 (impacto 20) | 27 | 17 | 20 | 18 | 52 | 51 | A = Attack1 y 2 · B = Attack3 y 4 |

Cada clip incluye una sombra en una capa aparte y un `OmnitrixLogo` cuyo color depende del reloj. Etiquetas internas del `AlienView`: `enter`, `out`, `idle`, `idlePoison`, `attack1`–`attack4`, `hitted`, `killed`, `miss`, `defenseIdle`, `defend`, `poisonHitted`.

### 14.3 Sonidos [SWF: sounds.swf]

105 sonidos MP3, 22 050 Hz, mono, unos 414 s en total. El volumen de cada uno sale de `config.xml: Volume_<id>`.

- **Música y bucles** (10): `GameOverFx` 42,67 s, `MusicBattle` 56,28 s, `MusicFixture` 34,91 s, `MusicMap` 32,0 s, `MusicScreens` 23,7 s, `MusicSilence` 1,0 s, `MusicSplash` 22,15 s, `MusicTournament` 48,0 s, `MusicTournamentFinal` 41,14 s, `VersusScreenLoop` 12,0 s.
- **Aliens: ataques y daño (referenciados en `config.json`)** (33): `dañovax` 0,61 s, `Feed1` 2,72 s, `Feed2` 1,14 s, `Feedllora` 0,56 s, `Frank1` 3,19 s, `Frank2` 1,46 s, `Frankillora` 0,76 s, `Goudaño` 0,66 s, `GourAttack1` 2,61 s, `GourAttack2` 0,68 s, `InsectoidAttack1` 2,66 s, `InsectoidAttack2` 1,1 s, `Insectoiddaño` 0,51 s, `Necro1` 2,82 s, `Necro2` 1,52 s, `Necrodaño` 0,75 s, `Nodaño` 0,72 s, `NosedeenianAttack1` 2,72 s, `NosedeenianAttack2` 0,84 s, `Piro1` 1,99 s, `Piro2` 1,72 s, `pirodaño` 0,68 s, `Spider1` 2,14 s, `Spider2` 1,46 s, `Spiderdaño` 0,43 s, `Splixdaño` 0,46 s, `splixsionarañazo` 2,82 s, `splixsonclonacion` 1,99 s, `Tetra1` 2,77 s, `Tetra2` 1,25 s, `Tetrallora` 0,58 s, `vax1` 2,51 s, `vax2` 1,83 s.
- **Interfaz y combate (referenciados en el código)** (54): `ActionButtonsIn` 0,45 s, `AlienDefeated` 1,81 s, `AlienEntrance` 1,84 s, `AlienExit` 0,61 s, `AlienMarkerSnd` 0,47 s, `AlienRollOver` 0,29 s, `AlienSelected` 0,91 s, `AttackHit` 0,52 s, `AttackHitDefense` 0,47 s, `AttackMissed` 0,69 s, `BarDownSnd` 0,53 s, `BarUpSnd` 0,6 s, `BurnFxOnAlienSnd` 1,14 s, `ClickOmnitrix` 0,45 s, `ClickSnd` 0,2 s, `CodeCorrect` 0,35 s, `CodeError` 0,41 s, `FirstAlienConfirmationFadeInSnd` 0,44 s, `FirstAlienFadeInSnd` 1,28 s, `FxOnAlienSnd` 0,91 s, `FxPositiveNegativeOut` 0,21 s, `IntroSplash` 0,89 s, `MapFadeInSnd` 1,6 s, `MapOpenFightSnd` 0,92 s, `MapOpenShopSnd` 0,92 s, `MapOpenTournamentSnd` 1,14 s, `MapOpenTrainingSnd` 0,92 s, `MapPopUpCloseSnd` 1,32 s, `MapRewardFlySnd` 0,48 s, `MapRewardLandedSnd` 1,57 s, `MapRollOverAreaSnd` 0,45 s, `MapRollOverCardsSnd` 0,23 s, `MenuFadeIn` 0,79 s, `OmnitrixStartUp` 0,78 s, `PoisonFxOnAlienSnd` 0,71 s, `Rewardfadein` 0,79 s, `RollOverAtkDefItemBtnSnd` 0,26 s, `RollOverCardSnd` 0,64 s, `RollOverOmnitrix` 0,41 s, `RollOverSnd` 0,26 s, `RollOverWatchSnd` 0,27 s, `ScrollDownBtnSnd` 0,12 s, `ScrollUpBtnSnd` 0,12 s, `ShopBuyItemSnd` 0,34 s, `SkillAnnouncement` 1,43 s, `TeamSelectionDeleteSnd` 0,2 s, `TrainingStatSnd` 1,41 s, `TutorialArrowSnd` 1,06 s, `TutorialBenIn` 0,79 s, `TutorialBenOut` 0,35 s, `TutorialTextIn` 0,21 s, `UpDownBtnSnd` 0,12 s, `VersusScreen` 6,02 s, `WatchSelectedSnd` 0,45 s.
- **Voces de Ben en el tutorial (referenciadas en `config.xml`)** (6): `TutorialBenVoice1` 0,71 s, `TutorialBenVoice2` 1,05 s, `TutorialBenVoice3` 0,93 s, `TutorialBenVoice4` 1,36 s, `TutorialBenVoice5` 1,06 s, `TutorialBenVoice6` 1,02 s.
- **Sin referencia en `game.swf` (se disparan desde líneas de tiempo de las pantallas)** (2): `TransitionFadeIn` 0,19 s, `TransitionFadeOut` 0,19 s.

Música por contexto: `MusicSplash` (menú), `MusicMap` (mapa), `MusicScreens` (tras ganar una pelea), `MusicBattle` (pelea rápida), `MusicTournament` y `MusicTournamentFinal` (torneo), `MusicFixture` (cuadro), `GameOverFx` (derrota), `VersusScreen`/`VersusScreenLoop` (carga/VS).

### 14.4 Fuentes

Incrustadas en las SWF: Aldo the Apache, Arial, Arial Black, DIN Next LT Pro (Black, Bold, Condensed, Heavy, Italic, Medium Condensed…), Helvetica, Stroke Regular y THURSTON_erc. JPEXS solo extrae los glifos que usa cada texto, y DIN Next y Helvetica son fuentes comerciales. Habrá que decidir si se usan las extraídas o sustitutas libres equivalentes.

### 14.5 Fondos

`background1`, `background2` y `background3`: escenarios de combate. Cada torneo fija el suyo por pelea; la pelea rápida elige uno al azar.

### 14.6 Textos

`texts-eng.xml` contiene los textos en español pese a su nombre (`config.xml: language = eng`). Incluye nombres de aliens, habilidades, objetos, torneos, relojes y cartas, y los textos de cada pantalla y del tutorial. Las 15 especies sin arte tienen nombre pero no nombres de habilidades.

### 14.7 Resolución del arte y proporción 16:9

Datos medidos en las SWF, útiles para la resolución de 1920 × 1080 (D-017, P-014):

- **Vectorial:** los 11 aliens son vectoriales casi por completo: solo llevan imágenes pequeñas (54 × 120, 67 × 59, 130 × 108) y alguna mayor (828 × 237 en Conductoid, Nosedeenian y Transylian; 412 × 720 en Aracnochimpance). También lo son la mayoría de botones, barras y efectos de interfaz. Exportados a escala 2 se ven nítidos a 1080p.
- **Raster:** hay unas 830 imágenes incrustadas (24,7 megapíxeles en total), a la resolución original. Las grandes: fondos de combate 1 y 2 (850 × 550), mapa (850 × 896), menú principal y pantalla de carga (850 × 550), cuadro del torneo (850 × 550), ventanas emergentes (423 × 283), retratos de selección (292 × 478) y paneles de victoria y cartas (750 × 462). El **fondo de combate 3 ya viene a 1700 × 1100**, el doble.
- **Proporción:** el escenario original mide 850 × 550 (1,55:1). En los fondos de combate 1 y 3, el mapa y el menú, la capa de fondo mide exactamente 850 de ancho; en el fondo 2 se extiende 70 px más a la izquierda. Lo que sobresale del encuadre son elementos sueltos (nubes y objetos que cruzan, botones que entran deslizándose) y algunas capas de primer plano del fondo 3 (hasta −134…1004). **Ningún fondo cubre el ancho 16:9**: escalado a 1080 px de alto, el encuadre original ocupa 1669 px y quedan dos franjas laterales de unos 125 px.

---

## 15. Comportamientos dudosos del original

Las decisiones están en `DECISIONES.md`. "Replicar" significa mantenerlo tal cual en la Fase 1, detrás de una opción de datos que permita cambiarlo después.

| # | Comportamiento | Dónde | Decisión |
|---|---|---|---|
| B1 | Los cambios de stats (Valor, Dureza, Adrenalina, Ceguera, Debilitar, Freno) nunca se retiran durante la pelea; expirar, Purify o Wipe solo quitan el icono | `Effect_*.Unaffect` | Replicar; la variante que los retira queda programada y desactivada (D-012) |
| B2 | El oro de recompensa se multiplica por la bonificación de XP; Bonus de oro no hace nada | `Battle.GetRewards` | Corregir (D-013) |
| B3 | La cuota del torneo se cobra en cada pelea (confirmado en el vídeo, sección 16) | `UILevelLoadingTransition.FadeOut` | Propuesta: corregir con un cobro único al entrar; opción en datos para replicar el original. Pendiente de visto bueno (P-005) |
| B4 | La Invulnerabilidad deja pasar 1 de daño (mínimo 1) | `BattleState_Attack` | Replicar (D-014) |
| B5 | La IA puede quedarse en un bucle infinito si no tiene ninguna acción posible | `AIPlayer.ChooseAction` | Corregir: cambia de alien y, si no puede, usa Amber Ogía de emergencia (D-015) |
| B6 | La IA nunca usa objetos | `AIPlayer` | Replicar en la Fase 1; candidata a mejora en la Fase 4 (salvo la emergencia de D-015) |
| B7 | El texto de Drain dice "Limpieza", igual que Wipe | `texts-eng.xml` | Corregir el texto (no afecta a la mecánica) |
| B8 | `availablealienslist` se comprueba buscando el id como subcadena | `AlienInfoFactory` | Usar comparación exacta (mismo resultado con los ids actuales) |
| B9 | Si hacen falta más rivales aleatorios que candidatos (por ejemplo, pelea rápida con 4 aliens cuando tu nivel máximo es 1–2 y solo hay 3 candidatos), el sorteo no asigna alien y la carga de la pelea probablemente falla | `AlienInfoFactory.GetQuickFightAliensInfo` | Corregir: se permite repetir solo cuando se agotan los candidatos (D-016) |

---

## 16. Pruebas en el juego original

Hechas por el director del proyecto el 2026-10-23 con el juego original en Flash Player 32. Vídeo en dos partes (`gc_parte_1.mp4` y `gc_parte_2.mp4`); los tiempos indican minuto:segundo de cada parte.

| # | Prueba | Resultado |
|---|---|---|
| 1 | Torneo 2 (cuota 50): oro antes, durante y después (B3) | **Se cobra en cada pelea.** Parte 1, 4:24: 69 de oro antes de entrar. Parte 2, 4:43: al volver al mapa tras ganarlo, 0 de oro antes de los premios (69 → 19 → 0, el oro no baja de 0); tras la ventana de oro, 345 (4:49). Con un cobro único habría quedado en 19 + 345 = 364 |
| 2 | Valor con Fuerza Tiranopede: ¿la FUE vuelve a su valor? (B1) | **No vuelve.** Parte 2, 3:13–3:19: FUERZA 28/33 → 33/33 (+5); sigue en 33/33 a los 3:40, 4:01 y 4:21, varios turnos después. La AGILIDAD baja 27 → 22 → 17 por el Freno del Aracnochimpance rival y tampoco se recupera |
| 3 | Duración de la presentación de habilidades, textos y barras | Tiempos sacados del código y del SWF, en la sección 6.4. En el vídeo, la presentación dura 1,3–1,4 s (parte 2, 4:03,9–4:05,2), como indica el código (1,40 s) |
| 4 | ¿El alien que entra tras una derrota actúa en ese mismo turno? | **Sí.** Parte 2, 0:04–0:10 en el lado del jugador y 0:34–0:36 en el de la IA |
| 5 | Ventanas de premios al volver al mapa tras ganar un torneo | Una ventana por premio, en este orden: XP de jugador → oro → carta → alien → objeto. El contador de oro del mapa se actualiza al cerrar la ventana de oro. Torneo 1 (parte 1, 3:40–3:50): XP 58, oro 136 (8 → 144), carta, alien Gourmand y después el mensaje del tutorial. Torneo 2 (parte 2, 4:44–4:52): XP 223, oro 345 (0 → 345), carta y objeto Heal_2 |
| 6 | Pelea rápida con 4 aliens de nivel 1–2 (B9) | No grabada. No hace falta: D-016 corrige el caso sea cual sea el resultado |

Otras comprobaciones del vídeo, todas coinciden con las fórmulas de la sección 5:

- Pelea rápida ganada: 6 XP de jugador y 8 de oro.
- Torneo 1: 58 XP de jugador y 136 de oro. Torneo 2: 223 XP (56 + 107 + 60) y 345 de oro (72 + 123 + 150): recompensas de cada pelea × 1,5 más el premio final.
- Nivel de jugador "LVL 3 · 1/90" con 64 XP: el nivel 3 empieza en 63 XP y el 4 en 153.
- Panel de stats de Splixson N4: FUERZA 23 + 5 entrenados = 28/33, DEFENSA 23/33, AGILIDAD 27/39.

---

## 17. Vectores de prueba

Calculados con una implementación de referencia de las fórmulas de la sección 5. Serán los primeros tests de GUT en la Fase 1.

| Caso | Resultado esperado |
|---|---|
| Insectoid jugador N1 | PV 21, MP 17, FUE 13, DEF 15, AGI 13; máx. entrenable 2/2/2 |
| Insectoid rival N1 (reducción 0.5/1/0.6) | PV 21, MP 17, FUE 6, DEF 15, AGI 7; máx. entrenable 1/2/1 |
| Insectoid jugador N5 | PV 44, MP 34, FUE 26, DEF 30, AGI 26; máx. entrenable 13/15/13 |
| Insectoid rival N5 (0.8/0.9/1) | PV 44, MP 34, FUE 21, DEF 27, AGI 26 |
| Pyronite N10 (jugador o rival) | PV 64, MP 54, FUE 54, DEF 50, AGI 57; máx. entrenable 33/31/36 |
| Vaxasauriano N25 | PV 234, MP 157, FUE 154, DEF 138, AGI 115; máx. entrenable 112/100/84 |
| Insectoid J N1, Arañar (7.4) → Insectoid rival N1 | Daño 6; crítico 11; con defensa del 55 %: 2. Esquivar 5 %, crítico 13 % |
| Pyronite J N10, Ciclón de fuego (12.8) → Tetramand rival N10 | Daño 23; crítico 37. Esquivar 5 %, crítico 17 % |
| Pelea rápida ganada contra 1 Insectoid N1 | 8 oro, 6 XP de jugador, 6 XP repartida entre tus aliens |
| Pelea de torneo ganada contra Pyronite N10 | 150 oro, 150 XP |
| Niveles | Alien: 5 XP → N1, 6 → N2, 583 → N9. Jugador: 17 XP → N1, 18 → N2 |

---

## Anexo A. Aliens definidos solo en datos (sin arte)

Estas 15 especies existen en `config.json` con stats y habilidades completas, pero no tienen SWF de animación, nombres de habilidades ni sonidos. Su `alienlevelreq` es enorme, así que nunca aparecen como rivales, no se venden, no son premio y no están en `availablealienslist`. El orden de esta lista sigue `config.json`. Los nombres visibles salen de `texts` (`<Id>Name`).

#### GeocheloneAerio (`GeocheloneAerio`)
Ratios: PV 100 · MP 51 · FUE 60 · DEF 100 · AGI 30 · valor oro 16 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 17.000.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.5 | 0 | — |
| Attack2 | — | Ataque | 7 | 11.4 | 12 | Brake 10 (25%), 1–3 t; Wipe 10 (25%) |
| Attack3 | — | Ataque | 9 | 14 | 28 | Trapped 40 (50%), 2–3 t; Drain 30 |
| Defense1 | — | Defensa | 1 | 55 | 0 | Recharge 30 |
| Defense2 | — | Defensa | 5 | 55 | 15 | Hardness 10, 2–4 t |
| Defense3 | — | Defensa | 10 | 55 | 23 | HP_regeneration 20, 2–4 t |
| Defense4 | — | Defensa | 18 | 70 | 38 | Hardness 15, 1–3 t; Heal 50 |

#### Ectonurite (`Ectonurite`)
Ratios: PV 71 · MP 70 · FUE 63 · DEF 65 · AGI 72 · valor oro 16 · valor XP 60 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 1.000.000.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 5 | 10.4 | 17 | Poison 12 (35%), 2–3 t; Wipe 100 (30%) |
| Attack3 | — | Ataque | 10 | 12.5 | 23 | Drain 25 (50%) |
| Attack4 | — | Ataque | 15 | 15 | 36 | Paralyze 40 (30%), 1–3 t; Poison 12, 2–4 t |
| Defense1 | — | Defensa | 1 | 30 | 0 | Recharge 45 |
| Defense2 | — | Defensa | 7 | 30 | 14 | HP_regeneration 20, 2–3 t |
| Defense3 | — | Defensa | 12 | 35 | 27 | Adrenalin 15, 1 t; Courage 15, 1 t |

#### Talpaedan (`Talpaedan`)
Ratios: PV 85 · MP 48 · FUE 85 · DEF 68 · AGI 55 · valor oro 16 · valor XP 65 · prob. de aparecer 10 · nivel mínimo para aparecer como rival nunca (valor 1.800.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.3 | 0 | — |
| Attack2 | — | Ataque | 5 | 10 | 15 | — |
| Attack3 | — | Ataque | 12 | 12 | 23 | Blind 15 (35%), 1–3 t |
| Attack4 | — | Ataque | 18 | 15 | 37 | Trapped 100, 1–3 t |
| Defense1 | — | Defensa | 1 | 30 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 7 | 35 | 13 | Courage 15, 1–3 t |
| Defense3 | — | Defensa | 10 | 35 | 20 | Hardness 20, 1–3 t |

#### Pelarota Alburiano (`PelarotaAlburiano`)
Ratios: PV 90 · MP 40 · FUE 58 · DEF 90 · AGI 63 · valor oro 16 · valor XP 90 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 20.000.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 3 | 10 | 10 | Blind 12 (30%), 1–3 t |
| Attack3 | — | Ataque | 9 | 14 | 23 | Brake 10 (40%), 2–4 t; Blind 10 (40%), 2–4 t; Weakening 10 (40%), 2–4 t |
| Defense1 | — | Defensa | 1 | 45 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 5 | 45 | 14 | Hardness 10, 2–4 t |
| Defense3 | — | Defensa | 12 | 55 | 25 | HP_regeneration 20, 2–5 t; Purify 100 |
| Defense4 | — | Defensa | 18 | 60 | 33 | Heal 50; Hardness 25, 1 t |

#### Appoplexian (`Appoplexian`)
Ratios: PV 70 · MP 46 · FUE 80 · DEF 60 · AGI 85 · valor oro 16 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 1.700.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 5 | 11.4 | 17 | Blind 10 (35%), 1–3 t |
| Attack3 | — | Ataque | 10 | 14.5 | 24 | Weakening 18 (60%), 1–3 t |
| Defense1 | — | Defensa | 1 | 35 | 0 | Recharge 30 |
| Defense2 | — | Defensa | 7 | 35 | 15 | Courage 15, 1 t |
| Defense3 | — | Defensa | 12 | 35 | 23 | Adrenalin 20, 1 t |

#### Kinceleran (`Kinceleran`)
Ratios: PV 50 · MP 50 · FUE 50 · DEF 65 · AGI 100 · valor oro 16 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 6.000.000.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 8.1 | 0 | — |
| Attack2 | — | Ataque | 5 | 11.7 | 14 | Brake 10 (30%), 1–3 t |
| Attack3 | — | Ataque | 8 | 13.2 | 19 | Weakening 12 (35%), 1–3 t |
| Attack4 | — | Ataque | 10 | 16 | 32 | Brake 15, 1–3 t; Paralyze 15 (30%), 1–2 t |
| Defense1 | — | Defensa | 1 | 30 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 6 | 30 | 13 | Adrenalin 10, 1 t |
| Defense3 | — | Defensa | 8 | 30 | 27 | HP_regeneration 30, 2–5 t; Purify 100 |

#### Gimlinopithecus (`Gimlinopithecus`)
Ratios: PV 73 · MP 40 · FUE 84 · DEF 84 · AGI 73 · valor oro 8 · valor XP 45 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 2.600.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.5 | 0 | — |
| Attack2 | — | Ataque | 5 | 10.2 | 9 | Blind 10 (20%), 1–3 t |
| Attack3 | — | Ataque | 13 | 12.4 | 15 | Weakening 15 (35%), 1–3 t |
| Attack4 | — | Ataque | 18 | 15 | 27 | Weakening 20 (50%), 1–2 t; Taunt 100 (35%), 1–2 t |
| Defense1 | — | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 1 | 35 | 14 | Hardness 10, 1 t |
| Defense3 | — | Defensa | 11 | 35 | 21 | Courage 15, 2–3 t |
| Defense4 | — | Defensa | 20 | 40 | 32 | Heal 20; Adrenalin 15, 1–3 t; Purify 100 |

#### Segmentasapien (`Segmentasapien`)
Ratios: PV 82 · MP 47 · FUE 60 · DEF 65 · AGI 61 · valor oro 16 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 1.300.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 8 | 0 | — |
| Attack2 | — | Ataque | 6 | 12.5 | 11 | Brake 10 (35%), 2–4 t |
| Attack3 | — | Ataque | 12 | 16 | 27 | Blind 15 (40%), 2–4 t; Brake 15 (40%), 2–4 t |
| Defense1 | — | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 4 | 35 | 12 | Hardness 15, 1 t |
| Defense3 | — | Defensa | 15 | 40 | 18 | HP_regeneration 20, 2–4 t |
| Defense4 | — | Defensa | 19 | 40 | 29 | Hardness 25, 1 t; Heal 30 |

#### Terradino (`Terradino`)
Ratios: PV 67 · MP 61 · FUE 77 · DEF 63 · AGI 73 · valor oro 16 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 320.000.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.5 | 0 | — |
| Attack2 | — | Ataque | 7 | 12 | 16 | Blind 20 (45%), 2–4 t |
| Attack3 | — | Ataque | 15 | 15 | 29 | Wipe 10; Taunt 10 (50%), 1–2 t |
| Defense1 | — | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 7 | 35 | 12 | Adrenalin 15, 1 t |
| Defense3 | — | Defensa | 17 | 35 | 20 | Courage 20, 1 t |

#### Methanosian (`Methanosian`)
Ratios: PV 77 · MP 68 · FUE 79 · DEF 75 · AGI 81 · valor oro 25 · valor XP 45 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 3.500.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 5 | 10.2 | 18 | Burn 15 (35%), 2–4 t |
| Attack3 | — | Ataque | 9 | 13.4 | 27 | Blind 10 (45%), 2–4 t; Burn 10 (35%), 2–4 t |
| Attack4 | — | Ataque | 15 | 16 | 40 | Trapped 100, 1–3 t; Burn 15, 2–4 t |
| Defense1 | — | Defensa | 1 | 30 | 0 | Recharge 40 |
| Defense2 | — | Defensa | 3 | 30 | 18 | HP_regeneration 20, 2–4 t |
| Defense3 | — | Defensa | 13 | 30 | 27 | Hardness 15, 1 t; Heal 30 |

#### Orishan (`Orishan`)
Ratios: PV 71 · MP 52 · FUE 74 · DEF 64 · AGI 80 · valor oro 15 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 150.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 5 | 12.2 | 13 | Weakening 10 (45%), 2–4 t |
| Attack3 | — | Ataque | 10 | 15 | 30 | Taunt 10 (50%), 1–2 t; Weakening 15 (60%), 2–4 t; Brake 15 (60%), 2–4 t |
| Defense1 | — | Defensa | 1 | 25 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 3 | 30 | 13 | Hardness 10, 1 t |
| Defense3 | — | Defensa | 7 | 30 | 27 | Courage 15, 1 t; Adrenalin 10, 1 t |

#### ThepKhufan (`ThepKhufan`)
Ratios: PV 75 · MP 46 · FUE 65 · DEF 50 · AGI 79 · valor oro 8 · valor XP 45 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 800.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 3 | 10.7 | 10 | Brake 10 (50%), 2–4 t |
| Attack3 | — | Ataque | 6 | 13.5 | 20 | Trapped 10 (30%), 1–3 t; Brake 15 (50%), 2–4 t |
| Defense1 | — | Defensa | 1 | 30 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 3 | 35 | 12 | Hardness 10, 1 t |
| Defense3 | — | Defensa | 8 | 35 | 17 | HP_regeneration 20, 2–4 t |

#### Aerofibio (`Aerofibio`)
Ratios: PV 67 · MP 70 · FUE 61 · DEF 52 · AGI 91 · valor oro 12 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 17.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 5 | 11.2 | 15 | Blind 15 (35%), 2–4 t |
| Attack3 | — | Ataque | 8 | 14.5 | 32 | Blind 20 (30%), 1–3 t; Weakening 20 (50%), 2–4 t |
| Defense1 | — | Defensa | 1 | 25 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 5 | 35 | 10 | Courage 15, 1 t |
| Defense3 | — | Defensa | 10 | 30 | 25 | Hardness 20, 1–3 t; Adrenalin 20, 1 t |

#### Loboan (`Loboan`)
Ratios: PV 95 · MP 49 · FUE 61 · DEF 60 · AGI 50 · valor oro 12 · valor XP 65 · prob. de aparecer 15 · nivel mínimo para aparecer como rival nunca (valor 800.000.000.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.8 | 0 | — |
| Attack2 | — | Ataque | 3 | 10 | 12 | Weakening 15 (35%), 2–4 t |
| Attack3 | — | Ataque | 5 | 12.5 | 21 | Blind 15 (35%), 1–3 t |
| Attack4 | — | Ataque | 8 | 14.6 | 35 | Paralyze 10 (35%), 1–2 t; Weakening 20 (50%), 2–4 t |
| Defense1 | — | Defensa | 1 | 35 | 0 | Recharge 35 |
| Defense2 | — | Defensa | 7 | 35 | 17 | Courage 5, 1 t; Hardness 5, 1 t; Adrenalin 5, 1 t |
| Defense3 | — | Defensa | 10 | 40 | 28 | Heal 30; HP_regeneration 20, 2–4 t |

#### Galilean (`Galilean`)
Ratios: PV 95 · MP 67 · FUE 80 · DEF 80 · AGI 58 · valor oro 25 · valor XP 90 · prob. de aparecer 8 · nivel mínimo para aparecer como rival nunca (valor 4.000.000).

| Habilidad | Nombre en el juego | Tipo | Nivel | Poder | MP | Efectos |
|---|---|---|---:|---:|---:|---|
| Attack1 | — | Ataque | 1 | 7.5 | 0 | — |
| Attack2 | — | Ataque | 10 | 10.2 | 17 | Brake 15 (15%), 2–4 t |
| Attack3 | — | Ataque | 17 | 12.3 | 25 | Blind 20 (25%), 2–4 t |
| Attack4 | — | Ataque | 20 | 14 | 40 | Trapped 10 (50%), 1–2 t; Weakening 15 (25%), 2–4 t; Blind 15 (25%), 2–4 t; Brake 15 (25%), 2–4 t |
| Defense1 | — | Defensa | 1 | 35 | 0 | Recharge 40 |
| Defense2 | — | Defensa | 10 | 35 | 19 | Hardness 15, 1 t; Heal 15 |
| Defense3 | — | Defensa | 18 | 40 | 35 | Heal 25; Courage 18, 1 t |
