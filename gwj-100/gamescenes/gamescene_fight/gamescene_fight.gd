class_name GameSceneFight extends GameScene

@export var planet_data: PlanetData

var _num_sections: int = 4
var _section_degrees: float = 0.0
var player_current_section: int = 0


@onready var player_pivot: PlayerPivot = %PlayerPivot


func _ready() -> void:
	_num_sections = planet_data.num_sections
	
	planet_data.planet_health
	planet_data.stagger_health
	
	_section_degrees = 360.0 / float(_num_sections)

func _physics_process(_delta: float) -> void:
	player_current_section = _get_section_id_from_pivot_rot_deg(player_pivot.rotation_degrees.y)
	print('rotation: ', player_pivot.rotation_degrees.y)
	print('section: ', player_current_section)

func _get_section_id_from_pivot_rot_deg(pivot_rotation_degrees: float) -> int:
	return floori(pivot_rotation_degrees / _section_degrees)
