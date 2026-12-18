class_name PlanetProjectile extends Projectile

signal projectile_timed_out_or_collided(projectile: PlanetProjectile)

var lifetime_seconds: float = 0.0
var elapsed_time: float = 0.0

func _physics_process(delta: float) -> void:
	elapsed_time += delta
	
	if elapsed_time >= lifetime_seconds:
		projectile_timed_out_or_collided.emit(self)
	
	rotation_degrees.y += mesh_instance_3d.rotation.x * speed * delta
	mesh_instance_3d.position.y +=  mesh_instance_3d.rotation.y * speed * delta
	
	if (mesh_instance_3d.global_position.y > Player.static_y_clamp_ud_meters || 
		mesh_instance_3d.global_position.y < -Player.static_y_clamp_ud_meters):
		projectile_timed_out_or_collided.emit(self)

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		var player := area.owner as Player
		player.hit_player()
		projectile_timed_out_or_collided.emit(self)
