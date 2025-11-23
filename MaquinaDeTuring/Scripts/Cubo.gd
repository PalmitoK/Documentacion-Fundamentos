extends StaticBody3D

# Señal para avisar al Main que hicimos clic en este cubo
signal cubo_cliqueado(nodo_cubo)

# --- REFERENCIAS ---
# Ajusta "CSGCombiner3D/Led" si tu jerarquía es distinta.
# "Led" es tu CSGSphere3D
@onready var esfera_led: MeshInstance3D = $CSGCombiner3D/Led

# Si tienes una luz real (OmniLight3D) dentro de la esfera, descomenta esta línea:
# @onready var luz_real: OmniLight3D = $CSGCombiner3D/Led/OmniLight3D 

# --- COLORES ---
# Colores brillantes para el LED encendido
const COL_ROJO = Color(1.0, 0.0, 0.0)
const COL_AZUL = Color(0.0, 0.5, 1.0)  # Separador Suma
const COL_VERDE = Color(0.0, 1.0, 0.0) # Separador Resta

# Colores oscuros para cuando está apagado
const COL_OFF_LUZ = Color(0.0, 0.0, 0.0)      # Negro total (sin emisión)
const COL_OFF_CUERPO = Color(0.2, 0.2, 0.2)   # Gris oscuro (plástico apagado)

# Variable de estado lógico (0, 1, 2, 3)
var valor_logico: int = 0

func _ready():
	# Conectar el evento de clic del mouse
	input_event.connect(_on_input_event)

# Detectar clic del mouse
func _on_input_event(_camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("¡Cubo tocado!")
		cubo_cliqueado.emit(self)

# --- FUNCIÓN PRINCIPAL DE CAMBIO DE COLOR ---
func pintar(codigo: int):
	valor_logico = codigo
	
	# Variables temporales para configurar el material
	var color_final = COL_OFF_CUERPO
	var color_emision = COL_OFF_LUZ
	var intensidad_brillo = 0.0
	
	match codigo:
		1: # Rojo (Dato 1)
			color_final = COL_ROJO
			color_emision = COL_ROJO
			intensidad_brillo = 5.0 # ¡Alto brillo!
		2: # Azul (Separador Suma)
			color_final = COL_AZUL
			color_emision = COL_AZUL
			intensidad_brillo = 5.0
		3: # Verde (Separador Resta)
			color_final = COL_VERDE
			color_emision = COL_VERDE
			intensidad_brillo = 5.0
		0: # Apagado (B)
			color_final = COL_OFF_CUERPO
			color_emision = COL_OFF_LUZ
			intensidad_brillo = 0.0

	# 1. Crear el material dinámico
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color_final
	
	# 2. Configurar la Emisión (Esto hace que parezca un LED)
	if intensidad_brillo > 0:
		mat.emission_enabled = true
		mat.emission = color_emision
		mat.emission_energy_multiplier = intensidad_brillo
	else:
		mat.emission_enabled = false

	# 3. Aplicar el material a TU ESFERA (CSGSphere3D)
	if esfera_led:
		esfera_led.material_override = mat
	
	# 4. (Opcional) Si tienes una luz real, cambiarla también
	# if luz_real:
	# 	luz_real.light_color = color_emision
	# 	luz_real.light_energy = 2.0 if intensidad_brillo > 0 else 0.0
