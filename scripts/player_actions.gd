extends Node

var interaction: Node
var player: CharacterBody3D
var action_cooldown := 0.0

func setup(owner_player: CharacterBody3D):
    player = owner_player
    interaction = Node.new()
    interaction.set_script(load("res://scripts/player_interaction.gd"))
    add_child(interaction)

func _process(delta):
    action_cooldown = maxf(0.0, action_cooldown - delta)

func collect_action() -> bool:
    if action_cooldown > 0.0 or interaction == null:
        return false
    action_cooldown = 0.35
    return interaction.interact(player)

func attack_action() -> bool:
    if action_cooldown > 0.0 or interaction == null:
        return false
    action_cooldown = 0.5
    return interaction.attack(player)

func jump_action():
    if player != null and player.is_on_floor():
        player.velocity.y = 4.5
