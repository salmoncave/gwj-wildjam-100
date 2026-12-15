class_name PlanetProjectile extends Projectile



func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		var player := area.owner as Player
		player.take_damage(damage)
		queue_free()
