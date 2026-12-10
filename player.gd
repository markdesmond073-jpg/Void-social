extends CharacterBody3D

@export var speed: float = 6.0
@export var jump_velocity: float = 5.2
@export var gravity: float = 18.0
@export var look_sensitivity: float = 0.0025

var camera: Camera3D
var pitch: float = 0.0

func _ready() -> void:
	camera = get_node_or_null("Camera3D") as Camera3D
	# Keep the pointer available for the chat and video controls; right-drag to look around.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotate_y(-event.relative.x * look_sensitivity)
		pitch = clampf(pitch - event.relative.y * look_sensitivity, -1.1, 1.1)
		if camera != null:
			camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction.length_squared() > 0.0:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed * delta * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, speed * delta * 2.0)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_physical_key_pressed(KEY_SPACE):
		velocity.y = jump_velocity
	else:
		velocity.y = 0.0
	move_and_slide()
