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

