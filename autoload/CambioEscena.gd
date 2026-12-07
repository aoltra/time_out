extends Node
## Cambia de escenario con un fundido a negro y coloca al jugador delante de la
## puerta por la que llega.
##
## Es un autoload porque tiene que "recordar" cosas DURANTE el cambio de escena:
## la escena vieja (con la puerta por la que sales) se destruye, y la nueva aún
## no sabe por dónde entras. Este nodo sobrevive al cambio y hace de puente.
## Por la misma razón el fundido vive aquí: si estuviera en la escena vieja,
## desaparecería con ella a mitad de la animación.
##
## Es una ESCENA autoload (CambioEscena.tscn), no solo un script, porque
## necesita nodos hijos: Fundido (CanvasLayer) → Negro (ColorRect).
##
## Uso:  CambioEscena.ir_a("res://escenas/acto1/Vestibulo.tscn", "PuertaPista")

## Se emite cuando termina un cambio de escenario (la pantalla ya está aclarada
## y el jugador desbloqueado). Útil para empezar una escena animada al llegar.
signal transicion_terminada

## Segundos que tarda en oscurecerse la pantalla (y otros tantos en aclararse).
@export var duracion_fundido: float = 0.25

# ¿Hay un cambio en marcha? Evita empezar otro a la vez (dos toques rápidos).
var _en_transicion: bool = false

@onready var _negro: ColorRect = $Fundido/Negro


func _ready() -> void:
	# Empieza transparente y sin estorbar a los clics.
	_negro.color.a = 0.0
	_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Va al escenario "escena" y aparece delante de la puerta llamada "puerta_llegada".
## Es una función ASÍNCRONA: tiene varios "await" y tarda medio segundo en acabar.
## Quien la llama no necesita esperarla.
func ir_a(escena: String, puerta_llegada: String = "") -> void:
	if _en_transicion:
		return
	_en_transicion = true

	# Durante el fundido nada responde: ni clics (el Negro los para)...
	_negro.mouse_filter = Control.MOUSE_FILTER_STOP
	# ...ni teclado (el jugador se queda quieto).
	_bloquear_jugador(true)

	# 1. Oscurecer y ESPERAR a que termine.
	await _fundir_a(1.0)

	# 2. Cambiar de escena y esperar a que la nueva esté lista. Ya no estamos
	#    dentro de un paso de física (venimos de un Tween), así que no hace
	#    falta call_deferred.
	get_tree().change_scene_to_file(escena)
	await get_tree().scene_changed

	# 3. Colocar al jugador (de la escena NUEVA) con la pantalla aún en negro.
	if puerta_llegada != "":
		var puerta := _buscar_puerta(puerta_llegada)
		if puerta == null:
			# push_warning sale en amarillo en el Depurador, sin parar el juego.
			push_warning("No hay ninguna puerta llamada '%s' en %s" \
					% [puerta_llegada, escena])
		else:
			_colocar_jugador(puerta)
	_bloquear_jugador(true)

	# 4. Aclarar y devolver el control.
	await _fundir_a(0.0)
	_bloquear_jugador(false)
	_negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en_transicion = false
	transicion_terminada.emit()


## ¿Hay un cambio de escenario en marcha?
func en_transicion() -> bool:
	return _en_transicion


## Anima la transparencia del Negro hasta "alfa" (1 = negro total, 0 = invisible)
## y no termina hasta que la animación acaba.
func _fundir_a(alfa: float) -> void:
	# El Tween pertenece a este nodo (autoload), así que sobrevive al cambio de escena.
	var tween := create_tween()
	tween.tween_property(_negro, "color:a", alfa, duracion_fundido)
	# Un Tween emite "finished" al acabar: esperarlo convierte la animación en
	# un paso más de la receta.
	await tween.finished


## Busca, entre todos los nodos del grupo "puertas", el que tenga ese nombre.
func _buscar_puerta(nombre: String) -> Node2D:
	for puerta in get_tree().get_nodes_in_group("puertas"):
		if puerta.name == nombre:
			return puerta
	return null


func _colocar_jugador(puerta: Node2D) -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return
	# La puerta y el jugador tienen el origen en la base: basta con igualarlos.
	jugador.global_position = puerta.global_position

	var camara := get_viewport().get_camera_2d()
	if camara != null:
		# Mirar hacia el centro del escenario (lo deducimos de los límites de la cámara).
		jugador.mirar_hacia((camara.limit_left + camara.limit_right) / 2.0)
		# Sin esto, la cámara "viajaría" con suavizado desde la posición vieja.
		camara.force_update_scroll()
		camara.reset_smoothing()


func _bloquear_jugador(valor: bool) -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador != null:
		jugador.bloqueado = valor
