extends CharacterBody3D
class_name BaseLing

@export var wander_speed: float = 2.0
@export var follow_speed: float = 6.0
@export var tame_distance: float = 3.0

enum State { WANDER, TAMED }
var state: State = State.WANDER
var owner_player: Node3D = null

@onready var wander_timer: Timer = $WanderTimer
var wander_dir := Vector3.ZERO

func _ready() -> void:
	add_to_group("interactable")
	wander_timer.timeout.connect(_pick_new_wander_dir)
	wander_timer.start()

func _physics_process(delta: float) -> void:
	match state:
		State.WANDER:
			velocity.x = wander_dir.x * wander_speed
			velocity.z = wander_dir.z * wander_speed
		State.TAMED:
			_follow_owner(delta)
	move_and_slide()

func _pick_new_wander_dir() -> void:
	wander_dir = Vector3(randf_range(-1,1), 0, randf_range(-1,1)).normalized()

func _follow_owner(delta: float) -> void:
	if owner_player == null:
		return
	var to_owner := owner_player.global_position - global_position
	to_owner.y = 0
	if to_owner.length() > tame_distance:
		velocity.x = to_owner.normalized().x * follow_speed
		velocity.z = to_owner.normalized().z * follow_speed
	else:
		velocity.x = 0
		velocity.z = 0

func interact(player) -> void:
	if state == State.WANDER:
		tame(player)

func tame(player) -> void:
	state = State.TAMED
	owner_player = player
	print("Ling tamed! Now following ", player.name)
