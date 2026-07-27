extends CharacterBody3D

@export var walk_speed: float = 5.0
@export var run_speed: float = 15.0
@export var rotation_speed: float = 10.0
@export var gravity: float = 20.0

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var visuals: Node3D = $Visuals
@onready var interact_ray: RayCast3D = $InteractionPivot/RayCast3D

var resources := {}

func _physics_process(delta: float) -> void:
	handle_movement(delta)
	update_interaction_pivot()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		try_interact()

func handle_movement(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_back", "move_forward")
	var current_speed := run_speed if Input.is_action_pressed("run") else walk_speed

	var cam_basis := spring_arm.global_transform.basis
	var forward := -cam_basis.z
	var right := cam_basis.x

	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()

	var move_dir := (right * input_dir.x + forward * input_dir.y)

	if move_dir.length() > 0.01:
		move_dir = move_dir.normalized()
		velocity.x = move_dir.x * current_speed
		velocity.z = move_dir.z * current_speed

		var target_angle := atan2(-move_dir.x, -move_dir.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, target_angle, rotation_speed * delta)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	
	move_and_slide()

func update_interaction_pivot() -> void:
	var cam_basis = $SpringArm3D/Camera3D.global_basis
	$InteractionPivot.global_basis = cam_basis

func try_interact() -> void:
	print("try interacting...")
	interact_ray.force_raycast_update()

	if not interact_ray.is_colliding():
		print("ray hit nothing")
		return

	var collider = interact_ray.get_collider()
	if collider == null:
		print("collider is null")
		return

	print("collider name: ", collider.name)
	print("collision point: ", interact_ray.get_collision_point())

	var node: Node = collider
	while node != null:
		if node.is_in_group("interactable") and node.has_method("interact"):
			node.interact(self)
			return
		node = node.get_parent()

	print("hit object is not interactable")

func get_resource(resource_type: String, quantity: int) -> void:
	resources[resource_type] = resources.get(resource_type, 0) + quantity
	print(resources)
