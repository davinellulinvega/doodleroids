@icon("res://assets/ship.svg")
class_name Ship extends Area2D

@onready var thrust: Sprite2D = $body/thrust
@onready var marker_2d: Marker2D = $Marker2D
@onready var next_shot_timer: Timer = %next_shot_timer
@onready var engine: AudioStreamPlayer = %Engine

var bullet_scene := preload("res://bullet.tscn")
var velocity := Vector2(0.0, 0.0)
var max_linear_speed := 750.0
var accel_rate := 750.0
var rotation_speed := 3.0
var fire_rate := 3.0  # bps
var can_fire := false
var thrust_scale := Vector2(0.7, 0.7)

func _ready() -> void:
	area_entered.connect(func (_area: Area2D) -> void:
		queue_free()
	)
	thrust.scale = Vector2(0.0, 0.0)
	next_shot_timer.wait_time = 1.0 / fire_rate
	next_shot_timer.timeout.connect(func() -> void:
		can_fire = true
	)


func _process(delta: float) -> void:
	if Input.is_action_pressed("shoot") and can_fire:
		shoot()
	
	var linear_accel := Input.get_action_strength("accelerate")
	if linear_accel == 1:
		if not engine.playing:
			engine.play()
		var tween := create_tween()
		tween.tween_property(thrust, "scale", thrust_scale, 0.15)
	else:
		var tween := create_tween()
		tween.tween_property(thrust, "scale", Vector2(0.0, 0.0), 0.15)
		engine.stop()
	
	# Turn the ship
	var direction := Input.get_axis("turn_left", "turn_right")
	rotation += direction * rotation_speed * delta
	# Compute the new velocity
	velocity += Vector2(linear_accel * accel_rate * delta, 0).rotated(rotation)
	velocity = velocity.limit_length(max_linear_speed)

	# Compute the new position
	position += velocity * delta
	# Wrap position around screen
	var screen_size = get_viewport_rect().size
	position.x = wrapf(position.x, 0, screen_size.x)
	position.y = wrapf(position.y, 0, screen_size.y)


func shoot() -> void:
	can_fire = false
	var bullet := bullet_scene.instantiate()
	bullet.scale = Vector2(0.0, 0.0)
	get_tree().get_root().add_child(bullet)
	bullet.position = marker_2d.global_position
	bullet.rotation = marker_2d.global_rotation
	var tween := create_tween()
	tween.tween_property(bullet, "scale", Vector2(1.0, 1.0), 0.15)
	next_shot_timer.start()
