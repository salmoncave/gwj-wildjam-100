class_name WeakspotArea extends Area3D

const ALBEDO_MAX_HP := Color(1.0, 0.0, 0.0, 0.15)
const ALBEDO_MED_HP := Color(1.0, 0.0, 0.0, 0.3)
const ALBEDO_LOW_HP := Color(1.0, 0.0, 0.0, 0.45)

signal weakpoint_broken

var weakpoint_health: int = 3

@export var sfx_hit: AudioStream
@export var sfx_shatter: AudioStream

@onready var collision_shape_3d: CollisionShape3D = %CollisionShape3D
@onready var weakspot_background: MeshInstance3D = %WeakspotBackground
@onready var weakspot_outline: MeshInstance3D = %WeakspotOutline



#func _ready() -> void:
	#_set_texture_albedo(ALBEDO_MAX_HP)

func hit() -> void:
	AudioManager.spawn_sound_emitter(sfx_hit, self.global_position, 2.0, 0.9, 1.1)
	weakpoint_health -= 1
	
	if weakpoint_health == 1:
		_set_texture_albedo(ALBEDO_LOW_HP)
	else:
		_set_texture_albedo(ALBEDO_MED_HP)
	
	if weakpoint_health <= 0:
		AudioManager.spawn_sound_emitter(sfx_shatter, self.global_position, 10.0, 0.9, 1.1)
		weakpoint_broken.emit()
		queue_free()

func resize_for_planet(planet_radius: float) -> void:
	#25 based off earth, where the weakpoints were created
	var relative_scale := planet_radius / 25.0
	var new_scale := Vector3.ONE * relative_scale
	
	weakspot_outline.scale = new_scale
	weakspot_background.scale = new_scale
	collision_shape_3d.scale = new_scale

func _set_texture_albedo(color: Color) -> void:
	weakspot_background.mesh.material.set_shader_parameter('line_color', color)
