extends Label3D
# Instructions Label

var message_id: int = 0

func _ready() -> void:
	hide()

func show_instruction(message: String, duration: float = 4.0) -> void:
	message_id += 1
	var current_id = message_id

	self.text = message
	self.visible = true

	await get_tree().create_timer(duration).timeout
	
	# Skip hiding label if there is a newer message that is then being displayed
	if current_id == message_id:
		self.visible = false
