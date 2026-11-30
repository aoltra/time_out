extends Area2D
## Zona que reacciona cuando el JUGADOR la pisa o la atraviesa (estilo Pyjamarama):
## un charco, una baldosa que suena, el empuje del ventilador...
## No se puede tocar con el ratón: solo la activa el cuerpo del jugador.
## El origen (0, 0) es la BASE de la zona (apoyada en el suelo).

## Se emite cuando el jugador entra en la zona.
signal jugador_entro
## Se emite cuando el jugador sale de la zona.
signal jugador_salio

## Lo que dice el personaje al entrar (vacío = no dice nada).
@export_multiline var texto_al_entrar: String = ""
## Si está activado, la zona solo reacciona la primera vez.
@export var solo_una_vez: bool = false
## Tamaño de la zona que detecta al jugador (ancho, alto), en píxeles.
@export var tamano: Vector2 = Vector2(32, 8)
## Imagen opcional (por ejemplo, el charco). Puede ser una zona invisible.
@export var textura: Texture2D

# Cuántas veces se ha activado.
var activaciones: int = 0


func _ready() -> void:
	# Forma de colisión propia (igual que en ObjetoEscenario), apoyada en el origen.
	var forma := RectangleShape2D.new()
	forma.size = tamano
	$Colision.shape = forma
	$Colision.position.y = -tamano.y / 2.0

	$Sprite.texture = textura
	if textura != null:
		$Sprite.position.y = -textura.get_size().y / 2.0

	# body_entered / body_exited: un CUERPO físico entra o sale de la zona.
	# Solo verá cuerpos cuyas capas estén en nuestra MÁSCARA (la capa "jugador").
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	# Doble seguridad: la máscara ya filtra, pero comprobamos que es el jugador.
	if not body.is_in_group("jugador"):
		return
	if solo_una_vez and activaciones > 0:
		return
	activaciones += 1
	if texto_al_entrar != "":
		print("\"%s\"" % texto_al_entrar)
	jugador_entro.emit()


func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	jugador_salio.emit()
	if solo_una_vez:
		# Apagamos la zona: deja de vigilar cuerpos. Se usa set_deferred porque
		# Godot no permite cambiar "monitoring" en medio de una señal de física;
		# así el cambio se aplica justo después, cuando es seguro.
		set_deferred("monitoring", false)
