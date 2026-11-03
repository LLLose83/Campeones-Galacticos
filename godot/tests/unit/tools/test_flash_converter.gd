extends GutTest
## Conversión de clips de Flash (hito 5, D-046): lectura del XML de JPEXS, compilación de la
## línea de tiempo en huecos y tramos, máscaras, filtros y traducción de los scripts de fotograma.
## Usa un XML pequeño escrito aquí con el formato de JPEXS 26.4.0.

const WORK_DIR: String = "user://test_flash_converter"
const XML: String = """<?xml version="1.0" encoding="UTF-8"?><swf _xmlExportMajor="4" _xmlExportMinor="2" type="SWF" frameCount="1" frameRate="30.0" version="10">
  <displayRect type="RECT" Xmax="17000" Xmin="0" Ymax="11000" Ymin="0" nbits="16"/>
  <tags>
    <item type="DefineShapeTag" forceWriteAsLong="true" shapeId="1">
      <shapeBounds type="RECT" Xmax="400" Xmin="-200" Ymax="100" Ymin="-100" nbits="10"/>
    </item>
    <item type="DefineFontNameTag" fontId="3" fontName="THURSTON_erc" forceWriteAsLong="true"/>
    <item type="DefineEditTextTag" align="2" characterID="2" fontHeight="660" fontId="3" html="true" initialText="&lt;p align=&quot;center&quot;&gt;&lt;font face=&quot;THURSTON_erc&quot; size=&quot;33&quot; color=&quot;#ffd800&quot;&gt;¡ESQUIVADO!&lt;/font&gt;&lt;/p&gt;" multiline="false" wordWrap="false">
      <bounds type="RECT" Xmax="3979" Xmin="-40" Ymax="1554" Ymin="-40" nbits="13"/>
      <textColor type="RGBA" alpha="255" blue="0" green="216" red="255"/>
    </item>
    <item type="DefineSpriteTag" forceWriteAsLong="true" frameCount="3" hasEndTag="true" spriteId="4">
      <subTags>
        <item type="FrameLabelTag" forceWriteAsLong="true" name="idle" namedAnchor="false"/>
        <item type="PlaceObject2Tag" characterId="1" depth="1" name="box" placeFlagHasCharacter="true" placeFlagHasClipDepth="false" placeFlagHasColorTransform="false" placeFlagHasMatrix="true" placeFlagHasName="true" placeFlagHasRatio="false" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="true" scaleX="2.0" scaleY="1.0" translateX="200" translateY="0"/>
        </item>
        <item type="PlaceObject2Tag" characterId="2" depth="3" name="label_txt" placeFlagHasCharacter="true" placeFlagHasClipDepth="false" placeFlagHasColorTransform="false" placeFlagHasMatrix="true" placeFlagHasName="true" placeFlagHasRatio="false" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" translateX="0" translateY="0"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="PlaceObject2Tag" depth="1" placeFlagHasCharacter="false" placeFlagHasClipDepth="false" placeFlagHasColorTransform="true" placeFlagHasMatrix="true" placeFlagHasName="false" placeFlagHasRatio="false" placeFlagMove="true">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" translateX="400" translateY="0"/>
          <colorTransform type="CXFORMWITHALPHA" alphaMultTerm="128" blueMultTerm="256" greenMultTerm="256" hasAddTerms="true" hasMultTerms="true" redMultTerm="256" redAddTerm="51" greenAddTerm="0" blueAddTerm="0" alphaAddTerm="0"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
        <item type="RemoveObject2Tag" depth="1" forceWriteAsLong="false"/>
        <item type="PlaceObject3Tag" blendMode="4" characterId="1" depth="1" placeFlagHasBlendMode="true" placeFlagHasCharacter="true" placeFlagHasClipDepth="false" placeFlagHasColorTransform="false" placeFlagHasFilterList="true" placeFlagHasMatrix="true" placeFlagHasName="false" placeFlagHasRatio="false" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" translateX="0" translateY="0"/>
          <surfaceFilterList>
            <item type="GLOWFILTER" blurX="4.0" blurY="6.0" compositeSource="true" id="2" innerGlow="false" knockout="false" passes="2" strength="1.5">
              <glowColor type="RGBA" alpha="255" blue="0" green="0" red="153"/>
            </item>
            <item type="COLORMATRIXFILTER" id="6">
              <matrix>
                <item>1.0</item><item>0.0</item><item>0.0</item><item>0.0</item><item>32.0</item>
                <item>0.0</item><item>1.0</item><item>0.0</item><item>0.0</item><item>32.0</item>
                <item>0.0</item><item>0.0</item><item>1.0</item><item>0.0</item><item>32.0</item>
                <item>0.0</item><item>0.0</item><item>0.0</item><item>1.0</item><item>0.0</item>
              </matrix>
            </item>
          </surfaceFilterList>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
      </subTags>
    </item>
    <item type="DefineSpriteTag" forceWriteAsLong="true" frameCount="1" hasEndTag="true" spriteId="5">
      <subTags>
        <item type="PlaceObject2Tag" characterId="1" clipDepth="3" depth="1" placeFlagHasCharacter="true" placeFlagHasClipDepth="true" placeFlagHasColorTransform="false" placeFlagHasMatrix="true" placeFlagHasName="false" placeFlagHasRatio="false" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" translateX="20" translateY="0"/>
        </item>
        <item type="PlaceObject2Tag" characterId="4" depth="2" name="content" placeFlagHasCharacter="true" placeFlagHasClipDepth="false" placeFlagHasColorTransform="false" placeFlagHasMatrix="true" placeFlagHasName="true" placeFlagHasRatio="false" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" translateX="0" translateY="0"/>
        </item>
        <item type="PlaceObject2Tag" characterId="1" depth="5" placeFlagHasCharacter="true" placeFlagHasClipDepth="false" placeFlagHasColorTransform="false" placeFlagHasMatrix="true" placeFlagHasName="false" placeFlagHasRatio="false" placeFlagMove="false">
          <matrix type="MATRIX" hasRotate="false" hasScale="false" translateX="0" translateY="0"/>
        </item>
        <item type="ShowFrameTag" forceWriteAsLong="false"/>
      </subTags>
    </item>
    <item type="SymbolClassTag" forceWriteAsLong="true">
      <tags>
        <item>5</item>
      </tags>
      <names>
        <item>TestAsset</item>
      </names>
    </item>
    <item type="ShowFrameTag" forceWriteAsLong="false"/>
  </tags>
</swf>
"""
const SCRIPT: String = """package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   public dynamic class Test_1 extends MovieClip
   {
      public function Test_1()
      {
         super();
         addFrameScript(0,this.frame1,44,this.frame45);
      }
      internal function frame1() : *
      {
         stop();
      }
      internal function frame45() : *
      {
         MovieClip(parent).gotoAndStop("idle");
         parent.dispatchEvent(new Event("skillFinished"));
         this.visible = false;
         trace("hola");
      }
   }
}
"""

var _model: FlashSwfModel


func before_all() -> void:
	DirAccess.make_dir_recursive_absolute(WORK_DIR)
	var file := FileAccess.open(WORK_DIR.path_join("test.xml"), FileAccess.WRITE)
	file.store_string(XML)
	file.close()
	_model = FlashSwfModel.load_file(WORK_DIR.path_join("test.xml"))


func after_all() -> void:
	DirAccess.remove_absolute(WORK_DIR.path_join("test.xml"))
	DirAccess.remove_absolute(WORK_DIR)


func test_model_reads_characters_classes_and_frames() -> void:
	assert_not_null(_model)
	if _model == null:
		return
	assert_eq(_model.stage_size, Vector2(850.0, 550.0))
	assert_eq(_model.get_kind(1), FlashSwfModel.Kind.SHAPE)
	assert_eq(_model.characters[1].bounds, Rect2(-10.0, -5.0, 30.0, 10.0), "límites en píxeles de Flash")
	assert_eq(_model.get_kind(2), FlashSwfModel.Kind.EDIT_TEXT)
	assert_eq(_model.font_names[3], "THURSTON_erc")
	assert_eq(_model.find_class("TestAsset"), 5)
	var sprite := _model.sprites[4] as FlashSwfModel.Sprite
	assert_eq(sprite.frames.size(), 3)
	assert_eq(sprite.labels, {"idle": 0} as Dictionary[String, int])
	assert_eq(_model.reachable_sprites(PackedInt32Array([5])), PackedInt32Array([5, 4]))


func test_timeline_is_compiled_into_slots_and_keys() -> void:
	var result := FlashTimelineCompiler.new(_model).compile(4)
	assert_eq(result.frame_count, 3)
	assert_eq(result.labels, {&"idle": 0} as Dictionary[StringName, int])
	assert_eq(result.slots.size(), 2, "una profundidad con el mismo personaje es un solo hueco")
	var box := result.slots[0]
	assert_eq(box.node_name, "box", "el nombre de instancia de Flash")
	assert_eq(box.keys.size(), 3)
	assert_eq(box.keys[0].transform, Transform2D(Vector2(2.0, 0.0), Vector2(0.0, 1.0), Vector2(20.0, 0.0)), "traslación × 2 (escenario de 1700 × 1100)")
	assert_eq(box.keys[1].instance, box.keys[0].instance, "«move» cambia la instancia que ya está")
	assert_eq(box.keys[1].mult.a, 0.5)
	assert_almost_eq(box.keys[1].add.r, 0.2, 0.0001)
	assert_ne(box.keys[2].instance, box.keys[0].instance, "quitar y colocar de nuevo crea otra instancia")
	assert_true(box.uses_color_add)
	var effect := result.effects[box.keys[2].effect]
	assert_eq(effect.blend, FlashEffectData.Blend.SCREEN)
	assert_eq(effect.filters.size(), 2)
	var glow := effect.filters[0]
	assert_eq(glow.type, FlashFilterData.Type.GLOW)
	assert_eq(glow.blur, Vector2(8.0, 12.0), "desenfoque × 2")
	assert_eq(glow.passes, 2)
	assert_eq(glow.strength, 1.5)
	assert_eq(glow.color, Color8(153, 0, 0))
	var matrix := effect.filters[1]
	assert_eq(matrix.type, FlashFilterData.Type.COLOR_MATRIX)
	assert_eq(matrix.matrix.size(), 20)
	assert_eq(matrix.matrix[4], 32.0)
	assert_eq(result.slots[1].node_name, "label_txt")


func test_masks_take_the_slots_they_cover() -> void:
	var result := FlashTimelineCompiler.new(_model).compile(5)
	assert_eq(result.slots.size(), 3)
	assert_eq(result.slots[0].clip_depth, 3, "la máscara recorta hasta la profundidad 3")
	assert_eq(result.slots[1].mask, 0, "content está bajo la máscara")
	assert_eq(result.slots[2].mask, -1, "la profundidad 5 queda fuera")


func test_edit_text_format() -> void:
	var format := FlashTextFormat.from_edit_text(_model.characters[2], _model)
	assert_eq(format.text, "¡ESQUIVADO!")
	assert_eq(format.font_name, "THURSTON_erc")
	assert_eq(format.size, 33.0)
	assert_eq(format.color, Color.html("ffd800"))
	assert_eq(format.align, HORIZONTAL_ALIGNMENT_CENTER)
	var label := Label.new()
	var fonts := FontCatalog.load_default()
	format.configure_label(label, fonts)
	assert_eq(label.label_settings.font_size, roundi(33.0 * 2.0 * fonts.get_size_scale("THURSTON_erc")), "tamaño × 2 × la escala de la fuente sustituta (D-045)")
	assert_eq(label.label_settings.font_size, 40)
	assert_eq(label.position, Vector2(0.0, 0.0), "dentro del margen de 2 píxeles de Flash (sin métricas de la fuente original no se baja la línea base)")
	assert_eq(label.label_settings.font.resource_path.get_file(), "RussoOne-Regular.ttf", "fuente elegida en D-045")
	label.free()


func test_texts_of_dynamic_text_containers_get_their_key() -> void:
	var result := FlashTimelineCompiler.new(_model).compile(4)
	var nodes: Array[Node2D] = [Node2D.new(), FlashText.new()]
	FlashSceneBuilder._set_text_keys(result, nodes)
	assert_eq((nodes[1] as FlashText).text_key, &"label_txt", "el nombre del texto es la clave de su texto")
	for node: Node2D in nodes:
		node.free()


func test_class_extends_reads_the_base_class() -> void:
	var scripts_dir := WORK_DIR.path_join("scripts")
	DirAccess.make_dir_recursive_absolute(scripts_dir.path_join("battlehud_fla"))
	var files: Dictionary[String, String] = {
		"textoataque.as": "package\n{\n   public dynamic class textoataque extends ContenedorTextosDinamicos\n   {\n   }\n}\n",
		"battlehud_fla/Test_1.as": SCRIPT,
	}
	for file_name: String in files:
		var file := FileAccess.open(scripts_dir.path_join(file_name), FileAccess.WRITE)
		file.store_string(files[file_name])
		file.close()
	assert_true(FrameScripts.class_extends(scripts_dir, "textoataque", FlashConverter.DYNAMIC_TEXT_CONTAINER))
	assert_false(FrameScripts.class_extends(scripts_dir, "battlehud_fla.Test_1", FlashConverter.DYNAMIC_TEXT_CONTAINER), "hereda de MovieClip")
	assert_false(FrameScripts.class_extends(scripts_dir, "no_existe", FlashConverter.DYNAMIC_TEXT_CONTAINER))
	for file_name: String in files:
		DirAccess.remove_absolute(scripts_dir.path_join(file_name))
	DirAccess.remove_absolute(scripts_dir.path_join("battlehud_fla"))
	DirAccess.remove_absolute(scripts_dir)


func test_snapshot_keeps_one_frame() -> void:
	var compiler := FlashTimelineCompiler.new(_model)
	var result := compiler.compile(4)
	var snap := compiler.snapshot(result, 1)
	assert_eq(snap.frame_count, 1)
	assert_eq(snap.slots.size(), 2)
	var box := snap.slots[0]
	assert_eq(box.keys.size(), 1)
	assert_eq(box.keys[0].frame, 0, "el fotograma pasa a ser el primero")
	assert_eq(box.keys[0].transform.origin, Vector2(40.0, 0.0), "con la posición de ese fotograma")
	assert_eq(box.keys[0].mult.a, 0.5)
	var masked := compiler.snapshot(compiler.compile(5), 0)
	assert_eq(masked.slots[1].mask, 0, "la máscara sigue tapando lo suyo")
	assert_eq(masked.slots[2].mask, -1)


func test_frame_scripts_are_translated() -> void:
	var scripts := FrameScripts.parse(SCRIPT)
	var commands := scripts.get_commands()
	assert_eq(commands[0], PackedStringArray(["stop"]))
	assert_eq(commands[44], PackedStringArray(["parent.goto_and_stop:idle", "parent.dispatch:skillFinished", "visible:false"]))
	assert_eq(scripts.get_unknown(), PackedStringArray(["45: trace(\"hola\")"]), "lo que no se traduce queda anotado")
	assert_eq(FrameScripts.translate_statement("gotoAndPlay(3)"), "goto_and_play:3")
	assert_eq(FrameScripts.translate_statement("this.parent.visible = false"), "parent.visible:false")
	assert_eq(FrameScripts.translate_statement("dispatchEvent(new Event(\"fxEnd\"))"), "dispatch:fxEnd")
	assert_eq(FrameScripts.translate_statement("gotoAndStop(this.someVar)"), "")
