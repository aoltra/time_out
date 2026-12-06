extends Node
## Las combinaciones de ítems del juego. No están escritas en el código: se
## leen de datos/recetas.json al arrancar. Para añadir una receta basta con
## editar ese archivo (diseño orientado a datos).
##
## Uso:  var texto := Recetas.combinar(chicle, palo)

const RUTA: String = "res://datos/recetas.json"

## Lo que dice el personaje si dos ítems no se pueden combinar.
## (En el paso 6.5 habrá frases graciosas distintas.)
const TEXTO_NO_COMBINAN: String = "No se me ocurre cómo juntar %s con %s."

# Lista de recetas tal cual vienen del JSON: cada una es un Dictionary con
# "ingredientes" (lista de 2 ids), "resultado" (id) y "texto".
var _recetas: Array = []


func _ready() -> void:
	_cargar()


func _cargar() -> void:
	# 1. Leer el archivo entero como un texto.
	if not FileAccess.file_exists(RUTA):
		push_error("No encuentro %s" % RUTA)
		return
	var texto := FileAccess.get_file_as_string(RUTA)

	# 2. Convertir el texto JSON en datos de Godot (Dictionary, Array, String…).
	#    Con un objeto JSON (en vez de JSON.parse_string) sabemos en qué línea
	#    está el error si nos equivocamos al escribir el archivo.
	var json := JSON.new()
	if json.parse(texto) != OK:
		push_error("Error en %s, línea %d: %s" \
				% [RUTA, json.get_error_line(), json.get_error_message()])
		return
	var datos: Variant = json.data
	if not (datos is Dictionary and datos.has("recetas")):
		push_error("%s debe ser { \"recetas\": [ ... ] }" % RUTA)
		return
	_recetas = datos["recetas"]

	# 3. Comprobar que los resultados existen: mejor un aviso al arrancar que
	#    un fallo raro en mitad de la partida.
	for receta in _recetas:
		if not ResourceLoader.exists(ItemData.ruta(receta["resultado"])):
			push_warning("Receta %s: no existe el ítem resultado '%s'" \
					% [receta["ingredientes"], receta["resultado"]])


## Busca la receta de dos ítems (en cualquier orden). {} si no hay.
func buscar(id_a: String, id_b: String) -> Dictionary:
	for receta in _recetas:
		var ingredientes: Array = receta["ingredientes"]
		if (ingredientes[0] == id_a and ingredientes[1] == id_b) \
				or (ingredientes[0] == id_b and ingredientes[1] == id_a):
			return receta
	return {}


## Intenta combinar dos ítems del inventario. Si hay receta, gasta los dos
## ingredientes y añade el resultado. Devuelve lo que debe decir el personaje.
func combinar(a: ItemData, b: ItemData) -> String:
	var receta := buscar(a.id, b.id)
	if receta.is_empty():
		return TEXTO_NO_COMBINAN % [a.nombre.to_lower(), b.nombre.to_lower()]

	var resultado := ItemData.cargar(receta["resultado"])
	if resultado == null:
		return "Algo ha fallado al combinar. (Mira el Depurador.)"
	GameState.quitar_item(a.id)
	GameState.quitar_item(b.id)
	GameState.anadir_item(resultado)
	return receta.get("texto", "¡Has conseguido: %s!" % resultado.nombre)
