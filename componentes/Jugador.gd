extends CharacterBody2D
## El protagonista. Cae con la gravedad, salta y camina con el teclado
## o hasta la X donde se hace clic.

## Se emite cuando termina un "caminar hasta": llegado = true si alcanzó el
## destino, false si se canceló (teclado, otro clic o una pared en medio).
signal destino_terminado(llegado: bool)

## Aceleración de la gravedad, en píxeles por segundo al cuadrado.
## Cuanto más alta, más rápido cae (y más "pesado" se siente el salto).
@export var gravedad: float = 900.0

## Velocidad al caminar, en píxeles por segundo.
@export var velocidad: float = 120.0

## A qué distancia (en píxeles) del destino consideramos que ya hemos llegado.
@export var margen_llegada: float = 2.0

## Velocidad hacia arriba al empezar el salto, en píxeles por segundo.
## Altura máxima del salto = fuerza_salto² / (2 × gravedad).
## Con 330 y 900 → unos 60 px (algo más que la altura del personaje).
@export var fuerza_salto: float = 330.0

# Coordenada X del mundo a la que queremos ir.
var destino_x: float = 0.0
# ¿Estamos caminando hacia un destino?
var tiene_destino: bool = false
## Si es true, el jugador no hace caso a los controles (bocadillo abierto,
## escenas animadas…). La gravedad sigue funcionando.
var bloqueado: bool = false


## Empieza a caminar hacia la X indicada. La usan el clic en el suelo y los
## objetos ("ven hasta aquí"). Si ya íbamos a otro sitio, ese viaje se cancela.
func caminar_hasta(x: float) -> void:
	_terminar_destino(false)
	destino_x = x
	tiene_destino = true


## Termina el viaje actual (si lo hay) y avisa a quien estuviera esperando.
func _terminar_destino(llegado: bool) -> void:
	if tiene_destino:
		tiene_destino = false
		destino_terminado.emit(llegado)


func _unhandled_input(event: InputEvent) -> void:
	if bloqueado:
		return
	# Solo nos interesa el botón izquierdo del ratón en el momento de pulsarlo.
	# (Con "Emulate Mouse From Touch", un toque con el dedo llega como esto mismo.)
	if event is InputEventMouseButton \
			and event.button_index == MOUSE_BUTTON_LEFT \
			and event.pressed:
		# Posición del ratón en coordenadas del MUNDO (correcta aunque la cámara
		# esté desplazada).
		caminar_hasta(get_global_mouse_position().x)


func _physics_process(delta: float) -> void:
	# Si no estamos apoyados en nada, la gravedad aumenta la velocidad de caída.
	if not is_on_floor():
		velocity.y += gravedad * delta

	# Salto: solo en el instante de pulsar ("just_pressed") y solo si pisamos suelo.
	# En Godot la Y crece hacia abajo, así que "hacia arriba" es velocidad NEGATIVA.
	if Input.is_action_just_pressed("saltar") and is_on_floor() and not bloqueado:
		velocity.y = -fuerza_salto

	# Teclado: get_axis() devuelve -1 (izquierda), 1 (derecha) o 0 (ninguna o las dos).
	# No sabe qué teclas son: eso se decide en el Input Map.
	var direccion_teclado: float = Input.get_axis("izquierda", "derecha")

	# Movimiento horizontal. Bloqueado: quietos. Si no, el teclado tiene
	# prioridad sobre el clic.
	if bloqueado:
		velocity.x = 0.0
	elif direccion_teclado != 0.0:
		_terminar_destino(false)  # Usar el teclado cancela el destino del clic.
		velocity.x = direccion_teclado * velocidad
	elif tiene_destino:
		var distancia: float = destino_x - global_position.x
		if absf(distancia) <= margen_llegada:
			# Hemos llegado: nos paramos y avisamos.
			velocity.x = 0.0
			_terminar_destino(true)
		else:
			# signf() devuelve -1 si el destino está a la izquierda y 1 si está a la derecha.
			velocity.x = signf(distancia) * velocidad
	else:
		velocity.x = 0.0

	# Miramos hacia donde QUEREMOS ir, antes de movernos: después de chocar
	# con una pared, velocity.x ya valdría 0.
	_mirar_hacia_donde_camina()

	# Mueve el cuerpo según "velocity", choca con lo que encuentre
	# y actualiza is_on_floor() / is_on_wall() para el siguiente fotograma.
	move_and_slide()

	# Si vamos hacia un destino pero una pared nos frena, renunciamos
	# (si no, el jugador se quedaría empujando la pared para siempre).
	if tiene_destino and is_on_wall():
		_terminar_destino(false)


## Se gira para mirar hacia una X del mundo, sin moverse (por ejemplo, al
## inspeccionar un objeto).
func mirar_hacia(x: float) -> void:
	if x > global_position.x:
		$Visual.scale.x = 1.0
	elif x < global_position.x:
		$Visual.scale.x = -1.0


func _mirar_hacia_donde_camina() -> void:
	# Voltear = escalar el eje X por -1 (como un espejo).
	# Solo cambiamos si nos movemos: parados, seguimos mirando al último lado.
	if velocity.x > 0.0:
		$Visual.scale.x = 1.0
	elif velocity.x < 0.0:
		$Visual.scale.x = -1.0
