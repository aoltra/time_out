extends CharacterBody2D
## El protagonista. De momento solo sabe caer y quedarse de pie en el suelo.

## Aceleración de la gravedad, en píxeles por segundo al cuadrado.
## Cuanto más alta, más rápido cae (y más "pesado" se siente el salto).
@export var gravedad: float = 900.0


func _physics_process(delta: float) -> void:
	# Si no estamos apoyados en nada, la gravedad aumenta la velocidad de caída.
	if not is_on_floor():
		velocity.y += gravedad * delta

	# Mueve el cuerpo según "velocity", choca con lo que encuentre
	# y actualiza is_on_floor() para el siguiente fotograma.
	move_and_slide()
