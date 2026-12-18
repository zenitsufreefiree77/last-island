extends StaticBody3D

signal destroyed

@export var piece_type := "foundation"
@export var durability := 150
@export var max_durability := 150

var owner_id := 1

func _ready():
    max_durability = durability

func take_damage(amount: int):
    if amount <= 0:
        return

    durability = maxi(0, durability - amount)

    if durability == 0:
        destroyed.emit()
        queue_free()

func repair(amount: int) -> bool:
    if amount <= 0 or durability >= max_durability:
        return false

    durability = mini(max_durability, durability + amount)
    return true

func get_health_percent() -> float:
    if max_durability <= 0:
        return 0.0

    return float(durability) / float(max_durability) * 100.0
