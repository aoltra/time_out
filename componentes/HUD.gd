extends CanvasLayer
## Botones de la interfaz que están siempre en pantalla. De momento, la Lupa.
##
## La Lupa es un MODO: se toca el botón (se queda encendido) y el SIGUIENTE
## toque inspecciona lo que haya debajo, en vez de caminar. Pensado para móvil,
## donde no existe el clic derecho.

## Capa de física de los objetos interactivos (la 3). En las máscaras cada capa
## es un bit: capa 1 = 1, capa 2 = 2, capa 3 = 4, capa 4 = 8...
const MASCARA_INTERACTIVOS: int = 4

## Lo que se dice al usar la lupa donde no hay nada.
@export var texto_nada: String = "No veo nada interesante por ahí."


func _ready() -> void:
	$CapaLupa.hide()
	# "toggled" se emite al encender o apagar un botón con toggle_mode.
	$BotonLupa.toggled.connect(_on_boton_lupa_toggled)
	$CapaLupa.gui_input.connect(_on_capa_lupa_gui_input)


## Con la lupa encendida, la CapaLupa tapa la pantalla y se queda los toques:
## ni el jugador camina ni los objetos hacen su acción obvia.
func _on_boton_lupa_toggled(encendida: bool) -> void:
	$CapaLupa.visible = encendida


func apagar_lupa() -> void:
	# Cambiar button_pressed también emite "toggled", que esconde la CapaLupa.
	$BotonLupa.button_pressed = false


## Un toque con la lupa encendida: miramos qué hay ahí y lo inspeccionamos.
func _on_capa_lupa_gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	$CapaLupa.accept_event()
	apagar_lupa()  # La lupa sirve para UN toque.

	var objeto := _objeto_en(event.position)
	if objeto != null:
		objeto.inspeccionar()
	else:
		var dialogo := get_tree().get_first_node_in_group("dialogo")
		if dialogo != null:
			dialogo.mostrar(texto_nada)


## Pregunta al motor de física: "¿qué objeto interactivo hay en este punto?".
## Devuelve el objeto o null si no hay ninguno.
func _objeto_en(posicion_pantalla: Vector2) -> Node:
	# El toque llega en coordenadas de PANTALLA, pero los objetos viven en el
	# MUNDO (que se desplaza con la cámara). La transformación del canvas pasa
	# del mundo a la pantalla; su inversa, de la pantalla al mundo.
	var posicion_mundo: Vector2 = \
			get_viewport().get_canvas_transform().affine_inverse() * posicion_pantalla

	var consulta := PhysicsPointQueryParameters2D.new()
	consulta.position = posicion_mundo
	consulta.collide_with_areas = true    # Los objetos son Area2D...
	consulta.collide_with_bodies = false  # ...no nos interesan suelo ni jugador.
	consulta.collision_mask = MASCARA_INTERACTIVOS

	var espacio := get_viewport().find_world_2d().direct_space_state
	for resultado in espacio.intersect_point(consulta):
		if resultado.collider.has_method("inspeccionar"):
			return resultado.collider
	return null
