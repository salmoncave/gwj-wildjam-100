class_name XPattern extends PivotPatternTemplate 


func _physics_process(delta: float) -> void:
	get_child(0).rotation.z += -delta * 5
