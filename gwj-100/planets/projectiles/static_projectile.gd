class_name StaticProjectile extends Projectile

signal projectile_destroyed(projectile: StaticProjectile)

func enable_projectile() -> void:
	#visible = true
	_toggle_process_mode.call_deferred(true)
	collision_shape_3d.disabled = false

func disable_projectile() -> void:
	#visible = false
	_toggle_process_mode.call_deferred(false)
	collision_shape_3d.disabled = true

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		var player := area.owner as Player
		player.hit_player()
		projectile_destroyed.emit(self)
		queue_free()

func _toggle_process_mode(toggle: bool) -> void:
	if toggle:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
