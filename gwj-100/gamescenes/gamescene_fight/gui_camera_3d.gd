extends Camera3D

@export var player: Player

func _process(_delta: float) -> void:
	global_position = player.global_position + Vector3(-3.0, 0.0, 0.0)
	#look_at(player.global_position)
