extends GutTest
## Grupos anidados en el arte convertido (D-050). Godot 4.7.2 no dibuja un grupo dentro de otro (se
## ve un rectángulo blanco), así que se recorren todas las escenas convertidas de Flash buscando
## clips que pueden dibujarse como grupo con otro posible grupo dentro. Cada caso tiene que estar
## resuelto: o el efecto del de fuera es solo una matriz de color (la reparte y no es un grupo) o
## es uno de los casos conocidos, en los que el de dentro se dibuja sin sus filtros mientras tanto.
## Si un arte nuevo trae otro caso, esta prueba lo dice.

const ART_ROOT := "res://assets/sprites"
const HUD_SCENE := "res://assets/sprites/ui/battlehud/hud_battle_asset.tscn"
## Clips que se dibujan como grupo y cuyos grupos de dentro pierden los filtros mientras tanto:
## - La luz del escenario 2 tiene un desenfoque con resplandor y, un instante cada 6,5 s, chispas con
##   su propio resplandor: se ven con el de la luz.
## - En la animación de la pantalla de carga, el contorno negro del alien (un resplandor) contiene una
##   sombra con fusión «multiplicar», y un clip con «multiplicar» contiene otro con «capa». Se ven sin
##   esas fusiones; comparado con JPEXS, la diferencia apenas se nota (hito 6).
## - En la pantalla VS (hito 6, parte 3), los seis rayos junto al «VS» (un resplandor amarillo)
##   contienen un rayo blanco con su propio resplandor: se ven con el amarillo. Son pequeños y duran
##   un instante.
const KNOWN_SUPPRESSING: Dictionary[String, Array] = {
	"res://assets/sprites/stages/background2/background_asset.tscn": [^"d44_clip55"],
	"res://assets/sprites/ui/screens/game/preloader_asset.tscn": [^"d5_clip138/d1_clip137", ^"d5_clip138/d91_clip74/d17_clip34/d3_clip28"],
	"res://assets/sprites/ui/screens/transitions/level_loading_transition_asset.tscn": [^"d12_clip1069", ^"d14_clip1069", ^"d16_clip1069", ^"d18_clip1069", ^"d20_clip1069", ^"d22_clip1069"],
}
## Carpetas en las que todos los casos son conocidos: los retratos animados de los aliens del
## entrenamiento (hito 6, parte 2) y los mismos retratos en la selección de equipo, la pantalla VS y
## la victoria (parte 3) y en la elección y la confirmación del primer alien (parte 4). El contorno
## del alien (dos resplandores) contiene sus sombras y brillos,
## con fusión «multiplicar», «trama» o «capa», que se ven sin esas fusiones; comparado con JPEXS, la
## diferencia apenas se nota. También los jefes de la selección de torneo (parte 3): su contorno
## (resplandores) contiene partes con «capa», «multiplicar» o su propio resplandor, que se ven sin
## ellos.
const KNOWN_SUPPRESSING_FOLDERS: PackedStringArray = [
	"res://assets/sprites/ui/screens/trainaliensscreen/art/picture/",
	"res://assets/sprites/ui/screens/teamselectionscreen/art/picture/",
	"res://assets/sprites/ui/screens/transitions/art/picture/",
	"res://assets/sprites/ui/screens/battlewonscreen/art/picture/",
	"res://assets/sprites/ui/screens/tournamentselection/art/boss/",
	"res://assets/sprites/ui/screens/firstalienscreen/art/picture/",
	"res://assets/sprites/ui/screens/firstalienconfirmation/art/picture/",
]


func test_every_nested_group_in_the_converted_art_is_handled() -> void:
	var files: Array[String] = []
	_collect(ART_ROOT, files)
	assert_gt(files.size(), 100, "escenas convertidas")
	var unhandled: PackedStringArray = []
	var spreading: PackedStringArray = []
	var suppressing: PackedStringArray = []
	var in_known_folders := 0
	for path: String in files:
		var root := (load(path) as PackedScene).instantiate()
		var marks: Dictionary[Node, Array] = {}
		_mark(root, marks)
		for outer: Node in marks:
			if not _has_marked_descendant(outer, marks):
				continue
			var where := "%s: %s" % [path.get_file(), root.get_path_to(outer)]
			if _all_color_only(marks[outer]):
				spreading.append(where)
			elif root.get_path_to(outer) in KNOWN_SUPPRESSING.get(path, []):
				suppressing.append(where)
			elif _in_known_folder(path):
				in_known_folders += 1
			else:
				unhandled.append(where)
		root.free()
	assert_eq(unhandled, PackedStringArray(), "clips con grupos dentro sin resolver")
	assert_true("hud_battle_asset.tscn: ActionsButtons/attack_btn/textContainer" in spreading, "el texto del botón de ataque bloqueado reparte el gris (%s)" % [spreading])
	assert_true("hud_battle_asset.tscn: ActionsButtons/defend_btn/textContainer" in spreading, "el texto del botón de defensa bloqueado reparte el gris")
	assert_eq(suppressing.size(), 9, "la luz del escenario 2, la pantalla de carga y los rayos de la pantalla VS (%s)" % [suppressing])
	assert_gt(in_known_folders, 0, "los retratos de los aliens y los jefes de los torneos")


static func _in_known_folder(path: String) -> bool:
	for folder: String in KNOWN_SUPPRESSING_FOLDERS:
		if path.begins_with(folder):
			return true
	return false


func _collect(dir_path: String, out: Array[String]) -> void:
	for sub: String in DirAccess.get_directories_at(dir_path):
		_collect(dir_path.path_join(sub), out)
	for file_name: String in DirAccess.get_files_at(dir_path):
		if file_name.get_extension() == "tscn":
			out.append(dir_path.path_join(file_name))


## Anota en [param marks] los nodos que algún fotograma de la línea de tiempo de su clip padre
## dibuja como grupo, con esos efectos.
func _mark(node: Node, marks: Dictionary[Node, Array]) -> void:
	if node is FlashClip and (node as FlashClip).timeline != null:
		var clip := node as FlashClip
		var timeline := clip.timeline
		for slot: int in timeline.get_slot_count():
			var target := clip.get_node_or_null(timeline.slot_paths[slot])
			if target == null:
				continue
			for key: int in range(timeline.slot_key_start[slot], timeline.slot_key_start[slot + 1]):
				var effect := timeline.get_effect(key)
				if effect != null and effect.needs_group(true):
					if not marks.has(target):
						marks[target] = []
					if not (effect in marks[target]):
						marks[target].append(effect)
	for child: Node in node.get_children():
		_mark(child, marks)


static func _has_marked_descendant(node: Node, marks: Dictionary[Node, Array]) -> bool:
	for other: Node in marks:
		if other != node and node.is_ancestor_of(other):
			return true
	return false


static func _all_color_only(effects: Array) -> bool:
	for effect: FlashEffectData in effects:
		if not effect.is_color_only():
			return false
	return true
