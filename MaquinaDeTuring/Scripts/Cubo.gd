extends StaticBody3D

signal cubo_cliqueado(nodo_cubo)

@onready var esfera_led: MeshInstance3D = $CSGCombiner3D/Led

const COL_ROJO = Color(1.0, 0.0, 0.0)
const COL_AZUL = Color(0.0, 0.5, 1.0)  
const COL_VERDE = Color(0.0, 1.0, 0.0) 

const COL_OFF_LUZ = Color(0.0, 0.0, 0.0)     
const COL_OFF_CUERPO = Color(0.2, 0.2, 0.2)  

var valor_logico: int = 0

func _ready():
	input_event.connect(_on_input_event)

func _on_input_event(_camera, event, _position, _normal, _shape_idx):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("¡Cubo tocado!")
		cubo_cliqueado.emit(self)

func pintar(codigo: int):
	valor_logico = codigo
	
	var color_final = COL_OFF_CUERPO
	var color_emision = COL_OFF_LUZ
	var intensidad_brillo = 0.0
	
	match codigo:
		1: 
			color_final = COL_ROJO
			color_emision = COL_ROJO
			intensidad_brillo = 5.0 
		2: 
			color_final = COL_AZUL
			color_emision = COL_AZUL
			intensidad_brillo = 5.0
		3:
			color_final = COL_VERDE
			color_emision = COL_VERDE
			intensidad_brillo = 5.0
		0: 
			color_final = COL_OFF_CUERPO
			color_emision = COL_OFF_LUZ
			intensidad_brillo = 0.0

	var mat = StandardMaterial3D.new()
	mat.albedo_color = color_final
	
	if intensidad_brillo > 0:
		mat.emission_enabled = true
		mat.emission = color_emision
		mat.emission_energy_multiplier = intensidad_brillo
	else:
		mat.emission_enabled = false

	if esfera_led:
		esfera_led.material_override = mat
