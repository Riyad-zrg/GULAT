extends CanvasLayer

@onready var personnage: CharacterBody2D = $"../Personnage"
@onready var stamina_bar: ProgressBar = $StaminaBar
@onready var label: Label = $StaminaBar/Label

func _ready() -> void:
	stamina_bar.value= personnage.stamina
	label.text = str(personnage.stamina," ⚡")


func _on_personnage_stamina_changed(stamina: Variant) -> void:
	stamina_bar.value=stamina
	label.text = str(int(stamina)," ⚡")
