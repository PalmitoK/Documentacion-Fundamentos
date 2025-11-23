extends Node3D

# --- REFERENCIAS ---
@onready var cinta_container = $MT/Cinta
@onready var cabezal = $MT/Cabezal
@onready var logic = $LogicController
@onready var ui_label = $CanvasLayer/Label 
@onready var camara = $Camera3D

# --- VARIABLES ---
var cinta_visuals = [] # Aquí guardaremos la lista de tus cubos manuales
var pincel_actual = TuringDefs.ColorCode.ROJO
var simulando = false
var estado_actual = TuringDefs.State.Q0
var index_cabezal = 0
var modo_suma = true

const ANCHO_CELDA = 0.05
const VELOCIDAD_PASO = 0.5

func _ready():
	cargar_cinta_existente()

func cargar_cinta_existente():
	cinta_visuals.clear()
	
	# Obtenemos todos los hijos que pusiste manualmente en el nodo Cinta
	var hijos = cinta_container.get_children()
	
	for cubo in hijos:
		# Verificamos que sea un cubo válido (que tenga la función pintar)
		if cubo.has_method("pintar"):
			# Conectamos la señal para poder pintarlo con clic
			# (Desconectamos primero por si acaso para no duplicar errores al reiniciar)
			if cubo.cubo_cliqueado.is_connected(_on_cubo_cliqueado):
				cubo.cubo_cliqueado.disconnect(_on_cubo_cliqueado)
			
			cubo.cubo_cliqueado.connect(_on_cubo_cliqueado)
			
			# Lo reiniciamos a blanco (apagado)
			cubo.pintar(TuringDefs.ColorCode.BLANCO)
			
			# Lo agregamos a la lista de memoria
			cinta_visuals.append(cubo)
			
	print("Cinta cargada con ", cinta_visuals.size(), " cubos.")

# --- INTERACCIÓN ---
func _on_cubo_cliqueado(cubo_ref):
	if simulando: return
	
	# LÓGICA DE INTERRUPTOR (Toggle):
	# 1. ¿El cubo ya tiene el color que tengo en el pincel?
	if cubo_ref.valor_logico == pincel_actual:
		# Sí, entonces lo APAGAMOS (Lo ponemos en Blanco/Negro)
		print("Apagando cubo")
		cubo_ref.pintar(TuringDefs.ColorCode.BLANCO)
	else:
		# No, tiene otro color (o estaba apagado), así que lo PINTAMOS
		print("Encendiendo cubo con color: ", pincel_actual)
		cubo_ref.pintar(pincel_actual)

func _on_btn_rojo_pressed(): pincel_actual = TuringDefs.ColorCode.ROJO
func _on_btn_azul_pressed(): pincel_actual = TuringDefs.ColorCode.AZUL
func _on_btn_verde_pressed(): pincel_actual = TuringDefs.ColorCode.VERDE
func _on_btn_borrar_pressed(): pincel_actual = TuringDefs.ColorCode.BLANCO

func _on_btn_reset_pressed():
	simulando = false
	cabezal.position.x = 0
	index_cabezal = 0
	if ui_label: ui_label.text = "Cinta Reiniciada"
	
	# Al reiniciar, simplemente volvemos a pintar todo de blanco
	for cubo in cinta_visuals:
		cubo.pintar(TuringDefs.ColorCode.BLANCO)

func _on_btn_simular_pressed():
	if simulando: return
	
	modo_suma = true
	for c in cinta_visuals:
		if c.valor_logico == TuringDefs.ColorCode.VERDE:
			modo_suma = false
			break
	
	simulando = true
	estado_actual = TuringDefs.State.Q0
	index_cabezal = 0
	cabezal.position.x = 0
	
	if ui_label: ui_label.text = "Iniciando " + ("SUMA" if modo_suma else "RESTA")
	_ejecutar_paso()

# --- BUCLE PRINCIPAL (Igual que antes) ---
func _ejecutar_paso():
	if not simulando: return
	
	if index_cabezal < 0 or index_cabezal >= cinta_visuals.size():
		print("Error: Cabezal fuera de rango")
		simulando = false
		return
		
	var cubo = cinta_visuals[index_cabezal]
	var color_leido = cubo.valor_logico
	
	if ui_label: ui_label.text = "Estado: Q" + str(estado_actual) + " | Leyendo: " + str(color_leido)
	
	var accion = logic.obtener_transicion(estado_actual, color_leido, modo_suma)
	
	if accion == null or estado_actual == TuringDefs.State.QH:
		print("FIN PROCESO - Iniciando limpieza final")
		if ui_label: ui_label.text = "CÁLCULO TERMINADO"
		
		# --- RUTINA DE LIMPIEZA FINAL INTELIGENTE ---
		
		# 1. Revisar DÓNDE quedó el cabezal (Celda Actual)
		# En la RESTA, la máquina termina moviéndose a la IZQUIERDA, cayendo SOBRE el separador.
		var cubo_actual = cinta_visuals[index_cabezal]
		if cubo_actual.valor_logico == TuringDefs.ColorCode.VERDE or cubo_actual.valor_logico == TuringDefs.ColorCode.AZUL:
			print("Limpiando separador bajo el cabezal...")
			cubo_actual.pintar(TuringDefs.ColorCode.BLANCO)
		
		# 2. Revisar la celda de ATRÁS (Celda Anterior)
		# En la SUMA, la máquina termina moviéndose a la DERECHA, dejando el separador atrás.
		var index_atras = index_cabezal - 1
		if index_atras >= 0:
			var cubo_atras = cinta_visuals[index_atras]
			if cubo_atras.valor_logico == TuringDefs.ColorCode.VERDE or cubo_atras.valor_logico == TuringDefs.ColorCode.AZUL:
				print("Limpiando separador anterior...")
				cubo_atras.pintar(TuringDefs.ColorCode.BLANCO)
				
				# Si borramos atrás, movemos el cabezal visualmente para que no quede en el aire
				var tween_back = create_tween()
				tween_back.tween_property(cabezal, "position:x", cubo_atras.position.x, 0.5).set_trans(Tween.TRANS_SINE)

		simulando = false
		if camara: camara.desactivar_seguimiento()
		return
	
	cubo.pintar(accion["write"])
	
	estado_actual = accion["next"]
	var dir = 0
	if accion["move"] == TuringDefs.Move.DERECHA: dir = 1
	elif accion["move"] == TuringDefs.Move.IZQUIERDA: dir = -1
	
	index_cabezal += dir
	
	var tween = create_tween()
	# OJO: Si colocas los cubos manualmente con espacios irregulares,
	# esta animación asume que están separados exactamente por ANCHO_CELDA.
	# Si los pones a mano, asegúrate que la posición X del cabezal coincida con la del cubo.
	
	# MEJORA: Moverse a la posición real del siguiente cubo físico
	if index_cabezal >= 0 and index_cabezal < cinta_visuals.size():
		var siguiente_cubo = cinta_visuals[index_cabezal]
		tween.tween_property(cabezal, "position:x", siguiente_cubo.position.x, VELOCIDAD_PASO)
	else:
		# Si se sale de la cinta, movemos genérico
		tween.tween_property(cabezal, "position:x", index_cabezal * ANCHO_CELDA, VELOCIDAD_PASO)
		
	tween.tween_callback(_ejecutar_paso)
	
# --- BOTÓN 1: PINCEL ROJO (Dato 1) ---
func _on_button_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.ROJO
	print("Pincel seleccionado: ROJO (1)")
	if ui_label: ui_label.text = "Pincel: ROJO"

# --- BOTÓN 2: PINCEL AZUL (Separador Suma) ---
func _on_button_2_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.AZUL
	print("Pincel seleccionado: AZUL (Suma)")
	if ui_label: ui_label.text = "Pincel: AZUL (+)"

# --- BOTÓN 3: PINCEL VERDE (Separador Resta) ---
func _on_button_3_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.VERDE
	print("Pincel seleccionado: VERDE (Resta)")
	if ui_label: ui_label.text = "Pincel: VERDE (-)"

# --- BOTÓN 4: BORRADOR (Blanco) ---
func _on_button_4_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.BLANCO
	print("Pincel seleccionado: BORRADOR")
	if ui_label: ui_label.text = "Pincel: BORRADOR"

# --- BOTÓN 5: EJECUTAR SIMULACIÓN ---
func _on_button_5_pressed() -> void:
	if simulando: return # Si ya corre, no hacer nada
	
	# 1. Detectar si es Suma o Resta buscando el color del separador
	modo_suma = true # Por defecto asumimos suma
	var separador_encontrado = false
	
	for cubo in cinta_visuals:
		if cubo.valor_logico == TuringDefs.ColorCode.VERDE:
			modo_suma = false # Es Resta
			separador_encontrado = true
			break
		elif cubo.valor_logico == TuringDefs.ColorCode.AZUL:
			modo_suma = true # Es Suma
			separador_encontrado = true
			break
	
	# 2. Configurar inicio
	simulando = true
	estado_actual = TuringDefs.State.Q0
	index_cabezal = 0
	cabezal.position.x = 0 # Mover cabezal visual al inicio
	if camara: camara.activar_seguimiento(cabezal)
	
	# 3. Feedback en pantalla
	var texto_modo = "SUMA (Azul)" if modo_suma else "RESTA (Verde)"
	if not separador_encontrado: texto_modo = "SIN SEPARADOR (Default: Suma)"
	
	print("Iniciando simulación. Modo: ", texto_modo)
	if ui_label: ui_label.text = "EJECUTANDO: " + texto_modo
	
	# 4. Arrancar el bucle
	_ejecutar_paso()

# --- BOTÓN 6: REINICIAR (Reset) ---
func _on_button_6_pressed() -> void:
	simulando = false
	if camara: camara.desactivar_seguimiento()
	cabezal.position.x = 0
	index_cabezal = 0
	
	for cubo in cinta_visuals:
		cubo.pintar(TuringDefs.ColorCode.BLANCO)
	
	print("Máquina reiniciada")
	if ui_label: ui_label.text = "Cinta Borrada. Lista para usar."
