extends Node
## Estado de la partida que debe sobrevivir al cambiar de escenario:
## qué llevas en el inventario y qué cosas han pasado ya (flags).
##
## Es un AUTOLOAD: Godot lo crea al arrancar el juego, antes que cualquier escena,
## y lo cuelga de la raíz del árbol (/root/GameState). Al cambiar de escena se
## destruye la escena vieja, pero los autoloads siguen ahí con sus datos.
## Desde cualquier script se usa por su nombre:  GameState.anadir_item("chicle")
##
## Regla: nadie toca "inventario" ni "flags" directamente; se usan las funciones,
## para que siempre se emitan las señales.

## Se emite cada vez que el inventario cambia (al coger o al gastar un ítem).
## La barra de inventario (paso 4.4) la escuchará para redibujarse.
signal inventario_cambiado
## Se emite al cambiar un flag. Por ejemplo, una puerta puede abrirse sola.
signal flag_cambiado(nombre: String, valor: bool)

## Identificadores de los ítems que llevas, en el orden en que los cogiste.
## (En el paso 4.2 serán recursos ItemData en lugar de textos.)
var inventario: Array[String] = []

## Cosas que han pasado en la partida: "verja_abierta", "canasta_bajada"...
## Si un flag no está en el diccionario, se considera false.
var flags: Dictionary = {}


# --- Inventario ---

## Añade un ítem. Devuelve false si ya lo tenías (no hay ítems repetidos).
func anadir_item(id: String) -> bool:
	if tiene_item(id):
		return false
	inventario.append(id)
	inventario_cambiado.emit()
	return true


## Gasta un ítem (por ejemplo, al usar la llave). Devuelve false si no lo tenías.
func quitar_item(id: String) -> bool:
	if not tiene_item(id):
		return false
	inventario.erase(id)
	inventario_cambiado.emit()
	return true


func tiene_item(id: String) -> bool:
	return id in inventario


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


# --- Partida ---

## Vacía todo, como al empezar una partida nueva.
func reiniciar() -> void:
	inventario.clear()
	flags.clear()
	inventario_cambiado.emit()
