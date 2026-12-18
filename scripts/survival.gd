extends Node

signal stats_changed(health, hunger, thirst)
signal player_died

var health := 100.0
var hunger := 100.0
var thirst := 100.0

var hunger_rate := 0.15
var thirst_rate := 0.25

var elapsed := 0.0

func _process(delta):
    elapsed += delta
    if elapsed >= 1.0:
        elapsed = 0.0
        update_survival()

func update_survival():
    hunger = maxf(0.0, hunger - hunger_rate)
    thirst = maxf(0.0, thirst - thirst_rate)

    if hunger <= 0:
        health -= 1.0
    if thirst <= 0:
        health -= 2.0

    health = clampf(health, 0.0, 100.0)
    stats_changed.emit(health, hunger, thirst)

    if health <= 0:
        player_died.emit()

func take_damage(amount: float):
    health = maxf(0.0, health - amount)
    stats_changed.emit(health, hunger, thirst)
    if health <= 0:
        player_died.emit()

func heal(amount: float):
    health = minf(100.0, health + amount)
    stats_changed.emit(health, hunger, thirst)

func eat(amount: float):
    hunger = minf(100.0, hunger + amount)
    stats_changed.emit(health, hunger, thirst)

func drink(amount: float):
    thirst = minf(100.0, thirst + amount)
    stats_changed.emit(health, hunger, thirst)
