extends CharacterBody3D

@export var move_speed: float = 5.0
@export var rotation_speed: float = 10.0
@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var visuals: Node3D = $Visuals
@onready var interact_ray: RayCast3D = $SpringArm3D/Camera3D/RayCast3D

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_back", "move_forward")

	var cam_basis := spring_arm.global_transform.basis
	var forward := -cam_basis.z
	var right := cam_basis.x

	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()

	var move_dir := (right * input_dir.x + forward * input_dir.y)
	
	if (Input.is_action_pressed("run")):
		move_speed = 15
	else:
		move_speed = 5

	if move_dir.length() > 0.01:
		move_dir = move_dir.normalized()
		velocity.x = move_dir.x * move_speed
		velocity.z = move_dir.z * move_speed

		var target_angle := atan2(-move_dir.x, -move_dir.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = 0
		velocity.z = 0

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0

	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		try_interact()

func try_interact() -> void:
	print("try interacting...")
	interact_ray.force_raycast_update()
	if interact_ray.is_colliding():
		print("there is item in the front")
		var collider = interact_ray.get_collider()
		print("collider name: " + collider.get("name"))
		if collider and collider.is_in_group("interactable"):
			if collider.has_method("interact"):
				collider.interact()
