extends ObjetoEscenario
## Una puerta: un objeto del escenario cuya acción obvia es IR A OTRO ESCENARIO.
## Hereda todo de ObjetoEscenario (nombre, resaltado, inspección, caminar hasta
## ella…) y solo cambia lo que pasa al llegar.
##
## Mientras no tenga dibujo (textura), se pinta como un rectángulo de caja gris.

## Escenario al que lleva. @export_file abre un selector de archivos en el Inspector.
@export_file("*.tscn") var escena_destino: String = ""
## Nombre del nodo Puerta del escenario de destino delante del que aparecerás
## (por ejemplo, "PuertaPista" en el Vestíbulo). Vacío = donde esté el jugador.
@export var puerta_llegada: String = ""

@export_group("Cerradura")
## id del ítem que la abre (por ejemplo "llave_dorada"). Vacío = no hace falta.
@export var requiere_item: String = ""
## Flag que tiene que estar puesto (por ejemplo "codigo_conserjeria"). Vacío = no.
@export var requiere_flag: String = ""
## Si true, el ítem se gasta al abrir (desaparece del inventario).
@export var gastar_item: bool = false
## Lo que dice al tocarla cerrada. ¡Que dé una pista!
@export_multiline var texto_cerrada: String = "Está cerrada."
## Lo que dice al abrirla por primera vez. Vacío = se cruza sin decir nada.
@export_multiline var texto_al_abrir: String = ""
## Dibujar un candado mientras esté cerrada (caja gris).
@export var mostrar_candado: bool = false

@export_group("Caja gris")
## Tamaño del rectángulo (y de la zona que se puede tocar) si no hay textura.
@export var tamano: Vector2 = Vector2(60, 100)
@export var color: Color = Color("#3e2731")


func _ready() -> void:
	# super() ejecuta el _ready() del padre (ObjetoEscenario): nombre, señales...
	super()

	if textura == null:
		_preparar_caja_gris()
	# En caja gris, el nombre de la puerta se ve siempre (ayuda a orientarse).
	$Nombre.visible = true
	_actualizar_candado()


## Dibuja la puerta como un rectángulo y crea su zona de toque del mismo tamaño.
## Como en ObjetoEscenario, el origen (0, 0) es la base: el centro del umbral.
func _preparar_caja_gris() -> void:
	$Visual.visible = true
	$Visual.color = color
	$Visual.size = tamano
	$Visual.position = Vector2(-tamano.x / 2.0, -tamano.y)
	$Visual/Pomo.position = Vector2(tamano.x - 12.0, tamano.y / 2.0)
	$Visual/Candado.position = Vector2(tamano.x - 16.0, tamano.y / 2.0 - 4.0)

	var forma := RectangleShape2D.new()
	forma.size = tamano
	$Colision.shape = forma
	$Colision.position.y = -tamano.y / 2.0
	$Nombre.position.y = -tamano.y - 16.0


## ¿Está abierta? Lo está si ya se abrió antes (lo recuerda la libreta del
## GameState) o si no tiene ninguna cerradura.
func esta_abierta() -> bool:
	if GameState.leer_estado(self, "abierta", false):
		return true
	return requiere_item == "" and requiere_flag == ""


## ¿Se cumplen ahora las condiciones para abrirla?
func _puede_abrirse() -> bool:
	if requiere_flag != "" and not GameState.flag(requiere_flag):
		return false
	if requiere_item != "" and not GameState.tiene_item(requiere_item):
		return false
	return true


## Sustituimos (override) la acción obvia del padre: en vez de coger o comentar,
## abrimos (si se puede) y cruzamos.
func _describir() -> void:
	if not esta_abierta():
		if not _puede_abrirse():
			_decir(texto_cerrada)
			return
		_abrir()
		if texto_al_abrir != "":
			# Primero el bocadillo; cruzamos cuando el jugador lo cierre.
			_decir(texto_al_abrir)
			var dialogo := get_tree().get_first_node_in_group("dialogo")
			if dialogo != null:
				await dialogo.cerrado
	_cruzar()


## Abre la puerta para siempre: lo apunta en la libreta del escenario.
func _abrir() -> void:
	if gastar_item and requiere_item != "":
		GameState.quitar_item(requiere_item)
	GameState.guardar_estado(self, "abierta", true)
	_actualizar_candado()


func _actualizar_candado() -> void:
	$Visual/Candado.visible = mostrar_candado and not esta_abierta()


## Va al escenario de destino (o explica por qué no se puede).
func _cruzar() -> void:
	if escena_destino == "":
		_decir(texto_no_puedo if texto_no_puedo != "" else "Esta puerta no se abre.")
		return
	# El objeto va a desaparecer con toda la escena: devolvemos la flecha del ratón.
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	# El autoload CambioEscena se encarga del cambio y de colocarnos al llegar.
	CambioEscena.ir_a(escena_destino, puerta_llegada)


## También ampliamos el resaltado: además del Sprite, iluminamos el rectángulo.
func _on_mouse_entered() -> void:
	super()  # Lo que ya hacía el padre (brillo, nombre, manita)...
	$Visual.modulate = $Sprite.modulate  # ...y además esto.


func _on_mouse_exited() -> void:
	super()
	$Visual.modulate = Color.WHITE
	$Nombre.visible = true  # El padre la esconde; en las puertas, siempre visible.
