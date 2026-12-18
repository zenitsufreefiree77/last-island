extends Node3D

@export var animal_scene: PackedScene

var animals = []
var spawn_positions = [
    Vector3(12, 1, 10),
    Vector3(-15, 1, 8),
    Vector3(18, 1, -12),
    Vector3(-10, 1, -17),
    Vector3(5, 1, 20),
    Vector3(-20, 1, -5)
]

func _ready():
    spawn_animals()

func spawn_animals():
    if animal_scene == null:
        return

    for position in spawn_positions:
        var animal = animal_scene.instantiate()
        animal.position = position
        add_child(animal)
        animals.append(animal)

func remove_animal(animal):
    if animals.has(animal):
        animals.erase(animal)
        animal.queue_free()
