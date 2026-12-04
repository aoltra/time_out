extends Node
## Cambia de escenario y coloca al jugador delante de la puerta por la que llega.
##
## Es un autoload porque tiene que "recordar" algo DURANTE el cambio de escena:
## la escena vieja (con la puerta por la que sales) se destruye, y la nueva aún
## no sabe por dónde entras. Este nodo sobrevive al cambio y hace de puente.
##
## Uso:  CambioEscena.ir_a("res://escenas/acto1/Vestibulo.tscn", "PuertaPista")

# Nombre del nodo Puerta del escenario NUEVO junto al que aparece el jugador.
# Vacío = el jugador se queda donde esté colocado en la escena (por ejemplo, F6).
var _puerta_llegada: String = ""


func _ready() -> void:
	# SceneTree avisa cuando la escena nueva ya está en el árbol y lista (_ready hecho).
	get_tree().scene_changed.connect(_on_escena_cambiada)


## Va al escenario "escena" y aparece delante de la puerta llamada "puerta_llegada".
func ir_a(escena: String, puerta_llegada: String = "") -> void:
	_puerta_llegada = puerta_llegada
	# call_deferred: quien nos llama suele estar en mitad de un paso de física
	# (el jugador acaba de llegar a la puerta). Cambiamos al final del fotograma.
	get_tree().change_scene_to_file.call_deferred(escena)


func _on_escena_cambiada() -> void:
	if _puerta_llegada == "":
		return
	var puerta := _buscar_puerta(_puerta_llegada)
	if puerta == null:
		# push_warning sale en amarillo en el Depurador, sin parar el juego.
		push_warning("No hay ninguna puerta llamada '%s' en %s" \
				% [_puerta_llegada, get_tree().current_scene.scene_file_path])
	else:
		_colocar_jugador(puerta)
	_puerta_llegada = ""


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
