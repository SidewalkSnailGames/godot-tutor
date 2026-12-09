# First script
cleanup: res://addons/godot_tutor/lessons/core/scenes/beetle.gd

A **script** is a text file of instructions for a node. Godot scripts use a language called **GDScript**.

To **attach** a script means to connect it to one node. That node then follows the instructions.

`print` is an instruction that writes text to the **Output** panel (at the bottom of the editor). It is the easiest way to see what your code does.

In this chapter you will attach a script to a beetle and make it print.

## Step: attach-script
type: task
check: res://addons/godot_tutor/checks/attach_script.gd
scene: res://addons/godot_tutor/lessons/core/scenes/04_script.tscn

Give the beetle a script.

- Click **Open scene** below.
- In the Scene panel, select `Beetle`.
- Attach a script to it by doing either of the following:
    - Click the **Attach Script** button (a small scroll icon at the top of the Scene panel).
    - Right-click on the node and click on **Attach Script**.
- Keep the default path `res://addons/godot_tutor/lessons/core/scenes/beetle.gd`.
- Click **Create**.

Then click **Check**.

## Step: hello-ready
type: task
check: res://addons/godot_tutor/checks/hello_ready.gd
scene: res://addons/godot_tutor/lessons/core/scenes/04_script.tscn
run: true

First, notice that Godot switched you from the **3D** view/tab to the **Script** editor/view. At the top of the Godot window, the Script tab should be highlighted in blue.

A **function** is a block of code with a name. `_ready()` is a function (note how in front of it, it says `func`). Godot runs the `_ready()` function **once**, when the node "enters" the game. You can think of "entering" as in Godot has initialized and added the node to the scene tree.

<details>
<summary>What is a function?</summary>

Think of a function like a named command. You call functions all the time! By pressing the "on" button on the remote control, you "call the turn_on_tv() function," which turns on the tv. Now, imagine this. Let's say a remote control allows you to customize and make your own commands or functions. Maybe every time you turn to Netflix, you want to perform the following commands:

```
func my_custom_go_to_netflix_command():
    turn_to("netflix")  (turn to Netflix)
    open_settings()     (open settings)
    go_to("audio_settings") (go to audio settings)
    switch_audio_mode("theater_mode") (switch audio mode to theater mode)
    If the TV is muted, unmute()
    If volume higher than 5, lower_volume() until it's 5
    Otherwise, if volume is lower than 5, raise_volume() until it's 5
```

What does this say? Well, we've created a command/function and named it "my_custom_go_to_netflix_command()". What does it do? It does 1. Turn to Netflix, 2. Open settings, 3. Go to audio settings, 4. Switch audio mode to theater mode, 5. Unmute() if the TV is muted, 6. Lower or raise volume until it's 5. It's a great and convenient 1-step function that does all that and get you automatically set up for a nice, Friday movie night. This, as opposed to you manually doing all those 6 steps yourself.

In our case, Godot allows us to customize the `_ready()` function. It says, "Hey, you can define and customize it however you want. I'm just gonna call that function when this node (Beetle, in our case) gets added to the scene tree."

We will see more practical examples of why it's not just convenient, but sometimes almost necessary, to have this function down the line :)

</details>

- Find the line that starts with `func _ready()`.

`pass` means "do nothing". Godot puts it there so the empty function is still valid code. Feel free to remove that line, wait for a second or two, then notice how the line that starts with `func _ready()` is now highlighted red; GDScript expects a function to contain some code, or to have `pass` inside it.

- On the line below it, replace the word `pass` with `print("Hello, Beetle!")`. Keep the indent (the space at the start of the line). If you lose the indent, delete all the spaces in front of the line, then press Tab.

The quotes `"` around `Hello, Beetle!` mark it as text to print, not code.

- Press Ctrl+S to save.

You should run the current scene with the movie clip play icon (or F6), not the play icon, and notice how at the bottom in the terminal window, it says "Hello, Beetle!".

Then click **Check**. The panel runs your scene and reads what it printed.

## Step: tick-process
type: task
check: res://addons/godot_tutor/checks/tick_process.gd
scene: res://addons/godot_tutor/lessons/core/scenes/04_script.tscn
run: true

`_process(delta)` is a function that Godot runs **on every frame**. `delta` is the time since the last frame, in seconds.

- Find the line that starts with `func _process(delta)` in your script.
- Replace its `pass` with `print("tick")`.
- Press Ctrl+S to save.

You should again run the current scene now, and notice that in the terminal window, it will keep printing "tick" as long as the game is running. Then stop it, and scroll up on the terminal window. Did you find the first print of "Hello, Beetle!"?

Click **Check**, which will check that the scene runs for 10 frames and printed "tick" every frame.

## Step: ready-or-process
type: choice
choices: _ready runs once, _process runs every frame | _process runs once, _ready runs every frame | Both run once | Both run every frame
answer: _ready runs once, _process runs every frame
explain: Use _ready for set-up that happens one time. Use _process for things that change every frame.
hint: Remember how many ticks you saw, and how many hellos.

Which sentence is true?

## Step: use-ready
title: Try it: set up once
type: choice
choices: _ready | _process
answer: _ready
explain: Picking a colour is set-up that only needs to happen once, when the ghost enters the game.
hint: How many times should the colour be picked?

When a ghost appears, it should pick a random colour **one time**. Which function should hold that code?

## Step: use-process
title: Try it: keep crawling
type: choice
choices: _process | _ready
answer: _process
explain: Crawling is a small move that has to happen again and again, so it goes in the function that runs every frame.
hint: Does crawling happen once, or all the time?

A beetle should keep crawling forward a little bit, the whole time the game runs. Which function should hold that code?

## Step: use-delta
title: Try it: fast and slow computers
type: choice
choices: The beetle moves faster on the fast computer | The beetle moves at the same speed on both | The beetle does not move at all
answer: The beetle moves faster on the fast computer
explain: More frames means more moves. Multiplying by `delta` (the time since the last frame) fixes this: each move then gets smaller when frames come faster, so the speed is the same everywhere.
hint: How many times does _process run on each computer?

In `_process`, a beetle moves 1 unit every frame. A fast computer runs 120 frames each second. A slow one runs 30. What happens?
