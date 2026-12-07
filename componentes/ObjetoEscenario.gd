class_name ObjetoEscenario
extends Area2D
## Algo del escenario con lo que se puede interactuar (una mochila, el silbato…).
## El origen (0, 0) es la BASE del objeto, igual que los pies del jugador:
## así se coloca "apoyado" en el suelo o en un mueble poniendo su position ahí.

## Nombre que verá el jugador (por ejemplo, al pasar el ratón por encima).
@export var nombre: String = "Objeto"
## Identificador para las recetas de "ítem + objeto" (por ejemplo "cubo").
## Vacío = ningún ítem tiene receta con este objeto.
@export var id: String = ""

@export_group("Textos")
## Comentario gracioso al inspeccionarlo con la lupa o el clic derecho.
@export_multiline var texto_inspeccion: String = ""
## Lo que dice el personaje si lo toca pero NO puede cogerlo ni usarlo todavía.
## Si está vacío y no da ningún ítem, tocarlo no hace nada especial.
@export_multiline var texto_no_puedo: String = ""

@export_group("Inventario")
## Ficha del ítem que se consigue al tocarlo (un .tres de datos/items/).
## Vacío = no se puede coger.
@export var item_que_da: ItemData
## true: el objeto ES el ítem (el silbato) y desaparece al cogerlo.
## false: el ítem estaba DENTRO (el chicle en la mochila) y el objeto se queda.
@export var desaparece_al_coger: bool = true
## id del ítem que hace falta para cogerlo (la manivela tras la verja solo se
## pesca con el "palo_pegajoso"). Vacío = se coge con la mano.
@export var item_necesario: String = ""
## Lo que dice al cogerlo. Vacío = "Te llevas: <nombre del ítem>."
@export_multiline var texto_al_coger: String = ""
## Lo que dice si vuelves a tocarlo cuando ya cogiste lo que había dentro.
@export var texto_vacio: String = "Ya cogí lo que había aquí."

@export_group("Aspecto")
## Imagen del objeto. La zona que se puede tocar se ajusta sola a su tamaño.
@export var textura: Texture2D
## Si NO tiene textura: tamaño de una zona invisible que se puede tocar, para
## cosas que ya están dibujadas en el fondo (el marcador, la verja…).
## La base de la zona es el origen del objeto. (0, 0) = sin zona.
@export var tamano_toque: Vector2 = Vector2.ZERO
## Píxeles extra alrededor de la imagen que también cuentan como "tocar".
## Los objetos de 16 px son pequeños para un dedo: un margen lo pone más fácil.
@export var margen_toque: float = 4.0
## Cuánto se ilumina el objeto al pasar el ratón por encima (1 = nada).
@export var brillo_resaltado: float = 1.4
## A qué distancia del objeto se coloca el jugador para usarlo (al lado, no encima).
@export var distancia_uso: float = 14.0


func _ready() -> void:
	# Si ya lo recogimos en otra visita, este objeto no debe estar: fuera.
	if desaparece_al_coger and GameState.leer_estado(self, "recogido", false):
		queue_free()
		return

	# Etiqueta con el nombre, oculta hasta que el ratón pase por encima.
	$Nombre.text = nombre

	$Sprite.texture = textura
	if textura != null:
		var tamano: Vector2 = textura.get_size()
		# Subimos la imagen media altura para que su base quede en el origen.
		$Sprite.position.y = -tamano.y / 2.0
		_crear_zona(tamano + Vector2(margen_toque, margen_toque) * 2.0)
	elif tamano_toque != Vector2.ZERO:
		# Sin dibujo propio: solo una zona invisible sobre el fondo ("hotspot").
		_crear_zona(tamano_toque)

	# Conectamos la señal "input_event" del Area2D con nuestra función.
	# Godot la emite cuando el ratón (o un dedo) hace algo sobre la forma de colisión.
	input_event.connect(_on_input_event)
	# Y estas dos, cuando el ratón entra en la zona o sale de ella.
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


## Cada objeto crea SU PROPIA forma de colisión, con la base en el origen, y
## coloca la etiqueta del nombre justo encima.
func _crear_zona(tamano: Vector2) -> void:
	var forma := RectangleShape2D.new()
	forma.size = tamano
	$Colision.shape = forma
	$Colision.position.y = -tamano.y / 2.0
	$Nombre.position.y = -tamano.y - 16.0


## Ilumina el objeto y enseña su nombre (o lo deja normal). Es pública porque
## también la usa el HUD al pasar un ítem arrastrado por encima.
func resaltar(encendido: bool) -> void:
	var brillo: float = brillo_resaltado if encendido else 1.0
	$Sprite.modulate = Color(brillo, brillo, brillo)
	$Nombre.visible = encendido


## El ratón entra: resaltamos y ponemos la "manita".
## (En pantallas táctiles no existe "pasar por encima": esto es solo una ayuda en PC.)
func _on_mouse_entered() -> void:
	resaltar(true)
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


## El ratón sale: todo vuelve a la normalidad.
func _on_mouse_exited() -> void:
	resaltar(false)
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	# Clic izquierdo (o toque): ir y hacer la acción obvia.
	# Clic derecho: inspeccionar desde donde estamos, sin caminar.
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			_ir_y_actuar()
		MOUSE_BUTTON_RIGHT:
			inspeccionar()


## Tocarlo: ir hasta él y hacer su acción obvia.
func _ir_y_actuar() -> void:
	_ir_y(_describir)


## Le han soltado encima un ítem del inventario: ir hasta él y usarlo.
func usar_item(item: ItemData) -> void:
	# bind() "pega" el ítem: cuando se llame, será _usar_item(item).
	_ir_y(_usar_item.bind(item))


## Pide al jugador que venga hasta el objeto y, SOLO si llega, hace "accion".
## "accion" es un Callable: una función guardada en una variable para llamarla
## después con accion.call().
func _ir_y(accion: Callable) -> void:
	# Buscamos al jugador por su grupo: así el objeto no necesita saber
	# dónde está en el árbol de la escena.
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador == null:
		return

	# El jugador se para al lado del objeto, en el lado por el que viene.
	var lado: float = signf(jugador.global_position.x - global_position.x)
	if lado == 0.0:
		lado = -1.0
	jugador.caminar_hasta(global_position.x + lado * distancia_uso)

	# "await" pausa ESTA función (no el juego) hasta que el jugador emita la señal.
	# Mientras tanto todo sigue: el jugador camina, la cámara se mueve...
	var llegado: bool = await jugador.destino_terminado
	if llegado:
		accion.call()


## Mirar el objeto con la lupa: el jugador se gira hacia él (sin moverse)
## y comenta lo que ve. Es pública (sin "_") porque el botón Lupa la usará.
func inspeccionar() -> void:
	var jugador := get_tree().get_first_node_in_group("jugador")
	if jugador != null:
		jugador.mirar_hacia(global_position.x)

	var texto := texto_inspeccion
	if texto == "":
		texto = "%s. Nada que destacar." % nombre
	_decir(texto)


## La "acción obvia" del objeto, contada en un bocadillo.
## (Coger de verdad llegará en la fase 4, con el inventario.)
func _describir() -> void:
	if item_que_da != null and item_necesario == "":
		_recoger()
	elif texto_no_puedo != "":
		_decir(texto_no_puedo)
	# Si no da nada ni tiene texto, tocarlo no hace nada especial.


## Mete el ítem en el inventario y el objeto desaparece del escenario.
func _recoger() -> void:
	# Lo que estaba dentro (el chicle de la mochila) ya se cogió en otra ocasión.
	# Aunque ya no lo llevemos (porque se gastó), no vuelve a aparecer.
	if GameState.leer_estado(self, "recogido", false):
		_decir(texto_vacio)
		return

	# GameState es el autoload: se usa por su nombre desde cualquier sitio.
	if not GameState.anadir_item(item_que_da):
		# Ya lo cogimos antes y el objeto se quedó (la mochila).
		_decir("Ya llevo el %s en el bolsillo." % item_que_da.nombre.to_lower())
		return

	_decir(texto_al_coger if texto_al_coger != "" else "Te llevas: %s." % item_que_da.nombre)
	# Lo apuntamos en el GameState para que siga así al volver al escenario.
	GameState.guardar_estado(self, "recogido", true)
	if not desaparece_al_coger:
		return

	# Que ya no se pueda tocar ni inspeccionar mientras desaparece: sin capa,
	# ni el ratón ni la lupa lo encuentran. "set_deferred" porque estamos dentro
	# de una señal de física (el jugador avisa desde su _physics_process).
	set_deferred("collision_layer", 0)
	$Nombre.visible = false
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)

	# Pequeña animación: el objeto sube un poco y se desvanece a la vez.
	var tween := create_tween()
	tween.set_parallel(true)  # Las dos animaciones siguientes, A LA VEZ.
	tween.tween_property($Sprite, "position:y", $Sprite.position.y - 12.0, 0.3)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	# chain(): lo siguiente, DESPUÉS de las anteriores. Al terminar, se borra.
	tween.chain().tween_callback(queue_free)


## Usar un ítem del inventario sobre este objeto (ya estamos a su lado).
func _usar_item(item: ItemData) -> void:
	# 1. ¿Es la herramienta que hace falta para cogerlo?
	if item_que_da != null and item_necesario == item.id:
		_recoger()
		return
	# 2. Si no, que decidan las recetas de "ítem + objeto".
	_decir(Recetas.usar_en_objeto(item, id, nombre))


## Muestra un texto en el bocadillo (o en la consola si la escena no tiene).
func _decir(texto: String) -> void:
	var dialogo := get_tree().get_first_node_in_group("dialogo")
	if dialogo == null:
		print(texto)  # Escena sin bocadillo (por ejemplo, una de pruebas).
		return
	dialogo.mostrar(texto)
