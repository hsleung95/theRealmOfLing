extends Item

class_name BaseResource

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func interact(player) -> void:
	print("resource interacted")
	if (player.has_method("get_resource")):
		player.get_resource(get_resource_type(),1)
		queue_free()

func get_resource_type() -> String:
	return "parent"
