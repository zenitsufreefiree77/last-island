extends Node

signal stats_changed
signal player_died

const MAX_STAT = 100.0

var health = 100.0
var hunger = 100.0
var thirst = 100.0

var hunger_rate = 0.12
var thirst_rate = 0.20
var alive = true

func _process(delta):
    if not alive:
        return

    hunger = maxf(0.0, hunger - hunger_rate * delta)
    thirst = maxf(0.0, thirst - thirst_rate * delta)

    if hunger <= 0 or thirst <= 0:
        health = maxf(0.0, health - 2.0 * delta)

    if health <= 0:
        alive = false
        player_died.emit()

    stats_changed.emit()

func take_damage(amount: float):
    if not alive:
        return

    health = clampf(health - amount, 0, MAX_STAT)
    stats_changed.emit()

    if health <= 0:
        alive = false
        player_died.emit()

func heal(amount: float):
    if alive:
        health = clampf(health + amount, 0, MAX_STAT)
        stats_changed.emit()

func eat(amount: float):
    if alive:
        hunger = clampf(hunger + amount, 0, MAX_STAT)
        stats_changed.emit()

func drink(amount: float):
    if alive:
        thirst = clampf(thirst + amount, 0, MAX_STAT)
        stats_changed.emit()

func get_stats() -> Dictionary:
    return {
        "health": health,
        "hunger": hunger,
        "thirst": thirst
    }

func reset_survival():
    health = MAX_STAT
    hunger = MAX_STAT
    thirst = MAX_STAT
    alive = true
    stats_changed.emit()
