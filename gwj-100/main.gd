extends Node

#func _physics_process(_delta: float) -> void:
	#if Input.is_action_just_pressed("ui_cancel"):
		#get_tree().quit()
