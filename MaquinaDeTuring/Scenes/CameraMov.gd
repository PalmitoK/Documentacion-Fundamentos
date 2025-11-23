extends Camera3D

# --- CONFIGURACIÓN ---
@export var velocidad_movimiento = 2.0
@export var sensibilidad_mouse = 0.003
const ALTURA_MINIMA = 0.045

# --- VARIABLES DE SEGUIMIENTO ---
var objetivo_a_seguir: Node3D = null
var offset_seguimiento = Vector3(0.5, 0.8, 1.2) # Distancia a la que la cámara sigue al cabezal
var suavizado_seguimiento = 5.0 # Qué tan suave se mueve la cámara

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# --- FUNCIONES PÚBLICAS (Para llamar desde Main) ---
func activar_seguimiento(nodo_objetivo: Node3D):
	objetivo_a_seguir = nodo_objetivo
	# Calculamos el offset actual para no saltar de golpe, o usamos uno fijo
	# Usaremos uno fijo para asegurar un buen encuadre
	offset_seguimiento = Vector3(-0.131, 0.045, -0.183) 

func desactivar_seguimiento():
	objetivo_a_seguir = null

# --- INPUT Y LÓGICA ---
func _unhandled_input(event):
	# 1. MODO CÁMARA LIBRE (Click Derecho)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				desactivar_seguimiento() # Si el usuario interviene, cortamos el automático
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# 2. ROTACIÓN
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		desactivar_seguimiento()
		rotate_y(-event.relative.x * sensibilidad_mouse)
		rotate_object_local(Vector3(1, 0, 0), -event.relative.y * sensibilidad_mouse)
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _process(delta):
	# --- CASO A: MODO AUTOMÁTICO (SIGUIENDO CABEZAL) ---
	if objetivo_a_seguir != null:
		# Posición deseada = Posición del cabezal + Distancia (offset)
		var posicion_destino = objetivo_a_seguir.global_position + offset_seguimiento
		
		# Interpolación lineal (Lerp) para que el movimiento sea fluido y no robótico
		global_position = global_position.lerp(posicion_destino, delta * suavizado_seguimiento)
		
		# Hacemos que la cámara mire suavemente al cabezal
		look_at(objetivo_a_seguir.global_position, Vector3.UP)
		
		return # Terminamos aquí, no ejecutamos movimiento manual

	# --- CASO B: MODO MANUAL (WASD) ---
	var direccion = Vector3.ZERO
	
	if Input.is_key_pressed(KEY_W): direccion -= transform.basis.z
	if Input.is_key_pressed(KEY_S): direccion += transform.basis.z
	if Input.is_key_pressed(KEY_A): direccion -= transform.basis.x
	if Input.is_key_pressed(KEY_D): direccion += transform.basis.x

	if direccion != Vector3.ZERO:
		desactivar_seguimiento() # Si tocas teclas, cortamos el automático
		position += direccion.normalized() * velocidad_movimiento * delta

	# Límite de suelo
	if position.y < ALTURA_MINIMA:
		position.y = ALTURA_MINIMA
