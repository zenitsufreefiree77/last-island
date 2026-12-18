extends Label

func _ready():
    horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    add_theme_font_size_override("font_size", 26)

func _process(_delta):
    text = "🕒 " + DayNight.get_time_string()
