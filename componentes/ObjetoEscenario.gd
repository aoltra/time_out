extends Area2D
## Algo del escenario con lo que se puede interactuar (una mochila, el silbato…).
## El origen (0, 0) es la BASE del objeto, igual que los pies del jugador:
## así se coloca "apoyado" en el suelo o en un mueble poniendo su position ahí.

## Imagen del objeto. La zona que se puede tocar se ajusta sola a su tamaño.
@export var textura: Texture2D

## Píxeles extra alrededor de la imagen que también cuentan como "tocar".
## Los objetos de 16 px son pequeños para un dedo: un margen lo pone más fácil.
@export var margen_toque: float = 4.0


func _ready() -> void:
	$Sprite.texture = textura
	if textura != null:
		var tamano: Vector2 = textura.get_size()
		# Subimos la imagen media altura para que su base quede en el origen.
		$Sprite.position.y = -tamano.y / 2.0
		# Cada objeto crea SU PROPIA forma de colisión, del tamaño de su imagen.
		var forma := RectangleShape2D.new()
		forma.size = tamano + Vector2(margen_toque, margen_toque) * 2.0
		$Colision.shape = forma
		$Colision.position.y = -tamano.y / 2.0

	# Conectamos la señal "input_event" del Area2D con nuestra función.
	# Godot la emite cuando el ratón (o un dedo) hace algo sobre la forma de colisión.
	input_event.connect(_on_input_event)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		print("Has tocado: ", name)
