extends Node
## Las combinaciones de ítems del juego. No están escritas en el código: se
## leen de datos/recetas.json al arrancar. Para añadir una receta basta con
## editar ese archivo (diseño orientado a datos).
##
## Uso:  var texto := Recetas.combinar(chicle, palo)

const RUTA: String = "res://datos/recetas.json"

## Por si el JSON no trae frases genéricas.
const FALLO_POR_DEFECTO: String = "No se me ocurre cómo juntar {a} con {b}."

# Lista de recetas tal cual vienen del JSON: cada una es un Dictionary con
# "ingredientes" (lista de 2 ids), "resultado" (id) y "texto".
var _recetas: Array = []
# Frases para combinaciones concretas que NO funcionan: "ingredientes" y "texto".
var _fallos: Array = []
# Frases para cualquier otro fallo, con {a} y {b} en lugar de los nombres
# ({A} y {B}: con la primera letra en mayúscula, para empezar una frase).
var _fallos_genericos: Array = []
# La última frase genérica dicha, para no repetirla dos veces seguidas.
var _ultima_generica: String = ""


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
	# get(..., []): si el JSON no trae fallos, listas vacías (no es un error).
	_fallos = datos.get("fallos", [])
	_fallos_genericos = datos.get("fallos_genericos", [])

	# 3. Comprobar que los resultados existen: mejor un aviso al arrancar que
	#    un fallo raro en mitad de la partida.
	for receta in _recetas:
		if not ResourceLoader.exists(ItemData.ruta(receta["resultado"])):
			push_warning("Receta %s: no existe el ítem resultado '%s'" \
					% [receta["ingredientes"], receta["resultado"]])


## Busca la receta de dos ítems (en cualquier orden). {} si no hay.
func buscar(id_a: String, id_b: String) -> Dictionary:
	return _buscar_en(_recetas, id_a, id_b)


## Busca en una lista (recetas o fallos) la entrada con esos dos ingredientes,
## en cualquier orden. {} si no hay.
func _buscar_en(lista: Array, id_a: String, id_b: String) -> Dictionary:
	for entrada in lista:
		var ingredientes: Array = entrada["ingredientes"]
		if (ingredientes[0] == id_a and ingredientes[1] == id_b) \
				or (ingredientes[0] == id_b and ingredientes[1] == id_a):
			return entrada
	return {}


## La frase cuando A y B no hacen nada juntos: primero una específica para esa
## pareja (que a veces da una pista); si no hay, una genérica al azar.
func frase_de_fallo(id_a: String, nombre_a: String, id_b: String, nombre_b: String) -> String:
	var fallo := _buscar_en(_fallos, id_a, id_b)
	if not fallo.is_empty():
		return fallo["texto"]

	var plantilla := FALLO_POR_DEFECTO
	if not _fallos_genericos.is_empty():
		plantilla = _fallos_genericos.pick_random()
		# Con más de una frase, evitamos repetir la última.
		while _fallos_genericos.size() > 1 and plantilla == _ultima_generica:
			plantilla = _fallos_genericos.pick_random()
		_ultima_generica = plantilla
	# format() sustituye cada {clave} por su valor del diccionario.
	var a := nombre_a.to_lower()
	var b := nombre_b.to_lower()
	return plantilla.format({"a": a, "b": b, "A": _mayuscula_inicial(a), "B": _mayuscula_inicial(b)})


## "silbato dorado" → "Silbato dorado" (capitalize() pondría "Silbato Dorado").
func _mayuscula_inicial(texto: String) -> String:
	return texto.left(1).to_upper() + texto.substr(1)


## Intenta combinar dos ítems del inventario. Si hay receta, gasta los dos
## ingredientes y añade el resultado. Devuelve lo que debe decir el personaje.
func combinar(a: ItemData, b: ItemData) -> String:
	var receta := buscar(a.id, b.id)
	if receta.is_empty():
		return frase_de_fallo(a.id, a.nombre, b.id, b.nombre)

	return _aplicar(receta)


## Intenta usar un ítem del inventario con un objeto del escenario (por su id,
## por ejemplo "cubo"). Devuelve lo que debe decir el personaje.
func usar_en_objeto(item: ItemData, id_objeto: String, nombre_objeto: String) -> String:
	var receta := {} if id_objeto == "" else buscar(item.id, id_objeto)
	if receta.is_empty():
		return frase_de_fallo(item.id, item.nombre, id_objeto, nombre_objeto)
	return _aplicar(receta)


## Aplica una receta: gasta los ingredientes QUE ESTÉN EN EL INVENTARIO (un
## objeto del escenario, como el cubo, no se gasta) y añade el resultado.
func _aplicar(receta: Dictionary) -> String:
	var resultado := ItemData.cargar(receta["resultado"])
	if resultado == null:
		return "Algo ha fallado al combinar. (Mira el Depurador.)"
	for id_ingrediente in receta["ingredientes"]:
		GameState.quitar_item(id_ingrediente)  # Si no lo llevamos, no hace nada.
	GameState.anadir_item(resultado)
	return receta.get("texto", "¡Has conseguido: %s!" % resultado.nombre)
