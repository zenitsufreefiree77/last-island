extends Node3D

var sun: DirectionalLight3D
var environment: WorldEnvironment

func _ready():
    sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-45, -35, 0)
    sun.light_energy = 1.0
    add_child(sun)

    environment = WorldEnvironment.new()

    var env = Environment.new()
    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.65, 0.8)
    env.ambient_light_energy = 0.8

    environment.environment = env
    add_child(environment)

    DayNight.time_changed.connect(update_lighting)

func update_lighting(hour: float, _is_day: bool):
    var daylight = DayNight.get_daylight()

    sun.light_energy = lerpf(0.04, 1.2, daylight)

    if hour >= 17.0 or hour < 7.0:
        sun.light_color = Color(1.0, 0.55, 0.3)
    else:
        sun.light_color = Color(1.0, 0.96, 0.85)

    sun.rotation_degrees.x = -((hour - 6.0) / 24.0) * 360.0
