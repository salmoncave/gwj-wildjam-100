class_name PlanetProjectile extends Projectile

func _physics_process(delta: float) -> void:
	rotation_degrees.y += mesh_instance_3d.rotation.x * speed * delta
	mesh_instance_3d.position.y +=  mesh_instance_3d.rotation.y * speed * delta
	
	if (mesh_instance_3d.position.y > Player.static_y_clamp_ud_meters || 
		mesh_instance_3d.position.y < -Player.static_y_clamp_ud_meters):
		queue_free()

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		var player := area.owner as Player
		player.hit_player()
		queue_free()
