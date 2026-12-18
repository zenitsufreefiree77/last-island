extends CanvasLayer

var health_label: Label
var hunger_label: Label
var thirst_label: Label

func _ready():
    create_hud()

    if not Survival.stats_changed.is_connected(update_stats):
        Survival.stats_changed.connect(update_stats)

    if not Survival.player_died.is_connected(on_player_died):
        Survival.player_died.connect(on_player_died)

    update_stats(Survival.health, Survival.hunger, Survival.thirst)

func create_hud():
    var panel = PanelContainer.new()
    panel.position = Vector2(20, 20)
    panel.custom_minimum_size = Vector2(260, 125)
    add_child(panel)

    var layout = VBoxContainer.new()
    panel.add_child(layout)

    var title = Label.new()
    title.text = "LAST ISLAND | ВЫЖИВАНИЕ"
    layout.add_child(title)

    health_label = create_stat(layout)
    hunger_label = create_stat(layout)
    thirst_label = create_stat(layout)

func create_stat(parent: VBoxContainer) -> Label:
    var label = Label.new()
    parent.add_child(label)
    return label

func update_stats(health: float, hunger: float, thirst: float):
    health_label.text = "❤️ Здоровье: %d" % int(health)
    hunger_label.text = "🍖 Голод: %d" % int(hunger)
    thirst_label.text = "💧 Жажда: %d" % int(thirst)

func on_player_died():
    var message = Label.new()
    message.text = "ВЫ ПОГИБЛИ"
    message.position = Vector2(0, 250)
    message.size = Vector2(500, 100)
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.add_theme_font_size_override("font_size", 36)
    add_child(message)
