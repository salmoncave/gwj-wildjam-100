class_name PlayerCamera extends Camera3D

@export var follow_node: Node3D

func _physics_process(_delta: float) -> void:
	look_at(follow_node.global_position)
