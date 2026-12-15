class_name Planet extends Node3D

signal planet_destroyed

signal stagger_reached
signal stagger_reset

signal stagger_health_changed(new_stagger_health: int)
signal max_stagger_health_changed(new_max_stagger_health: int)
signal current_health_changed(new_current_health: int)
signal max_health_changed(new_max_health: int)

@export var planet_data: PlanetData = null

var active_weakspot: WeakspotArea = null
var stagger_active: bool = false

@onready var weakspot_area: InstancePlaceholder = %WeakspotArea
@onready var weakspot_pivot: Node3D = %WeakspotPivot

##Counts down to zero
var _current_health: int = 100:
	set(value):
		_current_health = value
		current_health_changed.emit(_current_health)
		
		if _current_health <= 0:
			planet_destroyed.emit()

var _max_health: int = 100:
	set(value):
		_max_health = value
		max_health_changed.emit(_max_health)

##Counts up to [_stagger_max_health]
var _current_stagger_health: int = 0:
	set(value):
		_current_stagger_health = value
		stagger_health_changed.emit(_current_stagger_health)
		
		if _current_stagger_health >= _stagger_max_health:
			stagger_reached.emit()
			stagger_active = true
			reset_stagger()

var _stagger_max_health: int = 100:
	set(value):
		_stagger_max_health = value
		max_stagger_health_changed.emit(_stagger_max_health)

@onready var planet_mesh: MeshInstance3D = %PlanetMesh

func _ready() -> void:
	_spawn_weakpoint()

func take_damage(damage: int, stagger_damage: int) -> void:
	_current_health -= damage
	_current_stagger_health += stagger_damage

func reset_stagger() -> void:
	_current_stagger_health = 0
	stagger_reset.emit()

func spawn_new_weakpoint() -> void:
	if not active_weakspot:
		_spawn_weakpoint()

func consume_weakpoint() -> void:
	active_weakspot.queue_free()
	active_weakspot = null
	
	await get_tree().create_timer(0.5).timeout
	spawn_new_weakpoint()

func _spawn_weakpoint() -> void:
	var planet_mesh_radius := planet_mesh.mesh.radius as float
	var new_weakspot_instance := weakspot_area.create_instance() as WeakspotArea
	
	var rand_rotation_z := randf_range(-15.0, 15.0)
	var rand_rotation_y := randf_range(0.0, 360.0)
	
	active_weakspot = new_weakspot_instance
	
	new_weakspot_instance.position.x = planet_mesh_radius
	weakspot_pivot.rotation_degrees.z = rand_rotation_z
	weakspot_pivot.rotation_degrees.y = rand_rotation_y
	
