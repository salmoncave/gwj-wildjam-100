extends Node3D

@export var curve: Curve
@export var rot_speed: float = 20.0

func _physics_process(delta: float) -> void:
	rotation_degrees.y += (delta * rot_speed)

	#pivot group
		#pivot
			#projectile
		#pivot
			#projectile

	#curve x -> pivot rotation y
	#curve y -> projectile position y
	#pivot dist -> projectile position x
