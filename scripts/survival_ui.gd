extends Control

var bars = {}

func _ready():
    var panel = PanelContainer.new()
    panel.position = Vector2(20, 20)
    panel.size = Vector2(280, 190)
    add_child(panel)

    var layout = VBoxContainer.new()
    panel.add_child(layout)

    create_bar(layout, "health", "❤️ Здоровье")
    create_bar(layout, "hunger", "🍖 Голод")
    create_bar(layout, "thirst", "💧 Жажда")

    Survival.stats_changed.connect(update_stats)
    update_stats()

func create_bar(parent, id, title):
    var label = Label.new()
    label.text = title
    parent.add_child(label)

    var bar = ProgressBar.new()
    bar.max_value = 100
    bar.value = 100
    bar.custom_minimum_size = Vector2(240, 18)
    parent.add_child(bar)

    bars[id] = bar

func update_stats():
    var stats = Survival.get_stats()

    for id in bars:
        bars[id].value = stats[id]
