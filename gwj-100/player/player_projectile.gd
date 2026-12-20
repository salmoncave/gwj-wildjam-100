class_name PlayerProjectile extends Projectile

const STAGGER_DAMAGE_NORMAL: int = 2
const STAGGER_DAMAGE_WEAKSPOT: int = 25

var weakspot_hit: bool = false
var target: Planet

@export var sfx_hit: Array[AudioStream]

func _physics_process(delta: float) -> void:
	if target:
		global_position = global_position.move_toward(target.global_position, delta * speed)

func _on_area_3d_area_entered(area: Area3D) -> void:
	if area is WeakspotArea:
		var weakspot := area as WeakspotArea
		weakspot.hit()
		#weakspot_hit = true
		#area.queue_free()
		#target.consume_weakpoint()
		return
	
	if area.owner is Planet:
		var planet := area.owner as Planet
		
		#if weakspot_hit:
			#planet.take_damage(damage, STAGGER_DAMAGE_WEAKSPOT)
		#else:
		var collision_position = self.global_position
		#print(collision_position)
		planet.take_damage(damage, STAGGER_DAMAGE_NORMAL, collision_position)
		AudioManager.spawn_sound_emitter(sfx_hit.pick_random(), self.global_position, 2.0, 0.90, 1.20)
		queue_free()
