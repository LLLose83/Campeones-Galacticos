@tool
extends EditorScript
## Ejecuta el importador de datos (D-011) desde el editor de Godot.
##
## Uso: abre este script en el editor de scripts y elige Archivo → Ejecutar (Ctrl+Mayús+X). El
## resultado aparece en el panel Salida.
##
## Lee res://tools/data_import/source/ y escribe res://data/. Si ya hay datos importados no hace
## nada, para no perder lo editado en el inspector. Para regenerar el contenido del original, pon
## OVERWRITE a true, ejecuta y vuelve a ponerlo a false. El contenido añadido a mano (por ejemplo,
## un alien nuevo) se conserva.

const OVERWRITE: bool = false


func _run() -> void:
	var report := DataImporter.new().run(DataImporter.DEFAULT_SOURCE_DIR, DataImporter.DEFAULT_OUTPUT_DIR, OVERWRITE)
	print(report.get_summary())
	if not report.written_files.is_empty():
		EditorInterface.get_resource_filesystem().scan()
