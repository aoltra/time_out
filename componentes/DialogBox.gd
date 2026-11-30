extends CanvasLayer
## Bocadillo de texto. Muestra una frase abajo de la pantalla y se cierra con un toque.
## Es un CanvasLayer: se dibuja "pegado al cristal", así que NO se mueve con la cámara.
##
## Uso desde cualquier nodo:
##     var dialogo := get_tree().get_first_node_in_group("dialogo")
##     dialogo.mostrar("Hola")
##     await dialogo.cerrado   # (opcional) esperar a que el jugador lo cierre

## Se emite cuando el jugador cierra el bocadillo.
signal cerrado


func _ready() -> void:
	# Empieza escondido. CanvasLayer tiene su propio "visible" (show/hide).
	hide()
	# "gui_input" es como el "input_event" del Area2D, pero para nodos Control.
	$Bloqueador.gui_input.connect(_on_bloqueador_gui_input)


## Enseña el bocadillo con un texto. Si ya había uno abierto, lo sustituye.
func mostrar(texto: String) -> void:
	$Panel/Texto.text = texto
	show()
	_bloquear_jugador(true)


## Esconde el bocadillo y avisa a quien esté esperando.
func cerrar() -> void:
	if not visible:
		return
	hide()
	_bloquear_jugador(false)
	cerrado.emit()


## Mientras se lee el bocadillo, el jugador se queda quieto.
func _bloquear_jugador(valor: bool) -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador != null:
		jugador.bloqueado = valor


## El Bloqueador ocupa toda la pantalla: cualquier toque mientras el bocadillo
## está abierto llega aquí (y NO al jugador ni a los objetos del escenario).
func _on_bloqueador_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		# "Este evento ya está usado": nadie más lo recibirá.
		$Bloqueador.accept_event()
		cerrar()


## Con teclado también se cierra, con la acción "accion" (E / Intro).
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("accion"):
		get_viewport().set_input_as_handled()
		cerrar()
