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

## Velocidad del efecto máquina de escribir. Cuanto más alto, más rápido.
@export var letras_por_segundo: float = 40.0

# El Tween que va destapando las letras (null si no hay ninguno).
var _tween: Tween


func _ready() -> void:
	# Empieza escondido. CanvasLayer tiene su propio "visible" (show/hide).
	hide()
	# "gui_input" es como el "input_event" del Area2D, pero para nodos Control.
	$Bloqueador.gui_input.connect(_on_bloqueador_gui_input)


## Enseña el bocadillo con un texto, letra a letra. Si ya había uno abierto,
## lo sustituye.
func mostrar(texto: String) -> void:
	var etiqueta: Label = $Panel/Texto
	etiqueta.text = texto
	show()
	_bloquear_jugador(true)

	# Efecto máquina de escribir: visible_ratio va de 0 (ninguna letra) a 1 (todas).
	# El Tween hace ese cambio poco a poco, él solo, durante "duracion" segundos.
	_parar_escritura()
	etiqueta.visible_ratio = 0.0
	var duracion: float = texto.length() / letras_por_segundo
	_tween = create_tween()
	_tween.tween_property(etiqueta, "visible_ratio", 1.0, duracion)


## ¿Se están escribiendo todavía las letras?
func escribiendo() -> bool:
	return _tween != null and _tween.is_running()


## Un toque: si aún se está escribiendo, enseña todo el texto de golpe;
## si ya estaba entero, cierra el bocadillo.
func avanzar() -> void:
	if escribiendo():
		_parar_escritura()
		$Panel/Texto.visible_ratio = 1.0
	else:
		cerrar()


## Detiene el Tween (si lo hay). Un Tween parado con kill() ya no sirve: se tira.
func _parar_escritura() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


## Esconde el bocadillo y avisa a quien esté esperando.
func cerrar() -> void:
	if not visible:
		return
	_parar_escritura()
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
		avanzar()


## Con teclado también se avanza, con la acción "accion" (E / Intro).
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("accion"):
		get_viewport().set_input_as_handled()
		avanzar()
