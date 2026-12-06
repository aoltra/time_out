class_name ItemData
extends Resource
## La "ficha" de un ítem del inventario: solo datos, sin comportamiento.
## Cada ítem del juego es un archivo .tres en datos/items/ hecho con esta plantilla
## (Inspector → New Resource → ItemData). El GameState guarda estas fichas.
##
## REGLA: el archivo se llama como su id: el ítem "palo_pegajoso" está en
## datos/items/palo_pegajoso.tres. Así se puede encontrar solo con el id.

const CARPETA: String = "res://datos/items/"

## Identificador interno, sin espacios ni tildes: "chicle", "palo_pegajoso"...
## Es lo que usa el código (recetas, puertas) para reconocer el ítem.
@export var id: String = ""
## Nombre que ve el jugador: "Chicle gigante".
@export var nombre: String = ""
## Dibujo para la barra de inventario (16×16).
@export var icono: Texture2D
## Comentario gracioso al inspeccionarlo en el inventario.
@export_multiline var descripcion: String = ""


## Ruta del archivo de un ítem a partir de su id.
static func ruta(id_item: String) -> String:
	return CARPETA + id_item + ".tres"


## Carga la ficha de un ítem a partir de su id ("palo_pegajoso").
## Es "static": se llama sobre la clase, sin tener ninguna ficha:
##     var palo := ItemData.cargar("palo_pegajoso")
static func cargar(id_item: String) -> ItemData:
	if not ResourceLoader.exists(ruta(id_item)):
		push_error("No existe la ficha del ítem '%s' (%s)" % [id_item, ruta(id_item)])
		return null
	return load(ruta(id_item))
