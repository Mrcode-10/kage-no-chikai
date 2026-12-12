extends Node2D


var labels : Array[Node]

func _ready() -> void:
	labels = get_tree().get_nodes_in_group("level_labels")
	change_labels_text()
	if not Controller.change_controller_signal.is_connected(change_labels_text):
		Controller.change_controller_signal.connect(change_labels_text)
	
func change_labels_text() -> void:
	match Controller.controller:
		Controller.ControllerEnum.MODERN:
			labels[0].text = "Use A and D to move"
			labels[1].text = "Left-click to attack"
			labels[2].text = "Right-click to shoot your bow"
			labels[3].text = "Press Space to jump"
			labels[4].text = "Middle-click to unleash a Power Attack!"
		Controller.ControllerEnum.CLASSIC:
			labels[0].text = "Use Left and Right Arrows to move"
			labels[1].text = "Press X to attack"
			labels[2].text = "Press C to shoot your bow"
			labels[3].text = "Press Z to jump"
			labels[4].text = "Press V to unleash a Power Attack!"
