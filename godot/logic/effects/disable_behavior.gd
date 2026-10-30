@abstract
class_name DisableBehavior
extends EffectBehavior
## Efectos que impiden una acción al alien afectado mientras duran: Paralizado (atacar),
## Indefenso (defender) y Atrapado (cambiar de alien) (Effect_Paralyze, Effect_Taunt y
## Effect_Trapped; DISEÑO §7).
##
## Sus turnos se sortean al crear el efecto, como en el original: en el impacto del ataque, antes
## de tirar el crítico. Bloquean N − 1 turnos del afectado, porque el primer descuento llega en su
## E1, antes del menú. Que uno impida aplicar otro (Paralizado e Indefenso) está en los datos
## (EffectData.blocked_by).


## Acción que impide.
@abstract func _blocked_action() -> PlayerAction.Kind


func on_created(effect: BattleEffect, state: BattleState) -> void:
	effect.hits = roll_skill_turns(effect, state)


func blocks(action: PlayerAction.Kind) -> bool:
	return action == _blocked_action()
