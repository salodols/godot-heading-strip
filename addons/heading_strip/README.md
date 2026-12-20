# Heading Strip for Godot 4

Turn a velocity or aim vector into the nearest frame of a one-row PNG. The included 16-view tugboat turns toward the pointer and holds its last direction when input stops. Try it without installing an editor plugin.

## Run the example

Copy `addons/heading_strip` into a Godot 4.8 project. Open `addons/heading_strip/example/Preview.tscn` and press F6. Move the pointer or press the arrow keys to select a direction. Press Space to switch between manual control and automatic turning.

## Check a turn in the preview

Press the down arrow. The 16-view tug points down at **90°** and shows **frame 04**. The frame number starts at zero, just like Frame in the Inspector.

[Compare with the eight-view car in your browser](https://sprite-ferry.gonzalodbruno.workers.dev/godot-direction-calculator#coupe). The same turn uses **frame 02**. To repeat it in Godot, save a copy of the preview scene, replace the Tug texture with the free car strip, set Hframes to 8 and press F6. Right, down, left and up should give 0, 2, 4 and 6. If down and up are reversed, switch Clockwise.

The car is a separate download with its own license. You can [try the pickup mission](https://harbour-recovery.gonzalodbruno.workers.dev/) to see the empty and loaded truck switch at the same angle. The full vehicle pack is optional.

## Use your own artwork

1. Attach `heading_strip.gd` to an unrotated Sprite2D with no other script. Assign your PNG to Texture. Set Hframes to the number of views in the strip and Vframes to 1. Keep Region disabled. For pixel art, choose Nearest filtering.
2. Select the direction shown in the first frame with First Heading Degrees. Zero points right, 90 down, 180 left and 270 up. Clear Clockwise if the strip runs in the opposite direction. Try the Heading Degrees slider.
3. Pass the current movement vector from your character script. Use local, unrotated sprite axes. If the character rotates, convert the vector to the sprite's local basis first.

```gdscript
# Inside your CharacterBody2D controller, with a child named Hull.
func _physics_process(_delta: float) -> void:
    velocity = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down") * 120.0
    $Hull.face_vector(velocity)
    move_and_slide()
```

Hysteresis controls when to switch between views. At 0.05, an eight-view boat waits an extra 2.25 degrees past a boundary before changing frames. Use zero for exact snapping. The dead zone uses your vector's units. If you normalize the input, choose a threshold below 1. After changing Hframes in code, call `refresh_pose()`.

The script handles a single strip of evenly spaced directions. It does not create missing views, handle walk cycles or require network access. The example uses its own artwork. You may remove the example directory when you are ready to use your own strip.

## How the sample was made

A procedural harbor tug was rendered into a 1536 × 96 PNG with [Sprite Ferry](https://spriteferry.itch.io/sprite-ferry), a separate paid OBJ converter. Use any sprite exporter that produces a horizontal strip. The included scene and script work on their own.

## Compatibility and license

Tested with Godot 4.8 Standard on Windows. The Godot engine is not included. The script, example scene, documentation and tugboat strip are provided under the [MIT License](LICENSE). Keep the copyright and permission notice in redistributed copies.

## AI disclosure

OpenAI Codex wrote the GDScript, the example scene, tests and documentation. It also wrote the code that builds the sample tugboat model and the renderer used to produce the 16 illustrated directions. The included PNG is a render of that model. Neither the model generator nor the commercial converter is distributed here.
