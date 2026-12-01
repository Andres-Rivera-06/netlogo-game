# ⚔️ Kael: La Llama del Alba

Videojuego de aventura y acción hecho en **NetLogo** para la Unidad III de la Tecnología en Desarrollo de Software (UTP).

## Historia

El reino de **Aldoria** vivía en paz gracias a la **Llama del Alba**, el fuego sagrado que hace salir el sol cada mañana. Una noche, **Morvath, el Hechicero de Ceniza**, robó la llama y se encerró en su castillo, más allá del **Bosque de los Lobos**. Sin la llama, los días se oscurecen y las criaturas de la sombra salen de sus guaridas.

**Kael**, el hijo del herrero de la aldea de **Roble**, ve cómo los duendes de Morvath incendian su pueblo. Primero tiene que salvar la aldea: echar a los duendes y resistir en la muralla el ataque del ejército de Morvath. Después sale tras el hechicero. Para entrar al castillo necesita las **runas del sello antiguo**, repartidas por el reino: en los glaciares del norte, en las catacumbas bajo la montaña y en el bosque de los lobos.

**Personajes**

|Personaje|Descripción|
|-|-|
|⚔️ **Kael**|El protagonista. Un joven herrero que aprende a pelear con la espada de su padre.|
|👺 **Duendes**|Los soldados de Morvath. Incendian la aldea y atacan si te ven cerca.|
|👹 **Invasores, orcos y arietes**|El ejército de Morvath. Salen del bosque para derribar la muralla; los orcos aguantan más y los arietes la golpean muy fuerte.|
|🏰 **Torres de ballesta**|Kael las construye en los torreones de la muralla y disparan solas a los invasores.|
|🐺 **Lobos de sombra**|Persiguen a Kael por el bosque y salen sin parar de sus guaridas.|
|🪨 **Runas del sello**|Piedras antiguas que, juntas, abren el camino al castillo.|
|💎 **Cristales de escudo**|Protegen a Morvath con una barrera mágica.|
|🧙 **Morvath**|El jefe final: el Hechicero de Ceniza, que lanza bolas de fuego con su báculo.|

**Objetivo:** atravesar las 6 regiones del reino, reunir las runas, derrotar a Morvath y recuperar la Llama del Alba.

## Cómo jugar

1. Abrir `kael.nlogo` en NetLogo (versión 6.x o superior).
2. Presionar **Nuevo juego** y leer la historia.
3. Presionar **Jugar** (botón continuo: hace que el mundo se mueva).
4. Hacer clic sobre el mundo y moverse con las teclas **W A S D**. Atacar con la tecla **J** (onda de espada). En el nivel 2 se juega con el **mouse**.

|Control|Acción|
|-|-|
|`W` / botón **Arriba**|Mover hacia arriba|
|`A` / botón **Izq.**|Mover a la izquierda|
|`S` / botón **Abajo**|Mover hacia abajo|
|`D` / botón **Der.**|Mover a la derecha|
|**Clic en el campo** (nivel 2)|Kael dispara una flecha a ese punto|
|**Clic en un torreón** (nivel 2)|Construye una torre de ballesta (30 de oro) o, si ya hay una, la mejora (40 de oro)|
|`J` / botón **Atacar**|Onda de espada: Kael gira y golpea todo lo que tiene alrededor (las 8 casillas vecinas)|
|**Nuevo juego**|Reinicia el juego desde el nivel elegido en `nivel-inicial`|
|**Jugar**|Pone a correr el mundo (enemigos, oleadas, antorcha, etc.)|
|`nivel-inicial`|Deslizador para empezar en cualquier nivel (1 a 6)|

**Reglas**

* Cada nivel tiene un objetivo (derrotar duendes, defender la muralla, reunir runas o romper cristales). Al cumplirlo, el **portal de salida** se abre y empieza a brillar en amarillo.
* El ataque es una **onda de espada** que golpea en todas las direcciones a la vez, no hace falta apuntar. Después de cada onda hay un instante de recarga.
* Kael tiene **5 vidas** para todo el juego. Al perder una vida vuelve al inicio del nivel y queda invulnerable un instante (parpadea).
* Puntaje: +20 por duende, +10 por invasor, +15 por lobo, +10 por runa, +100 por cristal, +150 por el golpe final a Morvath, bonificación al terminar cada nivel y bonificación final por vidas restantes.
* **Cómo se gana:** superar los 5 primeros niveles (incluida la defensa de la muralla) y, en el nivel 6, romper los 4 cristales de escudo y darle un golpe a Morvath.
* **Cómo se pierde:** quedarse sin vidas. Se pierde una vida al tocar a un duende o a un lobo, pisar el fuego, caer en una grieta, pisar una trampa de pinchos, dejar que los invasores derriben la muralla de la aldea, quedarse sin antorcha en las catacumbas, recibir una bola de fuego o tocar a Morvath.

## Niveles

### Nivel 1 — Aldea de Roble en llamas

Los duendes de Morvath queman la aldea de Kael. Es el nivel donde se aprende a pelear: **el objetivo no es recoger nada, sino derrotar a los 6 duendes con la onda de espada**. Los duendes caminan despacio entre las casas y de vez en cuando se acercan a Kael; basta con ponerse junto a uno y presionar `J`. Las casillas en llamas quitan una vida. Al vencerlos se abre el camino del norte.

!\[Nivel 1](img/nivel1.png)

### Nivel 2 — La Muralla de Roble

Los duendes eran solo la avanzada: el ejército de Morvath sale del bosque y viene a derribar la muralla de la aldea. **El juego cambia por completo: es una defensa de la muralla y se juega con el mouse.** Los enemigos van llegando en oleadas, caminan hasta la muralla y la golpean. Kael está arriba, en el adarve:

* **Clic en el campo:** Kael se asoma a esa altura y dispara una flecha a ese punto (hay que calcular dónde va a estar el enemigo).
* **Clic en un torreón dorado:** construye una **torre de ballesta** (30 de oro), que dispara sola al enemigo más cercano a la muralla.
* **Clic en una torre:** la **mejora** (40 de oro) para que dispare más lejos y más rápido.

Cada enemigo derrotado da oro (invasor 3, orco 6, ariete 12) y cada oleada superada da 25 más. Se empieza con **120 de oro**, suficiente para 4 torres. Hay que resistir **4 oleadas**: aparecen **orcos** que aguantan más golpes y, al final, **arietes** que golpean la muralla con mucha fuerza. La muralla aguanta 40 golpes y se va agrietando; si cae, se pierde una vida y la defensa empieza de nuevo.

!\[Nivel 2](img/nivel2.png)

### Nivel 3 — Picos de Hrim

Con la aldea a salvo, Kael sale a buscar a Morvath y el camino cruza los glaciares. **Cambia todo:** ya no hay enemigos, el reto es un rompecabezas. **El hielo es resbaloso:** al moverte sigues deslizándote hasta chocar con una roca o pisar nieve blanca, así que cada movimiento se piensa. Las **grietas azul oscuro** quitan una vida. Hay que reunir **5 runas de hielo**.

!\[Nivel 3](img/nivel3.png)

### Nivel 4 — Catacumbas de Umbra

El único paso bajo la montaña son las catacumbas de los reyes antiguos. **Nueva regla: oscuridad y tiempo límite.** Es un laberinto donde solo se ve lo que ilumina la antorcha, que dura **60 segundos** y alumbra menos a medida que se gasta. Cada una de las **9 runas** aviva el fuego (+5 segundos). En los pasillos hay **trampas de pinchos** que solo se ven cuando ya estás cerca.

!\[Nivel 4](img/nivel4.png)

### Nivel 5 — Bosque de los Lobos

Al salir de las catacumbas, Kael entra al bosque donde Morvath cría a sus lobos de sombra; al otro lado está el castillo. **Vuelven los enemigos, pero más peligrosos:** los lobos son más rápidos que los duendes, **persiguen a Kael** cuando lo ven y **salen sin parar de sus guaridas** (cuevas). Se pueden vencer con la espada, pero siempre vendrán más, así que la clave es reunir rápido las **8 runas**.

!\[Nivel 5](img/nivel5.png)

### Nivel 6 — Castillo de Morvath

El jefe final. Morvath se mueve de lado a lado y **lanza bolas de fuego** (que se pueden cortar con la espada). **El objetivo cambia dos veces:** primero hay que **destruir los 4 cristales de escudo** de las esquinas. Con cada cristal Morvath se enfurece (cambia de color), se mueve más rápido y su ataque evoluciona: dispara hacia abajo, luego en abanico, después **apunta directo a Kael** y al final lanza ráfagas triples. Cuando cae el escudo, hay que acercarse y **darle un golpe** con la onda de espada para derrotarlo. La onda llega un poco más lejos contra Morvath por su tamaño.

!\[Nivel 6](img/nivel6.png)

## Creadores

|Nombre|Código|Correo UTP|Usuario GitHub|
|-|-|-|-|
|Andrés Rivera|1089933857|felipe.rivera@utp.edu.co|Andres-Rivera-06|
|Daniel Valencia Hernandez|1088357096|d.valencia2@utp.edu.co|DValenciaHernandez|



