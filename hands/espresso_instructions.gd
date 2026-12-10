extends Label3D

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
