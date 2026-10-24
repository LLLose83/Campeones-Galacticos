extends Node
## Red local (principio 7). Vacío a propósito hasta la Fase 6.
##
## Diseño previsto: servidor autoritativo con ENetMultiplayerPeer y descubrimiento de partidas
## en la LAN por broadcast UDP. El servidor resuelve el combate (res://logic/) y los clientes
## reproducen sus eventos; las decisiones de cada jugador viajan como [PlayerAction] a través
## de un InputProvider remoto.
