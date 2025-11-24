extends Node3D

@onready var cinta_container = $MT/Cinta
@onready var cabezal = $MT/Cabezal
@onready var logic = $LogicController
@onready var ui_label = $UI/Label
@onready var camara = $Camera3D

var cinta_visuals = [] 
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
	
	var hijos = cinta_container.get_children()
	
	for cubo in hijos:
		if cubo.has_method("pintar"):
			if cubo.cubo_cliqueado.is_connected(_on_cubo_cliqueado):
				cubo.cubo_cliqueado.disconnect(_on_cubo_cliqueado)
			
			cubo.cubo_cliqueado.connect(_on_cubo_cliqueado)
			
			cubo.pintar(TuringDefs.ColorCode.BLANCO)
			
			cinta_visuals.append(cubo)
			
	print("Cinta cargada con ", cinta_visuals.size(), " cubos.")

func _on_cubo_cliqueado(cubo_ref):
	if simulando: return
	
	if cubo_ref.valor_logico == pincel_actual:
		print("Apagando cubo")
		cubo_ref.pintar(TuringDefs.ColorCode.BLANCO)
	else:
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
	
	# --- CORRECCIÓN GLOBAL ---
	# Usamos global_position para ignorar cualquier desfase entre el Riel y la Cinta
	if cinta_visuals.size() > 0:
		# Convertimos la posición global del cubo al espacio local del cabezal para evitar saltos raros
		# O simplemente movemos el global_position del cabezal directamente (más fácil)
		cabezal.global_position.x = cinta_visuals[0].global_position.x
	else:
		cabezal.position.x = 0
	
	if camara: camara.activar_seguimiento(cabezal)
	
	var texto_modo = "SUMA" if modo_suma else "RESTA"
	print("Iniciando simulación. Modo: ", texto_modo)
	if ui_label: ui_label.text = "EJECUTANDO: " + texto_modo
	
	_ejecutar_paso()

func _ejecutar_paso():
	if not simulando: return
	
	if index_cabezal < 0 or index_cabezal >= cinta_visuals.size():
		print("Error: Cabezal fuera de rango")
		simulando = false
		if camara: camara.desactivar_seguimiento()
		return
		
	var cubo = cinta_visuals[index_cabezal]
	var color_leido = cubo.valor_logico
	
	if ui_label: ui_label.text = "Q" + str(estado_actual) + " | Leyendo: " + str(color_leido)
	
	var accion = logic.obtener_transicion(estado_actual, color_leido, modo_suma)
	
	if accion == null or estado_actual == TuringDefs.State.QH:
		print("FIN PROCESO - Iniciando limpieza final")
		if ui_label: ui_label.text = "CÁLCULO TERMINADO"
		
		# --- LIMPIEZA FINAL CON MOVIMIENTO GLOBAL ---
		var cubo_actual = cinta_visuals[index_cabezal]
		if cubo_actual.valor_logico == TuringDefs.ColorCode.VERDE or cubo_actual.valor_logico == TuringDefs.ColorCode.AZUL:
			print("Limpiando separador bajo el cabezal...")
			cubo_actual.pintar(TuringDefs.ColorCode.BLANCO)
		
		var index_atras = index_cabezal - 1
		if index_atras >= 0:
			var cubo_atras = cinta_visuals[index_atras]
			if cubo_atras.valor_logico == TuringDefs.ColorCode.VERDE or cubo_atras.valor_logico == TuringDefs.ColorCode.AZUL:
				print("Limpiando separador anterior...")
				cubo_atras.pintar(TuringDefs.ColorCode.BLANCO)
				
				# Retroceso visual usando Global Position
				var tween_back = create_tween()
				tween_back.tween_property(cabezal, "global_position:x", cubo_atras.global_position.x, 0.5).set_trans(Tween.TRANS_SINE)

		simulando = false
		if camara: camara.desactivar_seguimiento()
		return
	
	cubo.pintar(accion["write"])
	estado_actual = accion["next"]
	
	var dir = 0
	if accion["move"] == TuringDefs.Move.DERECHA: dir = 1
	elif accion["move"] == TuringDefs.Move.IZQUIERDA: dir = -1
	
	index_cabezal += dir
	
	# --- MOVIMIENTO GLOBAL EN EJE X ---
	var tween = create_tween()
	if index_cabezal >= 0 and index_cabezal < cinta_visuals.size():
		var siguiente_cubo = cinta_visuals[index_cabezal]
		
		# AL USAR "global_position:x", EL CABEZAL IRÁ EXACTAMENTE A LA COORDENADA X DEL CUBO
		# Esto asegura que siga el largo del riel si los cubos están debajo de él.
		tween.tween_property(cabezal, "global_position:x", siguiente_cubo.global_position.x, VELOCIDAD_PASO)
	else:
		# Si se sale de la cinta, calculamos una posición global segura
		var pos_safe = cinta_visuals[0].global_position.x + (index_cabezal * ANCHO_CELDA)
		tween.tween_property(cabezal, "global_position:x", pos_safe, VELOCIDAD_PASO)
		
	tween.tween_callback(_ejecutar_paso)
	
func _on_button_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.ROJO
	print("Pincel seleccionado: ROJO (1)")
	if ui_label: ui_label.text = "Pincel: ROJO"

func _on_button_2_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.AZUL
	print("Pincel seleccionado: AZUL (Suma)")
	if ui_label: ui_label.text = "Pincel: AZUL (+)"

func _on_button_3_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.VERDE
	print("Pincel seleccionado: VERDE (Resta)")
	if ui_label: ui_label.text = "Pincel: VERDE (-)"

func _on_button_4_pressed() -> void:
	pincel_actual = TuringDefs.ColorCode.BLANCO
	print("Pincel seleccionado: BORRADOR")
	if ui_label: ui_label.text = "Pincel: BORRADOR"

func _on_button_5_pressed() -> void:
	if simulando: return 
	
	modo_suma = true 
	var separador_encontrado = false
	
	for cubo in cinta_visuals:
		if cubo.valor_logico == TuringDefs.ColorCode.VERDE:
			modo_suma = false 
			separador_encontrado = true
			break
		elif cubo.valor_logico == TuringDefs.ColorCode.AZUL:
			modo_suma = true
			separador_encontrado = true
			break
	
	simulando = true
	estado_actual = TuringDefs.State.Q0
	index_cabezal = 0
	cabezal.position.x = 0 
	if camara: camara.activar_seguimiento(cabezal)
	
	var texto_modo = "SUMA (Azul)" if modo_suma else "RESTA (Verde)"
	if not separador_encontrado: texto_modo = "SIN SEPARADOR (Default: Suma)"
	
	print("Iniciando simulación. Modo: ", texto_modo)
	if ui_label: ui_label.text = "EJECUTANDO: " + texto_modo
	
	_ejecutar_paso()

func _on_button_6_pressed() -> void:
	simulando = false
	if camara: camara.desactivar_seguimiento()
	cabezal.position.x = 0
	index_cabezal = 0
	
	for cubo in cinta_visuals:
		cubo.pintar(TuringDefs.ColorCode.BLANCO)
	
	print("Máquina reiniciada")
	if ui_label: ui_label.text = "Cinta Reiniciada (Lista para usar)"
