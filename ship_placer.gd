extends Node2D

signal dead

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var lifes: HBoxContainer = %Lifes

var ship_scene := preload("res://ship.tscn")
var life_texture: Resource = preload("res://assets/life.svg")
var ship_life := 3


func _ready() -> void:
	child_exiting_tree.connect(_on_ship_collision)
	place_ship()
	display_lifes()

func display_lifes() -> void:
	for child in lifes.get_children():
		child.queue_free()

	for i in range(ship_life):
		var child := TextureRect.new()
		lifes.add_child(child)
		child.texture = life_texture

func _on_ship_collision(ship_node: Node) -> void:
	# Ignore non-ship nodes
	if not ship_node.is_in_group("Ship"):
		return

	# Play explosion sound
	if audio_stream_player.playing:
		audio_stream_player.stop()
	audio_stream_player.play()
	
	# Decrease ship's life
	ship_life -= 1
	
	# Update UI
	display_lifes()
	
	# Game over
	if ship_life == 0:
		emit_signal("dead")
	else:
		# Place a new ship
		place_ship()


func place_ship() -> void:
	# Get a new ship
	var ship: Ship = ship_scene.instantiate()
	# Make it invisible
	ship.monitorable = false
	ship.monitoring = false
	ship.scale = Vector2(0.0, 0.0)
	# Add to the tree here to trigger its `_ready()` function
	add_child.call_deferred(ship)
	# Put it on the map
	var screen_w := get_viewport_rect().size[0]
	var screen_h := get_viewport_rect().size[1]
	ship.position = Vector2(screen_w / 2, screen_h / 2)
	ship.velocity = Vector2(0.0, 0.0)
	ship.rotation = PI / 2
	# Animate its reveal on screen
	var tween := create_tween()
	tween.tween_property(ship, "scale", Vector2(1.0, 1.0), 0.2)
	tween.finished.connect(func () -> void:
		ship.monitorable = true
		ship.monitoring = true
		ship.can_fire = true
	)
