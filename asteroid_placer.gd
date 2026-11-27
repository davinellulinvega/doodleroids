extends Node2D

@onready var timer: Timer = $Timer
@onready var score_label: RichTextLabel = %Score

var ast_scene := preload("res://asteroid.tscn")
var asteroid_counter := 0
var impact_sound := preload("res://assets/impact.wav")
var min_speed := 50.0
var max_speed := 250.0
var score := 0


func _ready() -> void:
	# Connect signals
	timer.timeout.connect(_on_timer_timeout)
	child_exiting_tree.connect(_on_asteroid_collision)
	score_label.text = "Score: " + str(score)
	
	# Place some initial asteroids
	for i in range(6):
		place_asteroid()


func _on_asteroid_collision(parent_ast: Node) -> void:
	# Ignore non-asteroid children
	if not parent_ast.is_in_group("Asteroid"):
		return
	
	# Update score
	if parent_ast.size == 1:
		score += 100
	elif parent_ast.size == 2:
		score += 50
	else:
		score += 1
	score_label.text = "Score: " + str(score)
	
	# Play collision sound
	var player := AudioStreamPlayer.new()
	add_child.call_deferred(player)
	player.stream = impact_sound
	player.ready.connect(player.play)

	
	# Remove an asteroid from the total count
	asteroid_counter -= 1

	# Small asteroids do not spawn pieces
	if parent_ast.size == 0:
		return

	# Break in piece(s)
	var nb_pieces := 2 if asteroid_counter < 26 else 1
	for i in range(nb_pieces):
		var child: Area2D = ast_scene.instantiate()
		# Add the child here to trigger its `_ready()` function
		# Then set its parameters. Otherwise, weird stuff happens
		# `call_deferred()` needed since tree not in a stable state
		add_child.call_deferred(child)
		# Decrease the child's size
		child.size = parent_ast.size - 1
		child.scale = parent_ast.scale * 0.75
		# Child inherits parent's position and speed
		child.position = parent_ast.global_position
		var desired_speed := randf_range(min_speed, parent_ast.velocity.length())
		var parent_dir: float = parent_ast.velocity.angle()
		# But continues at a different angle
		if i % 2 == 0:
			child.velocity = Vector2(1.0, 0).rotated(parent_dir + randf_range(PI/8, PI/4)) * desired_speed
		else:
			child.velocity = Vector2(1.0, 0).rotated(parent_dir + randf_range(-PI/8, -PI/4)) * desired_speed
		# Add an asteroid to the total count
		asteroid_counter += 1


func _on_timer_timeout() -> void:  # timer.timeout signal
	# Limit the number of asteroids on screen at anytime
	if asteroid_counter >= 26:
		return
	place_asteroid() 


func place_asteroid() -> void:
	# Create a new asteroid
	var asteroid: Asteroid = ast_scene.instantiate()
	# Add it to the tree here to trigger its `_ready()` function
	add_child(asteroid)
	
	# Set random travel direction and speed
	var desired_speed := randf_range(min_speed, max_speed)
	var desired_dir := randf_range(0.0, 2 * PI)
	var desired_vel: Vector2 = Vector2(1.0, 0).rotated(desired_dir) * desired_speed
	asteroid.velocity = desired_vel
	# Rotate the asteroid in the direction of movement
	asteroid.rotation = desired_vel.angle()
	# Set random starting position
	asteroid.position = Vector2(randf_range(0, get_viewport_rect().size.x), randf_range(0, get_viewport_rect().size.y))
	asteroid_counter += 1
