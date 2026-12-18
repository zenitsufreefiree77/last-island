extends StaticBody3D

signal resource_destroyed

@export_enum("wood", "stone", "fiber") var resource_type := "wood"
@export var resource_amount := 5
@export var hits_required := 3

var current_hits := 0
var destroyed := false

func hit(amount: int = 1):
    if destroyed or amount <= 0:
        return

    current_hits += amount

    if current_hits >= hits_required:
        collect_resource()

func chop(amount: int = 1):
    hit(amount)

func take_damage(amount: int = 1):
    hit(amount)

func collect():
    collect_resource()

func collect_resource():
    if destroyed:
        return

    destroyed = true
    Inventory.add_item(resource_type, resource_amount)
    resource_destroyed.emit()
    queue_free()
