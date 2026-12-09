# Nodes and scenes
cleanup: res://addons/godot_tutor/lessons/core/scenes/ghost.tscn

Everything in a Godot game is built from **nodes**. A node is one small piece with one job, like a light, a camera or a 3D shape.

Nodes sit in a tree. A node can have **children**, and the node above it is its **parent**. A tree of nodes saved in a file is called a **scene**.

In this chapter you will edit a small practice scene.

## Step: add-flashlight
type: task
check: res://addons/godot_tutor/checks/add_flashlight.gd

Give the player a flashlight.

- If `02_tour.tscn` is still open, close it: click its tab above the 3D view, then the **x** on that tab.
- Open `03_nodes.tscn` yourself, the same way you opened the last scene.
- In the Scene panel, right-click `Player` and choose **Add Child Node**.
- Pick `OmniLight3D` (Godot's "point light": it shines in every direction) and click **Create**.
- Rename the new node to `Flashlight`. You can rename by doing any of the following:
    - Select the node and press F2.
    - Right-click on the node and select Rename.
    - Double-click on the node.

Then click **Check**.

## Step: move-player
type: task
check: res://addons/godot_tutor/checks/move_player.gd
scene: res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn

Every node in 3D has a **position**: where it is, written as three numbers X, Y and Z, like the coordinates in chapter 1. The **Move tool** lets you change it. Select a node, then press W (or click the four-arrow button above the 3D view). The node shows three arrows: red is X, green is Y (up) and blue is Z. Drag an arrow to slide the node along that axis.

- In the Scene panel, select `Player`.
- In the Inspector (right side), open **Transform** and find **Position**.
- Hover your mouse on the 3D view, then press W to pick the Move tool.
- Drag the red arrow to the right, about two squares.
- While you drag, watch x in **Position** change in the Inspector. You can also type a number into x instead.
- Made a mistake? Press Ctrl+Z to undo.

Look at the 3D view: the capsule (MeshInstance3D) and your Flashlight moved too. They are `Player`'s children, so they go wherever `Player` goes.

Then click **Check**.

## Step: rename-ghost
type: task
check: res://addons/godot_tutor/checks/rename_ghost.gd
scene: res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn

The monster is called `Enemy`, but in this chapter we call it the Ghost.

- Select the `Enemy` node in the Scene panel.
- Rename it to `Ghost`.

Do not delete anything. Its child `NavAgent` must stay.

## Step: children-follow
type: choice
choices: NavAgent is deleted too | NavAgent moves up to Level | Nothing happens to NavAgent
answer: NavAgent is deleted too
explain: A node's children belong to it. When you delete, move or copy a node, its children go with it.
hint: Children always stay with their parent.

When you moved `Player`, its children nodes moved with it. `NavAgent` is a child of `Ghost`.

Do not really delete it; just answer: if you deleted `Ghost`, what would happen to `NavAgent`?

## Step: save-ghost-scene
type: task
check: res://addons/godot_tutor/checks/save_ghost_scene.gd
scene: res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn

A **branch** is a node together with all its children. You can save a branch as its own scene. Then you can reuse it.

- In the Scene panel, right-click `Ghost`.
- Choose **Save Branch as Scene**.
- Save it as `res://addons/godot_tutor/lessons/core/scenes/ghost.tscn`.

Then click **Check**.

## Step: reuse-ghost
type: task
check: res://addons/godot_tutor/checks/reuse_ghost.gd
scene: res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn

Use the saved scene again.

- In the FileSystem panel, find `ghost.tscn` in `lessons/scenes`.
- Drag it onto `Level` in the Scene panel.
- Rename the new node `Ghost2` if not already.

Then click **Check**.

## Step: use-children
title: Try it: a hat that follows
type: choice
choices: As a child of Player | As a child of Level, next to Player | In the FileSystem panel
answer: As a child of Player
explain: Children go wherever their parent goes. A hat that is a child of Player moves, turns and gets deleted together with Player.
hint: When you moved Player, what moved with it?

You want to give the player a hat that stays on their head wherever they go. Where should the `Hat` node go in the tree?

## Step: use-position
title: Try it: float higher
type: choice
choices: Y, from 0 to 4 | X, from 2 to 6 | Z, from 5 to 9
answer: Y, from 0 to 4
explain: Y points up in Godot 3D, so floating higher means adding to y: 0 + 4 = 4.
hint: Which axis points up?

A ghost's **Position** is x = 2, y = 0, z = 5. You want it to float 4 units higher. What do you change?

## Step: use-branch-scene
title: Try it: five torches
type: choice
choices: Build one torch, save it as a scene, then add it five times | Build one torch, then copy and paste its nodes four times | Put five lights on one node
answer: Build one torch, save it as a scene, then add it five times
explain: Copies made with copy and paste are separate, so you would have to change each one. With a saved scene, you change it once and all five torches update.
hint: Remember what you did with the Ghost.

Your level needs five torches. Each torch is a light plus a 3D shape. Later you plan to change the colour of every torch. What is the best way to build them?
