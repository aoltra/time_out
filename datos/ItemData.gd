class_name ItemData
extends Resource
## La "ficha" de un ítem del inventario: solo datos, sin comportamiento.
## Cada ítem del juego es un archivo .tres en datos/items/ hecho con esta plantilla
## (Inspector → New Resource → ItemData). El GameState guarda estas fichas.

## Identificador interno, sin espacios ni tildes: "chicle", "palo_pegajoso"...
## Es lo que usa el código (recetas, puertas) para reconocer el ítem.
@export var id: String = ""
## Nombre que ve el jugador: "Chicle gigante".
@export var nombre: String = ""
## Dibujo para la barra de inventario (16×16).
@export var icono: Texture2D
## Comentario gracioso al inspeccionarlo en el inventario.
@export_multiline var descripcion: String = ""
