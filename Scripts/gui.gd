extends CanvasLayer

@onready var personnage1: CharacterBody2D = $"../Personnage"
@onready var stamina_bar1: ProgressBar = $StaminaBar
@onready var label1: Label = $StaminaBar/Label

@onready var personnage2: CharacterBody2D = $"../personnage2"
@onready var stamina_bar2: ProgressBar = $StaminaBar2
@onready var label2: Label = $StaminaBar2/Label

func _ready() -> void:
	# Initialisation des barres
	stamina_bar1.value = personnage1.stamina
	label1.text = str(int(personnage1.stamina), " ⚡")
	stamina_bar2.value = personnage2.stamina
	label2.text = str(int(personnage2.stamina), " ⚡")

	# Connexion aux signaux
	personnage1.connect("stamina_changed", Callable(self, "_on_personnage1_stamina_changed"))
	personnage2.connect("stamina_changed", Callable(self, "_on_personnage2_stamina_changed"))

func _on_personnage1_stamina_changed(stamina: float) -> void:
	stamina_bar1.value = stamina
	label1.text = str(int(stamina), " ⚡")

func _on_personnage2_stamina_changed(stamina: float) -> void:
	stamina_bar2.value = stamina
	label2.text = str(int(stamina), " ⚡")
