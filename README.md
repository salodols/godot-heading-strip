# Heading Strip for Godot 4

Turn a velocity or aim vector into the nearest frame of a one-row PNG. The included 16-view tugboat turns toward the pointer and holds its last direction when input stops. Try it without installing an editor plugin.

**[Download the runnable Godot project](https://github.com/salodols/godot-heading-strip/archive/refs/heads/main.zip)**. Unzip it, import `project.godot` in Godot 4.8 and press **F5**. Press the down arrow. You should see the tug pointing down, **Frame 04** and **90.00°**.

## Check a strip before you import it

[Open the direction calculator](https://sprite-ferry.gonzalodbruno.workers.dev/godot-direction-calculator) · [Download the offline ZIP](https://github.com/salodols/godot-heading-strip/releases/download/calculator-v1.0.0/Heading-Strip-Calculator.zip) · [Source](tools/heading-strip.html)

Try **Right → Down → Left → Up** on the tug. The frames should be **0 → 4 → 8 → 12**. Open your own one-row PNG, check the suggested frame count and set the direction of frame 0. If right looks correct but up points down, change the frame order. Copy the settings as a reference for the Inspector. The calculator runs in the browser and keeps your image on your device.

### Will more directions help my car turn?

[Steer two trucks side by side](https://sprite-ferry.gonzalodbruno.workers.dev/godot-direction-calculator#truck). At **34°**, the four-view truck still points right. The 16-view truck already faces **45°**. Drag the slider to **90°** and both point down.

[Try the car and tow truck in your browser](https://sprite-ferry.gonzalodbruno.workers.dev/godot-direction-calculator#coupe). The car starts at a **13°** steering angle. Compare the nearest sprite for the same turn.

| Directions | Sprite faces | Difference from 13° |
| ---: | ---: | ---: |
| 8 | 0° | 13° |
| 16 | 22.5° | 9.5° |
| 32 | 11.25° | 1.75° |

Choose **Load car**. The 16-view truck should stay on frame **01**. Choose **Down**, then **Unload**. The truck should stay on frame **04**. At 90° all three strips match exactly. If your sprite in Godot points up at 90°, check the starting direction and frame order before drawing more views.

Each of the 32 directions covers 11.25°, so the sprite can still point up to 5.625° away from its movement. The calculator includes a GDScript example for steering along the visible heading. The add-on itself leaves your velocity alone.

### Does your character walk sideways or spin in place?

Read the first row from left to right. If the character turns, the columns are directions and Heading Strip can use that row on its own. If the feet move while the character keeps facing the same way, the columns are animation frames. Use an `AnimatedSprite2D` with a separate animation for each direction.

For example, a 512 × 512 sheet with eight columns and eight rows has 64 × 64 cells. In Godot, add the eight cells in the **third row** to one animation. At 8 FPS it should take one second to loop. Selecting the third *column* instead cycles through all the directions.

[Try the free walk cycle checker and Buoy sample](https://sprite-ferry.gonzalodbruno.workers.dev/godot-walk-cycle). The PNG stays in your browser. The separate sample has its own license and works without this add-on. The page also identifies an optional affiliate link for rendering animated 3D models.

## Run the example

In an existing Godot 4.8 project, copy just `addons/heading_strip` if you haven't installed it yet. Open `addons/heading_strip/example/Preview.tscn` and press **F6**. Move the pointer or press the arrow keys to select a direction. Press Space to switch between manual control and automatic turning.

The GitHub preview numbers frames from zero, just like the Inspector. The gold tick marks the direction of the visible sprite. The angle can differ slightly from where you point when the nearest view is a few degrees away.

### Try the same turn with an eight-view car

1. Download **Free-Coupe.zip** from [Harbour Recovery under Download demo](https://spriteferry.itch.io/harbour-recovery#demo). Unzip it and copy `coupe.png` into the project. The image has its own license in `START-HERE.txt`.
2. Stop the GitHub preview, open `Preview.tscn` and select **Tug**. Drag the PNG onto **Texture**. Set **Hframes** to **8**, **Vframes** to **1** and **First Heading Degrees** to **0**. Keep **Clockwise** on and **Region** off.
3. Press **F6**. Try right, down, left and up. The car should show frames **0, 2, 4 and 6**. Hold right and down together to check frame **1** at **45°**.

The free car works in a finished game.

### Can I switch rows without changing direction?

Yes. Use an `AtlasTexture` to show one row at a time. Leave **Vframes** at **1** and **Region** off on the Sprite2D itself. With four directions, frame **2** points left whether the truck is empty or carrying a car.

**[Download the free four-view truck project](https://sprite-ferry.gonzalodbruno.workers.dev/Truck-4-Godot.zip)**. Unzip it, import `project.godot` in Godot 4.8 and press **F5**. Press **Left**, then **Space**. Watch the wheels as the car appears on the truck. The frame stays at **2**. The project includes Heading Strip. Its PNG has a separate license in `ART-LICENCE.txt` and can be used in finished commercial games.

<details>
<summary>Build the same row switch in your own scene</summary>

1. Get **Tow-Truck-4.zip** from [Download demo on Harbour Recovery](https://spriteferry.itch.io/harbour-recovery#demo). Copy only `tow-truck.png` next to `project.godot`. The two-row PNG has its own license in `START-HERE.txt`.
2. In a project with Heading Strip installed, create a **2D Scene** with a Node2D root. Attach the following script to that root, save the scene and press **F6**.

```gdscript
extends Node2D

const Strip = preload("res://addons/heading_strip/heading_strip.gd")
var truck := Strip.new()
var row := AtlasTexture.new()
var loaded := false

func _ready() -> void:
    row.atlas = preload("res://tow-truck.png")
    row.region = Rect2(0, 0, 384, 96)
    truck.texture = row
    truck.hframes = 4
    truck.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    truck.position = get_viewport_rect().size / 2.0
    add_child(truck)

func _process(_delta: float) -> void:
    truck.face_vector(Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down"))

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_accept"):
        loaded = not loaded
        row.region = Rect2(0, 96 if loaded else 0, 384, 96)
```

3. Press **Left** and let go. Tap **Space** to load the car, then tap it again to unload. Try the same while facing up. If the whole sheet appears, check that the truck uses `row` as its texture.

</details>

The free truck covers the four cardinal directions. For diagonal turns, [my optional vehicle pack](https://spriteferry.itch.io/harbour-recovery) includes matching 8-, 16- and 32-view strips and a playable pickup example.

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
