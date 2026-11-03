extends GutTest
## Pruebas de la herramienta de importación de assets (hito 4): lectura del XML de JPEXS, scripts
## de fotograma, estados de AlienView, SWF de render, empaquetado y recortes del logo.

const WORK_DIR: String = "user://test_asset_import"

## XML mínimo con la forma del que exporta JPEXS: un logo de dos relojes, un cuerpo que ataca y se
## para, un cuerpo en reposo y un AlienView con tres etiquetas (attack2 repite attack1). La sombra
## de attack1 se coloca sin matriz, como en algunos aliens del original.
const SAMPLE_XML: String = """<?xml version="1.0" encoding="UTF-8"?><!--
Prueba
--><swf _xmlExportMajor="4" type="SWF" frameCount="1" frameRate="30.0" version="10">
  <displayRect type="RECT" Xmax="17000" Xmin="0" Ymax="11000" Ymin="0" nbits="16"/>
  <tags>
    <item type="SetBackgroundColorTag" forceWriteAsLong="false">
      <backgroundColor type="RGB" blue="153" green="153" red="153"/>
    </item>
    <item type="DefineShapeTag" forceWriteAsLong="false" shapeId="1">
      <shapeBounds type="RECT" Xmax="200" Xmin="0" Ymax="200" Ymin="0" nbits="9"/>
    </item>
    <item type="DefineSpriteTag" forceWriteAsLong="true" frameCount="2" hasEndTag="true" spriteId="5">
      <subTags>
        <item type="FrameLabelTag" forceWriteAsLong="true" name="Watch1" namedAnchor="false"/>
        <item type="PlaceObject2Tag" characterId="1" depth="1" forceWriteAsLong="false" placeFlagHasCharacter="true" placeFlagHasMatrix="true" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" nRotateBits="0" nScaleBits="0" nTranslateBits="0" translateX="0" translateY="0"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="FrameLabelTag" forceWriteAsLong="true" name="Watch2" namedAnchor="false"/>
        <item type="RemoveObject2Tag" depth="1" forceWriteAsLong="false"/>
        <item type="PlaceObject2Tag" characterId="1" depth="2" forceWriteAsLong="false" placeFlagHasCharacter="true" placeFlagHasMatrix="true" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" nRotateBits="0" nScaleBits="0" nTranslateBits="6" translateX="20" translateY="20"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
      </subTags>
    </item>
    <item type="DefineSpriteTag" forceWriteAsLong="true" frameCount="10" hasEndTag="true" spriteId="6">
      <subTags>
        <item type="PlaceObject2Tag" characterId="5" depth="1" forceWriteAsLong="false" placeFlagHasCharacter="true" placeFlagHasMatrix="false" placeFlagMove="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
      </subTags>
    </item>
    <item type="DefineSpriteTag" forceWriteAsLong="true" frameCount="4" hasEndTag="true" spriteId="7">
      <subTags>
        <item type="PlaceObject2Tag" characterId="1" depth="1" forceWriteAsLong="false" placeFlagHasCharacter="true" placeFlagHasMatrix="false" placeFlagMove="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
      </subTags>
    </item>
    <item type="DefineSpriteTag" forceWriteAsLong="true" frameCount="3" hasEndTag="true" spriteId="8">
      <subTags>
        <item type="FrameLabelTag" forceWriteAsLong="true" name="idle" namedAnchor="false"/>
        <item type="PlaceObject2Tag" characterId="7" depth="2" forceWriteAsLong="false" name="inner_mc" placeFlagHasCharacter="true" placeFlagHasMatrix="true" placeFlagHasName="true" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="true" nRotateBits="0" nScaleBits="17" nTranslateBits="10" scaleX="0.5" scaleY="0.5" translateX="-100" translateY="-200"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="FrameLabelTag" forceWriteAsLong="true" name="attack1" namedAnchor="false"/>
        <item type="RemoveObject2Tag" depth="2" forceWriteAsLong="false"/>
        <item type="PlaceObject2Tag" characterId="1" depth="1" forceWriteAsLong="false" placeFlagHasCharacter="true" placeFlagHasMatrix="false" placeFlagMove="false"/>
        <item type="PlaceObject2Tag" characterId="6" depth="2" forceWriteAsLong="false" name="inner_mc" placeFlagHasCharacter="true" placeFlagHasMatrix="true" placeFlagHasName="true" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" nRotateBits="0" nScaleBits="0" nTranslateBits="10" translateX="-100" translateY="-200"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="FrameLabelTag" forceWriteAsLong="true" name="attack2" namedAnchor="false"/>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
      </subTags>
    </item>
    <item type="SymbolClassTag" forceWriteAsLong="true">
      <tags>
        <item>8</item>
        <item>5</item>
        <item>6</item>
      </tags>
      <names>
        <item>players.aliens.AlienView</item>
        <item>OmnitrixLogo</item>
        <item>test_fla.attack_1</item>
      </names>
    </item>
    <item type="ShowFrameTag" forceWriteAsLong="false"/>
  </tags>
</swf>
"""

## Código de fotograma con la forma del que exporta JPEXS.
const SAMPLE_SCRIPT: String = """package test_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;

   public dynamic class attack_1 extends MovieClip
   {
      public function attack_1()
      {
         super();
         addFrameScript(3,this.frame4,7,this.frame8);
      }

      internal function frame4() : *
      {
         parent.dispatchEvent(new Event("attackImpact"));
      }

      internal function frame8() : *
      {
         stop();
         parent.dispatchEvent(new Event("attackEnd"));
      }
   }
}
"""


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(WORK_DIR.path_join("scripts/test_fla"))
	_write(WORK_DIR.path_join("sample.xml"), SAMPLE_XML)
	_write(WORK_DIR.path_join("scripts/test_fla/attack_1.as"), SAMPLE_SCRIPT)


func after_all() -> void:
	for file_name: String in ["sample.xml", "render.xml", "scripts/test_fla/attack_1.as"]:
		DirAccess.remove_absolute(WORK_DIR.path_join(file_name))


#region SwfDocument

func test_document_reads_header_tags_and_classes() -> void:
	var document := SwfDocument.load_file(WORK_DIR.path_join("sample.xml"))
	assert_not_null(document)
	assert_eq(document.header.get("frameCount"), "1")
	assert_eq(document.display_rect.get("Xmax"), "17000")
	assert_eq(document.tags.size(), 8)
	assert_eq(document.tags[0].type, "SetBackgroundColorTag")
	assert_eq(document.tags[7].type, "ShowFrameTag")
	assert_eq(document.class_names, {8: "players.aliens.AlienView", 5: "OmnitrixLogo", 6: "test_fla.attack_1"} as Dictionary[int, String])
	assert_eq(document.find_class("OmnitrixLogo"), PackedInt32Array([5]))
	for character_id: int in [1, 5, 6, 7, 8]:
		assert_true(document.characters.has(character_id), "personaje %d" % character_id)
	assert_true(document.is_sprite(8))
	assert_false(document.is_sprite(1))


func test_document_reads_sprite_timeline_and_matrices() -> void:
	var document := SwfDocument.load_file(WORK_DIR.path_join("sample.xml"))
	var view := document.get_character(8)
	assert_eq(view.get_frame_count(), 3)
	var types: PackedStringArray = []
	for tag: SwfDocument.Tag in view.sub_tags:
		types.append(tag.type)
	# attack1 coloca la sombra (sin matriz) y el cuerpo.
	assert_eq(types, PackedStringArray(["FrameLabelTag", "PlaceObject2Tag", "ShowFrameTag", "FrameLabelTag", "RemoveObject2Tag", "PlaceObject2Tag", "PlaceObject2Tag", "ShowFrameTag", "FrameLabelTag", "ShowFrameTag"]))
	var place := view.sub_tags[1]
	assert_eq(place.get_int("characterId"), 7)
	assert_eq(place.matrix.get("scaleX"), "0.5")
	assert_eq(place.matrix.get("translateY"), "-200")
	assert_string_contains(document.slice_text(place.matrix_start, place.matrix_end), "<matrix ")
	assert_eq(document.slice_text(view.sub_tags[2].start, view.sub_tags[2].end), "<item type=\"ShowFrameTag\" forceWriteAsLong=\"false\"/>")


func test_document_build_replaces_ranges() -> void:
	var document := SwfDocument.load_file(WORK_DIR.path_join("sample.xml"))
	var background := document.tags[0]
	var text := document.build([SwfDocument.Replacement.new(background.start, background.end, "<!-- fuera -->")]).get_string_from_utf8()
	assert_false(text.contains("SetBackgroundColorTag"))
	assert_true(text.contains("<!-- fuera -->"))
	assert_eq(text.length(), SAMPLE_XML.length() - (background.end - background.start) + "<!-- fuera -->".length())


func test_element_escapes_values() -> void:
	assert_eq(SwfDocument.element("item", {"type": "A", "name": "x<\"&>"} as Dictionary[String, String]), "<item type=\"A\" name=\"x&lt;&quot;&amp;&gt;\"/>")

#endregion

#region FrameScripts

func test_frame_scripts_read_stops_and_events() -> void:
	var scripts := FrameScripts.parse(SAMPLE_SCRIPT)
	assert_eq(scripts.frames.size(), 2)
	assert_false(scripts.frames[4].stop)
	assert_eq(scripts.frames[4].events, PackedStringArray(["attackImpact"]))
	assert_true(scripts.frames[8].stop)
	assert_eq(scripts.frames[8].events, PackedStringArray(["attackEnd"]))
	assert_eq(scripts.first_stop(), 8)
	assert_eq(scripts.frames_with_event("attackImpact"), PackedInt32Array([4]))


func test_frame_scripts_without_calls_are_empty() -> void:
	assert_eq(FrameScripts.parse("package { public class A {} }").frames.size(), 0)
	assert_eq(FrameScripts.load_class(WORK_DIR.path_join("scripts"), "test_fla.missing").first_stop(), 0)

#endregion

#region AlienViewSource

func test_source_reads_states_timing_and_aliases() -> void:
	var source := _source()
	assert_eq(source.errors, PackedStringArray())
	assert_eq(source.alien_view_id, 8)
	assert_eq(source.logo_ids, PackedInt32Array([5]))
	assert_eq(source.stop_frames, {6: 8} as Dictionary[int, int])
	assert_eq(source.states.size(), 3)
	var idle := source.states[0]
	assert_eq(idle.label, &"idle")
	assert_true(idle.loops)
	assert_eq(idle.frame_count, 4)
	assert_eq(idle.timeline_start, 1)
	var attack := source.states[1]
	assert_eq(attack.label, &"attack1")
	assert_false(attack.loops)
	assert_eq(attack.frame_count, 8, "dura hasta su stop()")
	assert_eq(attack.impact_frames, PackedInt32Array([4]))
	assert_eq(attack.end_frame, 8)
	assert_eq(attack.end_event, &"attackEnd")
	assert_eq(attack.timeline_start, 5)
	assert_eq(source.states[2].alias_of, &"attack1")
	assert_eq(source.get_unique_states().size(), 2)
	assert_eq(source.get_total_frames(), 12)


func test_render_xml_lines_up_the_states() -> void:
	var source := _source()
	var bytes := source.build_render_xml(2, Vector2(100.0, 200.0), Vector2(300.0, 400.0), 5)
	_write_bytes(WORK_DIR.path_join("render.xml"), bytes)
	var render := SwfDocument.load_file(WORK_DIR.path_join("render.xml"))
	assert_not_null(render, "el XML generado se puede leer")
	assert_eq(render.header.get("frameCount"), "12")
	assert_eq(render.display_rect.get("Xmax"), "6000")
	assert_eq(render.display_rect.get("Ymax"), "8000")
	var shows := 0
	var placed: Array[int] = []
	for tag: SwfDocument.Tag in render.tags:
		assert_ne(tag.type, "SetBackgroundColorTag", "sin color de fondo")
		if tag.type == "ShowFrameTag":
			shows += 1
		elif tag.is_place_object():
			placed.append(tag.get_int("characterId"))
	assert_eq(shows, 12, "4 fotogramas de idle y 8 de attack1")
	assert_eq(placed, [7, 1, 6] as Array[int], "la sombra y el cuerpo de attack1; attack2 lo repite y no se renderiza")


func test_render_xml_moves_states_to_the_origin() -> void:
	var source := _source()
	_write_bytes(WORK_DIR.path_join("render.xml"), source.build_render_xml(1, Vector2(100.0, 200.0), Vector2(300.0, 400.0), 5))
	var render := SwfDocument.load_file(WORK_DIR.path_join("render.xml"))
	for tag: SwfDocument.Tag in render.tags:
		if tag.is_place_object() and tag.get_int("characterId") == 7:
			assert_eq(tag.matrix.get("translateX"), str(-100 + 2000))
			assert_eq(tag.matrix.get("translateY"), str(-200 + 4000))
			assert_eq(tag.matrix.get("scaleX"), "0.5", "conserva la escala del original")
			assert_eq(tag.attributes.get("placeFlagMove"), "false")
			return
	fail_test("No se colocó el estado idle.")


## Un objeto colocado sin matriz (en 0, 0) también se mueve al origen. Antes de corregirlo se
## perdía y faltaba la sombra en algunos estados de Gourmand, Insectoid y Splixson.
func test_render_xml_places_objects_without_matrix() -> void:
	var source := _source()
	_write_bytes(WORK_DIR.path_join("render.xml"), source.build_render_xml(1, Vector2(100.0, 200.0), Vector2(300.0, 400.0), 5))
	var render := SwfDocument.load_file(WORK_DIR.path_join("render.xml"))
	for tag: SwfDocument.Tag in render.tags:
		if tag.is_place_object() and tag.get_int("characterId") == 1:
			assert_eq(tag.matrix.get("translateX"), "2000")
			assert_eq(tag.matrix.get("translateY"), "4000")
			assert_eq(tag.attributes.get("placeFlagHasMatrix"), "true")
			return
	fail_test("No se colocó la sombra sin matriz.")


func test_render_xml_freezes_logo_and_stopping_clips() -> void:
	var source := _source()
	_write_bytes(WORK_DIR.path_join("render.xml"), source.build_render_xml(2, Vector2.ZERO, Vector2(100.0, 100.0), 5))
	var render := SwfDocument.load_file(WORK_DIR.path_join("render.xml"))
	var logo := render.get_character(5)
	assert_eq(logo.get_frame_count(), 1, "el logo queda en un fotograma")
	var logo_types: PackedStringArray = []
	for tag: SwfDocument.Tag in logo.sub_tags:
		logo_types.append(tag.type)
	assert_eq(logo_types, PackedStringArray(["PlaceObject2Tag", "RemoveObject2Tag", "PlaceObject2Tag", "ShowFrameTag"]), "estado de Watch2")
	var attack := render.get_character(6)
	assert_eq(attack.get_frame_count(), 13, "se corta en su stop() (8) y se alarga 5")
	var attack_shows := 0
	for tag: SwfDocument.Tag in attack.sub_tags:
		if tag.type == "ShowFrameTag":
			attack_shows += 1
	assert_eq(attack_shows, 13)

## Con el reloj 0 el logo queda vacío: así se renderizan los fotogramas, sin logo (sus capas lo
## añaden en AlienView).
func test_render_xml_without_watch_empties_the_logo() -> void:
	var source := _source()
	_write_bytes(WORK_DIR.path_join("render.xml"), source.build_render_xml(0, Vector2.ZERO, Vector2(100.0, 100.0), 5))
	var render := SwfDocument.load_file(WORK_DIR.path_join("render.xml"))
	var logo := render.get_character(5)
	assert_eq(logo.get_frame_count(), 1)
	var logo_types: PackedStringArray = []
	for tag: SwfDocument.Tag in logo.sub_tags:
		logo_types.append(tag.type)
	assert_eq(logo_types, PackedStringArray(["ShowFrameTag"]), "sin nada colocado")
	assert_eq(render.get_character(6).get_frame_count(), 13, "el resto no cambia")

#endregion

#region Empaquetado y recortes

func test_packer_places_without_overlaps() -> void:
	var sizes: Array[Vector2i] = []
	for i: int in 40:
		sizes.append(Vector2i(30 + (i * 37) % 200, 20 + (i * 53) % 150))
	var packer := SpriteSheetPacker.new()
	packer.max_size = 512
	assert_true(packer.pack(sizes))
	assert_gt(packer.page_sizes.size(), 1, "no cabe en una sola hoja de 512")
	for i: int in sizes.size():
		var rect := Rect2i(packer.positions[i], sizes[i])
		var page_size := packer.page_sizes[packer.pages[i]]
		assert_true(Rect2i(Vector2i.ZERO, page_size).encloses(rect), "dentro de su hoja")
		assert_true(rect.position.x >= packer.padding and rect.position.y >= packer.padding, "con separación")
		for j: int in range(i + 1, sizes.size()):
			if packer.pages[j] != packer.pages[i]:
				continue
			var grown := Rect2i(packer.positions[j], sizes[j]).grow(packer.padding - 1)
			assert_false(rect.intersects(grown), "%d y %d se solapan" % [i, j])
	for page_size: Vector2i in packer.page_sizes:
		assert_true(page_size.x <= 512 and page_size.y <= 512)
		assert_eq(page_size.x % 4, 0)
		assert_eq(page_size.y % 4, 0)


func test_packer_rejects_pieces_bigger_than_a_sheet() -> void:
	var packer := SpriteSheetPacker.new()
	packer.max_size = 64
	assert_false(packer.pack([Vector2i(80, 10)] as Array[Vector2i]))


func test_diff_finds_only_the_changed_area() -> void:
	var a := Image.create_empty(300, 200, false, Image.FORMAT_RGBA8)
	a.fill(Color(0.2, 0.3, 0.4, 1.0))
	var b := a.duplicate() as Image
	b.fill_rect(Rect2i(140, 60, 12, 9), Color.RED)
	var changed := AlienViewBuilder.diff_rect(a, b, Rect2i(0, 0, 300, 200))
	assert_true(changed.encloses(Rect2i(140, 60, 12, 9)))
	assert_true(changed.size.x <= 48 and changed.size.y <= 48, "solo los bloques que cambian")
	assert_eq(AlienViewBuilder.diff_rect(a, a.duplicate() as Image, Rect2i(0, 0, 300, 200)), Rect2i(), "iguales: nada")


## Las tres capas del logo convierten un fotograma en otro (el renderizado sin logo en el que lo
## lleva) tal como se mezclan en pantalla, sea cual sea el fondo: sobre el cuerpo opaco, dentro de
## una estela semitransparente, donde el logo cubre más y en el borde casi opaco del cuerpo.
func test_logo_layers_turn_one_watch_into_another() -> void:
	var cases: Array[Array] = [
		[Color8(200, 40, 40, 255), Color8(60, 90, 220, 255)],
		[Color8(200, 40, 40, 90), Color8(60, 90, 220, 90)],
		[Color8(0, 0, 0, 30), Color8(0, 0, 0, 200)],
		[Color8(10, 20, 30, 0), Color8(250, 240, 230, 160)],
		[Color8(120, 120, 120, 255), Color8(120, 120, 120, 255)],
		# Casi opaco: la opacidad apenas sube, y el color que pide la capa normal se sale de rango.
		[Color8(85, 118, 185, 253), Color8(44, 59, 70, 254)],
	]
	var a := Image.create_empty(cases.size(), 1, false, Image.FORMAT_RGBA8)
	var b := Image.create_empty(cases.size(), 1, false, Image.FORMAT_RGBA8)
	for i: int in cases.size():
		a.set_pixel(i, 0, cases[i][0])
		b.set_pixel(i, 0, cases[i][1])
	var layers := AlienViewBuilder.logo_layer_images(a, b, Rect2i(0, 0, cases.size(), 1))
	assert_not_null(layers[0], "capa normal donde el otro logo cubre más")
	assert_not_null(layers[1], "capa de suma")
	assert_not_null(layers[2], "capa de resta")
	var backgrounds: Array[Color] = [Color.BLACK, Color8(128, 200, 64), Color.WHITE]
	for background: Color in backgrounds:
		for i: int in cases.size():
			var shown := _apply_logo_layers(_mix(background, a.get_pixel(i, 0)), layers, i)
			var expected := _mix(background, b.get_pixel(i, 0))
			for channel: int in 3:
				assert_almost_eq(shown[channel], expected[channel], 2.5 / 255.0, "caso %d, canal %d, fondo %s" % [i, channel, background])
	var nothing := AlienViewBuilder.logo_layer_images(a, a.duplicate() as Image, Rect2i(0, 0, cases.size(), 1))
	assert_eq(nothing, [null, null, null] as Array[Image], "iguales: ninguna capa")


## Donde el fotograma de destino cubre bastante menos, las capas no son exactas: se cuenta para avisar.
func test_logo_alpha_loss_is_counted() -> void:
	var a := Image.create_empty(3, 1, false, Image.FORMAT_RGBA8)
	var b := Image.create_empty(3, 1, false, Image.FORMAT_RGBA8)
	a.set_pixel(0, 0, Color8(0, 0, 0, 220))
	b.set_pixel(0, 0, Color8(0, 0, 0, 40))
	a.set_pixel(1, 0, Color8(0, 0, 0, 100))
	b.set_pixel(1, 0, Color8(0, 0, 0, 80))
	assert_eq(AlienViewBuilder.count_alpha_loss(a, b, Rect2i(0, 0, 3, 1)), 1)


## Donde un reloj cubre menos que el fotograma sin logo, el fotograma toma el píxel del reloj que
## menos cubre, y las capas reconstruyen exactamente todos los relojes.
func test_base_takes_the_lowest_coverage_of_the_watches() -> void:
	var base := Image.create_empty(3, 1, false, Image.FORMAT_RGBA8)
	base.set_pixel(0, 0, Color8(0, 0, 0, 200))
	base.set_pixel(1, 0, Color8(40, 50, 60, 255))
	base.set_pixel(2, 0, Color8(10, 10, 10, 29))
	var original := base.duplicate() as Image
	var watch_a := base.duplicate() as Image
	watch_a.set_pixel(0, 0, Color8(0, 0, 0, 150))
	watch_a.set_pixel(1, 0, Color8(200, 30, 30, 255))
	var watch_b := base.duplicate() as Image
	watch_b.set_pixel(0, 0, Color8(0, 0, 0, 170))
	watch_b.set_pixel(2, 0, Color8(10, 10, 10, 24))
	var watches: Array[Image] = [watch_a, watch_b]
	assert_eq(AlienViewBuilder.lower_base_coverage(base, watches), 2)
	assert_eq(base.get_pixel(0, 0).to_rgba32(), Color8(0, 0, 0, 150).to_rgba32(), "toma el reloj que menos cubre")
	assert_eq(base.get_pixel(1, 0).to_rgba32(), original.get_pixel(1, 0).to_rgba32(), "si solo cambia el color, se queda")
	assert_eq(base.get_pixel(2, 0).to_rgba32(), Color8(10, 10, 10, 24).to_rgba32())
	var backgrounds: Array[Color] = [Color.BLACK, Color8(128, 200, 64), Color.WHITE]
	for watch: Image in watches:
		var layers := AlienViewBuilder.logo_layer_images(base, watch, Rect2i(0, 0, 3, 1))
		for background: Color in backgrounds:
			for x: int in 3:
				var shown := _apply_logo_layers(_mix(background, base.get_pixel(x, 0)), layers, x)
				var expected := _mix(background, watch.get_pixel(x, 0))
				for channel: int in 3:
					assert_almost_eq(shown[channel], expected[channel], 2.5 / 255.0, "píxel %d, canal %d, fondo %s" % [x, channel, background])

#endregion


## Mezcla normal de [param source] sobre un fondo opaco.
static func _mix(background: Color, source: Color) -> Color:
	return Color(background.r + (source.r - background.r) * source.a, background.g + (source.g - background.g) * source.a, background.b + (source.b - background.b) * source.a)


## Lo que hace AlienView: capa normal, luego suma y resta (rgb × alfa), con el resultado recortado.
static func _apply_logo_layers(shown: Color, layers: Array[Image], x: int) -> Color:
	var result := shown
	if layers[0] != null:
		result = _mix(result, layers[0].get_pixel(x, 0))
	for layer: int in [1, 2]:
		if layers[layer] == null:
			continue
		var pixel := layers[layer].get_pixel(x, 0)
		var direction := 1.0 if layer == 1 else -1.0
		result = Color(clampf(result.r + direction * pixel.r * pixel.a, 0.0, 1.0), clampf(result.g + direction * pixel.g * pixel.a, 0.0, 1.0), clampf(result.b + direction * pixel.b * pixel.a, 0.0, 1.0))
	return result


func test_art_block_is_written_as_the_editor_saves_it() -> void:
	# D-047: el arte se enlaza en los datos editando el texto (para no regenerarlos); el bloque debe
	# quedar igual que si el editor guardara el recurso, así guardar en el editor no cambia nada.
	var watch := WatchData.new()
	watch.id = &"WatchX"
	watch.sort_order = 3
	watch.name_key = &"WatchXName"
	DirAccess.make_dir_recursive_absolute(WORK_DIR)
	var plain_path := WORK_DIR.path_join("art_plain.tres")
	var full_path := WORK_DIR.path_join("art_full.tres")
	assert_eq(ResourceSaver.save(watch, plain_path), OK)
	var art: Dictionary[StringName, String] = {&"hud_marker": "res://b.tscn", &"hud_icon": "res://a.tscn", &"hud_avatar": "res://c.tscn"}
	watch.art = art
	assert_eq(ResourceSaver.save(watch, full_path), OK)
	var merged := AssetImporter.with_art(FileAccess.get_file_as_string(plain_path), art)
	assert_eq(_resource_section(merged), _resource_section(FileAccess.get_file_as_string(full_path)))
	var again := AssetImporter.with_art(merged, {&"hud_icon": "res://d.tscn"} as Dictionary[StringName, String])
	assert_string_contains(again, "&\"hud_icon\": \"res://d.tscn\"")
	assert_string_contains(again, "&\"hud_marker\": \"res://b.tscn\"", "lo que ya tenía se conserva")
	assert_eq(again.count("art = "), 1, "un solo bloque")
	DirAccess.remove_absolute(plain_path)
	DirAccess.remove_absolute(full_path)


## Sección [resource] de un .tres, sin los ids de los recursos externos (son al azar).
static func _resource_section(text: String) -> String:
	var section := text.substr(text.find("[resource]"))
	return RegEx.create_from_string("ExtResource\\(\"[^\"]*\"\\)").sub(section, "ExtResource()", true)


func _source() -> AlienViewSource:
	var document := SwfDocument.load_file(WORK_DIR.path_join("sample.xml"))
	return AlienViewSource.analyze(document, WORK_DIR.path_join("scripts"))


static func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


static func _write_bytes(path: String, bytes: PackedByteArray) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(bytes)
	file.close()
