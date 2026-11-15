class_name SkillDisplayer
extends RefCounted
## Cartel de la habilidad que usa un alien (SkillDisplayer del original; hito 5).
##
## Es el clip SkillDisplayerAsset, con un cartel por tipo de habilidad y jugador (attackP1,
## attackP2, defenseP1 y defenseP2). Al usar una habilidad se ve el suyo con el nombre de la
## habilidad y la cara del alien atacando o defendiendo (el arte [constant ArtRoles.HUD_ATTACK_FACE]
## o [constant ArtRoles.HUD_DEFENSE_FACE] del alien, D-047), y al terminar llama a su función.

const SCENE: String = "res://assets/sprites/ui/battlehud/skill_displayer_asset.tscn"
## Posición en el HUD, en unidades del escenario ((−321,5, 243,45) px).
const POSITION: Vector2 = Vector2(-643.0, 486.9)

## El clip SkillDisplayerAsset.
var view: FlashClip

var _container: Node2D
var _on_complete: Callable = Callable()


func _init(container: Node2D) -> void:
	_container = container
	view = (load(SCENE) as PackedScene).instantiate() as FlashClip
	view.name = "SkillDisplayerAsset"
	view.visible = false
	view.position = POSITION
	view.flash_event.connect(_on_view_event)
	# Se crea ya dentro del HUD (así empieza como lo creaba el original) y se oculta cuando
	# termina, en vez de sacarlo.
	_container.add_child(view)
	for child: Node2D in view.get_timeline_children():
		if child is FlashClip:
			(child as FlashClip).stop()


## Muestra el cartel de la habilidad [param skill] de [param alien] (del jugador [param player]) y
## llama a [param on_done] al terminar (ShowSkill).
func show_skill(skill: SkillData, player: int, alien: AlienData, on_done: Callable = Callable()) -> void:
	_on_complete = on_done
	var chosen_name := StringName(("attack" if skill.is_attack() else "defense") + ("P1" if player == 1 else "P2"))
	var chosen := view.get_clip(chosen_name)
	for child: Node2D in view.get_timeline_children():
		child.visible = child == chosen
	chosen.get_clip(&"text").get_text(&"text_txt").text = tr_skill_name(skill).to_upper()
	var face_role := ArtRoles.HUD_ATTACK_FACE if skill.is_attack() else ArtRoles.HUD_DEFENSE_FACE
	FlashArt.set_piece(chosen.get_child_by_name(&"inner_mc"), alien.get_art(face_role) if alien != null else "")
	view.visible = true
	_container.move_child(view, -1)
	chosen.goto_and_play(2)
	AudioManager.play_sfx(&"SkillAnnouncement")


## Nombre visible de una habilidad.
static func tr_skill_name(skill: SkillData) -> String:
	return String(TranslationServer.translate(skill.name_key)) if not skill.name_key.is_empty() else String(skill.id)


func _on_view_event(event_name: StringName) -> void:
	if event_name != &"skillFinished":
		return
	view.visible = false
	if _on_complete.is_valid():
		var callback := _on_complete
		_on_complete = Callable()
		callback.call()
