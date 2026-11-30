# Game Design Document (GDD): TIEMPO MUERTO

## 1. Ficha Técnica y Visión General

* **Título:** Tiempo Muerto
* **Género:** Aventura gráfica episódica 2D de puzles y humor, en **vista lateral (alzado)**, con interfaz contextual y **momentos arcade** puntuales.
* **Referentes:** *Pyjamarama* (vista lateral, puzles encadenados de objetos cotidianos en pantallas fijas y habitaciones con retos de habilidad) y *Loom* (interfaz limpia sin verbos, pistas audiovisuales y tono de cuento).
* **Público objetivo:** Jugadores de baloncesto de 9 a 11 años (Benjamín de 2º año y Alevín de 1º año) y sus familias.
* **Plataforma:** Navegador Web (HTML5 exportado desde Godot 4, alojado en itch.io o en la web del club), jugable con ratón en PC y pantalla táctil en móvil/tablet.
* **Formato de lanzamiento:** Episódico en 6 actos, publicados de forma escalonada (por ejemplo, las tardes de los sábados después de cada partido en casa).
* **Duración estimada:** 10–15 minutos por acto (60–90 minutos en total), repartidos en 4 escenarios nuevos por acto (24 en total).
* **Propuesta única (USP):** Cada uno de los 15 niños de la plantilla juega con su propio avatar y dorsal, mientras sus 14 compañeros forman parte activa del escenario, las mochilas, las taquillas y las pistas. Además, el ritmo episódico conecta los partidos reales del fin de semana con el avance de la investigación en equipo.

---

## 2. Mecánicas de Juego (Core Gameplay)

### Bucle principal (Core Loop)

1. **Explorar** la pantalla del acto buscando elementos interactivos y pistas visuales.
2. **Recoger** objetos del entorno y leer descripciones humorísticas.
3. **Combinar** objetos en el inventario o utilizarlos sobre elementos del escenario para resolver obstáculos.
4. **Superar los momentos arcade** del acto (retos cortos de habilidad).
5. **Resolver el enigma final del acto** para obtener la pista de la contraseña que abrirá el siguiente episodio.

### Vista y movimiento

* **Alzado puro (vista lateral):** Cada pantalla se ve de perfil, como un escenario de teatro. El suelo es una franja de parqué vista de canto; la pista se reconoce por sus elementos (canasta de perfil, gradas, marcador, banquillo), no por las líneas del suelo.
* **Movimiento horizontal con gravedad:** El personaje camina a izquierda y derecha sobre el suelo y las plataformas. No hay profundidad.
* **Subir y bajar:** Escaleras, colchonetas apiladas o gradas son **puntos de subida**: al tocarlos, el personaje sube o baja automáticamente (acción contextual).
* **Salto:** Disponible con teclado/botón y usado sobre todo en los momentos arcade. Nunca es obligatorio fuera de ellos.

### Controles e Interfaz (Adaptado a 9–11 años y pantallas táctiles)

Para evitar la frustración de los menús de verbos clásicos, el juego utiliza un **sistema contextual sin verbos**, con cuatro gestos:

| Gesto | Resultado |
| --- | --- |
| **Tocar / clic en el suelo** | Caminar hasta ese punto. |
| **Tocar / clic en un objeto** | Caminar hasta él y ejecutar su **acción obvia** (coger, abrir, pulsar, subir…). Si no se puede, el personaje explica por qué (lo que ya es una pista). |
| **Arrastrar y soltar** un ítem del inventario | Sobre otro ítem = **combinar**; sobre un elemento del escenario = **usar con**. |
| **Clic derecho / botón "Lupa"** | Inspeccionar: bocadillo con un comentario gracioso, sin moverse. |

* **Activadores al pasar (estilo *Pyjamarama*):** Algunas zonas reaccionan cuando el **personaje** (no el ratón) pasa por encima: pisar un charco, una baldosa que suena, el empuje del ventilador.
* **Teclado opcional en PC:** ← → o A D para caminar, ↑ / W / Espacio para saltar, E / Intro para interactuar.

### Momentos arcade

Retos de habilidad de 10–30 segundos integrados en los puzles. **Cada acto tiene como mínimo uno** (el detalle está en la sección 3). Tipos de reto, construidos con piezas reutilizables:

| Tipo | Se usa en |
| --- | --- |
| **Barra de potencia** (parar en el momento justo) | Acto I: tiro de la toalla |
| **Lanzamiento con ángulo y potencia** (canastas, disparos, pases) | Acto II: concurso de canastas · Acto IV: descolgar el cuadro · Acto V: pase picado · Acto VI: tiro final |
| **Saltos y plataformas** | Acto II: colchonetas · Acto V: escaleras · Acto VI: pasarela |
| **Esquivar a un enemigo que patrulla** | Acto III: la Fregadora Loca |
| **Correr y parar** (obstáculos que se encienden y apagan) | Acto III: vapor · Acto VI: focos y "¡PASOS!" |
| **Fuerza que empuja** | Acto V: el ventilador |

**Reglas anti-frustración:** sin *game over* (al fallar se reintenta al instante con una frase graciosa) y **ayuda automática** tras 3 fallos (el reto se vuelve más fácil), para que ningún niño se quede sin poder seguir la historia del equipo.

**Controles unificados (Input Map):** el código solo usa acciones con nombre (`izquierda`, `derecha`, `saltar`, `accion`), que se activan con teclado en PC, con clic/toque o con **botones táctiles en pantalla** (◀ ▶ ▲) que aparecen en los momentos arcade del móvil.

### Modelo Episódico, Fechas de Salida y Contraseñas Encadenadas

* **Pantalla de Convocatoria:** Al entrar, se muestra la pizarra con los 15 dorsales. Al elegir su dorsal, el sistema carga automáticamente el progreso guardado de ese niño; los otros 14 compañeros aparecen como dueños de las mochilas, las taquillas y las jugadas.
* **Calendario de Estrenos:** El Prólogo y el Acto I están disponibles desde el inicio. Los Actos II al VI permanecen bloqueados con un contador regresivo hasta su fecha y hora de publicación (programadas para las tardes posteriores a los partidos en casa).
* **Sistema de Pista + Contraseña:** Completar un acto no desbloquea directamente el siguiente, sino que entrega una **pista narrativa o visual** en la escena de cierre. Cuando llega la fecha de salida del nuevo acto, el jugador debe deducir la palabra clave de 4 letras a partir de la pista obtenida en el episodio anterior para poder entrar. Esto fomenta que los niños comenten las pistas en el vestuario y por el grupo del equipo antes del siguiente estreno.

---

## 3. Estructura de Escenarios y Progresión Episódica

### Visión general: 6 actos × 4 escenarios = 24 escenarios

Cada acto abre **4 escenarios nuevos** del polideportivo, conectados entre sí por puertas. Al terminar la temporada el jugador habrá recorrido un mapa de 24 escenarios, de fuera hacia dentro y de abajo hacia arriba: del parking hasta la cabina del marcador.

| Acto | Escenarios nuevos | Momentos arcade | Ventana de salida | Pista final → clave del siguiente acto |
| --- | --- | --- | --- | --- |
| **Prólogo + I** | Parking · Vestíbulo de entrada · Conserjería · **Pista principal** ↔ | Tiro de la toalla (barra de potencia) | Jornada 1 (estreno) | Recorte con un acertijo sobre el cristal de aumento → `LUPA` |
| **II** | Almacén de material · Gimnasio · Enfermería · Pista de minibasket | Concurso de canastas · Subir saltando por las colchonetas | Jornada 2 | Desde la ventana se ve una fuga en las duchas con un letrero → `AGUA` |
| **III** | Vestuario visitante · **Túnel de vestuarios** ↔ · Sala de máquinas · Vestuario local | Esquivar a la Fregadora Loca · Correr y parar entre chorros de vapor | Jornada 3 | El lector magnético imprime un recibo sobre el lanzamiento → `TIRO` |
| **IV** | **Pasillo de la Fama** ↔ · Despachos · Sala de reuniones · Vestuario de árbitros | Disparar balones para descolgar el 4º cuadro | Jornada 4 | Corriente fuerte tras la puerta blindada y una nota → `AIRE` |
| **V** | Ascensores y escaleras · Bar · Cocina del bar · **Grada alta** ↔ | Saltar balones que bajan rodando · Aguantar el viento + pase picado | Jornada 5 | Entrada VIP con un jugador colgado del aro → `MATE` |
| **VI** | Sala de megafonía · Sala de cronometraje · **Pasarela de focos** ↔ · Cabina del marcador | Cruzar la pasarela esquivando los focos · Luz roja, luz verde + tiro final | Jornada 6 | **Cierre de temporada:** Diploma de Detective y créditos |

↔ = **escenario ancho** (más grande que la pantalla, con cámara que se desplaza). Ver "Escenarios anchos".

**Duración estimada:** 10–15 minutos por acto (60–90 minutos en total).

### Reglas del mapa

* **Puertas:** Los escenarios se comunican con puertas, pasillos, escaleras o ventanas. Al tocar una puerta el jugador camina hasta ella y pasa al escenario contiguo, apareciendo junto a la puerta correspondiente.
* **Puertas bloqueadas:** Algunas necesitan un **objeto** (llave, tarjeta), una **clave** (teclado o candado numérico) o haber superado un **reto** (arcade o puzle). Al tocarlas cerradas, el personaje dice qué le falta con una pista graciosa.
* **Un acto, cuatro escenarios:** Durante un acto solo se puede circular por sus 4 escenarios. Las puertas hacia actos anteriores se muestran cerradas ("Ahí ya no queda nada que investigar"); las de actos futuros, bloqueadas por la historia.
* **El inventario viaja entre actos:** Algunos objetos se guardan para actos posteriores (silbato, pizarra táctica, balón desinflado, manivela, tarjeta magnética).
* **Mapa del pabellón:** Una pantalla de mapa (botón en el HUD) muestra los escenarios ya visitados y las puertas pendientes. Se va completando como un plano de detective.

### Escenarios anchos (cámara con desplazamiento)

Algunos escenarios miden **2 o 3 pantallas de ancho** (1280 o 1920 px). La cámara sigue al jugador cuando se acerca a un borde y se detiene en los límites del escenario, mostrando la parte oculta. Son escenarios anchos: **Pista principal** (2), **Túnel de vestuarios** (2), **Pasillo de la Fama** (2), **Grada alta** (2) y **Pasarela de focos** (3).

### Mapa de conexiones

```text
ACTO I       Parking ──(se cierra tras entrar)──▶ Vestíbulo ──▶ Pista principal ↔ ──[llave dorada]──▶ Almacén
                                                     │
                                                     └──[código: año de fundación]──▶ Conserjería

ACTO II      Almacén ──▶ Gimnasio ──▶ Enfermería
                │           └──▶ Pista de minibasket
                └──[ventana alta: quemar la cuerda]──▶ Vestuario visitante

ACTO III     Vestuario visitante ──▶ Túnel de vestuarios ↔ ──[esquivar Fregadora]──▶ Sala de máquinas
                                        ├──[esquivar Fregadora]──▶ Vestuario local
                                        └──[tarjeta magnética + señuelo]──▶ Pasillo de la Fama

ACTO IV      Pasillo de la Fama ↔ ──[tarjeta magnética]──▶ Despachos
                ├──▶ Sala de reuniones
                ├──[llave del cajón del presidente]──▶ Vestuario de árbitros
                └──[puerta blindada: 1-2-3-5]──▶ Ascensores y escaleras

ACTO V       Ascensores y escaleras ──[subir escaleras: arcade]──▶ Bar ──[llave de la cocina]──▶ Cocina del bar
                └──[planta 2]──▶ Grada alta ↔ ──[parar ventilador + pestillo con imán]──▶ Sala de megafonía

ACTO VI      Sala de megafonía ──▶ Sala de cronometraje ──[dar cuerda al reloj maestro]──▶ Pasarela de focos ↔
                                                                                  └──[claraboya]──▶ Cabina del marcador

EPÍLOGO      Vuelta a la Pista principal, con los focos encendidos y el equipo al completo.
```

### Desarrollo de cada acto

#### Prólogo + Acto I — "Cerrados por dentro"

| Escenario | Qué pasa | Objetos y elementos |
| --- | --- | --- |
| **Parking** (prólogo) | Sábado por la mañana. El parking está vacío salvo el coche del míster, con el motor aún caliente. Las puertas automáticas del pabellón se abren solas… y se cierran de golpe a tu espalda. | **Balón desinflado** (debajo del coche del míster). |
| **Vestíbulo de entrada** | Taquilla de entradas, vitrina de trofeos, placa conmemorativa del club, ascensores "fuera de servicio" y escaleras cortadas con cinta. La puerta de la conserjería tiene un teclado. | **Placa del club** (inspeccionar: año de fundación = código de la conserjería). |
| **Conserjería** | El cuarto del conserje: panel de llaves (falta justo la del almacén), cuarto de limpieza, monitor de cámaras que muestra la pista vacía. | **Palo de escoba**, **cubo de fregona** (elemento del escenario). |
| **Pista principal** ↔ | El marcador congelado en 00:00 "TIEMPO MUERTO". En el círculo central, la nota del Señor Bocina. La canasta norte subida al techo con algo brillante en la red. | **Silbato dorado**, **pizarra táctica**, **nota** (círculo central); **chicle gigante** (mochila del base), **toalla seca** (banquillo); **manivela** (tras la verja de las gradas); caja de engranajes; puerta del almacén. |

**Cadena de puzles:** placa → código de la conserjería → palo de escoba. Chicle + palo → palo pegajoso → manivela tras la verja → caja de engranajes: la canasta baja y se ve la **llave dorada**. Toalla seca + cubo → toalla mojada → **arcade: barra de potencia** para lanzarla a la red → cae la llave → se abre el almacén.

#### Acto II — "El rayo de sol"

| Escenario | Qué pasa | Objetos y elementos |
| --- | --- | --- |
| **Almacén de material** | Caos de conos, aros y carros. Una ventana alta atada con una cuerda gruesa; por ella se ve al míster pidiendo ayuda. Una claraboya deja entrar un rayo de sol que apunta a la pared equivocada. | 1ª colchoneta (libre), torre de conos, ventana con cuerda. |
| **Gimnasio** | Máquinas, espalderas y espejos. La 2ª colchoneta está bajo un carro de balones medicinales con una rueda oxidada; la 3ª, en una jaula con candado de 3 cifras. | Carro (rueda oxidada), jaula (código = 3 dorsales de la pizarra táctica). |
| **Enfermería** | Camilla, botiquín y la caja de "Objetos perdidos". | **Aceite multiusos** (botiquín); **lupa de detective** y **bigote postizo** (objetos perdidos). |
| **Pista de minibasket** | Canastas bajitas y una vitrina con el **trofeo plateado** y una nota del Señor Bocina: "Solo para tiradores de verdad". | **Arcade: concurso de canastas** (encestar 5 en 30 s) → se abre la vitrina → **trofeo plateado**. |

**Cadena de puzles:** aceite en la rueda → 2ª colchoneta; código de la pizarra → 3ª colchoneta (se llevan al almacén). Trofeo sobre la torre de conos → el rayo apunta a la ventana. Subir a las colchonetas (tocándolas o con el **arcade de saltos**) → lupa sobre la cuerda → *¡fsss-pop!* → la ventana se abre.

#### Acto III — "La Fregadora Loca"

| Escenario | Qué pasa | Objetos y elementos |
| --- | --- | --- |
| **Vestuario visitante** | Se entra por la ventana. Las duchas están inundadas por una fuga y el desagüe, atascado: allí brilla la tarjeta magnética, pero el agua está demasiado alta. | **Desatascador** (aseos); desagüe; agua que baja al cerrar la llave de paso. |
| **Túnel de vestuarios** ↔ | Pasillo largo que une todo. La Fregadora Loca patrulla de un extremo a otro. Al final, la puerta del lector magnético. | **Arcade: esquivar a la Fregadora** para llegar a las demás puertas. Lector magnético. |
| **Sala de máquinas** | Tuberías, calderas y chorros de vapor que salen a intervalos. Al fondo, la llave de paso del agua. | **Llave inglesa** (caja de herramientas); **arcade: correr y parar** entre los chorros de vapor. |
| **Vestuario local** | Las taquillas de los 15 jugadores, cada una con su dorsal y nombre. | **Zapatillas chirriantes** (taquilla de un compañero), **balón saltarín**. |

**Cadena de puzles:** cruzar el túnel → sala de máquinas → llave inglesa en la llave de paso → baja el agua. Desatascador en el desagüe → *¡glup-plop!* → **tarjeta magnética**. Zapatillas + balón saltarín → señuelo ruidoso → soltarlo en el túnel: la Fregadora lo persigue → pasar la tarjeta por el lector.

#### Acto IV — "El reglamento"

| Escenario | Qué pasa | Objetos y elementos |
| --- | --- | --- |
| **Pasillo de la Fama** ↔ | Cuadros históricos del club cubiertos de polvo de magnesio. Fuente de agua. Al fondo, la puerta blindada con teclado: "Solo pasan los que se saben el reglamento". | Cuadros 1 (tiro libre) y 2 (bandeja); **fuente de agua**; teclado de 4 dígitos. |
| **Despachos** | Se abre con la tarjeta magnética. El despacho del presidente: mesa, archivadores y el cuadro 3 (el triple) junto a la ventana. | Cuadro 3; **llave del vestuario de árbitros** (cajón del presidente). |
| **Sala de reuniones** | Mesa larga, proyector y una cesta de balones de entrenamiento. El cuadro 4 cuelga altísimo, sobre la pantalla. | **Arcade: disparar balones** para descolgar el cuadro 4 (el árbitro con la mano abierta: 5 faltas). |
| **Vestuario de árbitros** | La guarida del Señor Bocina: camisetas a rayas, megáfonos y su diario ("Odio los pitidos… salvo los míos"). | **Peto sucio** (perchero), **reglamento** con una página marcada: "de menos a más". |

**Cadena de puzles:** tarjeta → despachos → llave del cajón → vestuario de árbitros → peto sucio. Peto + fuente → peto húmedo → limpiar los 4 cuadros (el 4º tras el arcade). Ordenar de menos a más: **1-2-3-5**. Si se falla: "¡Falta personal! Vuelve al banquillo".

#### Acto V — "El túnel de viento"

| Escenario | Qué pasa | Objetos y elementos |
| --- | --- | --- |
| **Ascensores y escaleras** | El ascensor no tiene botones (se los ha llevado el Señor Bocina). Por las escaleras ruedan balones lanzados desde arriba. | **Arcade: saltar los balones que bajan rodando** hasta la planta 1. **Cordón** (en una zapatilla perdida a mitad de la escalera). |
| **Bar** | Barra, nevera, máquina de palomitas y la tele con la repetición de un mate. La puerta de la cocina está cerrada. | **Imán** (de la nevera); **llave de la cocina** (en la caja registradora). |
| **Cocina del bar** | Fogones, cámara frigorífica y restos de una fiesta de cumpleaños. | **Bomba de hinchar** con aguja (junto a los globos). |
| **Grada alta** ↔ | Pasarela elevada que lleva a la cabina. Un ventilador industrial gigante empuja hacia atrás. Mesa de prensa a mitad del camino. Puerta de la cabina con pestillo interior y rejilla. | **Arcade: aguantar el viento** y **pase picado** contra la barandilla para bloquear el ventilador. |

**Cadena de puzles:** escaleras (arcade) → bar → llave → cocina → bomba. Balón desinflado + bomba → **balón hinchado** → pase picado → el ventilador se para. Cordón + imán → **imán con cordón** → bajarlo por la rejilla y levantar el pestillo.

#### Acto VI — "El último tiempo muerto"

| Escenario | Qué pasa | Objetos y elementos |
| --- | --- | --- |
| **Sala de megafonía** | Mesa de mezclas y altavoces. El Señor Bocina ha conectado su megáfono a todo el pabellón. El interruptor de los focos del techo está aquí. | Interruptor de los focos; **cascos** (bajan el volumen del megáfono: hacen más fácil el arcade final). |
| **Sala de cronometraje** | Decenas de relojes parados. El reloj maestro necesita cuerda para abrir la trampilla del techo. | **Manivela** del Acto I como llave de cuerda (*¡ñiiii-clac!*). |
| **Pasarela de focos** ↔ | Pasarela estrecha sobre la pista, a oscuras, con focos que giran. | **Arcade: cruzar sin que te ilumine un foco** (correr y parar + saltar huecos). Claraboya hacia la cabina. |
| **Cabina del marcador** | El Señor Bocina custodia el botón "REANUDAR PARTIDO". El míster, atado a una silla con un cono en la cabeza. | **Arcade: luz roja, luz verde** ("¡PASOS!"), **silbato dorado** = falta técnica, **arcade: tiro parabólico** al botón con el balón hinchado. |

**Epílogo:** *¡BIIIIIIIP!* La pista principal se ilumina, el marcador pasa a 10:00 y entran los 14 compañeros. Créditos con los 15 jugadores y su rango en la "Agencia de Detectives Tiempo Muerto".

---

## 4. Tabla Maestra de Inventario y Puzles

| Objeto | Acto · Escenario | Interacción / Combinación | Resultado |
| --- | --- | --- | --- |
| **Balón desinflado** | I · Parking | Combinar con **Bomba de hinchar** (V) | **Balón hinchado**. |
| **Silbato dorado** | I · Pista principal | Usar sobre el Señor Bocina (VI) | Falta técnica: el villano se distrae 3 segundos. |
| **Pizarra táctica** | I · Pista principal | Inspeccionar en el Gimnasio (II) | Los 3 dorsales que abren la jaula. |
| **Palo de escoba** | I · Conserjería | Combinar con **Chicle gigante** | **Palo pegajoso**. |
| **Chicle gigante** | I · Pista (mochila del base) | Combinar con **Palo de escoba** | **Palo pegajoso**. |
| **Palo pegajoso** | I · Fabricado | Usar en la verja de las gradas | Recupera la **Manivela**. |
| **Manivela** | I · Pista (tras la verja) | Usar en la caja de engranajes (I) · en el reloj maestro (VI) | Baja la canasta · abre la trampilla de la pasarela. |
| **Toalla seca** | I · Pista (banquillo) | Usar en el **cubo de fregona** (Conserjería) | **Toalla mojada**. |
| **Toalla mojada** | I · Fabricada | Lanzar a la red (arcade) | Cae la **Llave dorada**. |
| **Llave dorada** | I · Pista (red) | Usar en la puerta del almacén | Abre el Acto II. |
| **Aceite multiusos** | II · Enfermería | Usar en la rueda del carro | Libera la 2ª colchoneta. |
| **Lupa de detective** | II · Enfermería | Usar sobre la cuerda (sobre las colchonetas) | Quema la cuerda y abre la ventana. |
| **Trofeo plateado** | II · Pista de minibasket (arcade) | Colocar sobre la torre de conos | Desvía el rayo de sol a la ventana. |
| **Llave inglesa** | III · Sala de máquinas | Usar en la llave de paso | Baja el agua de las duchas. |
| **Desatascador** | III · Vestuario visitante | Usar en el desagüe | Expulsa la **Tarjeta magnética**. |
| **Tarjeta magnética** | III · Vestuario visitante | Lector del túnel (III) · puerta de despachos (IV) | Abre ambas puertas. |
| **Zapatillas chirriantes** | III · Vestuario local | Combinar con **Balón saltarín** | **Señuelo ruidoso**. |
| **Señuelo ruidoso** | III · Fabricado | Soltar en el túnel | La Fregadora lo persigue. |
| **Llave del vestuario de árbitros** | IV · Despachos | Usar en su puerta | Abre el vestuario de árbitros. |
| **Peto sucio** | IV · Vestuario de árbitros | Usar en la **fuente de agua** | **Peto húmedo**. |
| **Peto húmedo** | IV · Fabricado | Usar en cada cuadro | Revela las cifras 1, 2, 3 y 5. |
| **Cordón** | V · Escaleras | Combinar con **Imán** | **Imán con cordón**. |
| **Imán** | V · Bar (nevera) | Combinar con **Cordón** | **Imán con cordón**. |
| **Imán con cordón** | V · Fabricado | Usar en la rejilla de la cabina | Levanta el pestillo. |
| **Llave de la cocina** | V · Bar | Usar en la puerta de la cocina | Abre la cocina. |
| **Bomba de hinchar** | V · Cocina del bar | Combinar con **Balón desinflado** | **Balón hinchado**. |
| **Balón hinchado** | V · Fabricado | Pase picado (V) · tiro final (VI) | Bloquea el ventilador · pulsa "REANUDAR PARTIDO". |
| **Cascos** | VI · Sala de megafonía | Ponérselos antes de la cabina | El grito "¡PASOS!" empuja menos (arcade más fácil). |

### Respuestas humorísticas por defecto (Feedback al error)

Para fomentar que los niños experimenten sin frustrarse, si combinan dos objetos incompatibles o usan algo donde no toca, el personaje responderá con frases personalizadas:

* *Usar el chicle en la canasta:* "Buen intento, pero ni siquiera Michael Jordan llegaría desde aquí."
* *Usar la lupa con el Señor Bocina:* "Efectivamente, lleva gafas de sol dentro de un pabellón cerrado. Sospechoso."
* *Usar el balón desinflado para tirar:* "Hace más ruido que un globo pinchado y bota menos que una sandía."

---

## 5. Dirección de Arte y Sonido

### Estilo Visual

* **Estética:** Pixel Art limpio y expresivo (resolución nativa **640×360**, escalado entero x2 o x3) con contornos oscuros para que los objetos interactivos destaquen claramente sobre el fondo.
* **Vista:** Alzado puro (perfil). Los fondos se dibujan como escenarios laterales con el suelo de parqué visto de canto en la parte inferior; los personajes tienen su origen en los pies. Los escenarios anchos se dibujan a 1280 o 1920 px de ancho manteniendo los 360 px de alto.
* **Volumen de producción:** 24 fondos. Para abarcarlo se reutilizan piezas (tiles de pared, suelo, puertas, taquillas) entre escenarios del mismo tipo.
* **Paleta:** *Endesga 32* + 4 verdes del club (C.B. Teodoro Llorente Abastos) = **36 colores**. Archivos en `arte/paleta/` (`tiempo_muerto.gpl` para Aseprite/LibreSprite/Pixelorama/GIMP, `.hex` y `.png`). Reglas:
  * **Contorno** `#181425` (casi negro azulado), nunca negro puro.
  * **Fondos apagados** (grises azulados, maderas) y **objetos interactivos saturados**, para que se distinga qué se puede tocar.
  * **Rampas de 3–4 tonos** por material (madera del parqué, pared, metal, piel…).
  * **Colores reservados:** verdes del club solo para jugadores, equipación y elementos del club; rojo `#e43b44` para El Señor Bocina y sus trampas; dorado `#feae34` para objetos clave (silbato, llave dorada).
  * **6–7 tonos de piel** disponibles para que los 15 niños puedan reconocerse.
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
│   ├── GameState.gd          # Estado en memoria: dorsal, inventario, flags, escenario actual y estado de cada escenario
│   ├── CambioEscena.gd       # Cambia de escenario con fundido y coloca al jugador en la puerta de llegada
│   └── SaveManager.gd        # Sincronización híbrida Supabase (nube) + IndexedDB (local)
├── escenas/
│   ├── MenuSeleccion.tscn    # Pantalla de convocatoria (15 dorsales) y selector de episodios
│   ├── ModalPassword.tscn    # Diálogo para introducir la contraseña del acto y validar fecha
│   ├── MapaPabellon.tscn     # Plano con los escenarios visitados y las puertas pendientes
│   ├── EscenarioBase.tscn    # Plantilla: suelo/plataformas, límites, cámara, HUD inventario y DialogBox
│   ├── acto1/                # Parking, Vestibulo, Conserjeria, PistaPrincipal (heredan de EscenarioBase)
│   ├── acto2/ … acto6/       # 4 escenarios por acto
│   └── CinematicaFinal.tscn
├── componentes/
│   ├── Jugador.tscn          # CharacterBody2D con gravedad, salto, caminar-a-punto y capas visuales
│   ├── Puerta.tscn           # Conecta con otro escenario; puede requerir objeto, clave o flag
│   ├── CamaraEscenario.tscn  # Camera2D que sigue al jugador con límites (escenarios anchos)
│   ├── TecladoCodigo.tscn    # Teclado/candado numérico reutilizable (conserjería, jaula, puerta blindada)
│   ├── ObjetoEscenario.tscn  # Area2D reutilizable con @export para textos, ítems y señales
│   ├── ZonaActivadora.tscn   # Area2D que reacciona cuando el jugador pasa por encima
│   ├── PuntoSubida.tscn      # Escalera/colchoneta: al tocarla el jugador sube o baja
│   ├── ItemInventario.tscn   # Control UI con soporte nativo para _get_drag_data() y _drop_data()
│   ├── ControlesTactiles.tscn# Botones ◀ ▶ ▲ (TouchScreenButton) para los momentos arcade en móvil
│   └── arcade/               # BarraPotencia, Lanzamiento, Patrulla, ObstaculoCiclico, Empuje, ObstaculoRodante
└── datos/
    ├── jugadores.json        # Nombre, dorsal, apodo y rasgos visuales de los 15 niños
    ├── recetas.json          # Combinaciones de objetos
    └── mapa.json             # Escenarios, acto al que pertenecen y conexiones entre puertas

```

### Persistencia Híbrida: Supabase + IndexedDB

Para que los niños puedan jugar tanto desde el móvil de sus padres al salir del pabellón como desde el ordenador de casa sin perder su avance, el juego implementa una arquitectura *offline-first* en dos capas:

1. **Capa Principal en la Nube (Supabase REST API):**
* Comunicación directa desde Godot mediante nodos `HTTPRequest` contra las tablas de Supabase protegidas con *Row Level Security (RLS)* básico por dorsal.
* **Tabla `progreso_equipo`:** Almacena `dorsal` (1–15), `acto_actual`, `escenario_actual`, `escenarios_visitados`, `actos_desbloqueados` (array), `inventario_actual` (JSON), `pistas_obtenidas` y `ultima_actualizacion`. Permite además que el entrenador consulte qué jugadores han resuelto el caso antes del siguiente entrenamiento.
* **Tabla `calendario_episodios`:** Almacena `numero_acto`, `fecha_publicacion_utc` y `password_clave`. Gracias a esto, puedes modificar la fecha y hora de salida de cada acto desde el panel de Supabase (por ejemplo, si un partido se aplaza o se adelanta) sin necesidad de recompilar ni volver a subir el juego.


2. **Capa de Respaldo Local (IndexedDB):**
* En las exportaciones Web (HTML5) de Godot 4, el sistema de archivos virtual `user://` escribe de forma nativa sobre la base de datos **IndexedDB** del navegador.
* **Flujo de guardado (`SaveManager.gd`):** Cada vez que el jugador recoge un objeto, resuelve un puzle o completa un acto, el estado se guarda instantáneamente en `user://save_dorsal_XX.json` (IndexedDB) y se lanza una petición asíncrona `UPSERT` a Supabase.
* **Resolución de conflictos y modo sin conexión:** Si el jugador entra sin cobertura o Supabase no responde, el juego lee el progreso y las fechas cacheadas en IndexedDB para permitir seguir jugando sin interrupciones, sincronizando los cambios con la nube en cuanto se recupere la conexión (comparando el campo `ultima_actualizacion` para conservar siempre la partida más avanzada).



### Ajustes clave para exportación Web (HTML5)

* Activar **`Emulate Mouse From Touch`** en *Project Settings* para que arrastrar objetos funcione igual con el dedo en pantallas táctiles que con ratón en PC.
* Definir en el **Input Map** las acciones `izquierda`, `derecha`, `saltar` y `accion`; el código nunca lee teclas concretas.
* Usar el renderer **GL Compatibility**, el único soportado en la exportación Web.
* Exportar en modo **Web (Single-Threaded)** para garantizar compatibilidad total en navegadores móviles (Safari en iOS y Chrome en Android) sin requerir configuraciones especiales de cabeceras `SharedArrayBuffer`.
