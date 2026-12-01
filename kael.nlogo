;; =====================================================================
;;  KAEL: LA LLAMA DEL ALBA
;;  Videojuego en NetLogo - Unidad III, Tecnología en Desarrollo de Software (UTP)
;;
;;  Kael, un joven herrero convertido en guerrero, defiende su aldea y
;;  cruza glaciares, catacumbas y bosques para derrotar a Morvath,
;;  el Hechicero de Ceniza, y recuperar la Llama del Alba.
;; =====================================================================

globals [
  nivel            ;; nivel actual
  nombre-nivel     ;; nombre que se muestra en el monitor
  vidas            ;; vidas restantes
  puntaje          ;; puntos acumulados
  recogidas        ;; avance del objetivo del nivel (duendes, runas o cristales)
  total-objetivo   ;; cuánto hay que completar en el nivel actual
  estado           ;; "jugando" o "fin"
  inicio           ;; casilla donde aparece Kael
  enfriamiento     ;; ticks que faltan para poder volver a atacar
  salida-abierta?  ;; el portal de salida ya está activo
  oro              ;; oro para construir y mejorar torres (nivel 2)
  muralla          ;; resistencia de la muralla (nivel 2)
  clic-previo?     ;; el botón del mouse ya estaba presionado (nivel 2)
  oleada           ;; oleada de invasores actual (nivel 2)
  por-salir        ;; invasores que faltan por salir en la oleada (nivel 2)
  descanso         ;; ticks de pausa antes de la siguiente oleada (nivel 2)
  tiempo           ;; segundos de antorcha (nivel 4)
  radio-vision     ;; qué tan lejos ilumina la antorcha (nivel 4)
  guaridas         ;; guaridas de lobos (nivel 5)
  vida-jefe        ;; golpes que le faltan a Morvath (nivel 6)
]

;; El orden de las razas define qué se dibuja encima: Kael y su onda van de últimos.
breed [decoraciones decoracion]   ;; casas, rocas, muros, árboles, fuego, pinchos
breed [salidas salida]            ;; portal de salida del nivel
breed [torres torre]              ;; torres de ballesta sobre la muralla (nivel 2)
breed [cristales cristal]         ;; cristales que protegen a Morvath (nivel 6)
breed [tesoros tesoro]            ;; runas del sello antiguo (coleccionables)
breed [enemigos enemigo]          ;; duendes, invasores, lobos, bolas de fuego
breed [jefes jefe]                ;; Morvath
breed [flechas flecha]            ;; flechas de Kael y de las torres (nivel 2)
breed [guerreros guerrero]        ;; el protagonista
breed [efectos efecto]            ;; onda de espada

patches-own [ tipo color-base ]
guerreros-own [ deslizando? inmune ]
enemigos-own [ clase salud ]
torres-own [ rango recarga ]
flechas-own [ de-kael? objetivo destino-x destino-y ]
jefes-own [ direccion ]
efectos-own [ vida ]

;; ---------------------------------------------------------------------
;;  INICIO DEL JUEGO
;; ---------------------------------------------------------------------

to setup
  clear-all
  set vidas 5
  set puntaje 0
  set estado "jugando"
  set radio-vision 4
  reset-ticks
  output-print "=== KAEL: LA LLAMA DEL ALBA ==="
  user-message texto-historia
  cargar-nivel nivel-inicial
end

to go
  if estado != "jugando" [ stop ]
  if nivel = 2 [ revisar-clic ]
  every 0.08 [
    tick
    if enfriamiento > 0 [ set enfriamiento enfriamiento - 1 ]
    if nivel = 1 [ mover-duendes animar-fuego ]
    if nivel = 2 [ manejar-oleadas mover-invasores disparar-torres mover-flechas ]
    if nivel = 3 [ deslizar ]
    if nivel = 4 [ correr-tiempo actualizar-oscuridad ]
    if nivel = 5 [ mover-lobos criar-lobos ]
    if nivel = 6 [ mover-jefe mover-bolas ]
    animar-efectos
    parpadear-guerrero
    animar-salida
    revisar-casilla
  ]
end

;; ---------------------------------------------------------------------
;;  CARGA DE NIVELES
;; ---------------------------------------------------------------------

to cargar-nivel [n]
  set nivel n
  clear-turtles
  clear-patches
  set recogidas 0
  set enfriamiento 0
  set salida-abierta? false
  set guaridas no-patches
  set nombre-nivel item (n - 1) [
    "1. Aldea de Roble en llamas"
    "2. La Muralla de Roble"
    "3. Picos de Hrim"
    "4. Catacumbas de Umbra"
    "5. Bosque de los Lobos"
    "6. Castillo de Morvath"
  ]
  dibujar-mapa (mapa n)
  set total-objetivo count enemigos with [clase = "duende"]
  if n = 2 [ preparar-defensa ]
  if n >= 3 [ set total-objetivo count tesoros ]
  if n = 6 [ set total-objetivo count cristales  set vida-jefe 1 ]
  create-guerreros 1 [
    set shape "guerrero"
    set color 106
    set size 1
    set heading 90
    set deslizando? false
    set inmune 0
    move-to inicio
  ]
  if n = 4 [ set tiempo 60 actualizar-oscuridad ]
  output-print ""
  output-print (word ">> " nombre-nivel)
  display
  user-message (texto-nivel n)
end

to dibujar-mapa [filas]
  let y max-pycor
  foreach filas [ fila ->
    let x 0
    repeat length fila [
      ask patch x y [ preparar-casilla (item x fila) ]
      set x x + 1
    ]
    set y y - 1
  ]
end

;; Colores y formas de cada nivel (posición 1 = nivel 1, ...)
to-report tema [lista]
  report item (nivel - 1) lista
end

to preparar-casilla [c]   ;; contexto de parcela
  set tipo "suelo"
  set color-base tema [56 54 88 2 52 112]
  if c = "#" or c = "h" [
    set tipo "pared"
    set color-base tema [55 53 87 1 51 1]
    sprout-decoraciones 1 [
      set shape tema ["empalizada" "pino" "roca" "muro" "pino" "bloque"]
      set color tema [35 53 6 6 53 5]
      if c = "h" [ set shape "casa" set color one-of [15 25 35 125] ]
      set size 1
    ]
  ]
  if c = "S" [
    set inicio self
    if nivel = 3 [ set tipo "nieve" set color-base 9.9 ]
  ]
  if c = "X" [
    set tipo "salida"
    sprout-salidas 1 [ set shape "portal" set color 4 set size 1 ]
  ]
  if c = "o" [
    set tipo "peligro"
    set color-base tema [14 0 102 2 0 0]
    if nivel = 1 [ sprout-decoraciones 1 [ set shape "fuego" set color 25 set size 1 ] ]
    if nivel = 4 [ sprout-decoraciones 1 [ set shape "pinchos" set color 7 set size 0.9 ] ]
  ]
  if c = "G" [
    sprout-enemigos 1 [ set clase "duende" set shape "duende" set color 65 set size 0.9 set salud 1 ]
  ]

  if c = "M" [
    set tipo "muralla"
    set color-base 4
    sprout-decoraciones 1 [ set shape "muro" set color 7 set size 1 ]
  ]
  if c = "B" [
    ;; torreón vacío: con un clic se construye una torre
    set tipo "torreon"
    set color-base 4
    sprout-decoraciones 1 [ set shape "muro" set color 7 set size 1 ]
    sprout-decoraciones 1 [ set shape "base" set color 45 set size 0.8 ]
  ]

  if c = ":" [ set tipo "nieve" set color-base 9.9 ]
  if c = "*" [
    sprout-tesoros 1 [
      set shape "runa"
      set color tema [45 45 85 45 65 45]
      set size 0.8
    ]
  ]

  if c = "W" [
    sprout-enemigos 1 [ set clase "lobo" set shape "lobo" set color 4 set size 0.95 set salud 1 ]
  ]
  if c = "L" [
    set tipo "pared"
    set guaridas (patch-set guaridas self)
    sprout-decoraciones 1 [ set shape "cueva" set color 5 set size 1 ]
  ]

  if c = "C" [
    sprout-cristales 1 [ set shape "cristal" set color 85 set size 0.9 ]
  ]
  if c = "J" [
    sprout-jefes 1 [ set shape "hechicero" set color 115 set size 3 set direccion 1 ]
  ]

  set pcolor color-base
end

;; ---------------------------------------------------------------------
;;  CONTROLES
;; ---------------------------------------------------------------------

to mover [h]
  if estado != "jugando" [ stop ]
  if nivel = 2 [ stop ]
  let g one-of guerreros
  if g = nobody [ stop ]

  if nivel = 3 [
    ;; sobre el hielo: elige dirección y se desliza en GO
    ask g [ if not deslizando? [ mirar h set deslizando? true ] ]
    stop
  ]

  ask g [
    mirar h
    let destino patch-ahead 1
    if destino != nobody and [tipo] of destino != "pared" [ move-to destino ]
  ]
  revisar-casilla
end

to mirar [h]   ;; contexto de guerrero
  set heading h
  if h = 90 [ set shape "guerrero" ]
  if h = 270 [ set shape "guerrero-izq" ]
end

;; Onda de espada: Kael gira con la espada y golpea todo lo que tiene alrededor
;; (las 8 casillas vecinas), en cualquier dirección.
to atacar
  if estado != "jugando" [ stop ]
  if enfriamiento > 0 [ stop ]
  let g one-of guerreros
  if g = nobody [ stop ]
  if nivel = 2 [ output-print "En la muralla se pelea con el mouse: haz clic en el campo para disparar." stop ]
  set enfriamiento 5
  ask g [
    hatch-efectos 1 [ set shape "onda" set color white set size 1 set vida 4 set hidden? false ]
  ]
  let alcance 1.6

  ;; la onda quita 2 de salud a todo enemigo que alcance
  ask enemigos with [distance g <= alcance] [ herir 2 ]
  if nivel = 1 and recogidas >= total-objetivo [ abrir-salida ]

  ;; cristales de Morvath
  let c one-of cristales with [distance g <= alcance]
  if c != nobody [ romper-cristal c stop ]

  ;; Morvath, cuando ya no tiene escudo
  if nivel = 6 and recogidas >= total-objetivo and any? jefes with [distance g < 2.4] [ golpear-jefe ]

end

to herir [dano]   ;; contexto de enemigo
  set salud salud - dano
  if salud > 0 [ stop ]
  if clase = "duende" [ set recogidas recogidas + 1 set puntaje puntaje + 20 ]
  if member? clase ["invasor" "orco" "ariete"] [
    set oro oro + item (position clase ["invasor" "orco" "ariete"]) [3 6 12]
    set puntaje puntaje + 10
  ]
  if clase = "lobo" [ set puntaje puntaje + 15 ]
  if clase = "bola" [ set puntaje puntaje + 2 ]
  die
end

to-report texto-objetivo   ;; lo que muestra el monitor "Objetivo"
  if nivel = 1 [ report (word "Duendes " recogidas " / " total-objetivo) ]
  if nivel = 2 [ report (word "Oleada " oleada "/4  Muralla " muralla "  Oro " oro) ]

  if nivel = 6 [
    report ifelse-value (recogidas < total-objetivo)
      [ (word "Cristales " recogidas " / " total-objetivo) ]
      [ "Morvath: ¡dale el golpe final!" ]
  ]

  report (word "Runas " recogidas " / " total-objetivo)
end

;; ---------------------------------------------------------------------
;;  REGLAS GENERALES
;; ---------------------------------------------------------------------

to revisar-casilla
  if estado != "jugando" [ stop ]
  let g one-of guerreros
  if g = nobody [ stop ]
  let p [patch-here] of g

  ;; recoger runas
  let t one-of tesoros-on p
  if t != nobody [
    ask t [ die ]
    set recogidas recogidas + 1
    set puntaje puntaje + 10
    if nivel = 4 [ set tiempo tiempo + 5 ]
    if recogidas >= total-objetivo [ abrir-salida ]
  ]

  ;; peligros del terreno
  if [tipo] of p = "peligro" [ morir mensaje-peligro stop ]

  ;; enemigos
  let atacante one-of enemigos with [distance g < 0.7]
  if atacante != nobody [ morir mensaje-enemigo ([clase] of atacante) stop ]
  if any? jefes with [distance g < 1.4] [ morir "¡Morvath te atrapó con su magia!" stop ]

  ;; salida
  if [tipo] of p = "salida" and salida-abierta? [ completar-nivel ]
end

to-report mensaje-peligro
  if nivel = 3 [ report "¡Caíste en una grieta del glaciar!" ]
  if nivel = 4 [ report "¡Pisaste una trampa de pinchos!" ]
  report "¡Te quemaste con el fuego de la aldea!"
end

to-report mensaje-enemigo [quien]
  if quien = "lobo" [ report "¡Un lobo te mordió!" ]
  if quien = "bola" [ report "¡Te quemó una bola de fuego!" ]
  report "¡Un duende te apuñaló!"
end

to morir [motivo]
  let g one-of guerreros
  if [inmune] of g > 0 [ stop ]
  set vidas vidas - 1
  output-print (word motivo " Vidas: " vidas)
  ifelse vidas <= 0 [
    set estado "fin"
    ask g [ set color 2 ]
    display
    user-message (word "GAME OVER\n\nKael cayó en el camino... y la Llama del Alba sigue en manos de Morvath.\n\nPuntaje: " puntaje "\n\nPresiona NUEVO JUEGO para intentarlo otra vez.")
  ] [
    ask g [ move-to inicio set deslizando? false set inmune 15 ]
    if nivel = 4 [ set tiempo max (list tiempo 30) ]
  ]
end

to parpadear-guerrero
  ask guerreros [
    ifelse inmune > 0
      [ set inmune inmune - 1 set hidden? (inmune mod 2 = 1) ]
      [ set hidden? false ]
  ]
end

to abrir-salida
  if salida-abierta? [ stop ]
  set salida-abierta? true
  ask salidas [ set color yellow ]
  if nivel = 1 [ output-print "¡Derrotaste a todos los duendes! El camino a la muralla está libre." stop ]
  if nivel = 2 [ output-print "¡La aldea resistió! El portal hacia el norte se abrió." stop ]
  output-print "¡Reuniste todas las runas! El portal se abrió."
end

to animar-salida
  if salida-abierta? [
    ask salidas [ set color ifelse-value (ticks mod 6 < 3) [yellow] [white] ]
  ]
end

to animar-efectos
  ask efectos [
    set vida vida - 1
    set size size + 0.5
    if vida <= 0 [ die ]
  ]
end

to completar-nivel
  set puntaje puntaje + 50 * nivel
  if nivel = 4 [ set puntaje puntaje + round tiempo ]
  output-print (word "¡Nivel " nivel " superado! Puntaje: " puntaje)
  cargar-nivel (nivel + 1)
end
;; ---------------------------------------------------------------------
;;  NIVEL 1: DUENDES EN LA ALDEA (aprender a usar la espada)
;; ---------------------------------------------------------------------

to mover-duendes
  if ticks mod 10 != 0 [ stop ]
  let g one-of guerreros
  ask enemigos with [clase = "duende"] [
    let libres neighbors4 with [tipo = "suelo" and not any? enemigos-here]
    if any? libres [
      ifelse g != nobody and distance g < 4 and random 10 < 3
        [ move-to min-one-of libres [distance g] ]
        [ move-to one-of libres ]
    ]
  ]
end

to animar-fuego
  if ticks mod 3 != 0 [ stop ]
  ask patches with [tipo = "peligro"] [ set pcolor one-of [13 14 15 24] ]
  ask decoraciones with [shape = "fuego"] [ set color one-of [25 26 27 45] ]
end

;; ---------------------------------------------------------------------
;;  NIVEL 2: LA MURALLA DE ROBLE (defensa de la muralla con el mouse)
;;  Los invasores salen del bosque y caminan hasta la muralla para golpearla.
;;  Clic en el campo: Kael dispara una flecha a ese punto.
;;  Clic en un torreón: construye una torre de ballesta, o la mejora.
;; ---------------------------------------------------------------------

to preparar-defensa
  set oro 120
  set muralla 40
  set oleada 0
  set por-salir 0
  set descanso 100
  set total-objetivo 4
  set clic-previo? false
end

;; Detecta cada clic una sola vez (cuando el botón pasa de suelto a presionado).
to revisar-clic
  ifelse mouse-down? [
    if not clic-previo? [
      set clic-previo? true
      clic mouse-xcor mouse-ycor
    ]
  ] [ set clic-previo? false ]
end

to clic [x y]
  let p patch x y
  if p = nobody [ stop ]
  if [tipo] of p = "torreon" [ construir-o-mejorar p stop ]
  if [pxcor] of p >= 3 and [tipo] of p != "pared" [ disparar-kael x y ]
end

to construir-o-mejorar [p]
  let t one-of torres-on p
  ifelse t = nobody [
    if oro < 30 [ output-print (word "Una torre cuesta 30 de oro (tienes " oro ")." ) stop ]
    set oro oro - 30
    ask p [ sprout-torres 1 [ set shape "torre" set color 15 set size 1 set rango 6 set recarga 0 ] ]
    output-print (word "¡Torre de ballesta construida! Oro: " oro)
  ] [
    if [rango] of t > 6 [ output-print "Esa torre ya está mejorada al máximo." stop ]
    if oro < 40 [ output-print (word "Mejorar una torre cuesta 40 de oro (tienes " oro ")." ) stop ]
    set oro oro - 40
    ask t [ set rango 8 set color 45 set size 1.1 ]
    output-print (word "¡Torre mejorada: dispara más lejos y más rápido! Oro: " oro)
  ]
end

;; Kael se asoma por la muralla a la altura del clic y dispara.
to disparar-kael [x y]
  if enfriamiento > 0 [ stop ]
  set enfriamiento 6
  let g one-of guerreros
  if g = nobody [ stop ]
  ask g [
    move-to patch 1 (max (list 1 (min (list (max-pycor - 1) round y))))
    hatch-flechas 1 [
      set shape "flecha" set color 9.9 set size 0.7
      set de-kael? true set objetivo nobody set destino-x x set destino-y y
      facexy x y
    ]
  ]
end

to manejar-oleadas
  if estado != "jugando" [ stop ]
  ;; pausa antes de cada oleada
  if descanso > 0 [
    set descanso descanso - 1
    if descanso = 0 [
      set oleada oleada + 1
      set por-salir item (oleada - 1) [8 12 16 22]
      ifelse oleada = 4
        [ output-print "¡¡GRAN OLEADA FINAL!! Llegan los arietes. ¡Que no tumben la muralla!" ]
        [ output-print (word "¡Oleada " oleada " de 4! Vienen " por-salir " invasores.") ]
    ]
    stop
  ]
  ;; los invasores van llegando desde el bosque, en filas al azar
  if por-salir > 0 [
    if ticks mod (item (oleada - 1) [30 22 16 11]) = 0 [
      ask one-of patches with [pxcor = max-pxcor - 1 and pycor > 0 and pycor < max-pycor] [
        sprout-enemigos 1 [
          set heading 270
          let dado random 100
          ifelse dado < item (oleada - 1) [0 0 10 15] [
            set clase "ariete" set shape "ariete" set color 35 set size 1.2 set salud 14
          ] [
            ifelse dado < item (oleada - 1) [0 25 45 55]
              [ set clase "orco" set shape "orco" set color 25 set size 1 set salud 5 ]
              [ set clase "invasor" set shape "duende" set color 15 set size 0.85 set salud 2 ]
          ]
        ]
      ]
      set por-salir por-salir - 1
    ]
    stop
  ]
  ;; la oleada termina cuando ya no queda ningún invasor
  if not any? enemigos with [member? clase ["invasor" "orco" "ariete"]] [
    set recogidas oleada
    set oro oro + 25
    ifelse oleada >= 4 [
      defensa-ganada
    ] [
      set descanso 90
      output-print (word "¡Oleada " oleada " superada! +25 de oro. Aprovecha para construir torres...")
    ]
  ]
end

to mover-invasores
  ask enemigos with [member? clase ["invasor" "orco" "ariete"]] [
    ifelse pxcor > 3 [
      if ticks mod (item (position clase ["invasor" "orco" "ariete"]) [8 12 18]) = 0 [ fd 1 ]
    ] [
      ;; llegó a la muralla: la golpea
      if ticks mod 12 = 0 [
        set muralla muralla - item (position clase ["invasor" "orco" "ariete"]) [1 2 5]
        ask patches with [tipo = "muralla" or tipo = "torreon"] [
          ask decoraciones-here with [shape = "muro"] [
            set color ifelse-value (muralla > 26) [7] [ifelse-value (muralla > 13) [5] [3]]
          ]
        ]
      ]
    ]
  ]
  if muralla <= 0 [ muralla-tomada ]
end

to muralla-tomada
  set vidas vidas - 1
  output-print (word "¡Derribaron la muralla! Vidas: " vidas)
  ifelse vidas <= 0 [
    set estado "fin"
    display
    user-message (word "GAME OVER\n\nLos invasores derribaron la muralla de Roble.\n\nPuntaje: " puntaje "\n\nPresiona NUEVO JUEGO para intentarlo otra vez.")
  ] [
    user-message "¡Los invasores derribaron la muralla!\n\nPierdes una vida y la defensa empieza de nuevo."
    cargar-nivel 2
  ]
end

to defensa-ganada
  display
  user-message (word "¡La muralla resistió!\n\n"
    "El ejército de Morvath huye hacia el bosque. La aldea de Roble está a salvo.\n"
    "Ahora Kael puede salir a buscar al hechicero...")
  completar-nivel
end

to disparar-torres
  ask torres [
    set recarga recarga - 1
    if recarga <= 0 [
      let blanco min-one-of (enemigos with [member? clase ["invasor" "orco" "ariete"] and distance myself <= [rango] of myself]) [pxcor]
      if blanco != nobody [
        hatch-flechas 1 [ set shape "flecha" set color 36 set size 0.6 set de-kael? false set objetivo blanco face blanco ]
        set recarga ifelse-value (rango > 6) [8] [15]
      ]
    ]
  ]
end

to mover-flechas
  ask flechas [
    ifelse de-kael? [
      ;; flecha de Kael: vuela hasta el punto del clic y hiere lo que haya ahí
      ifelse distancexy destino-x destino-y < 1.2 [
        ask enemigos with [member? clase ["invasor" "orco" "ariete"] and distancexy [destino-x] of myself [destino-y] of myself < 0.8] [ herir 1 ]
        die
      ] [ fd 1.2 ]
    ] [
      ;; flecha de torre: persigue a su blanco
      ifelse objetivo = nobody [ die ] [
        face objetivo
        ifelse distance objetivo < 0.8 [
          ask objetivo [ herir 1 ]
          die
        ] [ fd 1 ]
      ]
    ]
  ]
end

;; ---------------------------------------------------------------------
;;  NIVEL 3: HIELO RESBALOSO
;; ---------------------------------------------------------------------

to deslizar
  ask guerreros with [deslizando?] [
    let destino patch-ahead 1
    ifelse destino = nobody or [tipo] of destino = "pared" [
      set deslizando? false
    ] [
      move-to destino
      if member? ([tipo] of destino) ["nieve" "salida" "peligro"] [ set deslizando? false ]
    ]
  ]
end

;; ---------------------------------------------------------------------
;;  NIVEL 4: OSCURIDAD Y ANTORCHA
;; ---------------------------------------------------------------------

to correr-tiempo
  set tiempo tiempo - 0.08
  if tiempo <= 0 [
    morir "¡Tu antorcha se apagó en la oscuridad!"
    if estado = "jugando" [ set tiempo 30 ]
  ]
end

to actualizar-oscuridad
  let g one-of guerreros
  if g = nobody [ stop ]
  ;; la luz de la antorcha se achica a medida que se gasta
  set radio-vision max (list 1.5 (min (list 4.5 (1.5 + tiempo / 20))))
  ask patches [
    let d distance g
    set pcolor ifelse-value (d <= radio-vision) [color-base]
      [ ifelse-value (d <= radio-vision + 1.5) [max (list 0 (color-base - 2))] [black] ]
  ]
  ask (turtle-set decoraciones tesoros salidas) [ set hidden? (distance g > radio-vision + 1) ]
end

;; ---------------------------------------------------------------------
;;  NIVEL 5: LOBOS QUE PERSIGUEN Y SALEN DE SUS GUARIDAS
;; ---------------------------------------------------------------------

to mover-lobos
  if ticks mod 4 != 0 [ stop ]
  let g one-of guerreros
  ask enemigos with [clase = "lobo"] [
    let libres neighbors4 with [tipo = "suelo" and not any? enemigos-here]
    if any? libres [
      ifelse g != nobody and distance g < 7 and random 10 < 8
        [ move-to min-one-of libres [distance g] ]
        [ move-to one-of libres ]
    ]
  ]
end

to criar-lobos
  if ticks mod 90 != 0 [ stop ]
  if count enemigos with [clase = "lobo"] >= 6 or not any? guaridas [ stop ]
  let g one-of guerreros
  ask one-of guaridas [
    let libre one-of neighbors4 with [tipo = "suelo" and not any? turtles-here and distance g > 3]
    if libre != nobody [
      ask libre [
        sprout-enemigos 1 [ set clase "lobo" set shape "lobo" set color 4 set size 0.95 set salud 1 ]
      ]
      output-print "¡Un lobo salió de su guarida!"
    ]
  ]
end

;; ---------------------------------------------------------------------
;;  NIVEL 6: MORVATH, EL HECHICERO DE CENIZA
;; ---------------------------------------------------------------------

to mover-jefe
  let ritmo ifelse-value (recogidas >= 4) [1] [max (list 1 (4 - recogidas))]
  if ticks mod ritmo = 0 [
    ask jefes [
      let destino patch-at direccion 0
      if destino = nobody or [pxcor] of destino < 2 or [pxcor] of destino > max-pxcor - 2 [
        set direccion direccion * -1
        set destino patch-at direccion 0
      ]
      move-to destino
    ]
  ]
  let cadencia ifelse-value (recogidas >= 4) [7] [max (list 6 (16 - 3 * recogidas))]
  if ticks mod cadencia = 0 [ disparar ]
end

to disparar
  let g one-of guerreros
  if g = nobody [ stop ]
  ask jefes [
    let angulos [180]
    if recogidas = 1 [ set angulos [155 180 205] ]
    if recogidas >= 2 and distance g > 0 [
      let a towards g
      set angulos ifelse-value (recogidas = 2) [ (list a) ] [ (list (a - 25) a (a + 25)) ]
    ]
    foreach angulos [ ang ->
      hatch-enemigos 1 [
        set clase "bola"
        set shape "bola-fuego"
        set color 25
        set size 0.6
        set salud 1
        set heading ang
        fd 1.2
      ]
    ]
  ]
end

to mover-bolas
  ask enemigos with [clase = "bola"] [
    let adelante patch-ahead 0.4
    ifelse adelante = nobody or [tipo] of adelante = "pared" [ die ] [ fd 0.4 ]
  ]
end

to romper-cristal [c]
  ask c [ die ]
  set recogidas recogidas + 1
  set puntaje puntaje + 100
  ask enemigos with [clase = "bola"] [ die ]
  ask jefes [ set color item recogidas [115 125 13 15 45] ]
  output-print (word "¡Cristal destruido! (" recogidas " de 4) Morvath se enfurece...")
  if recogidas >= 4 [
    display
    user-message (word "¡El escudo de Morvath se rompió!\n\n"
      "Ahora es vulnerable: acércate y dale un golpe con la onda de tu espada (tecla J).\n"
      "Cuidado: está furioso y te lanza ráfagas de fuego.")
  ]
end

to golpear-jefe
  set vida-jefe vida-jefe - 1
  set puntaje puntaje + 150
  ask enemigos with [clase = "bola"] [ die ]
  ask jefes [ set color white ]
  display
  wait 0.15
  ask jefes [ set color 45 ]
  output-print (word "¡Golpe a Morvath! Le quedan " vida-jefe " golpes.")
  ifelse vida-jefe <= 0 [
    victoria
  ] [
    ;; el golpe lanza a Kael de vuelta a la entrada
    ask guerreros [ move-to inicio set inmune 15 ]
    ask jefes [ set direccion direccion * -1 ]
  ]
end

to victoria
  set estado "fin"
  set puntaje puntaje + 300 + 100 * vidas
  repeat 12 [
    ask jefes [ set size size * 0.8 set color one-of [45 15 9.9] ]
    display
    wait 0.06
  ]
  ask jefes [ die ]
  ask enemigos [ die ]
  ask patches with [tipo != "pared"] [ set pcolor 45 ]
  display
  output-print (word "* ¡VICTORIA! Puntaje final: " puntaje " *")
  user-message (word "¡VICTORIA!\n\nMorvath se deshace en un remolino de ceniza y la Llama del Alba vuelve a brillar.\n"
    "El sol sale otra vez sobre Aldoria y las criaturas de la sombra regresan a sus cuevas.\n\n"
    "Kael vuelve a su aldea con la llama en las manos... ya no como herrero, sino como el Guerrero del Alba.\n\n"
    "Puntaje final: " puntaje "\n\n¡Gracias por jugar!")
end

;; ---------------------------------------------------------------------
;;  HISTORIA
;; ---------------------------------------------------------------------

to-report texto-historia
  report (word "KAEL: LA LLAMA DEL ALBA\n\n"
    "El reino de Aldoria vivía en paz gracias a la Llama del Alba, el fuego sagrado que hace salir el sol cada mañana. "
    "Una noche, Morvath, el Hechicero de Ceniza, robó la llama y se encerró en su castillo, más allá del Bosque de los Lobos.\n\n"
    "Sin la llama, los días se oscurecen y las criaturas de la sombra salen de sus guaridas.\n\n"
    "Kael, el hijo del herrero de la aldea de Roble, toma la espada y el escudo de su padre y sale a recuperarla. "
    "Para entrar al castillo necesitará las runas del sello antiguo, repartidas por todo el reino.\n\n"
    "Controles: W A S D para moverte y J para lanzar una onda con la espada. Presiona JUGAR para que el mundo se mueva.")
end

to-report texto-nivel [n]
  if n = 1 [ report (word "NIVEL 1 - Aldea de Roble en llamas\n\n"
    "Los duendes de Morvath están quemando la aldea de Kael. ¡Es hora de usar la espada!\n\n"
    "Acércate a un duende y presiona J: Kael gira con la espada y lanza una onda que golpea todo a su alrededor. "
    "Si un duende se mete en tu casilla, pierdes una vida. No pises el fuego.\n\n"
    "Derrota a los 6 duendes para abrir el camino a la muralla (arriba a la derecha).") ]
  if n = 2 [ report (word "NIVEL 2 - La Muralla de Roble\n\n"
    "Los duendes eran solo la avanzada: el ejército de Morvath sale del bosque y viene a derribar la muralla de la aldea.\n\n"
    "Kael sube a la muralla. Este nivel se juega con el MOUSE:\n"
    "  - Clic en el campo: Kael dispara una flecha a ese punto.\n"
    "  - Clic en un torreón dorado de la muralla: construye una torre de ballesta (30 de oro).\n"
    "  - Clic en una torre: la mejora para que dispare más lejos y más rápido (40 de oro).\n\n"
    "Cada invasor derrotado da oro. Los orcos aguantan más y los arietes golpean muy fuerte la muralla.\n\n"
    "Empiezas con 120 de oro: ¡construye torres desde el principio!\n\nResiste 4 oleadas sin que la muralla caiga (aguanta 40 golpes).") ]
  if n = 3 [ report (word "NIVEL 3 - Picos de Hrim\n\n"
    "La aldea está a salvo. Kael sale a buscar a Morvath, y el camino cruza los glaciares del norte, donde están las primeras runas.\n\n"
    "El hielo es resbaloso: cuando te mueves sigues deslizándote hasta chocar con una roca o pisar nieve blanca.\n"
    "Cuidado con las grietas azul oscuro: si caes en una, pierdes una vida.\n\n"
    "Reúne las 5 runas de hielo y llega al portal.") ]
  if n = 4 [ report (word "NIVEL 4 - Catacumbas de Umbra\n\n"
    "El único paso bajo la montaña son las catacumbas de los reyes antiguos. Allí no llega la luz.\n\n"
    "Tu antorcha dura 60 segundos y su luz se achica a medida que se gasta. "
    "Cada runa que recojas aviva el fuego: +5 segundos. Cuidado con las trampas de pinchos.\n\n"
    "Recoge las 9 runas y encuentra la salida del laberinto.") ]
  if n = 5 [ report (word "NIVEL 5 - Bosque de los Lobos\n\n"
    "Al salir de las catacumbas, Kael entra al bosque donde Morvath cría a sus lobos de sombra. "
    "Al otro lado está el castillo.\n\n"
    "Los lobos te persiguen si te ven y salen sin parar de sus guaridas: "
    "puedes vencerlos con la espada, pero siempre vendrán más. Muévete rápido.\n\n"
    "Recoge las 8 runas del bosque y llega al portal del castillo.") ]
  if n = 6 [ report (word "NIVEL 6 - Castillo de Morvath\n\n"
    "Con todas las runas, la puerta se abre. Ahí está Morvath, con la Llama del Alba en su báculo.\n\n"
    "Lo protege un escudo mágico que sale de 4 cristales en las esquinas: destrúyelos con la onda de tu espada (J). "
    "Con cada cristal se enfurece, se mueve más rápido y empieza a apuntarte con sus bolas de fuego "
    "(la onda también las destruye).\n\n"
    "Cuando caiga el escudo, acércate y dale un golpe. ¡Recupera la Llama del Alba!") ]
  report ""
end



;; ---------------------------------------------------------------------
;;  MAPAS (25 x 17). # pared  h casa  . suelo  * runa  S inicio  X salida
;;  o peligro  : nieve  M muralla  B torreón
;;  G duende  W lobo  L guarida  C cristal  J jefe
;; ---------------------------------------------------------------------

to-report mapa [n]
  if n = 1 [ report [
    "#########################"
    "#S...#.......G....#....X#"
    "#....#..o........##.....#"
    "#..........hh...........#"
    "#.hh...G...hh....o......#"
    "#.hh....................#"
    "#.......o.....hh.....hh.#"
    "#....hh.......hh..G..hh.#"
    "#....hh..G..............#"
    "#................hh.....#"
    "#.o....hh........hh..o..#"
    "#......hh...G...........#"
    "#...........o.....hh....#"
    "#..hh..G..........hh....#"
    "#..hh........hh.........#"
    "#............hh....o....#"
    "#########################"
  ] ]
  if n = 2 [ report [
    "#########################"
    "#.M.....................#"
    "#.B.....................#"
    "#.M.....................#"
    "#.M.....................#"
    "#.B.....................#"
    "#.M.....................#"
    "#.M.....................#"
    "#SB.....................#"
    "#.M.....................#"
    "#.M.....................#"
    "#.B.....................#"
    "#.M.....................#"
    "#.M.....................#"
    "#.B.....................#"
    "#.M.....................#"
    "#########################"
  ] ]
  if n = 3 [ report [
    "#########################"
    "#....#.......*.#:.o....X#"
    "#.....:.*.......:.*.....#"
    "#.........#............o#"
    "##.........*.o..#....#..#"
    "##.#....#.##............#"
    "#........#......#.......#"
    "#..#....#........#....#.#"
    "##........#....::o..#...#"
    "#...........#...........#"
    "#.#......##o............#"
    "#:.*.##......o.......#o##"
    "#:..:....#......:...#...#"
    "#.......#.#.........#...#"
    "#..........#............#"
    "#S..........o...........#"
    "#########################"
  ] ]
  if n = 4 [ report [
    "#########################"
    "#*......#*#......o.....*#"
    "#####.#.#.#.#######*#o###"
    "#.....#.....#.....#.....#"
    "#.#.#####.#.#.###.#.###X#"
    "#.#*#.....#.#.......#...#"
    "#.###.#.###.#.###.###.#.#"
    "#.....#...........#...#.#"
    "#.###.#.#.#.#######.###.#"
    "#...#.#.o.#.......#.#...#"
    "###.#.#####.###.#.#*#.#.#"
    "#.....#*#...#....o#.#...#"
    "#.###.#.#.###.#####.###.#"
    "#...#...#.#*#...#*......#"
    "#.#.#####.#.#.#.#######o#"
    "#S#.....o.#.............#"
    "#########################"
  ] ]
  if n = 5 [ report [
    "#########################"
    "#S...##.....*.....##...X#"
    "#.....#...........#.....#"
    "#..#..#...####..W..#..#.#"
    "#..#......#..#.........*#"
    "#..####...#.*#..###.....#"
    "#.....#...#.........##L##"
    "#*....#.......W.........#"
    "###...####..#####...##..#"
    "#L........*.#...........#"
    "#..##.......#...*..#....#"
    "#...#..W....#......#..W.#"
    "#...#####........###....#"
    "#.......#...##........#.#"
    "#.*.....#....#L..*....#.#"
    "#............#........#.#"
    "#########################"
  ] ]
  if n = 6 [ report [
    "#########################"
    "#C.....................C#"
    "#.......................#"
    "#...........J...........#"
    "#.......................#"
    "#.......................#"
    "#...##.............##...#"
    "#.......................#"
    "#.........#.....#.......#"
    "#.......................#"
    "#...##.............##...#"
    "#.......................#"
    "#.......................#"
    "#C...........S.........C#"
    "#.......................#"
    "#.......................#"
    "#########################"
  ] ]
  report []
end
@#$#@#$#@
GRAPHICS-WINDOW
235
10
885
452
-1
-1
26.0
1
10
1
1
1
0
0
0
1
0
24
0
16
1
1
1
ticks
30.0

BUTTON
10
10
115
50
Nuevo juego
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
120
10
225
50
Jugar
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
10
55
225
88
nivel-inicial
nivel-inicial
1
6
1
1
1
NIL
HORIZONTAL

TEXTBOX
10
93
225
111
Controles (clic en el mundo primero):
11
0.0
1

BUTTON
82
113
152
146
Arriba (W)
mover 0
NIL
1
T
OBSERVER
NIL
W
NIL
NIL
1

BUTTON
10
148
80
181
Izq. (A)
mover 270
NIL
1
T
OBSERVER
NIL
A
NIL
NIL
1

BUTTON
82
148
152
181
Abajo (S)
mover 180
NIL
1
T
OBSERVER
NIL
S
NIL
NIL
1

BUTTON
154
148
225
181
Der. (D)
mover 90
NIL
1
T
OBSERVER
NIL
D
NIL
NIL
1

BUTTON
10
185
225
220
ATACAR con la espada (J)
atacar
NIL
1
T
OBSERVER
NIL
J
NIL
NIL
1

MONITOR
10
226
225
271
Nivel
nombre-nivel
0
1
11

MONITOR
10
276
75
321
Vidas
vidas
0
1
11

MONITOR
80
276
225
321
Objetivo
texto-objetivo
0
1
11

MONITOR
10
326
115
371
Puntaje
puntaje
0
1
11

MONITOR
120
326
225
371
Antorcha (s)
ifelse-value (nivel = 4) [ceiling tiempo] ["--"]
0
1
11

TEXTBOX
10
380
225
450
1. Nuevo juego  2. Jugar\nMuévete con W A S D y ataca con J: la onda golpea todo alrededor.\nEn la muralla se juega con el mouse.\nEl deslizador elige el nivel inicial.
10
0.0
1

OUTPUT
235
460
885
580
12
@#$#@#$#@
## ¿QUÉ ES?

**Kael: La Llama del Alba** es un videojuego de aventura y acción. Kael, el hijo del herrero de la aldea de Roble, toma la espada de su padre para recuperar la Llama del Alba, robada por Morvath, el Hechicero de Ceniza.

Versión completa: 6 niveles.

## CÓMO JUGAR

1. Presiona **Nuevo juego** y luego **Jugar**.
2. Haz clic sobre el mundo y muévete con **W A S D** (o con los botones).
3. Ataca con la tecla **J**: Kael gira con la espada y lanza una onda que golpea todo lo que tiene alrededor.
4. En la muralla (nivel 2) se juega con el mouse: clic en el campo para disparar, clic en un torreón para construir una torre (30 de oro) y clic en una torre para mejorarla (40).
5. Cumple el objetivo del nivel para abrir el portal de salida. Tienes 5 vidas para todo el juego.

## NIVELES

1. **Aldea de Roble en llamas**: aprende a usar la onda de espada; derrota a 6 duendes y esquiva el fuego.
2. **La Muralla de Roble**: defensa de la muralla con el mouse: dispara con clics, construye y mejora torres, y resiste 4 oleadas.
3. **Picos de Hrim**: hielo resbaloso y grietas; reúne 5 runas.
4. **Catacumbas de Umbra**: oscuridad, antorcha con tiempo límite y trampas de pinchos.
5. **Bosque de los Lobos**: lobos que persiguen y salen sin parar de sus guaridas.
6. **Castillo de Morvath**: jefe final; rompe sus 4 cristales y dale un golpe.

## EXTRAS

- El deslizador `nivel-inicial` permite empezar en cualquier nivel (útil para la presentación).
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

roca
false
0
Polygon -14145496 true false 15 255 40 110 120 40 225 55 285 150 270 260
Polygon -7500403 true true 35 240 55 120 125 60 215 72 265 155 252 245
Polygon -1644826 true false 80 120 125 80 170 85 120 115

bloque
false
0
Rectangle -14803426 true false 0 0 300 300
Rectangle -7500403 true true 15 15 285 285
Polygon -3618616 true false 30 30 270 30 240 60 60 60 60 240 30 270
Circle -14145496 true false 40 40 24
Circle -14145496 true false 236 40 24
Circle -14145496 true false 40 236 24
Circle -14145496 true false 236 236 24

pino
false
0
Rectangle -10206941 true false 125 215 175 295
Polygon -15448546 true false 150 5 50 135 250 135
Polygon -7500403 true true 150 20 68 128 232 128
Polygon -15448546 true false 150 70 25 230 275 230
Polygon -7500403 true true 150 88 45 222 255 222

portal
false
0
Circle -14145496 true false 10 10 280
Circle -7500403 true true 25 25 250
Circle -14145496 true false 70 70 160
Circle -7500403 true true 95 95 110
Polygon -1 true false 150 100 162 134 198 135 169 156 179 190 150 170 121 190 131 156 102 135 138 134

guerrero
false
0
Polygon -7197919 true false 95 110 205 110 228 272 72 272
Rectangle -10863842 true false 112 215 140 282
Rectangle -10863842 true false 160 215 188 282
Rectangle -12901358 true false 105 262 145 292
Rectangle -12901358 true false 155 262 195 292
Polygon -7500403 true true 100 108 200 108 212 222 88 222
Rectangle -9747421 true false 90 198 210 214
Rectangle -2839539 true false 140 196 160 216
Polygon -2839539 true false 150 128 170 155 150 184 130 155
Circle -933251 true false 110 42 80
Polygon -7500403 true true 104 82 108 45 150 22 192 45 196 82 184 68 116 68
Polygon -4179669 true false 146 26 160 0 205 4 178 32
Circle -16777216 true false 140 80 13
Circle -16777216 true false 168 80 13
Polygon -7448004 true false 148 104 172 104 160 110
Circle -8762849 true false 28 118 96
Circle -3562969 true false 40 130 72
Circle -8762849 true false 64 154 24
Circle -933251 true false 196 146 32
Polygon -1709848 true false 221 26 237 26 237 150 221 150
Polygon -1709848 true false 221 26 229 0 237 26
Polygon -5589064 true false 229 10 233 10 233 148 229 148
Rectangle -2839539 true false 204 148 254 160
Rectangle -10863842 true false 223 160 235 194
Circle -2839539 true false 221 190 16

guerrero-izq
false
0
Polygon -7197919 true false 205 110 95 110 72 272 228 272
Rectangle -10863842 true false 160 215 188 282
Rectangle -10863842 true false 112 215 140 282
Rectangle -12901358 true false 155 262 195 292
Rectangle -12901358 true false 105 262 145 292
Polygon -7500403 true true 200 108 100 108 88 222 212 222
Rectangle -9747421 true false 90 198 210 214
Rectangle -2839539 true false 140 196 160 216
Polygon -2839539 true false 150 128 130 155 150 184 170 155
Circle -933251 true false 110 42 80
Polygon -7500403 true true 196 82 192 45 150 22 108 45 104 82 116 68 184 68
Polygon -4179669 true false 154 26 140 0 95 4 122 32
Circle -16777216 true false 147 80 13
Circle -16777216 true false 119 80 13
Polygon -7448004 true false 152 104 128 104 140 110
Circle -8762849 true false 176 118 96
Circle -3562969 true false 188 130 72
Circle -8762849 true false 212 154 24
Circle -933251 true false 72 146 32
Polygon -1709848 true false 79 26 63 26 63 150 79 150
Polygon -1709848 true false 79 26 71 0 63 26
Polygon -5589064 true false 71 10 67 10 67 148 71 148
Rectangle -2839539 true false 46 148 96 160
Rectangle -10863842 true false 65 160 77 194
Circle -2839539 true false 63 190 16

duende
false
0
Polygon -9744598 true false 100 150 200 150 216 262 84 262
Rectangle -12702697 true false 110 255 140 292
Rectangle -12702697 true false 160 255 190 292
Polygon -7500403 true true 92 112 18 66 96 142
Polygon -7500403 true true 208 112 282 66 204 142
Circle -7500403 true true 85 50 130
Circle -733121 true false 108 92 34
Circle -733121 true false 158 92 34
Circle -16777216 true false 122 104 13
Circle -16777216 true false 172 104 13
Polygon -16777216 true false 100 88 140 100 142 92 104 80
Polygon -16777216 true false 200 88 160 100 158 92 196 80
Polygon -16777216 true false 112 148 188 148 150 170
Polygon -1 true false 122 148 132 160 142 148
Polygon -1 true false 158 148 168 160 178 148
Rectangle -4340793 true false 226 140 238 222
Rectangle -10863842 true false 214 220 250 230
Rectangle -10863842 true false 226 230 238 258

lobo
false
0
Polygon -7500403 true true 60 110 74 18 132 80
Polygon -7500403 true true 240 110 226 18 168 80
Polygon -1531744 true false 80 92 84 45 114 80
Polygon -1531744 true false 220 92 216 45 186 80
Polygon -7500403 true true 55 100 150 60 245 100 255 170 205 232 150 282 95 232 45 170
Polygon -2762532 true false 112 176 150 156 188 176 176 242 150 266 124 242
Circle -16777216 true false 134 202 32
Circle -1618884 true false 92 122 34
Circle -1618884 true false 174 122 34
Circle -16777216 true false 104 132 13
Circle -16777216 true false 186 132 13
Polygon -16777216 true false 82 112 138 134 138 122 88 102
Polygon -16777216 true false 218 112 162 134 162 122 212 102
Polygon -1 true false 128 246 137 276 146 246
Polygon -1 true false 154 246 163 276 172 246

runa
false
0
Polygon -10654338 true false 60 25 240 25 272 150 240 275 60 275 28 150
Polygon -13746093 true false 76 46 224 46 250 150 224 254 76 254 50 150
Polygon -7500403 true true 140 70 160 70 160 230 140 230
Polygon -7500403 true true 160 86 214 128 202 144 160 112
Polygon -7500403 true true 140 184 86 148 98 134 140 160

casa
false
0
Rectangle -2705012 true false 45 130 255 288
Polygon -7500403 true true 18 145 150 22 282 145
Rectangle -9549014 true false 124 198 176 288
Rectangle -8011287 true false 65 165 105 205
Rectangle -8011287 true false 195 165 235 205
Rectangle -10665929 true false 83 165 87 205
Rectangle -10665929 true false 213 165 217 205
Polygon -1671646 true false 190 70 205 30 220 60 232 20 245 75 230 100 200 100
Polygon -399457 true false 205 95 212 62 222 80 230 55 236 95

empalizada
false
0
Polygon -12901358 true false 240 300 240 60 270 12 300 60 300 300
Polygon -7500403 true true 242 298 242 62 270 18 298 62 298 298
Polygon -12901358 true false 180 300 180 60 210 12 240 60 240 300
Polygon -7500403 true true 182 298 182 62 210 18 238 62 238 298
Polygon -12901358 true false 120 300 120 60 150 12 180 60 180 300
Polygon -7500403 true true 122 298 122 62 150 18 178 62 178 298
Polygon -12901358 true false 60 300 60 60 90 12 120 60 120 300
Polygon -7500403 true true 62 298 62 62 90 18 118 62 118 298
Polygon -12901358 true false 0 300 0 60 30 12 60 60 60 300
Polygon -7500403 true true 2 298 2 62 30 18 58 62 58 298
Rectangle -11915497 true false 0 120 300 140
Rectangle -11915497 true false 0 222 300 242
Rectangle -11915497 true false 0 120 300 140
Rectangle -11915497 true false 0 222 300 242

fuego
false
0
Polygon -4179669 true false 60 288 38 180 84 88 112 160 150 12 190 150 216 80 262 180 240 288
Polygon -7500403 true true 86 288 76 200 110 140 126 190 150 80 174 190 194 140 224 200 214 288
Polygon -399457 true false 114 288 108 230 150 158 192 230 186 288

muro
false
0
Rectangle -7500403 true true 0 0 300 300
Rectangle -14935012 true false 0 94 300 106
Rectangle -14935012 true false 0 194 300 206
Rectangle -14935012 true false 144 0 156 94
Rectangle -14935012 true false 70 106 82 194
Rectangle -14935012 true false 218 106 230 194
Rectangle -14935012 true false 144 206 156 300
Rectangle -13730510 true false 20 250 60 262
Rectangle -13730510 true false 240 40 270 50

pinchos
false
0
Rectangle -11711155 true false 18 238 282 282
Polygon -7500403 true true 28 240 60 58 92 240
Polygon -7500403 true true 104 240 150 26 196 240
Polygon -7500403 true true 208 240 240 58 272 240
Polygon -1 true false 56 90 60 58 66 120
Polygon -1 true false 146 60 150 26 156 100
Polygon -1 true false 236 90 240 58 246 120
Polygon -7197919 true false 140 60 150 26 160 60

cueva
false
0
Polygon -10662345 true false 8 290 28 118 100 36 200 36 272 118 292 290
Polygon -7500403 true true 30 290 46 130 108 58 192 58 254 130 270 290
Polygon -15658735 true false 70 290 80 172 150 118 220 172 230 290
Circle -1618884 true false 112 198 20
Circle -1618884 true false 168 198 20
Rectangle -1 true false 40 272 90 280
Circle -1 true false 32 266 16
Circle -1 true false 84 266 16

cristal
false
0
Polygon -14987406 true false 150 8 232 110 192 292 108 292 68 110
Polygon -7500403 true true 150 30 212 114 178 272 122 272 88 114
Polygon -1 true false 150 50 170 114 150 200 134 114
Rectangle -11184811 true false 88 268 212 296

hechicero
false
0
Polygon -7500403 true true 150 40 256 296 44 296
Polygon -15066578 true false 150 60 230 296 70 296
Polygon -7500403 true true 88 62 150 0 212 62 224 132 76 132
Circle -16777216 true false 104 52 92
Circle -932849 true false 118 82 22
Circle -932849 true false 160 82 22
Polygon -4340793 true false 118 124 182 124 150 210
Rectangle -932849 true false 96 196 204 206
Polygon -932849 true false 140 230 160 230 150 260
Polygon -932849 true false 110 250 125 250 118 275
Rectangle -9549014 true false 254 40 268 296
Circle -3628422 true false 236 146 32
Circle -1671646 true false 236 4 50
Circle -399457 true false 250 16 22

bola-fuego
true
0
Polygon -1671646 true false 92 150 150 300 208 150
Circle -4179669 true false 72 22 156
Circle -7500403 true true 86 36 128
Circle -399457 true false 115 62 70

orco
false
0
Polygon -10665929 true false 80 140 220 140 240 265 60 265
Rectangle -12703965 true false 95 255 135 292
Rectangle -12703965 true false 165 255 205 292
Circle -8545446 true false 70 40 160
Polygon -7500403 true true 72 85 150 20 228 85 228 100 72 100
Rectangle -7500403 true true 140 60 160 125
Circle -733121 true false 100 108 30
Circle -733121 true false 170 108 30
Circle -16777216 true false 110 116 12
Circle -16777216 true false 180 116 12
Polygon -16777216 true false 105 165 195 165 185 185 115 185
Polygon -1 true false 112 165 120 145 128 165
Polygon -1 true false 172 165 180 145 188 165
Rectangle -9549014 true false 236 110 250 250
Circle -8418163 true false 218 70 50

torre
false
0
Rectangle -8418163 true false 70 110 230 295
Rectangle -6969946 true false 85 110 215 295
Rectangle -8418163 true false 50 70 250 120
Rectangle -8418163 true false 50 40 85 75
Rectangle -8418163 true false 132 40 168 75
Rectangle -8418163 true false 215 40 250 75
Rectangle -13877680 true false 135 150 165 200
Rectangle -10654338 true false 85 240 215 250
Rectangle -10654338 true false 85 180 120 188
Rectangle -10654338 true false 180 210 215 218
Rectangle -9549014 true false 146 0 154 45
Polygon -7500403 true true 154 0 205 12 154 25
Polygon -9549014 true false 95 92 205 92 205 100 95 100
Polygon -2839539 true false 150 80 160 96 140 96

base
false
0
Circle -10654338 true false 20 20 260
Circle -7500403 true true 40 40 220
Rectangle -10654338 true false 145 40 155 260
Rectangle -10654338 true false 40 145 260 155
Circle -10654338 true false 115 115 70

ariete
false
0
Polygon -10665929 true false 60 60 240 60 270 130 30 130
Rectangle -9549014 true false 40 125 260 215
Rectangle -12901358 true false 40 160 260 170
Rectangle -7500403 true true 0 145 300 185
Polygon -8418163 true false 0 135 30 135 30 195 0 195
Circle -12901358 true false 45 200 70
Circle -8418163 true false 68 223 24
Circle -12901358 true false 185 200 70
Circle -8418163 true false 208 223 24

flecha
true
0
Rectangle -9549014 true false 140 60 160 270
Polygon -4340793 true false 150 0 185 70 115 70
Polygon -7500403 true true 140 230 105 290 140 270
Polygon -7500403 true true 160 230 195 290 160 270

onda
false
0
Circle -7500403 false true 10 10 280
Circle -7500403 false true 40 40 220
Circle -5318927 false false 70 70 160
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
