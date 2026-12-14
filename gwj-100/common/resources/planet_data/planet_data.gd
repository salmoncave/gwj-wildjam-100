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
