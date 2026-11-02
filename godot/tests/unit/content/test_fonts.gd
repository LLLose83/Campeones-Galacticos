extends GutTest
## Fuentes elegidas por el director (hito 4, D-045): el catálogo cubre todas las fuentes del
## original de la hoja comparativa con la alternativa elegida, y cada fuente lleva su licencia OFL.

const FontCompare: Script = preload("res://tools/font_compare/font_compare.gd")
const FONTS_DIR: String = "res://assets/fonts"

## Elección del director en la hoja comparativa (2026-11-02): fuente del original → alternativa.
const CHOSEN: Dictionary[String, String] = {
	"DIN Next LT Pro Black Condensed": "BarlowCondensed-ExtraBold.ttf",
	"DIN Next LT Pro Heavy Condensed": "BarlowCondensed-Bold.ttf",
	"DIN Next LT Pro Bold Condensed": "BarlowCondensed-SemiBold.ttf",
	"DIN Next LT Pro Medium Condensed": "BarlowCondensed-Medium.ttf",
	"DIN Next LT Pro Condensed": "BarlowCondensed-Regular.ttf",
	"DIN Next LT Pro Black": "Barlow-ExtraBold.ttf",
	"DIN Next LT Pro Heavy": "Barlow-Bold.ttf",
	"DIN Next LT Pro Bold": "Barlow-Bold.ttf",
	"DIN Next LT Pro Italic": "Barlow-Italic.ttf",
	"THURSTON_erc": "RussoOne-Regular.ttf",
	"Aldo the Apache": "SquadaOne-Regular.ttf",
	"Arial": "LiberationSans-Regular.ttf",
	"Arial Black": "ArchivoBlack-Regular.ttf",
	"Helvetica": "LiberationSans-Regular.ttf",
	"Stroke Regular": "LiberationSans-Regular.ttf",
}


func test_catalog_has_the_chosen_font_for_every_original() -> void:
	var catalog := FontCatalog.load_default()
	assert_not_null(catalog, FontCatalog.DEFAULT_PATH)
	if catalog == null:
		return
	var families: Array[Dictionary] = FontCompare.FAMILIES
	assert_eq(catalog.fonts.size(), families.size(), "una fuente por cada una del original")
	for family: Dictionary in families:
		var family_name: String = family["name"]
		assert_true(catalog.has_font(family_name), family_name)
		var font := catalog.get_font(family_name)
		assert_not_null(font, family_name)
		if font == null:
			continue
		var file_name := font.resource_path.get_file()
		assert_eq(file_name, CHOSEN.get(family_name, ""), family_name)
		assert_true((family["candidates"] as Array).has(file_name), "%s: es una alternativa de la hoja" % family_name)
		assert_eq(font.resource_path.get_base_dir(), FONTS_DIR, "%s: está en assets/fonts" % family_name)


func test_unknown_fonts_use_the_fallback() -> void:
	var catalog := FontCatalog.load_default()
	if catalog == null:
		fail_test("Falta el catálogo de fuentes.")
		return
	assert_not_null(catalog.fallback)
	assert_false(catalog.has_font("Times New Roman"))
	assert_eq(catalog.get_font("Times New Roman"), catalog.fallback)


func test_every_font_has_its_license() -> void:
	var fonts := 0
	for file_name: String in DirAccess.get_files_at(FONTS_DIR):
		if not file_name.ends_with(".ttf"):
			continue
		fonts += 1
		var family := file_name.get_basename().get_slice("-", 0)
		assert_true(FileAccess.file_exists(FONTS_DIR.path_join(family + "-OFL.txt")), "licencia de %s" % file_name)
	assert_eq(fonts, 12, "las 12 fuentes elegidas, sin las alternativas descartadas")
