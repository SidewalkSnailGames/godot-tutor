# Editor tour

The Godot editor has several **panels**. Each one has a job.

A scene is made of **nodes**. A node is one piece of the scene, like a light, a camera or a box. Chapter 3 explains nodes in more detail.

- **Scene** panel (top left): the list of nodes in the open scene.
- **FileSystem** panel (bottom left): all the files in the project.
- **Inspector** panel (right): the settings of the selected node.
- **3D view** (middle): the world you are building.
- **Run buttons** (top right): they start your game.

In this chapter you will find each panel and use it once.

## Step: open-tour
type: task
check: res://addons/godot_tutor/checks/open_tour.gd

Open the practice scene.

- Find the FileSystem panel (bottom left).
- Open the `lessons` folder, then the `scenes` folder.
- Double-click `02_tour.tscn`.

Then click **Check**.

## Step: look-around
type: choice
choices: Scene | FileSystem | Inspector
answer: FileSystem
explain: FileSystem lists the files in your project. Scene lists the nodes inside one scene.
hint: The panel is bottom left, and it shows folders.

To **orbit** means to circle around what you are looking at.

**On any computer:**

- Drag the small colored axis ball in the top-right corner of the 3D view. The view orbits.
- Select a node and press F. The view moves to it, and now you can orbit around it.

**With a mouse:**

- Scroll the wheel to zoom.
- Hold the middle mouse button (press the wheel down) and drag to orbit.
- Hold the right mouse button and press W, A, S, D to fly.

**With a touchpad only:**

- Press Shift+F to start flying. Move with W, A, S, D and look around with the touchpad. Press Shift+F again to stop.
- For easier touchpad controls, open **Editor > Editor Settings**. Go to **Editors > 3D > Navigation** and set **Navigation Scheme** to **Tablet/Trackpad**. Then use two fingers on the touchpad and move around, while holding Alt to orbit, Shift to pan (slide), and Ctrl to zoom.

Try these. Then answer: which panel lists the project's files?

## Step: select-lantern
type: task
check: res://addons/godot_tutor/checks/select_lantern.gd
scene: res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn

A **node** is selected when you click it. The Inspector then shows its settings.

- In the Scene panel, click `Lantern`.

Select only that one node. Then click **Check**.

## Step: lantern-energy
type: task
check: res://addons/godot_tutor/checks/lantern_energy.gd
scene: res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn

Make the lantern brighter.

- Select `Lantern`.
- In the Inspector, find **Light**. Open it.
- Set **Energy** to `3`. Press Enter.

Then click **Check**.

## Step: run-scene
type: task
check: res://addons/godot_tutor/checks/run_tour.gd
scene: res://addons/godot_tutor/lessons/core/scenes/02_tour.tscn

Run the scene to see it as a player would.

- Press **Run Current Scene** (the button at the top right, or F6).
- A game window opens. Leave it open.
- Click **Check** in this panel.

You can close the game window (by clicking the Stop Running Project button, or the square stop button) after the check passes.

## Step: use-find-file
title: Try it: open a level
type: choice
choices: FileSystem | Scene | Inspector
answer: FileSystem
explain: Files live in the FileSystem panel. Double-click a scene file there to open it.
hint: The scene is a file, and it is not open yet.

A friend asks you to look at the level `maze.tscn`. No scene is open yet. Which panel do you use to find and open it?

## Step: use-inspector
title: Try it: too dark
type: choice
choices: Select it in the Scene panel, then change Energy in the Inspector | Rename its file in the FileSystem panel | Run the scene and click on the light
answer: Select it in the Scene panel, then change Energy in the Inspector
explain: The Scene panel picks the node, and the Inspector changes its settings. That is the same thing you did with the lantern.
hint: Remember how you made the lantern brighter.

A friend says a hallway light is too dark. How do you make it brighter?

## Step: use-run
title: Try it: does it feel right?
type: choice
choices: Run the scene and try it | Read the numbers in the Inspector again | Close the editor and open it again
answer: Run the scene and try it
explain: Running the scene shows it as a player sees it. Game makers run their scenes many times a day to test small changes.
hint: How does a player see the game?

You changed how fast a ghost moves. You want to know if the new speed feels fun. What do you do?
