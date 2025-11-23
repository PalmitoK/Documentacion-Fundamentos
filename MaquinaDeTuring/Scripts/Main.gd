extends Node3D

# --- REFERENCIAS ---
@onready var cinta_container = $MT/Cinta
@onready var cabezal = $MT/Cabezal
@onready var logic = $LogicController
@onready var ui_label = $CanvasLayer/Label 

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
	# EN LUGAR DE GENERAR, CARGAMOS LOS QUE YA PUSISTE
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
	print("RECIBIDO EN MAIN: ", cubo_ref.name)
	if simulando: return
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
		print("FIN PROCESO")
		if ui_label: ui_label.text = "FIN DEL CÁLCULO"
		simulando = false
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
	
func _on_button_pressed() -> void:
	pass # Replace with function body.


func _on_button_2_pressed() -> void:
	pass # Replace with function body.


func _on_button_3_pressed() -> void:
	pass # Replace with function body.


func _on_button_4_pressed() -> void:
	pass # Replace with function body.


func _on_button_5_pressed() -> void:
	pass # Replace with function body.


func _on_button_6_pressed() -> void:
	pass # Replace with function body.
