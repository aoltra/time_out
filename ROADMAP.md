# Hoja de ruta de programación — TIEMPO MUERTO

Basada en `GDD/Game Design Document.md` y `GDD/Story Bible.md`.

## Cómo usar esta hoja de ruta

- **Un paso = una sesión corta** (30–90 min). Cada paso termina con algo que puedes **ejecutar y ver**.
- Marca `[x]` al terminar. No pases al siguiente hasta cumplir el **✅ Hecho cuando**.
- **Arte provisional primero**: rectángulos de colores y texto. El pixel art se añade al final de cada fase, cuando la mecánica ya funciona.
- Trabaja siempre sobre el **Acto I** hasta que esté completo. Es el "vertical slice": si el Acto I funciona entero, los demás actos son repetir la receta.
- Lo difícil (Supabase, calendario, contraseñas) va **al final**, cuando ya dominas Godot.

---

## Fase 0 — Preparación (1–2 sesiones)

- [x] **0.1 Instalar Godot 4 (versión estable, estándar, no .NET) y crear el proyecto** `tiempo_muerto`.
  - Aprendes: el editor, el panel FileSystem, escenas vs. nodos.
- [x] **0.2 Configurar el proyecto según el GDD**
  - Display → Window: viewport `640×360`, Stretch Mode `viewport`, Aspect `keep`, Scale Mode `integer`.
  - Rendering → Textures → Default Texture Filter: `Nearest` (pixel art nítido).
  - Input Devices → Pointing → `Emulate Mouse From Touch` activado.
  - ✅ Hecho cuando: una escena vacía se ejecuta (F5) a 640×360 escalada sin borrosidad.
- [x] **0.3 Control de versiones**: `git init` + `.gitignore` de Godot (ignorar `.godot/`). Primer commit.
- [x] **0.4 Crear la estructura de carpetas** del GDD: `autoload/`, `escenas/`, `componentes/`, `datos/`, y añade `arte/` y `audio/`.

---

## Fase 1 — Moverse por una pantalla (3–4 sesiones)

Objetivo: un personaje que camina hasta donde haces clic.

- [ ] **1.1 Escena de prueba `Acto1.tscn`** con un `Sprite2D` o `ColorRect` como fondo (la pista).
  - Aprendes: nodos 2D, coordenadas, árbol de escena.
- [ ] **1.2 `Jugador.tscn`** (`CharacterBody2D` + un rectángulo de color + `CollisionShape2D`).
- [ ] **1.3 Caminar en línea recta al punto del clic** con un script GDScript (`_unhandled_input`, `velocity`, `move_and_slide`).
  - Aprendes: GDScript básico, input del ratón, `_physics_process`.
  - ✅ Hecho cuando: haces clic y el jugador va hasta allí y se para.
- [ ] **1.4 Zona caminable con `NavigationRegion2D` + `NavigationAgent2D`**: el jugador solo anda por el suelo y rodea obstáculos (banquillo).
  - Aprendes: navegación 2D, polígonos de navegación.
- [ ] **1.5 Voltear el sprite** según la dirección (izquierda/derecha).

---

## Fase 2 — Objetos interactivos (3–4 sesiones)

Objetivo: hacer clic en cosas y que el juego responda.

- [ ] **2.1 `ObjetoEscenario.tscn`** (`Area2D` + `CollisionShape2D` + sprite) que detecta clic (`input_event`).
  - Aprendes: `Area2D`, señales.
- [ ] **2.2 Variables `@export`**: `nombre`, `texto_inspeccion`, `item_que_da`. Configura cada objeto desde el Inspector sin tocar código.
  - Aprendes: `@export`, escenas reutilizables (instancias).
- [ ] **2.3 Cursor/resaltado al pasar por encima** (`mouse_entered` / `mouse_exited`): el objeto se ilumina y muestra su nombre.
- [ ] **2.4 "Caminar y luego actuar"**: al hacer clic en un objeto, el jugador camina hasta él y *después* se ejecuta la acción.
  - Aprendes: señales personalizadas, `await`.
  - ✅ Hecho cuando: haces clic en la mochila del base, el jugador va y se imprime "Has llegado a la mochila" en consola.

---

## Fase 3 — Bocadillos de texto / inspección (2 sesiones)

- [ ] **3.1 `DialogBox.tscn`** (`CanvasLayer` + `PanelContainer` + `Label`) que muestra un texto y se cierra con un clic.
  - Aprendes: nodos `Control`, UI, `CanvasLayer`.
- [ ] **3.2 Clic derecho = inspeccionar**: muestra el `texto_inspeccion` del objeto.
- [ ] **3.3 Botón "Lupa"** en pantalla como alternativa al clic derecho (para móvil): activas el modo lupa y el siguiente toque inspecciona.
- [ ] **3.4 Efecto máquina de escribir** (`visible_ratio` con `Tween`).
  - ✅ Hecho cuando: puedes inspeccionar 3 objetos del Acto I con ratón y con el botón lupa.

---

## Fase 4 — Estado global e inventario (4–5 sesiones)

- [ ] **4.1 Autoload `GameState.gd`** con `inventario: Array` y `flags: Dictionary`.
  - Aprendes: singletons/autoloads, por qué existen.
- [ ] **4.2 Definir los ítems como datos** (`Resource` personalizado `ItemData` con `id`, `nombre`, `icono`, `descripcion`).
  - Aprendes: `class_name`, recursos `.tres`.
- [ ] **4.3 Recoger un objeto**: desaparece del escenario y se añade a `GameState.inventario`.
- [ ] **4.4 Barra de inventario inferior** (`HBoxContainer`) que se redibuja cuando cambia el inventario (señal `inventario_cambiado`).
  - ✅ Hecho cuando: recoges chicle, palo de escoba, toalla y balón desinflado, y aparecen abajo.
- [ ] **4.5 Inspeccionar ítems del inventario** (clic derecho sobre el icono).

---

## Fase 5 — Arrastrar, soltar y combinar (4–5 sesiones)

El corazón del juego.

- [ ] **5.1 `ItemInventario.tscn` arrastrable** con `_get_drag_data()` y `set_drag_preview()`.
  - Aprendes: el sistema de drag & drop de `Control`.
- [ ] **5.2 Soltar ítem sobre ítem** (`_can_drop_data` / `_drop_data`).
- [ ] **5.3 Tabla de recetas** (`datos/recetas.json` o un `Dictionary`): `chicle + palo_escoba → palo_pegajoso`, `toalla_seca + cubo → toalla_mojada`.
  - Aprendes: leer JSON, diseño orientado a datos.
- [ ] **5.4 Soltar ítem sobre objeto del escenario** (convertir posición de pantalla a mundo, detectar el `Area2D` bajo el puntero).
- [ ] **5.5 Frases de error graciosas** cuando la combinación no existe (genéricas + específicas, ver GDD §4).
  - ✅ Hecho cuando: con ratón Y en móvil (o emulación táctil) fabricas el palo pegajoso y al probar algo absurdo sale una frase graciosa.

---

## Fase 6 — Puzles y Acto I completo (5–6 sesiones)

- [ ] **6.1 Flags de puzle**: `GameState.flags["manivela_recogida"] = true`. Los objetos cambian según los flags (la verja, la canasta).
- [ ] **6.2 Puzle 1**: palo pegajoso sobre la verja → obtienes la manivela.
- [ ] **6.3 Puzle 2**: manivela sobre la caja de engranajes → la canasta baja (animación con `Tween` o `AnimationPlayer`) y aparece la llave.
  - Aprendes: `AnimationPlayer`.
- [ ] **6.4 Puzle 3**: toalla mojada sobre la canasta baja → cae la llave → abres el almacén.
- [ ] **6.5 Prólogo**: escena inicial con la nota del Señor Bocina y recoger el silbato dorado y la pizarra táctica.
- [ ] **6.6 Cierre del acto**: pantalla con el recorte/acertijo (pista `LUPA`).
- [ ] **6.7 Refactor a `ActoBase.tscn`**: saca lo común (navegación, HUD, DialogBox) a una plantilla de la que heredará cada acto.
  - Aprendes: herencia de escenas.
  - ✅ Hecho cuando: un amigo/hijo juega el Prólogo + Acto I de principio a fin sin ayuda.

🎯 **Hito 1: Acto I jugable con arte provisional.**

---

## Fase 7 — Exportar a la web pronto (1–2 sesiones)

Mejor descubrir problemas de HTML5 ahora que al final.

- [ ] **7.1 Instalar plantillas de exportación** y exportar en **Web (Single-Threaded)**.
- [ ] **7.2 Probar en local** (servidor HTTP) y en un móvil real: arrastrar con el dedo, tamaño de botones.
- [ ] **7.3 Subir una versión privada a itch.io** (proyecto en borrador).
  - ✅ Hecho cuando: juegas el Acto I desde el móvil.

---

## Fase 8 — Guardado local (2–3 sesiones)

- [ ] **8.1 `SaveManager.gd`** (autoload): serializar `GameState` a JSON y guardar en `user://save_dorsal_XX.json`.
  - Aprendes: `FileAccess`, `JSON.stringify` / `JSON.parse_string`.
- [ ] **8.2 Guardar automáticamente** al recoger objeto, resolver puzle o terminar acto.
- [ ] **8.3 Cargar al iniciar** y restaurar el escenario según flags (que no reaparezca lo ya recogido).
  - ✅ Hecho cuando: recargas la página del navegador y sigues donde lo dejaste (IndexedDB).

---

## Fase 9 — Los 15 jugadores (3–4 sesiones)

- [ ] **9.1 `datos/jugadores.json`** con nombre, dorsal, apodo y rasgos (usa datos ficticios mientras desarrollas).
- [ ] **9.2 `MenuSeleccion.tscn`**: pizarra con 15 botones de dorsal generados por código (`GridContainer`).
  - Aprendes: instanciar escenas desde código, cambiar de escena.
- [ ] **9.3 Jugador por capas** (cuerpo, equipación + dorsal, pelo, rasgo) con 4 `Sprite2D`/`AnimatedSprite2D` sincronizados.
- [ ] **9.4 Los 14 compañeros en el escenario**: las mochilas/taquillas muestran el nombre del compañero (sustitución en textos: "La mochila de {nombre}").

---

## Fase 10 — Arte y sonido del Acto I (sesiones variables)

- [ ] **10.1 Fondo pixel art 640×360** de la pista principal y sprites de objetos con contorno oscuro.
- [ ] **10.2 Animaciones del personaje base**: parado, caminar, coger, lanzar (`AnimatedSprite2D` o `AnimationPlayer`).
- [ ] **10.3 Música chiptune** (`AudioStreamPlayer`) que baja de volumen con los diálogos (buses de audio).
- [ ] **10.4 SFX**: suelas, bote, silbato, canasta, etc.

🎯 **Hito 2: Prólogo + Acto I "de verdad", publicable.**

---

## Fase 11 — Episodios, calendario y contraseñas (3–4 sesiones)

- [ ] **11.1 Selector de episodios** en el menú: actos bloqueados/desbloqueados.
- [ ] **11.2 Calendario local** (fechas en un JSON) y **contador regresivo** (`Time.get_unix_time_from_system()`, `Timer`).
- [ ] **11.3 `ModalPassword.tscn`**: introducir la clave de 4 letras (`LineEdit`), validar y desbloquear.
  - ✅ Hecho cuando: el Acto II aparece bloqueado hasta su fecha y luego pide `LUPA`.

---

## Fase 12 — Nube con Supabase (4–6 sesiones)

- [ ] **12.1 Crear proyecto Supabase** y tablas `progreso_equipo` y `calendario_episodios`; activar RLS.
- [ ] **12.2 Leer el calendario** con `HTTPRequest` (GET a la REST API) y cachearlo localmente.
  - Aprendes: HTTP, JSON, peticiones asíncronas.
- [ ] **12.3 UPSERT del progreso** tras cada guardado local.
- [ ] **12.4 Modo sin conexión y conflictos**: si falla la red, usar caché; al reconectar, quedarse con la `ultima_actualizacion` más reciente.
- [ ] **12.5 Validar contraseñas** contra la tabla del calendario.
  - ⚠️ Revisar seguridad: la clave anónima de Supabase es pública en un juego web; diseña las políticas RLS pensando en ello.

---

## Fase 13 — Actos II a VI (la receta repetida)

Para cada acto: **escena hereda de `ActoBase` → objetos con arte provisional → recetas/flags → puzles → pista final → arte → sonido → exportar y probar**.

- [ ] **Acto II — Cuarto de Material**: carro con rueda oxidada, candado de 3 cifras (nuevo: UI de candado), rayo de sol (nuevo: `Line2D`/`RayCast2D` para el haz), quemar la cuerda.
- [ ] **Acto III — Vestuarios**: desatascador, tarjeta, **la Fregadora Loca** (nuevo: NPC que patrulla con `Path2D`/`PathFollow2D` y reacciona a un señuelo).
- [ ] **Acto IV — Pasillo de la Fama**: limpiar 4 cuadros (estado por cuadro), teclado de 4 dígitos.
- [ ] **Acto V — Grada Alta**: ventilador que empuja al jugador (nuevo: fuerza sobre el movimiento), pase picado, cordón + imán.
- [ ] **Acto VI — Cabina**: el Señor Bocina (nuevo: NPC con estados y una ventana de 3 segundos), tiro parabólico.
- [ ] **Epílogo y créditos** con los 15 jugadores y el Diploma de Detective.

🎯 **Hito 3: temporada completa.**

---

## Fase 14 — Pulido y lanzamiento

- [ ] Pruebas con niños de 9–11 años: ¿se atascan? ¿entienden el arrastrar?
- [ ] Sistema de pistas opcional si se atascan demasiado.
- [ ] Accesibilidad: tamaño de texto, botones grandes en móvil.
- [ ] Publicación pública en itch.io / web del club con calendario real.

---

## Conceptos de Godot que irás aprendiendo (por fase)

| Fase | Conceptos clave |
| --- | --- |
| 0–1 | Editor, nodos, escenas, GDScript, input, `CharacterBody2D`, navegación |
| 2–3 | `Area2D`, señales, `@export`, UI con `Control`, `Tween` |
| 4–5 | Autoloads, `Resource`, JSON, drag & drop |
| 6 | `AnimationPlayer`, herencia de escenas, máquina de estados sencilla |
| 7–8 | Exportación Web, `FileAccess`, `user://` |
| 9–11 | Instanciar por código, cambio de escena, tiempo y temporizadores |
| 12 | `HTTPRequest`, APIs REST, asincronía |
| 13 | `Path2D`, `RayCast2D`, NPCs con estados |
