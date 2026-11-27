@icon("res://assets/bullet.svg")
class_name Bullet extends Area2D

@onready var timer: Timer = $Timer
@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer

var speed := 1200.0

func _process(delta: float) -> void:
	position += Vector2(speed, 0).rotated(rotation) * delta
	var screen_width := get_viewport_rect().size.x
	var screen_height := get_viewport_rect().size.y
	position.x = wrapf(position.x, 0, screen_width)
	position.y = wrapf(position.y, 0, screen_height)


func _ready() -> void:
	area_entered.connect(_on_area_entered)
	timer.timeout.connect(queue_free)  # Bullets have a finite lifespan
	audio_stream_player.play()


func _on_area_entered(_other_area: Area2D) -> void:
	# Just make the bullet disappear
	queue_free()
