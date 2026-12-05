# Hoja de ruta de programación — TIEMPO MUERTO

Basada en `GDD/Game Design Document.md` y `GDD/Story Bible.md`.

**Decisiones de diseño clave** (ver GDD §2 y §3):
- **Alzado puro**: vista lateral, movimiento horizontal con gravedad, sin profundidad.
- **24 escenarios**: 6 actos × 4 escenarios nuevos, conectados por puertas (algunas con objeto, clave o reto). Algunos son **anchos** y la cámara se desplaza.
- **Interfaz contextual sin verbos**: tocar = ir + acción obvia; arrastrar = combinar / usar con; lupa = inspeccionar.
- **Activadores al pasar** (estilo *Pyjamarama*) y **al menos un momento arcade por acto**, sin *game over*.
- **Input Map**: el código usa acciones (`izquierda`, `derecha`, `saltar`, `accion`), nunca teclas concretas.

## Cómo usar esta hoja de ruta

- **Un paso = una sesión corta** (30–90 min). Cada paso termina con algo que puedes **ejecutar y ver**.
- Marca `[x]` al terminar. No pases al siguiente hasta cumplir el **✅ Hecho cuando**.
- **Arte provisional primero**: rectángulos de colores y texto. El pixel art se añade cuando la mecánica ya funciona.
- **"Caja gris" por acto**: monta los 4 escenarios de un acto con arte provisional y puertas antes de programar sus puzles.
- Trabaja sobre el **Acto I** hasta que esté completo (el "vertical slice"). Los demás actos repiten la receta.
- Lo difícil (Supabase, calendario, contraseñas) va **al final**, cuando ya dominas Godot.

---

## Fase 0 — Preparación

- [x] **0.1 Instalar Godot 4 y crear el proyecto** `tiempo_muerto`.
- [x] **0.2 Configurar el proyecto según el GDD**: 640×360, escalado entero, filtro `Nearest`, `Emulate Mouse From Touch`, renderer `GL Compatibility`.
- [x] **0.3 Control de versiones**: `git init` + `.gitignore`. Primer commit.
- [x] **0.4 Estructura de carpetas** del GDD.

---

## Fase 1 — Moverse en alzado

Objetivo: un personaje con gravedad que camina con clic o teclado, salta, y una cámara que le sigue en un escenario ancho.

- [x] **1.1 `Acto1.tscn` en alzado** (será la **Pista principal**): pared, parqué de canto (y = 320), marcador, almacén, caja de engranajes, banquillo, cubo, gradas con verja y canasta norte de perfil.
  - Aprendes: nodos 2D, coordenadas (Y hacia abajo), orden de dibujo, posiciones relativas al padre.
- [x] **1.2 `Jugador.tscn`**: `CharacterBody2D` con el origen en los pies, `Visual` separado de la `Colision`.
- [x] **1.3 Suelo físico y gravedad**: un `StaticBody2D` para el suelo; el jugador cae y se apoya en él.
  - Aprendes: tu primer script GDScript, `_physics_process`, `velocity`, `move_and_slide()`, `is_on_floor()`.
  - ✅ Hecho cuando: si colocas al jugador en el aire, cae y se queda de pie sobre el parqué.
- [x] **1.4 Caminar hasta la X del clic**: el jugador va hacia el punto pulsado (solo en horizontal) y se para al llegar.
  - Aprendes: `_unhandled_input`, eventos de ratón, comparar posiciones.
- [x] **1.5 Input Map y teclado**: crear las acciones `izquierda`, `derecha`, `saltar`, `accion`; caminar con ← →. Si pulsas una tecla, se cancela el destino del clic.
  - Aprendes: *Project Settings → Input Map*, `Input.get_axis()`.
- [x] **1.6 Saltar** con `saltar` (↑ / Espacio), solo si está en el suelo.
  - Aprendes: impulso vertical, gravedad, ajustar la "sensación" del salto con `@export`.
- [x] **1.7 Voltear `Visual`** según la dirección y **límites del escenario** (paredes invisibles izquierda y derecha).
- [x] **1.8 Escenario ancho y cámara**: ampliar la pista a **1280 px** (2 pantallas) y añadir una `Camera2D` que siga al jugador, con límites (`limit_left`, `limit_right`) y suavizado. El clic debe seguir funcionando con la cámara desplazada.
  - Aprendes: `Camera2D`, coordenadas de pantalla vs. coordenadas del mundo (`get_global_mouse_position()`).
  - ✅ Hecho cuando: recorres la pista de 1280 px con ratón o teclado, la cámara te acompaña y se para en los bordes.

---

## Fase 2 — Objetos interactivos

Objetivo: tocar cosas y que el juego responda.

- [x] **2.1 `ObjetoEscenario.tscn`** (`Area2D` + `CollisionShape2D` + sprite) que detecta clic (`input_event`).
  - Aprendes: `Area2D`, señales.
- [x] **2.2 Variables `@export`**: `nombre`, `texto_inspeccion`, `item_que_da`, `texto_no_puedo`. Cada objeto se configura en el Inspector.
  - Aprendes: `@export`, escenas reutilizables.
- [x] **2.3 Resaltado al pasar el ratón** y nombre del objeto (ayuda solo para PC: en móvil no hay *hover*).
- [x] **2.4 "Caminar y luego actuar"**: al tocar un objeto, el jugador camina hasta él y *después* se ejecuta su acción obvia.
  - Aprendes: señales personalizadas, `await`.
  - ✅ Hecho cuando: tocas la mochila del banquillo, el jugador va y se imprime "Has llegado a la mochila".
- [x] **2.5 `ZonaActivadora.tscn`**: un charco que reacciona cuando el **jugador** lo pisa (`body_entered`).
  - Aprendes: detectar cuerpos con `Area2D`, capas y máscaras de colisión.

---

## Fase 3 — Bocadillos de texto / inspección

- [x] **3.1 `DialogBox.tscn`** (`CanvasLayer` + `PanelContainer` + `Label`) que muestra un texto y se cierra con un toque.
  - Aprendes: nodos `Control`, UI, `CanvasLayer` (la UI no se mueve con la cámara).
- [x] **3.2 Clic derecho = inspeccionar** (el jugador no camina).
- [x] **3.3 Botón "Lupa"** en pantalla para móvil.
- [x] **3.4 Efecto máquina de escribir** (`visible_ratio` con `Tween`).
  - ✅ Hecho cuando: puedes inspeccionar 3 objetos de la pista con ratón y con el botón lupa.

---

## Fase 4 — Estado global e inventario

- [x] **4.1 Autoload `GameState.gd`** con `inventario: Array` y `flags: Dictionary`.
  - Aprendes: autoloads y por qué existen (sobreviven al cambiar de escena).
- [x] **4.2 Ítems como datos** (`Resource` personalizado `ItemData`: `id`, `nombre`, `icono`, `descripcion`).
  - Aprendes: `class_name`, recursos `.tres`.
- [x] **4.3 Recoger un objeto**: desaparece del escenario y se añade al inventario.
- [x] **4.4 Barra de inventario inferior** que se redibuja con la señal `inventario_cambiado`.
  - ✅ Hecho cuando: recoges chicle, toalla y silbato, y aparecen abajo.
- [x] **4.5 Inspeccionar ítems del inventario.**

---

## Fase 5 — Escenarios conectados y puertas

Objetivo: moverse entre varios escenarios sin perder nada.

- [x] **5.1 Reorganizar**: `Acto1.tscn` → `escenas/acto1/PistaPrincipal.tscn`. Crear `Vestibulo.tscn` y `Conserjeria.tscn` en caja gris.
- [x] **5.2 `Puerta.tscn`**: al tocarla, el jugador camina hasta ella y se cambia de escenario.
  - Aprendes: `get_tree().change_scene_to_file()`, `@export` de rutas de escena.
- [x] **5.3 Punto de llegada**: autoload `CambioEscena.gd` que recuerda por qué puerta sales y coloca al jugador junto a la puerta de llegada.
  - Aprendes: grupos de nodos, buscar nodos por nombre al cargar una escena.
- [x] **5.4 Estado de cada escenario** en `GameState`: lo recogido no reaparece al volver; lo abierto sigue abierto.
- [x] **5.5 Transición con fundido** a negro.
  - Aprendes: `CanvasLayer` + `ColorRect` + `Tween`, `await` de una animación.
- [x] **5.6 Puertas bloqueadas**: `requiere_item` / `requiere_flag` en el Inspector; si falta, frase con pista.
- [ ] **5.7 `TecladoCodigo.tscn`**: teclado numérico reutilizable (la conserjería ahora; la jaula y la puerta blindada después).
  - ✅ Hecho cuando: vas Vestíbulo → Pista → Vestíbulo → Conserjería (con código), recoges algo, vuelves, y no ha reaparecido.

---

## Fase 6 — Arrastrar, soltar y combinar

El corazón del juego.

- [ ] **6.1 `ItemInventario.tscn` arrastrable** con `_get_drag_data()` y `set_drag_preview()`.
- [ ] **6.2 Soltar ítem sobre ítem** (`_can_drop_data` / `_drop_data`).
- [ ] **6.3 Tabla de recetas** (`datos/recetas.json`).
  - Aprendes: leer JSON, diseño orientado a datos.
- [ ] **6.4 Soltar ítem sobre el escenario** (también con la cámara desplazada) → el jugador camina hasta él y lo usa. Sirve también para usar llaves en puertas.
- [ ] **6.5 Frases de error graciosas.**
  - ✅ Hecho cuando: con ratón Y con el dedo fabricas el palo pegajoso, y al probar algo absurdo sale una frase graciosa.

---

## Fase 7 — Acto I completo (4 escenarios)

- [ ] **7.1 Caja gris del Acto I**: Parking, Vestíbulo, Conserjería y Pista principal con todos sus objetos y puertas (GDD §3).
- [ ] **7.2 Prólogo en el Parking**: balón desinflado bajo el coche; al entrar al vestíbulo, la puerta se cierra de golpe a tu espalda.
  - Aprendes: secuencias sencillas con `await` y `AnimationPlayer`.
- [ ] **7.3 Conserjería**: placa del vestíbulo → código → palo de escoba y cubo.
- [ ] **7.4 Puzle de la verja**: chicle + palo → palo pegajoso → manivela.
- [ ] **7.5 Puzle de la canasta**: manivela en la caja de engranajes → la canasta baja (`Tween` sobre `CanastaNorte.position`) y aparece la llave.
- [ ] **7.6 Primer arcade — `BarraPotencia`**: lanzar la toalla mojada. Sin *game over*: frase graciosa y reintento; tras 3 fallos, la zona buena se agranda.
  - Aprendes: escena reutilizable, `_process`, comunicar el resultado con una señal.
- [ ] **7.7 Cierre del acto**: la llave abre el almacén; recorte con el acertijo (pista `LUPA`).
- [ ] **7.8 Refactor a `EscenarioBase.tscn`**: suelo, límites, cámara, HUD y DialogBox en una plantilla que heredan los 24 escenarios.
  - Aprendes: herencia de escenas.
  - ✅ Hecho cuando: un niño juega el Prólogo + Acto I de principio a fin sin ayuda.

🎯 **Hito 1: Acto I jugable con arte provisional.**

---

## Fase 8 — Exportar a la web pronto

- [ ] **8.1 Plantillas de exportación** y exportar en **Web (Single-Threaded)**.
- [ ] **8.2 Probar en un móvil real**: caminar con el dedo, arrastrar, cámara, la barra de potencia, tamaño de botones.
- [ ] **8.3 Versión privada en itch.io** (borrador).
  - ✅ Hecho cuando: juegas el Acto I desde el móvil.

---

## Fase 9 — Guardado local

- [ ] **9.1 `SaveManager.gd`**: serializar `GameState` (inventario, flags, escenario actual, estado de cada escenario) a `user://save_dorsal_XX.json`.
  - Aprendes: `FileAccess`, `JSON.stringify` / `JSON.parse_string`.
- [ ] **9.2 Guardar automáticamente** al recoger, resolver, cambiar de escenario o terminar un acto.
- [ ] **9.3 Cargar al iniciar** en el escenario donde lo dejaste.
  - ✅ Hecho cuando: recargas la página del navegador y sigues en el mismo escenario con lo mismo.

---

## Fase 10 — Los 15 jugadores

- [ ] **10.1 `datos/jugadores.json`** (datos ficticios mientras desarrollas).
- [ ] **10.2 `MenuSeleccion.tscn`**: pizarra con 15 dorsales generados por código (`GridContainer`).
  - Aprendes: instanciar escenas desde código.
- [ ] **10.3 Jugador por capas**: sustituir `Visual` por 4 capas (cuerpo, equipación + dorsal, pelo, rasgo).
- [ ] **10.4 Los 14 compañeros en el escenario**: "La mochila de {nombre}", taquillas con nombre y dorsal.

---

## Fase 11 — Mapa del pabellón

- [ ] **11.1 `datos/mapa.json`**: los 24 escenarios, su acto y sus conexiones.
- [ ] **11.2 Puertas entre actos**: cerradas según el acto actual ("Ahí ya no queda nada que investigar").
- [ ] **11.3 `MapaPabellon.tscn`**: plano con los escenarios visitados y las puertas pendientes, abierto desde un botón del HUD.
  - Aprendes: dibujar UI desde datos, `TextureRect`/`Control` posicionados por código.

---

## Fase 12 — Arte y sonido del Acto I

- [ ] **12.1 Cuatro fondos pixel art en alzado** (la pista a 1280 px) y sprites de objetos con contorno oscuro. Reutiliza piezas entre escenarios.
- [ ] **12.2 Animaciones del personaje**: parado, caminar, saltar, coger, lanzar.
- [ ] **12.3 Música chiptune** que baja de volumen con los diálogos (buses de audio).
- [ ] **12.4 SFX**: suelas, bote, silbato, canasta, puerta que se cierra…

🎯 **Hito 2: Prólogo + Acto I "de verdad", publicable.**

---

## Fase 13 — Caja de herramientas arcade

Piezas para los Actos II a VI. Cada una se prueba primero en una escena de prueba propia.

- [ ] **13.1 Gestor de reintentos**: "fallo → frase graciosa → reintento; 3 fallos → más fácil".
- [ ] **13.2 `ControlesTactiles.tscn`**: botones ◀ ▶ ▲ (`TouchScreenButton`) que disparan las acciones del Input Map en los momentos arcade del móvil.
- [ ] **13.3 Plataformas *one-way*** (colchonetas, escalones) y **`PuntoSubida.tscn`** (subir tocando, sin saltar).
- [ ] **13.4 `Lanzamiento`**: ángulo y potencia con trayectoria visible (canastas, descolgar el cuadro, pase picado, tiro final).
  - Aprendes: física de proyectiles (`RigidBody2D` o parábola calculada), vectores.
- [ ] **13.5 `Patrulla`**: enemigo que va y viene (`Path2D` / `PathFollow2D`) y te devuelve al inicio si te toca.
- [ ] **13.6 `ObstaculoCiclico`**: algo que se activa y desactiva a intervalos (vapor, focos, "¡PASOS!") → correr y parar.
  - Aprendes: `Timer`, estados sencillos.
- [ ] **13.7 `ObstaculoRodante`**: balones que bajan rodando y hay que saltar.
- [ ] **13.8 `Empuje`**: zona que aplica una fuerza horizontal (el ventilador).

---

## Fase 14 — Episodios, calendario y contraseñas

- [ ] **14.1 Selector de episodios**: actos bloqueados/desbloqueados.
- [ ] **14.2 Calendario local** (JSON) y **contador regresivo** (`Time.get_unix_time_from_system()`).
- [ ] **14.3 `ModalPassword.tscn`**: clave de 4 letras (`LineEdit`), validar y desbloquear.
  - ✅ Hecho cuando: el Acto II aparece bloqueado hasta su fecha y luego pide `LUPA`.

---

## Fase 15 — Nube con Supabase

- [ ] **15.1 Proyecto Supabase** con tablas `progreso_equipo` y `calendario_episodios`; activar RLS.
- [ ] **15.2 Leer el calendario** con `HTTPRequest` y cachearlo localmente.
  - Aprendes: HTTP, JSON, peticiones asíncronas.
- [ ] **15.3 UPSERT del progreso** tras cada guardado local.
- [ ] **15.4 Modo sin conexión y conflictos** (gana la `ultima_actualizacion` más reciente).
- [ ] **15.5 Validar contraseñas** contra la tabla del calendario.
  - ⚠️ La clave anónima de Supabase es pública en un juego web: diseña las políticas RLS pensando en ello.

---

## Fase 16 — Actos II a VI (la receta repetida)

Para cada acto: **caja gris de los 4 escenarios y sus puertas → objetos → recetas/flags → puzles → arcade(s) → pista final → arte → sonido → exportar y probar**.

- [ ] **Acto II** — Almacén · Gimnasio · Enfermería · Pista de minibasket. Arcades: **concurso de canastas** (13.4) y **subir por las colchonetas** (13.3). Nuevo: rayo de sol (`Line2D`/`RayCast2D`).
- [ ] **Acto III** — Vestuario visitante · Túnel ↔ · Sala de máquinas · Vestuario local. Arcades: **esquivar a la Fregadora** (13.5) y **correr y parar entre el vapor** (13.6). Nuevo: nivel de agua que baja.
- [ ] **Acto IV** — Pasillo de la Fama ↔ · Despachos · Sala de reuniones · Vestuario de árbitros. Arcade: **disparar balones al cuadro** (13.4). Nuevo: puerta blindada con `TecladoCodigo`.
- [ ] **Acto V** — Ascensores y escaleras · Bar · Cocina · Grada alta ↔. Arcades: **saltar balones rodantes** (13.7), **aguantar el viento** (13.8) y **pase picado** (13.4).
- [ ] **Acto VI** — Megafonía · Cronometraje · Pasarela de focos ↔ · Cabina. Arcades: **pasarela de focos** (13.3 + 13.6), **luz roja, luz verde** (13.6) y **tiro final** (13.4).
- [ ] **Epílogo y créditos** en la Pista principal iluminada, con los 15 jugadores y el Diploma de Detective.

🎯 **Hito 3: temporada completa (24 escenarios).**

---

## Fase 17 — Pulido y lanzamiento

- [ ] Pruebas con niños de 9–11 años: ¿se atascan? ¿se pierden en el mapa? ¿los arcades son justos?
- [ ] Sistema de pistas opcional.
- [ ] Accesibilidad: tamaño de texto, botones grandes en móvil.
- [ ] Publicación en itch.io / web del club con el calendario real.

---

## Conceptos de Godot que irás aprendiendo

| Fase | Conceptos clave |
| --- | --- |
| 0–1 | Editor, nodos, escenas, GDScript, `CharacterBody2D`, gravedad, Input Map, `Camera2D` |
| 2–3 | `Area2D`, señales, `@export`, capas de colisión, UI con `Control`, `CanvasLayer`, `Tween` |
| 4–5 | Autoloads, `Resource`, cambio de escena, estado persistente entre escenas |
| 6–7 | Drag & drop, JSON, `AnimationPlayer`, herencia de escenas, primer minijuego |
| 8–9 | Exportación Web, `FileAccess`, `user://` |
| 10–12 | Instanciar por código, UI desde datos, animación de sprites, audio |
| 13 | Plataformas *one-way*, `TouchScreenButton`, `Path2D`, `Timer`, física de proyectiles |
| 14–15 | Tiempo, `HTTPRequest`, APIs REST, asincronía |
