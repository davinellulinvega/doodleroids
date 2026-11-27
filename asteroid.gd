@icon("res://assets/asteroid.svg")
class_name Asteroid extends Area2D

var size := 2  # 2->big, 1->medium, and 0->small
var velocity := Vector2(0.0, 0.0)


func _ready() -> void:
	area_entered.connect(func (_area: Area2D) -> void:
		queue_free()
	)


func _process(delta: float) -> void:
	position += delta * velocity
	var screen_width := get_viewport_rect().size.x
	var screen_height := get_viewport_rect().size.y
	position.x = wrapf(position.x, 0, screen_width)
	position.y = wrapf(position.y, 0, screen_height)
