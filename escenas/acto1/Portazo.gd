extends Node2D
## Prólogo: la primera vez que entras al Vestíbulo, las puertas automáticas se
## cierran de golpe a tu espalda. ¡BLAM! Estás cerrado por dentro.
##
## Es una pequeña escena animada: una receta de pasos encadenados con await.
## La animación (puertas, cámara que tiembla, letrero) está en el AnimationPlayer.

## Flag que recuerda que ya pasó (para que no se repita al volver al Vestíbulo).
const FLAG: String = "prologo_visto"

## Hasta dónde camina el jugador, él solo, antes del portazo.
@export var x_pasos_dentro: float = 130.0
## Hacia dónde se gira al oír el golpe (las puertas).
@export var x_puertas: float = 45.0


func _ready() -> void:
	if GameState.flag(FLAG):
		queue_free()  # Ya pasó: las hojas abiertas no deben verse.
		return
	# Si venimos de cruzar una puerta, esperamos a que acabe el fundido.
	if CambioEscena.en_transicion():
		await CambioEscena.transicion_terminada
	await _secuencia()
	GameState.poner_flag(FLAG)
	queue_free()  # Las hojas cerradas son iguales que la puerta: no se nota.


func _secuencia() -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")

	# 1. Unos pasos hacia dentro, sin que el jugador toque nada.
	jugador.caminar_hasta(x_pasos_dentro)
	await jugador.destino_terminado
	jugador.bloqueado = true

	# 2. ¡BLAM! Reproducimos la animación y esperamos a que termine.
	$AnimationPlayer.play("portazo")
	await $AnimationPlayer.animation_finished

	# 3. Se gira y lo cuenta (cada bocadillo espera a que lo cierres).
	jugador.mirar_hacia(x_puertas)
	await _decir("¡¿Eh?! ¡Las puertas se han cerrado solas!")
	await _decir("Están bloqueadas. Ni a empujones. Estamos… cerrados por dentro.")


func _decir(texto: String) -> void:
	var dialogo := get_tree().get_first_node_in_group("dialogo")
	dialogo.mostrar(texto)
	await dialogo.cerrado
