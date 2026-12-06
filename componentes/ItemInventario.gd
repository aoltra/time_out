extends PanelContainer
## Un hueco de la barra de inventario con su ítem. Se puede:
##   - TOCAR (pulsar y soltar sin moverse): emite "tocado" → el HUD lo inspecciona.
##   - ARRASTRAR (pulsar y mover): Godot llama a _get_drag_data() y el icono
##     sigue al dedo o al ratón hasta que se suelta.
##   - RECIBIR otro ítem que le sueltan encima: emite "combinado".

## Se emite al tocarlo sin arrastrar.
signal tocado(item: ItemData)
## Se emite cuando le sueltan otro ítem encima: "combina arrastrado con destino".
signal combinado(arrastrado: ItemData, destino: ItemData)

## Cuánto se sube el icono arrastrado por encima del dedo, para que el dedo
## no lo tape (en PC queda un poco por encima del cursor).
@export var elevacion_arrastre: float = 12.0
## Transparencia del hueco mientras su ítem va "en la mano".
@export var alfa_arrastrando: float = 0.35
## Aspecto del hueco mientras le pasas por encima otro ítem que puede recibir.
@export var estilo_resaltado: StyleBox

## El ítem de este hueco. Se pone ANTES de añadirlo al árbol.
var item: ItemData

# ¿Ha empezado un arrastre desde que se pulsó? Así sabemos si fue un toque.
var _arrastrado: bool = false
# El estilo normal del hueco, para volver a él después de resaltarlo.
var _estilo_normal: StyleBox


func _ready() -> void:
	name = item.id
	$Icono.texture = item.icono
	tooltip_text = item.nombre  # En PC, al dejar el ratón encima.
	_estilo_normal = get_theme_stylebox("panel")


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.pressed:
		_arrastrado = false  # Empieza un posible toque… o un arrastre.
		accept_event()
	elif not _arrastrado:
		# Se soltó sin haber arrastrado: era un toque.
		accept_event()
		tocado.emit(item)


## Godot la llama SOLO cuando se pulsa sobre este nodo y se mueve un poco.
## Lo que devuelve son los "datos" que viajan con el arrastre (aquí, la ficha
## del ítem). Si devolviera null, no habría arrastre.
func _get_drag_data(_at_position: Vector2) -> Variant:
	_arrastrado = true

	# La "vista previa": lo que se dibuja pegado al cursor mientras se arrastra.
	# Godot coloca la esquina de arriba a la izquierda del nodo en el cursor,
	# así que metemos el icono dentro de un Control y lo desplazamos para que
	# quede centrado en horizontal y un poco por encima.
	var vista := Control.new()
	var icono := TextureRect.new()
	icono.texture = item.icono
	icono.position = -item.icono.get_size() / 2.0 - Vector2(0, elevacion_arrastre)
	vista.add_child(icono)
	set_drag_preview(vista)

	modulate.a = alfa_arrastrando  # El hueco se queda "vacío" mientras tanto.
	return item


# --- Recibir un ítem (este hueco es el DESTINO del arrastre) ---

## Godot la llama una y otra vez mientras un arrastre pasa por ENCIMA de este
## nodo: "¿aceptarías esto si te lo soltaran aquí?". Si devuelve false, el
## cursor muestra que ahí no se puede soltar y _drop_data no se llamará.
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	# Solo ítems, y no él mismo (soltar el chicle sobre el chicle no tiene sentido).
	var vale: bool = data is ItemData and data != item
	_resaltar(vale)
	return vale


## Godot la llama al soltar encima (solo si _can_drop_data dijo que sí).
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	_resaltar(false)
	# El hueco no decide QUÉ pasa al combinar: solo avisa. Lo decidirán las
	# recetas (paso 6.3).
	combinado.emit(data, item)


func _resaltar(encendido: bool) -> void:
	add_theme_stylebox_override("panel", estilo_resaltado if encendido else _estilo_normal)


## Las notificaciones son avisos que Godot manda a los nodos.
func _notification(what: int) -> void:
	match what:
		NOTIFICATION_DRAG_END:
			# Llega a TODOS los Control cuando termina cualquier arrastre.
			modulate.a = 1.0
			_resaltar(false)
		NOTIFICATION_MOUSE_EXIT:
			# El arrastre se fue de encima sin soltar: dejamos de resaltar.
			_resaltar(false)
