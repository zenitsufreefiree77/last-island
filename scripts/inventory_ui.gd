extends Control

var labels = {}

func _ready():
    var panel = PanelContainer.new()
    panel.position = Vector2(20, 20)
    panel.size = Vector2(260, 180)
    add_child(panel)

    var layout = VBoxContainer.new()
    panel.add_child(layout)

    var title = Label.new()
    title.text = "🎒 ИНВЕНТАРЬ"
    layout.add_child(title)

    for item in ["wood", "stone", "fiber", "food"]:
        var label = Label.new()
        labels[item] = label
        layout.add_child(label)

    Inventory.inventory_changed.connect(update_inventory)
    update_inventory()

func update_inventory():
    var names = {
        "wood": "🪵 Древесина",
        "stone": "🪨 Камень",
        "fiber": "🌿 Волокно",
        "food": "🍎 Еда"
    }

    for item in labels:
        labels[item].text = names[item] + ": " + str(Inventory.get_item(item))
