extends ObjetoEscenario
## Una puerta: un objeto del escenario cuya acción obvia es IR A OTRO ESCENARIO.
## Hereda todo de ObjetoEscenario (nombre, resaltado, inspección, caminar hasta
## ella…) y solo cambia lo que pasa al llegar.
##
## Mientras no tenga dibujo (textura), se pinta como un rectángulo de caja gris.

## Escenario al que lleva. @export_file abre un selector de archivos en el Inspector.
@export_file("*.tscn") var escena_destino: String = ""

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


## Dibuja la puerta como un rectángulo y crea su zona de toque del mismo tamaño.
## Como en ObjetoEscenario, el origen (0, 0) es la base: el centro del umbral.
func _preparar_caja_gris() -> void:
	$Visual.visible = true
	$Visual.color = color
	$Visual.size = tamano
	$Visual.position = Vector2(-tamano.x / 2.0, -tamano.y)
	$Visual/Pomo.position = Vector2(tamano.x - 12.0, tamano.y / 2.0)

	var forma := RectangleShape2D.new()
	forma.size = tamano
	$Colision.shape = forma
	$Colision.position.y = -tamano.y / 2.0
	$Nombre.position.y = -tamano.y - 16.0


## Sustituimos (override) la acción obvia del padre: en vez de coger o comentar,
## cambiamos de escenario.
func _describir() -> void:
	if escena_destino == "":
		_decir(texto_no_puedo if texto_no_puedo != "" else "Esta puerta no se abre.")
		return
	# El objeto va a desaparecer con toda la escena: devolvemos la flecha del ratón.
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	# Destruye la escena actual y carga la nueva. Los autoloads (GameState) siguen.
	# call_deferred: estamos dentro del _physics_process del jugador (de ahí viene
	# su señal destino_terminado). Si borramos la escena AHORA, el jugador se queda
	# a medio paso de física sin mundo. Así se cambia al final del fotograma.
	get_tree().change_scene_to_file.call_deferred(escena_destino)


## También ampliamos el resaltado: además del Sprite, iluminamos el rectángulo.
func _on_mouse_entered() -> void:
	super()  # Lo que ya hacía el padre (brillo, nombre, manita)...
	$Visual.modulate = $Sprite.modulate  # ...y además esto.


func _on_mouse_exited() -> void:
	super()
	$Visual.modulate = Color.WHITE
	$Nombre.visible = true  # El padre la esconde; en las puertas, siempre visible.
