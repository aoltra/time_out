extends PanelContainer
## Un hueco de la barra de inventario con su ítem. Se puede:
##   - TOCAR (pulsar y soltar sin moverse): emite "tocado" → el HUD lo inspecciona.
##   - ARRASTRAR (pulsar y mover): Godot llama a _get_drag_data() y el icono
##     sigue al dedo o al ratón hasta que se suelta.

## Se emite al tocarlo sin arrastrar.
signal tocado(item: ItemData)

## Cuánto se sube el icono arrastrado por encima del dedo, para que el dedo
## no lo tape (en PC queda un poco por encima del cursor).
@export var elevacion_arrastre: float = 12.0
## Transparencia del hueco mientras su ítem va "en la mano".
@export var alfa_arrastrando: float = 0.35

## El ítem de este hueco. Se pone ANTES de añadirlo al árbol.
var item: ItemData

# ¿Ha empezado un arrastre desde que se pulsó? Así sabemos si fue un toque.
var _arrastrado: bool = false


func _ready() -> void:
	name = item.id
	$Icono.texture = item.icono
	tooltip_text = item.nombre  # En PC, al dejar el ratón encima.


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


## Las notificaciones son avisos que Godot manda a los nodos. DRAG_END llega a
## todos los Control cuando termina cualquier arrastre (se suelte donde se suelte).
func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		modulate.a = 1.0
