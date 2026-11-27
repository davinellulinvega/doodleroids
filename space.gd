extends Node2D

@onready var audio_stream_player: AudioStreamPlayer = %AudioStreamPlayer
@onready var ship_placer: Node2D = $ShipPlacer
@onready var asteroid_placer: Node2D = $AsteroidPlacer
@onready var end_screen: Control = %EndScreen
@onready var button: Button = %Button
@onready var rich_text_label: RichTextLabel = $EndScreen/VBoxContainer/RichTextLabel

func _ready() -> void:
	# Play the background music
	audio_stream_player.play()
	ship_placer.dead.connect(func() -> void:
		end_screen.visible = true
		rich_text_label.text = "Score: " + str(asteroid_placer.score)
	)
	button.pressed.connect(func() -> void:
		get_tree().quit()
	)
