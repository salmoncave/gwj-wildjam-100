##Defines the various properties of a planet for the sake of [GameSceneFight]
class_name PlanetData extends Resource

##Name of the planet as a plain text string
@export var planet_name: String = 'PLANETNAME'
##Current idea is that the planets only take a single damage from regular attacks
##and a significantly larger amount from stagger attacks
@export var planet_health: int = 200
##Stagger health represents the number of hits a planet needs before it stops attacking and
##allows for a stagger animation
@export var stagger_health: int = 100
##The number of sections that a planet gets sliced into, used to determine projectile
##spawn positioning and where to place weakpoints
@export_range(2, 32, 2) var num_sections: int = 4

@export var planet_packed_scene: PackedScene
@export var planet_id: int = 0

##ALL PLAYER VALUES EARTH RELATIVE (50m) Radius
@export_group("Player", "player_")
@export_range(0.0, 360.0, 1.0) var player_custom_spawn_rot_y: float = 0.0
@export var player_projectile_speed: float = 100.0
@export var player_pivot_dist_meters: float = 50.0
@export var player_move_speed_meters: float = 20.0
@export var player_move_speed_dash_multiplier: float = 5.0
@export var player_speed_rotation_degrees: float = 40.0
@export var player_rotation_speed_dash_multiplier: float = 10.0
@export var player_y_clamp: float = 25
