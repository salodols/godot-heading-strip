extends Node2D
## This script belongs only to the example. Your game calls face_vector().

@onready var tug = $Tug
var direction := Vector2.RIGHT
var free_turn := true
var time := 0.0

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion or event is InputEventMouseButton:
        direction = event.position - tug.position
        free_turn = false
    if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
        free_turn = not free_turn

func _process(delta: float) -> void:
    time += delta
    var arrows := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    if not arrows.is_zero_approx():
        direction = arrows
        free_turn = false
    elif free_turn:
        direction = Vector2.from_angle(time * 1.4)
    if direction.length_squared() > 0.0:
        tug.face_vector(direction.normalized())
    queue_redraw()

func word(value: String, x: int, y: int, sz: int, ink: Color) -> void:
    draw_string(ThemeDB.fallback_font, Vector2(x, y), value, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, ink)

func _draw() -> void:
    var sun := Color("#ffd978")
    var ink := Color("#11243a")
    var foam := Color("#c1f5e1")
    draw_rect(Rect2(0,0,800,464), ink)
    draw_rect(Rect2(0,63,800,327), Color("#1b4858"))
    word("Heading Strip", 28, 41, 28, foam)
    word("GODOT   /   2D", 637, 39, 19, sun)
    for i in 16:
        var rim := Vector2.from_angle(i * TAU / 16.0)
        var at := Vector2(225, 225)
        var selected: bool = tug != null and i == tug.frame
        draw_line(at + rim * 131, at + rim * 144, sun if selected else Color("#589692"), 5.0 if selected else 2.0)
    if tug == null:
        return
    draw_arc(tug.position, 125, 0, TAU, 96, Color("#306575"), 1.5)
    word("VIEW   %02d   /   16" % (tug.frame + 1), 441, 158, 19, sun)
    word("%05.1f°" % (22.5 * tug.frame), 437, 239, 64, Color("#f0fbf9"))
    word("Clockwise from right", 441, 292, 20, foam)
    word("Move the pointer or use the arrow keys.", 27, 435, 19, foam)
    word("Space    " + ("Pause" if free_turn else "Spin"), 638, 435, 18, sun)
