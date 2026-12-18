extends Node

@export var interaction_distance := 3.5
@export var attack_damage := 1

func find_target(player: Node3D) -> Node:
    var space = player.get_world_3d().direct_space_state
    var origin = player.global_position + Vector3.UP * 1.4
    var forward = -player.global_transform.basis.z

    var query = PhysicsRayQueryParameters3D.create(
        origin,
        origin + forward * interaction_distance
    )
    query.exclude = [player.get_rid()]

    var result = space.intersect_ray(query)
    if result.is_empty():
        return null

    return result.collider

func interact(player: Node3D) -> bool:
    var target = find_target(player)
    if target == null:
        return false

    if target.has_method("collect"):
        target.collect()
        return true

    if target.has_method("chop"):
        target.chop(1)
        return true

    return false

func attack(player: Node3D) -> bool:
    var target = find_target(player)
    if target == null:
        return false

    if target.has_method("take_damage"):
        target.take_damage(attack_damage)
        return true

    if target.has_method("hit"):
        target.hit(attack_damage)
        return true

    return false
