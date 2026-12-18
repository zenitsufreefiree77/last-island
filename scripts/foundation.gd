extends StaticBody3D

@export var durability := 200
var max_durability := 200

func _ready():
    max_durability = durability

func take_damage(amount: int):
    if amount <= 0:
        return

    durability = maxi(0, durability - amount)
    if durability == 0:
        queue_free()

func repair(amount: int) -> bool:
    if amount <= 0 or durability >= max_durability:
        return false

    durability = mini(max_durability, durability + amount)
    return true
