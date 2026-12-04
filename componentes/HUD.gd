extends CanvasLayer
## La interfaz que está siempre en pantalla: la barra de inventario y la Lupa.
##
## La Lupa es un MODO: se toca el botón (se queda encendido) y el SIGUIENTE
## toque inspecciona lo que haya debajo, en vez de caminar. Pensado para móvil,
## donde no existe el clic derecho.

## Capa de física de los objetos interactivos (la 3). En las máscaras cada capa
## es un bit: capa 1 = 1, capa 2 = 2, capa 3 = 4, capa 4 = 8...
const MASCARA_INTERACTIVOS: int = 4

## Lo que se dice al usar la lupa donde no hay nada.
@export var texto_nada: String = "No veo nada interesante por ahí."

@export_group("Inventario")
## Recuadro de cada hueco de la barra de inventario.
@export var estilo_hueco: StyleBox
## Tamaño de cada hueco. Los iconos son de 16×16; el resto es margen.
@export var tamano_hueco: Vector2 = Vector2(24, 24)


func _ready() -> void:
	$CapaLupa.hide()
	# "toggled" se emite al encender o apagar un botón con toggle_mode.
	$BotonLupa.toggled.connect(_on_boton_lupa_toggled)
	$CapaLupa.gui_input.connect(_on_capa_lupa_gui_input)

	# La barra no sabe CUÁNDO cambia el inventario: el GameState le avisa.
	GameState.inventario_cambiado.connect(_redibujar_inventario)
	# Y la dibujamos ya, por si al cargar la escena ya llevábamos cosas.
	_redibujar_inventario()


# --- Barra de inventario ---

## Borra todos los huecos y vuelve a crear uno por cada ítem del inventario.
## (Rehacerla entera es más sencillo que averiguar qué ha cambiado, y con
## unos pocos ítems no se nota.)
func _redibujar_inventario() -> void:
	var huecos: HBoxContainer = $BarraInventario/Huecos
	for hueco in huecos.get_children():
		huecos.remove_child(hueco)  # Fuera del contenedor YA...
		hueco.queue_free()          # ...y de la memoria al final del fotograma.
	for item in GameState.inventario:
		huecos.add_child(_crear_hueco(item))


## Crea por código el nodo de un hueco: un recuadro con el icono dentro.
##   Hueco (PanelContainer)
##   └── Icono (TextureRect)
func _crear_hueco(item: ItemData) -> Control:
	var hueco := PanelContainer.new()
	hueco.name = item.id
	hueco.custom_minimum_size = tamano_hueco
	# Que la barra no lo estire en vertical: centrado y de su tamaño mínimo.
	hueco.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hueco.add_theme_stylebox_override("panel", estilo_hueco)
	hueco.tooltip_text = item.nombre  # En PC, al dejar el ratón encima.

	var icono := TextureRect.new()
	icono.texture = item.icono
	icono.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED  # 16×16, sin estirar.
	hueco.add_child(icono)

	# Al tocar el hueco, inspeccionamos SU ítem. bind() "pega" el ítem a la
	# llamada: la señal solo trae el evento, y bind añade el item detrás.
	hueco.gui_input.connect(_on_hueco_gui_input.bind(item))
	return hueco


## Un toque (con cualquier botón, o con la lupa encendida) sobre un ítem de la
## barra lo inspecciona. Arrastrarlo para usarlo llegará en la fase 6.
func _on_hueco_gui_input(event: InputEvent, item: ItemData) -> void:
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		apagar_lupa()  # Si estaba encendida, ya ha cumplido.
		inspeccionar_item(item)


## Muestra la descripción de un ítem del inventario en el bocadillo.
func inspeccionar_item(item: ItemData) -> void:
	var texto := item.descripcion
	if texto == "":
		texto = "%s. Nada que destacar." % item.nombre
	var dialogo := get_tree().get_first_node_in_group("dialogo")
	if dialogo != null:
		dialogo.mostrar(texto)


# --- Lupa ---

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
