class_name PlanetProjectile extends Projectile

func _physics_process(delta: float) -> void:
	rotation.y += mesh_instance_3d.rotation.x * delta
	position.y += mesh_instance_3d.rotation.y * delta

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		var player := area.owner as Player
		player.take_damage(damage)
		queue_free()
