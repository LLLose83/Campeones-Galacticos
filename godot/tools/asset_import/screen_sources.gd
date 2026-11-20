class_name ScreenSources
extends RefCounted
## Tabla de las SWF de pantallas del original que convierte la herramienta de assets (hito 6,
## D-051): qué clases usa el juego de cada una, qué clips eligen su arte por fotograma según el
## contenido (D-047) y con qué datos se enlaza cada pieza.
##
## Cada parte del hito 6 añade aquí las SWF de sus pantallas. Convertir otra pantalla es añadir
## una entrada; el paso «Pantallas» de [AssetImporter] no cambia.

## Clases del original con comportamiento propio → script que las porta (los clips de esas clases
## llevan ese script; ver [member FlashConverter.class_scripts]).
const CLASS_SCRIPTS: Dictionary[String, String] = {
	"RollOutBtn": "res://core/flash/flash_rollout_button.gd",
	"SoundButton": "res://core/flash/flash_sound_button.gd",
	"OmnitrixAsset": "res://core/flash/flash_omnitrix_logo.gd",
}
## Fotograma de los clips que cambian con el idioma (MovieClipConFramePorIdioma): el texto
## frame_label_default de texts-eng.xml, que está en español.
const LANGUAGE_FRAME: String = "esp"
## Carpeta de las pantallas convertidas, dentro de la de assets.
const OUTPUT_DIR: String = "sprites/ui/screens"


## Enlace de las piezas de un papel con los datos de su contenido.
class ArtLink:
	extends RefCounted
	## Papel de las piezas en la conversión (carpeta art/<papel>/).
	var piece_role: String = ""
	## Carpeta de res://data/ con el contenido (aliens, items, watches, tournaments…).
	var data_folder: String = ""
	## Papel con que se guarda en [member ContentData.art] ([ArtRoles]).
	var art_role: StringName = &""
	## Propiedad del contenido cuyo valor es la etiqueta del fotograma: su id o, en las cartas de
	## los torneos, card_id.
	var id_property: String = "id"

	func _init(role: String, folder: String, content_role: StringName, property: String = "id") -> void:
		piece_role = role
		data_folder = folder
		art_role = content_role
		id_property = property


## Una SWF de pantallas.
class Source:
	extends RefCounted
	## Nombre de la SWF sin extensión; también el de su carpeta de salida.
	var swf: String = ""
	## Clases que usa el juego (ExternalLoader.GetNewInstance).
	var roots: PackedStringArray = []
	## Clips que eligen su arte por fotograma: clase → papel de sus piezas.
	var selectors: Dictionary[String, String] = {}
	var links: Array[ArtLink] = []

	func _init(swf_name: String, root_classes: PackedStringArray, selector_roles: Dictionary[String, String] = {}, art_links: Array[ArtLink] = []) -> void:
		swf = swf_name
		roots = root_classes
		selectors = selector_roles
		links = art_links


## Todas las SWF de pantallas, en el orden en que se convierten.
static func all() -> Array[Source]:
	return [
		# Parte 1: entrada y mapa.
		Source.new("game", ["PreloaderAsset"]),
		Source.new("splash", ["MainMenuAsset"]),
		Source.new("transitions", ["SimpleTransitionAsset"]),
		Source.new("newgamewarningscreen", ["NewGameWarningAsset"]),
		Source.new("map", ["MapAsset"], {
			"map_fla.watch2_45": "watch",
		}, [
			ArtLink.new("watch", "watches", ArtRoles.MAP_WATCH),
		]),
		Source.new("mapreward", ["MapRewardAsset"], {
			"mapreward_fla.faceContainer_26": "face",
			"mapreward_fla.item_icon_30": "item_icon",
			"mapreward_fla.cardscontainer_32": "card",
		}, [
			ArtLink.new("face", "aliens", ArtRoles.MAP_REWARD_FACE),
			ArtLink.new("item_icon", "items", ArtRoles.MAP_REWARD_ITEM),
			ArtLink.new("card", "tournaments", ArtRoles.MAP_REWARD_CARD, "card_id"),
		]),
		# Parte 2: ventanas del mapa.
		Source.new("shopscreen", ["ShopScreenAsset"], {
			"shopscreen_fla.item_icon_37": "item_icon",
			"shopscreen_fla.faceContainercopy_58": "face",
		}, [
			ArtLink.new("item_icon", "items", ArtRoles.SHOP_ICON),
			ArtLink.new("face", "aliens", ArtRoles.SHOP_FACE),
		]),
		Source.new("buyscreen", ["BuyScreenAsset"], {
			"buyscreen_fla.faceContainer_43": "face",
			"buyscreen_fla.item_icon_47": "item_icon",
		}, [
			ArtLink.new("face", "aliens", ArtRoles.BUY_FACE),
			ArtLink.new("item_icon", "items", ArtRoles.BUY_ICON),
		]),
		Source.new("nogoldscreen", ["NoGoldAsset"]),
		Source.new("trainaliensscreen", ["TrainAliensScreenAsset"], {
			"trainaliensscreen_fla.faceContainer_282": "face",
			"players.aliens.AlienViewScreen": "picture",
		}, [
			ArtLink.new("face", "aliens", ArtRoles.TRAINING_FACE),
			ArtLink.new("picture", "aliens", ArtRoles.TRAINING_PICTURE),
		]),
		Source.new("watchselectionscreen", ["WatchSelectionAsset"], {
			"watchselectionscreen_fla.watchbase_38": "watch",
			"watchselectionscreen_fla.wristwatchbase_35": "wrist",
		}, [
			ArtLink.new("watch", "watches", ArtRoles.WATCH_SELECTION_OPTION),
			ArtLink.new("wrist", "watches", ArtRoles.WATCH_SELECTION_WRIST),
		]),
		Source.new("tournamentcardsscreen", ["TournamentCardsScreenAsset"], {
			"tournamentcardsscreen_fla.cardbase_35": "card",
		}, [
			ArtLink.new("card", "tournaments", ArtRoles.CARDS_SCREEN_CARD, "card_id"),
		]),
	]


## La SWF con ese nombre, o null.
static func find(swf_name: String) -> Source:
	for source: Source in all():
		if source.swf == swf_name:
			return source
	return null
