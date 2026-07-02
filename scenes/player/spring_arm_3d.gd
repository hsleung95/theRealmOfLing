extends SpringArm3D

@export var mouse_sensitivity: float = 0.003
@export var min_pitch: float = deg_to_rad(-60)
@export var max_pitch: float = deg_to_rad(-10)

var yaw: float = 0.0
var pitch: float = deg_to_rad(-20)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, min_pitch, max_pitch)
		rotation = Vector3(pitch, yaw, 0)

	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
