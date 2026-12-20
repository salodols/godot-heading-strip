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
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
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

func _frame_heading(index: int) -> float:
    var step := 360.0 / float(tug.hframes)
    var turn := step if tug.clockwise else -step
    return fposmod(float(tug.first_heading_degrees) + turn * index, 360.0)

func _draw() -> void:
    var sun := Color("#ffd978")
    var ink := Color("#11243a")
    var foam := Color("#c1f5e1")
    draw_rect(Rect2(0,0,800,464), ink)
    draw_rect(Rect2(0,63,800,327), Color("#1b4858"))
    word("Heading Strip", 28, 41, 28, foam)
    word("GODOT   /   2D", 637, 39, 19, sun)
    if tug == null:
        return
    var at: Vector2 = tug.position
    for i in tug.hframes:
        var rim := Vector2.from_angle(deg_to_rad(_frame_heading(i)))
        var selected: bool = i == tug.frame
        draw_line(at + rim * 131, at + rim * 144, sun if selected else Color("#589692"), 5.0 if selected else 2.0)
    draw_arc(tug.position, 125, 0, TAU, 96, Color("#306575"), 1.5)
    var degrees := fposmod(snappedf(_frame_heading(tug.frame), 0.01), 360.0)
    word("FRAME   %02d    /    %d VIEWS" % [tug.frame, tug.hframes], 441, 158, 19, sun)
    word("%.2f°" % degrees, 437, 239, 64, Color("#f0fbf9"))
    word("Sprite angle, clockwise from right", 441, 292, 19, foam)
    word("Move the pointer or use the arrow keys.", 27, 435, 19, foam)
    word("Space    " + ("Pause" if free_turn else "Spin"), 638, 435, 18, sun)
