extends Node3D

@export var damage = 1
@export var attack_cooldown = 0.8

var can_attack = true

func attack(target: Node3D):
    if not can_attack or target == null:
        return

    if target.has_method("chop"):
        target.chop(damage)
        can_attack = false
        await get_tree().create_timer(attack_cooldown).timeout
        can_attack = true
