extends StaticBody3D

@export var durability = 100

func take_damage(amount: int):
    durability -= amount

    if durability <= 0:
        queue_free()
