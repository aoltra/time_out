extends CanvasLayer
## Teclado numérico reutilizable (conserjería, jaula del gimnasio, puerta blindada).
## Aparece encima del juego; se teclea con los botones (o con el teclado del PC).
##
## Uso (siempre con await, porque espera a que el jugador termine):
##     var teclado := preload("res://componentes/TecladoCodigo.tscn").instantiate()
##     get_tree().current_scene.add_child(teclado)
##     var acertado: bool = await teclado.pedir_codigo("1985")
##     teclado.queue_free()

## Se emite al acabar: true si acertó el código, false si se fue sin acertarlo.
signal terminado(acertado: bool)

## Teclas en el orden de la rejilla (3 columnas).
const TECLAS: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "←", "0", "OK"]

@export_group("Aspecto")
@export var estilo_boton: StyleBox
@export var estilo_boton_encima: StyleBox
@export var estilo_boton_pulsado: StyleBox
@export var tamano_boton: Vector2 = Vector2(32, 24)
@export var color_normal: Color = Color("#2ce8f5")
@export var color_error: Color = Color("#e43b44")
@export var color_acierto: Color = Color("#63c74d")

var _codigo: String = ""
var _tecleado: String = ""
# Mientras enseña "ERROR" o "ABIERTO", las teclas no hacen nada.
var _ocupado: bool = false

@onready var _pantalla: Label = $Panel/Caja/Pantalla


func _ready() -> void:
	hide()
	# Los 12 botones se crean por código, en orden, y la rejilla los coloca.
	for tecla in TECLAS:
		$Panel/Caja/Botones.add_child(_crear_boton(tecla))
	# Tocar fuera del teclado = salir sin abrir.
	$Fondo.gui_input.connect(_on_fondo_gui_input)


## Enseña el teclado y ESPERA hasta que el jugador acierte o se vaya.
## Devuelve true si acertó. Es asíncrona: hay que llamarla con await.
func pedir_codigo(codigo: String, titulo: String = "Introduce el código") -> bool:
	_codigo = codigo
	_tecleado = ""
	$Panel/Caja/Titulo.text = titulo
	_actualizar_pantalla(color_normal)
	show()
	_bloquear_jugador(true)

	# Aquí la función se queda "en pausa" hasta que alguien emita "terminado".
	var acertado: bool = await terminado

	hide()
	_bloquear_jugador(false)
	return acertado


func _crear_boton(tecla: String) -> Button:
	var boton := Button.new()
	boton.text = tecla
	boton.custom_minimum_size = tamano_boton
	boton.focus_mode = Control.FOCUS_NONE  # Que Espacio/Intro no lo pulsen.
	boton.add_theme_stylebox_override("normal", estilo_boton)
	boton.add_theme_stylebox_override("hover", estilo_boton_encima)
	boton.add_theme_stylebox_override("pressed", estilo_boton_pulsado)
	boton.add_theme_font_size_override("font_size", 12)
	# Todos los botones llaman a la misma función; bind() le dice cuál fue.
	boton.pressed.connect(_pulsar.bind(tecla))
	return boton


func _pulsar(tecla: String) -> void:
	if _ocupado:
		return
	match tecla:
		"←":
			_tecleado = _tecleado.left(-1)  # Todo menos el último carácter.
		"OK":
			_comprobar()
			return
		_:  # Cualquier otra cosa: es un número.
			if _tecleado.length() < _codigo.length():
				_tecleado += tecla
	_actualizar_pantalla(color_normal)


func _comprobar() -> void:
	_ocupado = true
	if _tecleado == _codigo:
		_pantalla.text = "ABIERTO"
		_pantalla.add_theme_color_override("font_color", color_acierto)
		await get_tree().create_timer(0.5).timeout
		_ocupado = false
		terminado.emit(true)
	else:
		_pantalla.text = "ERROR"
		_pantalla.add_theme_color_override("font_color", color_error)
		await get_tree().create_timer(0.6).timeout
		_tecleado = ""
		_actualizar_pantalla(color_normal)
		_ocupado = false


## Pinta lo tecleado y rayas en los huecos que faltan: "1 9 _ _".
func _actualizar_pantalla(color: Color) -> void:
	var cifras: Array[String] = []
	for i in _codigo.length():
		cifras.append(_tecleado[i] if i < _tecleado.length() else "_")
	_pantalla.text = " ".join(cifras)
	_pantalla.add_theme_color_override("font_color", color)


func _salir() -> void:
	if not _ocupado:
		terminado.emit(false)


func _on_fondo_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		$Fondo.accept_event()
		_salir()


## En PC también se puede usar el teclado de verdad: cifras, borrar, Intro y Esc.
func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel"):
		_salir()
	elif event is InputEventKey and event.pressed and not event.echo:
		var caracter := char(event.unicode)
		if caracter >= "0" and caracter <= "9" and caracter != "":
			_pulsar(caracter)
		elif event.keycode == KEY_BACKSPACE:
			_pulsar("←")
		elif event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_pulsar("OK")
		else:
			return
	else:
		return
	get_viewport().set_input_as_handled()


func _bloquear_jugador(valor: bool) -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador != null:
		jugador.bloqueado = valor
