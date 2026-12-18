class_name Earth extends Planet

#@onready var projectile_spawner: ProjectileSpawner = $ProjectileSpawner
@onready var pringle_projectile_spawner: PringleProjectileSpawner = $PringleProjectileSpawner

func _ready() -> void:
	super()
	#projectile_spawner.start_spawning(4)
	pringle_projectile_spawner.spawn_timer.start(.5)

#func _physics_process(delta: float) -> void:
	#if Input.is_action_just_released("ui_select"):
				#projectile_spawner.stop_spawning()
