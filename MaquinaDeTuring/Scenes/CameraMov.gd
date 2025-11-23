extends Camera3D

# --- CONFIGURACIÓN ---
@export var velocidad_movimiento = 2.0
@export var sensibilidad_mouse = 0.003
const ALTURA_MINIMA = 0.1

func _ready():
	# IMPORTANTE: Empezamos con el mouse VISIBLE para poder tocar la UI
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _unhandled_input(event):
	# 1. DETECTAR CLICK DERECHO PARA ACTIVAR/DESACTIVAR CÁMARA
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				# Al mantener presionado: Atrapamos el mouse para girar
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				# Al soltar: Liberamos el mouse para hacer clic en botones
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# 2. ROTACIÓN CON EL MOUSE (Solo si está atrapado/clic derecho presionado)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * sensibilidad_mouse)
		rotate_object_local(Vector3(1, 0, 0), -event.relative.y * sensibilidad_mouse)
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _process(delta):
	# 3. MOVIMIENTO CON TECLADO (W, A, S, D)
	# Puedes moverte siempre, o puedes poner un 'if' si prefieres moverte solo con clic derecho
	var direccion = Vector3.ZERO
	
	if Input.is_key_pressed(KEY_W):
		direccion -= transform.basis.z
	if Input.is_key_pressed(KEY_S):
		direccion += transform.basis.z
	if Input.is_key_pressed(KEY_A):
		direccion -= transform.basis.x
	if Input.is_key_pressed(KEY_D):
		direccion += transform.basis.x

	if direccion != Vector3.ZERO:
		position += direccion.normalized() * velocidad_movimiento * delta

	# 4. LÍMITE DE SUELO
	if position.y < ALTURA_MINIMA:
		position.y = ALTURA_MINIMA
