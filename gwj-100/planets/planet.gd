class_name Planet extends Node3D

signal planet_destroyed

signal stagger_reached
signal stagger_reset

signal stagger_health_changed(new_stagger_health: int)
signal max_stagger_health_changed(new_max_stagger_health: int)
signal current_health_changed(new_current_health: int)
signal max_health_changed(new_max_health: int)

@export var planet_data: PlanetData = null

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
			reset_stagger()

var _stagger_max_health: int = 100:
	set(value):
		_stagger_max_health = value
		max_stagger_health_changed.emit(_stagger_max_health)

@onready var planet_mesh: MeshInstance3D = %PlanetMesh

func take_damage(damage: int, stagger_damage: int) -> void:
	_current_health -= damage
	_current_stagger_health += stagger_damage

func reset_stagger() -> void:
	_current_stagger_health = 0
	stagger_reset.emit()
