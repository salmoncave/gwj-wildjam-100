class_name PlayerCamera extends Camera3D

@export var follow_node: Node3D
@export var height_follow_offset_y := 10.0

@export var noise_speed_shake: float = 30.0
@export var noise_shake_strength: float = 60.0
@export var shake_decay_rate: float = 5.0

var noise: FastNoiseLite
var rand := RandomNumberGenerator.new()

var noise_i: float = 0.0
var shake_strength: float = 0.0

func _ready() -> void:
	rand.randomize()
	noise = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = rand.randi()

func _physics_process(_delta: float) -> void:
	RenderingServer.global_shader_parameter_set("camera_pos", self.global_position)
	#if Input.is_action_just_pressed("dash"):
		#_start_screen_shake()
	##

func _process(delta: float) -> void:
	shake_strength = lerp(shake_strength, 0.0, shake_decay_rate * delta)
	
	var offset := _get_noise_offset(delta)
	h_offset = offset.x
	v_offset = offset.y
	if follow_node:
		look_at(Vector3(0.0, height_follow_offset_y, 0.0))
		#look_at(follow_node.global_position + Vector3(0.0, height_follow_offset_y, 0.0))

func perform_screen_shakes(num_times: int, delay_seconds: float) -> void:
	for i in range(num_times):
		_start_screen_shake()
		
		await get_tree().create_timer(delay_seconds).timeout

func _start_screen_shake() -> void:
	noise.seed = rand.randi()
	shake_strength = noise_shake_strength

func _get_noise_offset(delta: float) -> Vector2:
	noise_i += delta * noise_speed_shake
	
	return Vector2(
		noise.get_noise_2d(1, noise_i) * shake_strength,
		noise.get_noise_2d(100, noise_i) * shake_strength
	)
