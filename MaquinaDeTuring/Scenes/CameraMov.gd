extends Camera3D

@export var velocidad_movimiento = 2.0
@export var sensibilidad_mouse = 0.003
const ALTURA_MINIMA = 0.045

var objetivo_a_seguir: Node3D = null
var offset_seguimiento = Vector3(0.5, 0.8, 1.2) 
var suavizado_seguimiento = 5.0 

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func activar_seguimiento(nodo_objetivo: Node3D):
	objetivo_a_seguir = nodo_objetivo
	offset_seguimiento = Vector3(-0.131, 0.045, -0.183) 

func desactivar_seguimiento():
	objetivo_a_seguir = null

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.pressed:
				desactivar_seguimiento()
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		desactivar_seguimiento()
		rotate_y(-event.relative.x * sensibilidad_mouse)
		rotate_object_local(Vector3(1, 0, 0), -event.relative.y * sensibilidad_mouse)
		rotation.x = clamp(rotation.x, deg_to_rad(-90), deg_to_rad(90))

func _process(delta):
	if objetivo_a_seguir != null:
		var posicion_destino = objetivo_a_seguir.global_position + offset_seguimiento
		
		global_position = global_position.lerp(posicion_destino, delta * suavizado_seguimiento)
		
		look_at(objetivo_a_seguir.global_position, Vector3.UP)
		
		return 

	var direccion = Vector3.ZERO
	
	if Input.is_key_pressed(KEY_W): direccion -= transform.basis.z
	if Input.is_key_pressed(KEY_S): direccion += transform.basis.z
	if Input.is_key_pressed(KEY_A): direccion -= transform.basis.x
	if Input.is_key_pressed(KEY_D): direccion += transform.basis.x

	if direccion != Vector3.ZERO:
		desactivar_seguimiento() 
		position += direccion.normalized() * velocidad_movimiento * delta

	if position.y < ALTURA_MINIMA:
		position.y = ALTURA_MINIMA
