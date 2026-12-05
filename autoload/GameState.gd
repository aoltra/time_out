extends Node
## Estado de la partida que debe sobrevivir al cambiar de escenario:
## qué llevas en el inventario y qué cosas han pasado ya (flags).
##
## Es un AUTOLOAD: Godot lo crea al arrancar el juego, antes que cualquier escena,
## y lo cuelga de la raíz del árbol (/root/GameState). Al cambiar de escena se
## destruye la escena vieja, pero los autoloads siguen ahí con sus datos.
## Desde cualquier script se usa por su nombre:  GameState.tiene_item("chicle")
##
## Regla: nadie toca "inventario" ni "flags" directamente; se usan las funciones,
## para que siempre se emitan las señales.

## Se emite cada vez que el inventario cambia (al coger o al gastar un ítem).
## La barra de inventario (paso 4.4) la escuchará para redibujarse.
signal inventario_cambiado
## Se emite al cambiar un flag. Por ejemplo, una puerta puede abrirse sola.
signal flag_cambiado(nombre: String, valor: bool)

## Las fichas (ItemData) de los ítems que llevas, en el orden en que los cogiste.
var inventario: Array[ItemData] = []

## Cosas que han pasado en la partida: "verja_abierta", "canasta_bajada"...
## Si un flag no está en el diccionario, se considera false.
var flags: Dictionary = {}

## Lo que ha cambiado en cada escenario, para que siga así al volver.
## { ruta de la escena: { ruta del nodo: { clave: valor } } }
## Por ejemplo:
## { "res://escenas/acto1/PistaPrincipal.tscn": { "Objetos/Silbato": { "recogido": true } } }
var escenarios: Dictionary = {}


# --- Inventario ---

## Añade un ítem. Devuelve false si ya lo tenías (no hay ítems repetidos).
func anadir_item(item: ItemData) -> bool:
	if item == null or tiene_item(item.id):
		return false
	inventario.append(item)
	inventario_cambiado.emit()
	return true


## Gasta un ítem (por ejemplo, al usar la llave). Devuelve false si no lo tenías.
## Se pide por id: quien gasta la llave sabe cómo se llama, no necesita la ficha.
func quitar_item(id: String) -> bool:
	var item := buscar_item(id)
	if item == null:
		return false
	inventario.erase(item)
	inventario_cambiado.emit()
	return true


func tiene_item(id: String) -> bool:
	return buscar_item(id) != null


## Devuelve la ficha del ítem con ese id si lo llevas, o null si no.
func buscar_item(id: String) -> ItemData:
	for item in inventario:
		if item.id == id:
			return item
	return null


# --- Flags ---

## Marca que algo ha pasado (o deja de haber pasado, con valor = false).
func poner_flag(nombre: String, valor: bool = true) -> void:
	if flags.get(nombre, false) == valor:
		return  # Nada cambia: no molestamos a nadie con la señal.
	flags[nombre] = valor
	flag_cambiado.emit(nombre, valor)


## ¿Ha pasado esto? Los flags que nunca se pusieron valen false.
func flag(nombre: String) -> bool:
	return flags.get(nombre, false)


# --- Estado de cada escenario ---

## Apunta algo de un nodo del escenario actual ("recogido", "abierta"...).
func guardar_estado(nodo: Node, clave: String, valor: Variant) -> void:
	var escena: String = nodo.get_tree().current_scene.scene_file_path
	var ruta := _ruta_en_escena(nodo)
	# get(..., {}) devuelve un diccionario vacío si aún no había nada apuntado.
	var del_escenario: Dictionary = escenarios.get(escena, {})
	var del_nodo: Dictionary = del_escenario.get(ruta, {})
	del_nodo[clave] = valor
	del_escenario[ruta] = del_nodo
	escenarios[escena] = del_escenario


## Lee lo apuntado de un nodo del escenario actual, o "por_defecto" si no hay nada.
func leer_estado(nodo: Node, clave: String, por_defecto: Variant = null) -> Variant:
	var escena: String = nodo.get_tree().current_scene.scene_file_path
	var del_escenario: Dictionary = escenarios.get(escena, {})
	var del_nodo: Dictionary = del_escenario.get(_ruta_en_escena(nodo), {})
	return del_nodo.get(clave, por_defecto)


## Ruta del nodo dentro de su escenario ("Objetos/Silbato"). Es la misma cada
## vez que se carga la escena, así que sirve para reconocerlo al volver.
func _ruta_en_escena(nodo: Node) -> String:
	return str(nodo.get_tree().current_scene.get_path_to(nodo))


# --- Partida ---

## Vacía todo, como al empezar una partida nueva.
func reiniciar() -> void:
	inventario.clear()
	flags.clear()
	escenarios.clear()
	inventario_cambiado.emit()
