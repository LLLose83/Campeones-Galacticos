# PLAN — Ports del juego nativo

| | |
|---|---|
| Estado | Aprobado por el director el 2027-01-01. Port 1.1.0 (Linux y Mac) entregado el mismo día; falta probarlo |
| Objetivo | El juego original en Windows, Linux, Mac y Android, con el mismo contenido y la misma sensación |
| Referencias | `DECISIONES.md` (D-064, D-065) · `CHANGELOG.md` · `PARIDAD.md` |

Después de estos ports empieza el remake (2.0.0), en su propia carpeta y repositorio. Lo primero será el sistema de actualizaciones.

| Versión | Plataforma | Qué incluye | Cómo se prueba | Estado |
|---|---|---|---|---|
| 1.0.0 | Windows | Fase 1 completa | — | Cerrada el 2026-12-29 |
| 1.1.0 | Linux | Presets, exportación desde Windows y LEEME | Linux Mint en VirtualBox, con aceleración 3D | Entregada; pendiente de tu prueba |
| 1.1.0 | Mac | App universal, sin la certificación de Apple, y atajo de pantalla completa | Alguien con una Mac: abrirla, jugar una pelea y mandar `godot.log` | Entregada **sin comprobar** |
| 1.2.0 | Android | Abajo | Un teléfono Android de verdad | Por empezar: necesita su propio plan aprobado |

## Port 1.1.0 · qué probar

**Linux** (máquina virtual):
- [ ] El `.tar.gz` se descomprime y el juego abre con doble clic.
- [ ] Se oyen la música y los sonidos.
- [ ] Partida nueva, una pelea completa, cerrar y «Continuar».
- [ ] Alt+Enter o F11: pantalla completa y vuelta a la ventana.

**Mac** (cuando haya una):
- [ ] Se abre después de autorizarlo en Ajustes del Sistema.
- [ ] Los aliens, los brillos y los fondos se ven como en Windows.
- [ ] Sonido, pelea completa, cerrar y «Continuar», y Control+Comando+F.
- [ ] La línea «Equipo» de `godot.log` dice `texturas bptc`. Si dice «sin comprimir», el juego gasta mucha más memoria.

## Port 1.2.0 · Android, lo que ya se sabe

- **Táctil:** unas 10 partes del juego muestran cosas al pasar el ratón (ficha de los objetos de la tienda, reloj de la muñeca, cartas…). En un teléfono hay que mostrarlas al tocar.
- **Memoria:** cada alien ocupa unos 100 MB de texturas, y una pelea de 4 contra 4 carga hasta 8. Hace falta una versión del arte a menor resolución.
- **Herramientas en tu PC:** OpenJDK 17 y el SDK de Android.
- **Falta saber:** con qué teléfono lo vas a probar.
