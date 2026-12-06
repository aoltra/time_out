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

## Escena de cada hueco de la barra (se instancia una por ítem).
const ITEM_INVENTARIO: PackedScene = preload("res://componentes/ItemInventario.tscn")


func _ready() -> void:
	$CapaLupa.hide()
	# "toggled" se emite al encender o apagar un botón con toggle_mode.
	$BotonLupa.toggled.connect(_on_boton_lupa_toggled)
	$CapaLupa.gui_input.connect(_on_capa_lupa_gui_input)

	# CapaSoltar no tiene script: le "prestamos" dos funciones del HUD para que
	# pueda recibir ítems arrastrados (el primer Callable vacío = no se arrastra
	# nada DESDE ella).
	$CapaSoltar.set_drag_forwarding(Callable(), _puede_soltar_en_escenario, _soltar_en_escenario)
	$CapaSoltar.mouse_exited.connect(_resaltar_objeto.bind(null))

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


## Crea el hueco de un ítem a partir de la escena ItemInventario.tscn.
func _crear_hueco(item: ItemData) -> Control:
	var hueco := ITEM_INVENTARIO.instantiate()
	hueco.item = item  # Antes de add_child, para que su _ready() ya lo tenga.
	# El hueco sabe arrastrarse solo; al HUD solo le avisa cuando lo TOCAN.
	hueco.tocado.connect(_on_item_tocado)
	hueco.combinado.connect(_on_items_combinados)
	return hueco


## Un toque sin arrastrar (con cualquier botón, o con la lupa encendida) sobre
## un ítem de la barra lo inspecciona.
func _on_item_tocado(item: ItemData) -> void:
	apagar_lupa()  # Si estaba encendida, ya ha cumplido.
	inspeccionar_item(item)


## Se ha soltado un ítem encima de otro: que decidan las recetas.
## (Si se combinan, el GameState avisa y la barra se redibuja sola.)
func _on_items_combinados(arrastrado: ItemData, destino: ItemData) -> void:
	_decir(Recetas.combinar(arrastrado, destino))


## Muestra la descripción de un ítem del inventario en el bocadillo.
func inspeccionar_item(item: ItemData) -> void:
	var texto := item.descripcion
	if texto == "":
		texto = "%s. Nada que destacar." % item.nombre
	_decir(texto)


func _decir(texto: String) -> void:
	var dialogo := get_tree().get_first_node_in_group("dialogo")
	if dialogo != null:
		dialogo.mostrar(texto)


# --- Soltar ítems sobre el escenario ---

# El objeto del escenario que está resaltado mientras arrastramos.
var _objeto_resaltado: ObjetoEscenario = null


## Las notificaciones de arrastre llegan a TODOS los nodos del árbol.
## Solo mientras se arrastra algo, la CapaSoltar recibe el ratón; el resto del
## tiempo es "invisible" y los toques llegan al escenario como siempre.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_DRAG_BEGIN:
			$CapaSoltar.mouse_filter = Control.MOUSE_FILTER_STOP
		NOTIFICATION_DRAG_END:
			$CapaSoltar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_resaltar_objeto(null)


## "¿Se puede soltar aquí?": solo si es un ítem y hay un objeto debajo.
func _puede_soltar_en_escenario(posicion: Vector2, data: Variant) -> bool:
	var objeto: ObjetoEscenario = _objeto_en(posicion) if data is ItemData else null
	_resaltar_objeto(objeto)
	return objeto != null


func _soltar_en_escenario(posicion: Vector2, data: Variant) -> void:
	var objeto := _objeto_en(posicion)
	_resaltar_objeto(null)
	if objeto != null:
		objeto.usar_item(data)  # El jugador va hasta él y lo usa.


## Apaga el resaltado del objeto anterior y enciende el del nuevo (o ninguno).
func _resaltar_objeto(objeto: ObjetoEscenario) -> void:
	if objeto == _objeto_resaltado:
		return
	if is_instance_valid(_objeto_resaltado):
		_objeto_resaltado.resaltar(false)
	_objeto_resaltado = objeto
	if objeto != null:
		objeto.resaltar(true)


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
		_decir(texto_nada)


## Pregunta al motor de física: "¿qué objeto interactivo hay en este punto?".
## Devuelve el objeto o null si no hay ninguno.
func _objeto_en(posicion_pantalla: Vector2) -> ObjetoEscenario:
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
		if resultado.collider is ObjetoEscenario:
			return resultado.collider
	return null
