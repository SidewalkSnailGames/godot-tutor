# Node paths

A script often needs to communicate with or use other nodes. A **node path** tells it how to get a node, like directions to a house.

- `$Name` means "the child called Name".
- `/` goes one step deeper: `$Head/Camera3D` is the Camera3D child inside the Head parent node.
- `..` means "my parent". `$../Flashlight` goes up one level, then down to Flashlight.
- `get_node("Head/Camera3D")` is the long way to write `$Head/Camera3D`. Both mean the same thing.
- `get_parent()` is a function that **returns** (gives back) the parent node.
- `%Name` reaches a node that has a **unique name**, wherever it is in the scene.

Close any and all previous scenes like before, and then open up `05_paths.tscn`.

You'll go through the following puzzles by accessing a real node tree! The node that the script is attached to is shown in each question.

## Step: down-one
type: question
tree: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn
from: Player
answers: $Head
hint: Start at Player, but don't write Player; the script knows about the Player itself. Start with its children nodes.
explain: Yes--`$Head` is the child Head of the Player parent node!

A script is attached to `Player`, and wants to access the `Head` node. Write the path that reaches it. Hint: start with `$`.

## Step: down-path
type: question
tree: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn
from: Player
answers: $Head/Camera3D
hint: Start at Player. Go down to Head, then down to Camera3D.
explain: `$Head` is the child Head. Then `/Camera3D` goes one step deeper.

A script is attached to `Player`, and wants to access the `Camera3D` node. Write the path that reaches `Camera3D`.

## Step: up-and-over
type: question
tree: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn
from: Player/Head/Camera3D
answers: $../../Flashlight
hint: Each `..` goes up one parent. Go up until you are above Flashlight, then down.
explain: The first `..` reaches Head. The second reaches Player. Flashlight is a child of Player.

A script is attached to `Camera3D`. Write the path that reaches `Flashlight`.

## Step: get-parent
type: choice
tree: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn
from: Ghosts/Ghost2
choices: Ghosts | Level | NavAgent
answer: Ghosts
explain: `get_parent()` returns one level up. The parent of Ghost2 is Ghosts.
hint: The parent is the node directly above, not the children below.

A script is attached to `Ghost2`. Which node does `get_parent()` return?

## Step: make-unique
type: task
check: res://addons/godot_tutor/checks/make_unique.gd
scene: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn

A **unique name** lets you reach a node with `%` from anywhere in the scene.

- In the Scene panel, right-click `ScoreLabel`.
- Choose **Access as Unique Name**.

A `%` sign appears next to the node. Then click **Check**.

## Step: unique-path
type: question
tree: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn
from: Ghosts/Ghost1
answers: %ScoreLabel
hint: A unique name starts with `%`.
explain: `%ScoreLabel` finds the node by its unique name. It still works if you move the node somewhere else in the tree.

ScoreLabel is far away from `Ghost1`. A script attached to `Ghost1` needs it. Write the short path, using its unique name.

## Step: use-unique
title: Try it: one label, many scripts
type: choice
choices: Give it a unique name and use %ScoreLabel | Write a long path with .. from each script | Use get_parent() from each script
answer: Give it a unique name and use %ScoreLabel
explain: A unique name works from any script in the scene, and it keeps working if ScoreLabel moves to a new place in the tree.
hint: Which path keeps working when a node moves?

The player, every ghost and a timer all need to change the score text in `ScoreLabel`. You may move ScoreLabel to a different place in the tree later. How should their scripts reach it?

## Step: use-child-path
title: Try it: the player's own child
type: choice
choices: $Flashlight | %Flashlight | get_parent()
answer: $Flashlight
explain: For a direct child, `$Name` is short and clear. You only need a unique name for nodes that are far away.
hint: Flashlight is directly below Player.

A script on `Player` turns its own child `Flashlight` on and off. Which is the simplest way to reach `Flashlight`?

## Step: use-get-parent
title: Try it: tell the group
type: choice
choices: get_parent() | $Ghosts | %Ghost1
answer: get_parent()
explain: `get_parent()` always gives the node directly above, whatever its name is. So the same ghost script works in any group.
hint: The group is the node directly above each ghost.

Each ghost sits under a group node. The ghost script tells its group "I was caught". The same ghost scene is used in groups with different names. How should the ghost script reach its group?
