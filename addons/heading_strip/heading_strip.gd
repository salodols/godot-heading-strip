@tool
extends Sprite2D
## Show the nearest direction from a single row of a PNG sprite sheet.
## The script uses the Sprite2D Hframes property. Vframes must be one.
## Call face_vector(velocity) from a controller. Idle input preserves the pose.

## Direction represented by the first frame in screen coordinates.
## Zero degrees is right. Ninety degrees is down.
@export_range(-360.0, 360.0, 0.1) var first_heading_degrees := 0.0:
    set(value):
        first_heading_degrees = value
        refresh_pose()

## Enable when successive frames turn clockwise in screen coordinates.
@export var clockwise := true:
    set(value):
        clockwise = value
        refresh_pose()

## Move this slider to preview direction changes in the inspector.
@export_range(-360.0, 360.0, 0.1) var heading_degrees := 0.0:
    set(value):
        heading_degrees = value
        refresh_pose()

## Ignore velocity vectors with a magnitude at or below this threshold.
@export_range(0.0, 100.0, 0.05, "or_greater") var dead_zone := 0.0

## Keep the current frame a little beyond each boundary to avoid flicker.
## Measured in fractions of a frame, from zero to one quarter.
@export_range(0.0, 0.25, 0.01) var hysteresis := 0.05


func _ready() -> void:
    if Engine.is_editor_hint() and not texture_changed.is_connected(_recheck_texture):
        texture_changed.connect(_recheck_texture)
    refresh_pose()


func _recheck_texture() -> void:
    update_configuration_warnings()
    refresh_pose()


func _get_configuration_warnings() -> PackedStringArray:
    var warnings := PackedStringArray()
    if not texture:
        warnings.append("Set Texture to a transparent PNG strip.")
    if hframes < 2:
        warnings.append("Set Hframes to the number of views in the strip.")
    elif texture and texture.get_width() % hframes != 0:
        warnings.append("The strip width must be a multiple of Hframes.")
    if vframes != 1 or region_enabled:
        warnings.append("Use one row with Region disabled.")
    if flip_h or flip_v:
        warnings.append("Flipping the sprite changes the visible heading.")
    return warnings


## Select the closest view for a heading in radians. Midpoints round
## toward the next frame in strip order, including across the seam.
func frame_for(angle: float) -> int:
    if not is_finite(angle) or hframes < 2:
        return 0
    var turns := (angle - deg_to_rad(first_heading_degrees)) / TAU
    var index := fposmod(turns if clockwise else -turns, 1.0) * hframes
    return floori(index + 0.5 + 0.0000001) % hframes


## Use when changing Hframes in code, or when an exact snap is wanted.
func refresh_pose() -> void:
    if is_inside_tree() and vframes == 1 and not region_enabled:
        frame = frame_for(deg_to_rad(heading_degrees))


## Pass a movement or aim vector in the unrotated sprite's local axes.
## Returns true when the visible frame actually changes.
func face_vector(direction: Vector2) -> bool:
    if not direction.is_finite() or direction.length() <= maxf(0.0, dead_zone):
        return false
    if not is_inside_tree() or hframes < 2 or vframes != 1 or region_enabled:
        return false
    var angle := direction.angle()
    var sign_dir := 1.0 if clockwise else -1.0
    var middle := deg_to_rad(first_heading_degrees) + sign_dir * TAU * frame / hframes
    var residual := absf(angle_difference(middle, angle)) * hframes / TAU
    if hysteresis > 0.0 and residual < 0.5 + minf(hysteresis, 0.25):
        return false
    var before := frame
    heading_degrees = rad_to_deg(angle)
    return frame != before
