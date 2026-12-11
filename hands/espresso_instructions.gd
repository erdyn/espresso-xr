extends Label3D
# espresso instructions

var steps: Array[String] = [
	"Grind the coffee",
	"Tamp the coffee grounds",
	"Lock the portafilter",
	"Position the cup",
	"Extract the espresso"
]

var completed: Array[bool] = [
	false, false, false, false, false
]

@onready var cup = $"../Cup"
@onready var portafilter = $"../PortalifterHead"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"

func _ready() -> void:
	update_checklist()

func complete_step(step: int) -> void:
	completed[step] = true
	update_checklist()

func uncomplete_step(step: int) -> void:
	completed[step] = false
	update_checklist()

func update_checklist() -> void:
	text = "ESPRESSO PREPARATION\n\n"

	for i in range(steps.size()):
		var symbol = "☐"

		if completed[i]:
			symbol = "✓"

		text += "%s %d. %s\n" % [symbol, i + 1, steps[i]]

func reset_checklist() -> void:
	for i in range(completed.size()):
		completed[i] = false
	update_checklist()

func check_reset() -> void:
	if not completed[4]:
		return

	if cup.contains_coffee or not portafilter.is_filter_empty():
		return

	reset_checklist()

	if cup.in_position:
		complete_step(3)

	instruction.show_instruction(
		"Ready to make another espresso!\n\nPlace the portafilter in the grinder.",
		6.0
	)
