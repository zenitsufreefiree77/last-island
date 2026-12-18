extends Control

var layout: VBoxContainer

func _ready():
    var panel = PanelContainer.new()
    panel.position = Vector2(20, 20)
    panel.size = Vector2(350, 420)
    add_child(panel)

    layout = VBoxContainer.new()
    panel.add_child(layout)

    var title = Label.new()
    title.text = "🔨 МАСТЕРСКАЯ"
    layout.add_child(title)

    create_recipe("axe", "🪓 Каменный топор")
    create_recipe("pickaxe", "⛏ Каменная кирка")
    create_recipe("campfire", "🔥 Костёр")
    create_recipe("shelter", "🏕 Укрытие")

func create_recipe(id: String, title: String):
    var button = Button.new()
    button.text = title
    button.custom_minimum_size = Vector2(300, 55)
    layout.add_child(button)

    button.pressed.connect(func():
        if Crafting.craft(id):
            button.text = title + " ✓"
        else:
            button.text = title + " — нет ресурсов"
    )
