extends Camera3D

const VEL_MOVE = 2.0
const VEL_ZOOM = 0.5

func _process(delta):
	# Lateral
	if Input.is_action_pressed("ui_right"): position.x += VEL_MOVE * delta
	if Input.is_action_pressed("ui_left"): position.x -= VEL_MOVE * delta
	
	# Zoom (Acercar/Alejar)
	if Input.is_action_pressed("ui_up"):
		position.y -= VEL_ZOOM * delta
		position.z -= VEL_ZOOM * delta
	if Input.is_action_pressed("ui_down"):
		position.y += VEL_ZOOM * delta
		position.z += VEL_ZOOM * delta
