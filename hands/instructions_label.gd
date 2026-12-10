extends Label3D
# instructions label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func show_instruction(message: String) -> void:
	self.text = message
	self.visible = true

	await get_tree().create_timer(3.0).timeout

	self.visible = false
