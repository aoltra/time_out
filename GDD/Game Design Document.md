# Game Design Document (GDD): TIEMPO MUERTO

## 1. Ficha Técnica y Visión General

* **Título:** Tiempo Muerto
* **Género:** Aventura gráfica episódica 2D *Point & Click* de puzles y humor.
* **Referentes:** *Pyjamarama* (puzles encadenados de objetos cotidianos en pantallas fijas) y *Loom* (interfaz limpia, pistas audiovisuales y tono de cuento).
* **Público objetivo:** Jugadores de baloncesto de 9 a 11 años (Benjamín de 2º año y Alevín de 1º año) y sus familias.
* **Plataforma:** Navegador Web (HTML5 exportado desde Godot 4, alojado en itch.io o en la web del club), jugable con ratón en PC y pantalla táctil en móvil/tablet.
* **Formato de lanzamiento:** Episódico en 6 actos, publicados de forma escalonada (por ejemplo, las tardes de los sábados después de cada partido en casa).
* **Duración estimada:** 5–8 minutos por acto (30–45 minutos en total).
* **Propuesta única (USP):** Cada uno de los 15 niños de la plantilla juega con su propio avatar y dorsal, mientras sus 14 compañeros forman parte activa del escenario, las mochilas, las taquillas y las pistas. Además, el ritmo episódico conecta los partidos reales del fin de semana con el avance de la investigación en equipo.

---

## 2. Mecánicas de Juego (Core Gameplay)

### Bucle principal (Core Loop)

1. **Explorar** la pantalla del acto buscando elementos interactivos y pistas visuales.
2. **Recoger** objetos del entorno y leer descripciones humorísticas.
3. **Combinar** objetos en el inventario o utilizarlos sobre elementos del escenario para resolver obstáculos.
4. **Resolver el enigma final del acto** para obtener la pista de la contraseña que abrirá el siguiente episodio.

### Controles e Interfaz (Adaptado a 9–11 años y pantallas táctiles)

Para evitar la frustración de los menús de verbos clásicos, el juego utiliza un **sistema contextual de dos acciones**:

* **Clic izquierdo / Toque simple:** Caminar hacia ese punto, recoger un objeto o activar un mecanismo.
* **Arrastrar y soltar (Drag & Drop):** Arrastrar un ítem de la barra inferior del inventario sobre otro ítem (para combinarlos) o sobre un elemento del escenario.
* **Clic derecho / Icono "Lupa de inspección":** Muestra un bocadillo de texto con un comentario gracioso del personaje sobre ese objeto o pista.

### Modelo Episódico, Fechas de Salida y Contraseñas Encadenadas

* **Pantalla de Convocatoria:** Al entrar, se muestra la pizarra con los 15 dorsales. Al elegir su dorsal, el sistema carga automáticamente el progreso guardado de ese niño; los otros 14 compañeros aparecen como dueños de las mochilas, las taquillas y las jugadas.
* **Calendario de Estrenos:** El Prólogo y el Acto I están disponibles desde el inicio. Los Actos II al VI permanecen bloqueados con un contador regresivo hasta su fecha y hora de publicación (programadas para las tardes posteriores a los partidos en casa).
* **Sistema de Pista + Contraseña:** Completar un acto no desbloquea directamente el siguiente, sino que entrega una **pista narrativa o visual** en la escena de cierre. Cuando llega la fecha de salida del nuevo acto, el jugador debe deducir la palabra clave de 4 letras a partir de la pista obtenida en el episodio anterior para poder entrar. Esto fomenta que los niños comenten las pistas en el vestuario y por el grupo del equipo antes del siguiente estreno.

---

## 3. Estructura de Escenarios y Progresión Episódica

Cada acto transcurre en una pantalla fija distinta del polideportivo, diseñada para que todos los puzles de esa entrega se resuelvan dentro de ese mismo espacio.

| Acto | Escenario | Ventana de salida | Objetivo principal | Pista final y contraseña para el siguiente acto |
| --- | --- | --- | --- | --- |
| **Prólogo + Acto I** | Centro y Pista Principal | **Estreno (Jornada 1 - Tarde)** | Bajar la canasta norte con la manivela y tirar una toalla mojada para abrir el almacén. | Al abrir el almacén cae un recorte con un acertijo sobre el cristal de aumento. **Clave Acto II:** `LUPA` |
| **Acto II** | Cuarto de Material | **Jornada 2 (Tarde post-partido)** | Apilar 3 colchonetas, desviar un rayo de sol con un trofeo y quemar la cuerda de la ventana. | Al asomarse por la ventana ven una fuga en las duchas con un letrero de 4 letras. **Clave Acto III:** `AGUA` |
| **Acto III** | Túnel de Vestuarios | **Jornada 3 (Tarde post-partido)** | Desatascar la tarjeta magnética y distraer a la fregadora loca con zapatillas chirriantes. | El lector magnético imprime un recibo con la pista del lanzamiento a canasta. **Clave Acto IV:** `TIRO` |
| **Acto IV** | Pasillo de la Fama | **Jornada 4 (Tarde post-partido)** | Limpiar 4 cuadros con un peto húmedo para deducir el código del reglamento (`1-2-3-5`). | Detrás de la puerta blindada notan una corriente fuerte y una nota en la pared. **Clave Acto V:** `AIRE` |
| **Acto V** | Grada Alta | **Jornada 5 (Tarde post-partido)** | Hinchar el balón, frenar el ventilador gigante de un pase picado y abrir el pestillo con un imán. | Al soltar el pestillo cae una entrada VIP con el dibujo de un jugador colgándose del aro. **Clave Acto VI:** `MATE` |
| **Acto VI** | Cabina del Marcador | **Jornada 6 (Tarde post-partido)** | Pitar falta técnica al Señor Bocina con el silbato y encestar el balón en el botón verde. | **Cierre de temporada:** Diploma de Detective y créditos con los 15 jugadores. |

---

## 4. Tabla Maestra de Inventario y Puzles

| Objeto | Ubicación | Interacción / Combinación | Resultado |
| --- | --- | --- | --- |
| **Silbato dorado** | Círculo central (Prólogo) | Usar sobre El Señor Bocina (Acto VI) | Pita una técnica y distrae al villano 3 segundos. |
| **Chicle gigante** | Mochila del base (Acto I) | Combinar con **Palo de escoba** | Crea el **Palo pegajoso**. |
| **Palo pegajoso** | Fabricado (Acto I) | Usar en la verja de las gradas | Recupera la **Manivela de la canasta**. |
| **Manivela** | Tras la verja (Acto I) | Usar en la caja de engranajes | Baja la canasta norte y deja ver la **Llave dorada**. |
| **Toalla seca** | Banquillo (Acto I) | Combinar con **Cubo de fregona** | Crea la **Toalla mojada pesada**. |
| **Toalla mojada** | Fabricada (Acto I) | Lanzar a la red de la canasta baja | Derriba la **Llave dorada** para abrir el almacén. |
| **Balón desinflado** | Banquillo (Acto I) | Combinar con **Bomba de aire** (Acto V) | Crea el **Balón reglamentario hinchado**. |
| **Aceite multiusos** | Botiquín almacén (Acto II) | Usar en rueda del carro pesado | Libera la 2ª colchoneta azul. |
| **Pizarra táctica** | Banquillo (Acto I) | Examinar en Acto II | Muestra los 3 dorsales que abren la jaula de la 3ª colchoneta. |
| **Trofeo plateado** | Estantería almacén (Acto II) | Colocar sobre torre de conos | Redirige el rayo de sol hacia la ventana alta. |
| **Lupa de detective** | Caja objetos perdidos (Acto II) | Usar sobre la cuerda (subido a colchonetas) | Concentra la luz, quema la cuerda y abre la ventana. |
| **Desatascador** | Aseos vestuario (Acto III) | Usar en el desagüe de las duchas | Expulsa la **Tarjeta magnética**. |
| **Zapatillas chirriantes** | Taquilla compañero (Acto III) | Combinar con **Balón saltarín** | Crea el **Señuelo ruidoso** que distrae a la barredora. |
| **Peto sucio** | Perchero pasillo (Acto IV) | Combinar con **Fuente de agua** | Crea el **Peto húmedo** para limpiar los 4 cuadros. |
| **Cordón + Imán** | Mochila + Mesa prensa (Acto V) | Combinar y usar en rejilla de puerta | Levanta el pestillo interior de la cabina. |

### Respuestas humorísticas por defecto (Feedback al error)

Para fomentar que los niños experimenten sin frustrarse, si combinan dos objetos incompatibles o usan algo donde no toca, el personaje responderá con frases personalizadas:

* *Usar el chicle en la canasta:* "Buen intento, pero ni siquiera Michael Jordan llegaría desde aquí."
* *Usar la lupa con el Señor Bocina:* "Efectivamente, lleva gafas de sol dentro de un pabellón cerrado. Sospechoso."
* *Usar el balón desinflado para tirar:* "Hace más ruido que un globo pinchado y bota menos que una sandía."

---

## 5. Dirección de Arte y Sonido

### Estilo Visual

* **Estética:** Pixel Art limpio y expresivo (resolución nativa **640×360**, escalado entero x2 o x3) con contornos oscuros para que los objetos interactivos destaquen claramente sobre el fondo.
* **Sistema modular para los 15 jugadores (Ahorro de producción):** En lugar de dibujar 15 hojas de sprites completas, se diseña un **personaje base animado** (parado, caminando, cogiendo objeto, lanzando) dividido en 4 capas sincronizadas:
1. Cuerpo y tono de piel.
2. Equipación del club con una etiqueta dinámica (`Label`) o sprite superpuesto para el **dorsal (1–15)**.
3. Peinado y color de pelo.
4. Rasgo distintivo opcional (gafas, cinta en el pelo, muñequera).



### Diseño Sonoro

* **Música:** Melodía *chiptune* alegre con un ritmo marcado de 110 BPM que recuerda al bote constante de un balón, bajando suavemente el volumen cuando aparecen cuadros de diálogo.
* **Efectos clave (SFX):** Chirrido de suelas sobre parqué al caminar, bote de balón, silbato de árbitro, chirrido metálico de la canasta bajando, *fsss-pop* de la cuerda quemándose y bocina final de posesión.

---

## 6. Arquitectura Técnica en Godot 4 y Persistencia

### Estructura de carpetas del proyecto

```text
res://
├── autoload/
│   ├── GameState.gd          # Estado en memoria: dorsal activo, inventario y flags del acto
│   └── SaveManager.gd        # Sincronización híbrida Supabase (nube) + IndexedDB (local)
├── escenas/
│   ├── MenuSeleccion.tscn    # Pantalla de convocatoria (15 dorsales) y selector de episodios
│   ├── ModalPassword.tscn    # Diálogo para introducir la contraseña del acto y validar fecha
│   ├── ActoBase.tscn         # Plantilla con NavigationRegion2D, HUD inventario y DialogBox
│   └── ... (Actos 1 al 6 + CinematicaFinal.tscn)
├── componentes/
│   ├── Jugador.tscn          # CharacterBody2D con NavigationAgent2D y capas visuales
│   ├── ObjetoEscenario.tscn  # Area2D reutilizable con @export para textos, ítems y señales
│   └── ItemInventario.tscn   # Control UI con soporte nativo para _get_drag_data() y _drop_data()
└── datos/
    └── jugadores.json        # Nombre, dorsal, apodo y rasgos visuales de los 15 niños

```

### Persistencia Híbrida: Supabase + IndexedDB

Para que los niños puedan jugar tanto desde el móvil de sus padres al salir del pabellón como desde el ordenador de casa sin perder su avance, el juego implementa una arquitectura *offline-first* en dos capas:

1. **Capa Principal en la Nube (Supabase REST API):**
* Comunicación directa desde Godot mediante nodos `HTTPRequest` contra las tablas de Supabase protegidas con *Row Level Security (RLS)* básico por dorsal.
* **Tabla `progreso_equipo`:** Almacena `dorsal` (1–15), `acto_actual`, `actos_desbloqueados` (array), `inventario_actual` (JSON), `pistas_obtenidas` y `ultima_actualizacion`. Permite además que el entrenador consulte qué jugadores han resuelto el caso antes del siguiente entrenamiento.
* **Tabla `calendario_episodios`:** Almacena `numero_acto`, `fecha_publicacion_utc` y `password_clave`. Gracias a esto, puedes modificar la fecha y hora de salida de cada acto desde el panel de Supabase (por ejemplo, si un partido se aplaza o se adelanta) sin necesidad de recompilar ni volver a subir el juego.


2. **Capa de Respaldo Local (IndexedDB):**
* En las exportaciones Web (HTML5) de Godot 4, el sistema de archivos virtual `user://` escribe de forma nativa sobre la base de datos **IndexedDB** del navegador.
* **Flujo de guardado (`SaveManager.gd`):** Cada vez que el jugador recoge un objeto, resuelve un puzle o completa un acto, el estado se guarda instantáneamente en `user://save_dorsal_XX.json` (IndexedDB) y se lanza una petición asíncrona `UPSERT` a Supabase.
* **Resolución de conflictos y modo sin conexión:** Si el jugador entra sin cobertura o Supabase no responde, el juego lee el progreso y las fechas cacheadas en IndexedDB para permitir seguir jugando sin interrupciones, sincronizando los cambios con la nube en cuanto se recupere la conexión (comparando el campo `ultima_actualizacion` para conservar siempre la partida más avanzada).



### Ajustes clave para exportación Web (HTML5)

* Activar **`Emulate Mouse From Touch`** en *Project Settings* para que arrastrar objetos funcione igual con el dedo en pantallas táctiles que con ratón en PC.
* Exportar en modo **Web (Single-Threaded)** para garantizar compatibilidad total en navegadores móviles (Safari en iOS y Chrome en Android) sin requerir configuraciones especiales de cabeceras `SharedArrayBuffer`.
