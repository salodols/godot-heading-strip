# Heading Strip for Godot 4

Turn a velocity or aim vector into the nearest frame of a one-row PNG. The included 16-view tugboat turns toward the pointer and holds its last direction when input stops. Try it without installing an editor plugin.

## Check a strip before you import it

[Open the direction calculator](https://sprite-ferry.gonzalodbruno.workers.dev/godot-direction-calculator) · [Download the offline ZIP](https://github.com/salodols/godot-heading-strip/releases/download/calculator-v1.0.0/Heading-Strip-Calculator.zip) · [Source](tools/heading-strip.html)

Try **Right → Down → Left → Up** on the tug. The frames should be **0 → 4 → 8 → 12**. Open your own one-row PNG, check the suggested frame count and set the direction of frame 0. If right looks correct but up points down, change the frame order. Copy the settings as a reference for the Inspector. The calculator runs in the browser and keeps your image on your device.

For a car with 32 directions, each view spans 11.25°. Even a correctly aligned sprite can point up to 5.625° away from its movement when snapping to the nearest frame. The calculator includes a GDScript example for steering along the visible heading. The add-on itself leaves your velocity alone.

### Does your character walk sideways or spin in place?

Read the first row from left to right. If the character turns, the columns are directions and Heading Strip can use that row on its own. If the feet move while the character keeps facing the same way, the columns are animation frames. Use an `AnimatedSprite2D` with a separate animation for each direction.

For example, a 512 × 512 sheet with eight columns and eight rows has 64 × 64 cells. In Godot, add the eight cells in the **third row** to one animation. At 8 FPS it should take one second to loop. Selecting the third *column* instead cycles through all the directions.

[Try the free walk cycle checker and Buoy sample](https://sprite-ferry.gonzalodbruno.workers.dev/godot-walk-cycle). The PNG stays in your browser. The separate sample has its own license and works without this add-on. The page also identifies an optional affiliate link for rendering animated 3D models.

## Run the example

Copy `addons/heading_strip` into a Godot 4.8 project. Open `addons/heading_strip/example/Preview.tscn` and press F6. Move the pointer or press the arrow keys to select a direction. Press Space to switch between manual control and automatic turning.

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

## Calibrate a strip that starts at an angle

If the vehicle seems to slide sideways, check the first view. The [free camper sample](https://sprite-ferry.gonzalodbruno.workers.dev/#sample) starts 35° clockwise from right. To test it locally in Godot 4.8, take just `Camper32.png` from the ZIP. Leave the separate animated turntable aside.

1. Put the PNG on a Sprite2D with `heading_strip.gd`. Set **Hframes** to **32**, **Vframes** to **1** and leave **Region** off. Each cell should be 96 × 96 pixels.
2. Set **First Heading Degrees** to **35** and enable **Clockwise**.
3. Move **Heading Degrees** through the four values below. Check the headlights and the zero-based **Frame** number.

| Heading Degrees | Headlights point | Frame |
| ---: | --- | ---: |
| 0 | Right | 29 |
| 90 | Down | 5 |
| 180 | Left | 13 |
| 270 | Up | 21 |

Each step covers 11.25°. Frame 29 points at 361.25°, just 1.25° past right. If right and left look correct but down and up are swapped on your own strip, reverse the **Clockwise** setting.

The camper is for local evaluation only and has its own terms. You can also [preview your own OBJ and save one free frame](https://sprite-ferry.gonzalodbruno.workers.dev/). A single frame lets you check the silhouette. For steering, use a full strip from your renderer or the optional 8- or 32-view export in Sprite Ferry.

## How the sample was made

A procedural harbor tug was rendered into a 1536 × 96 PNG with [Sprite Ferry](https://spriteferry.itch.io/sprite-ferry), a separate paid OBJ converter. Use any sprite exporter that produces a horizontal strip. The included scene and script work on their own.

## Compatibility and license

Tested with Godot 4.8 Standard on Windows. The Godot engine is not included. The script, example scene, documentation and tugboat strip are provided under the [MIT License](LICENSE). Keep the copyright and permission notice in redistributed copies.

## AI disclosure

OpenAI Codex wrote the GDScript, the example scene, tests and documentation. It also wrote the code that builds the sample tugboat model and the renderer used to produce the 16 illustrated directions. The included PNG is a render of that model. Neither the model generator nor the commercial converter is distributed here.
