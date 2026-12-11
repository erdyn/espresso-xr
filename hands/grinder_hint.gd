extends Label3D
# Place portafilter here script- grinder_hint
@export var portafilter: Node

var starting_position: Vector3
var bounce_tween: Tween

func _ready() -> void:
	starting_position = position

	bounce_tween = create_tween().set_loops()
	bounce_tween.set_trans(Tween.TRANS_SINE)
	bounce_tween.set_ease(Tween.EASE_IN_OUT)

	bounce_tween.tween_property(
		self, "position:y", starting_position.y + 0.02, 1.0
	)

	bounce_tween.tween_property(
		self, "position:y", starting_position.y, 1.0
	)

func _process(_delta: float) -> void:
	visible = portafilter.is_filter_empty() and not portafilter.in_grinder and not portafilter.busy
