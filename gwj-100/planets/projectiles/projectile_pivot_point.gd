class_name ProjectilePivotPoint extends Marker3D

@export var projectile_dist_meters: float
@export var speed: float
@onready var projectile: PlanetProjectile = $Projectile


func _ready() -> void:
	await get_child(0).ready
	spawn_projectile()

func _physics_process(delta: float) -> void:
	rotation.y += (speed * delta) * delta

func spawn_projectile() -> PlanetProjectile:
	var active_projectile = projectile
	projectile.position.x = self.get_parent_node_3d().position.x
	active_projectile.timer.start(5)
	return active_projectile
