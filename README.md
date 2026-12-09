# Godot Tutor

A Godot editor plugin that teaches Godot to complete beginners, one small step at a time. A panel in the editor shows a step. You do the task in the real editor, then click **Check**.

What sets it apart:

- Lessons are graded by **deterministic checks** that look at your real scene, script or run output. There is no AI judge, so a pass always means the same thing.
- You work in the real Godot editor, not in a simulation.
- Lessons are plain Markdown files. You can add your own without touching the plugin code.

Needs Godot 4.7. The five core chapters cover: game dev ideas, the editor tour, nodes and scenes, a first script, and node paths.

## Try it

1. Install Godot 4.7.
2. In the project manager, click **Import** and pick `project.godot` in this folder.
3. The plugin is already enabled. If the **Godot Tutor** panel is missing: Project > Project Settings > Plugins > tick **Godot Tutor**.
4. The panel docks at the top right. Pick a chapter and follow the steps.

Progress is saved in `user://godot_tutor_progress.json`. The panel also remembers the last chapter you opened (in the editor's per-project settings) and opens it next time.

## Install it in your own project

1. Copy the folder `addons/godot_tutor/` into your project's `addons/` folder.
2. Project > Project Settings > Plugins > tick **Godot Tutor**.

The core chapters are inside the addon (`addons/godot_tutor/lessons/core/`). They come with practice scenes you can open from the panel.

## Chapters

1. **Game dev ideas**: frames, the game loop, coordinates, 2D vs 3D, scenes (questions only).
2. **Editor tour**: the editor panels, moving in the 3D view, selecting, the Inspector, running a scene.
3. **Nodes and scenes**: adding, renaming, moving and nesting nodes; saving a branch as a scene and reusing it.
4. **First script**: attaching a script, `_ready`, `_process`, `print`.
5. **Node paths**: `$`, `..`, `get_parent()`, `%UniqueName`.

## Reset chapter

**Reset chapter** asks first. If you say OK, it clears your progress for that chapter, puts its practice scenes back to their original state and deletes the files the chapter made.

## Add your own lessons

Put Markdown files in `res://lessons/` in your project. The panel lists the core chapters first, then yours, in file-name order. Two chapters with the same file name give a clear error that names both files.

A chapter looks like this:

```markdown
# Title of the chapter
cleanup: res://lessons/scenes/made_by_member.gd

Intro text, shown before step 1.

## Step: open-room
type: task
check: res://lessons/checks/open_room.gd
scene: res://lessons/scenes/room.tscn

Instructions, in simple Markdown.

## Step: which-axis
type: choice
choices: X | Y | Z
answer: Y
explain: Shown after a right answer.
hint: Shown after a wrong answer.

Which axis points up?
```

- Each `## Step: <id>` starts a step. The `key: value` lines right after it are its settings, up to the first blank line. The rest is the text.
- Step types: `task` (needs `check:`), `question` (needs `answers:`, alternatives split by ` | `) and `choice` (needs `choices:` and `answer:`, which must be one of the choices).
- Other keys: `scene:` (the panel offers an **Open scene** button), `run: true` (the panel runs the scene and gives the output to the check), `tree:` (shows a scene's node tree above the text), `from:`, `explain:`, `hint:`.
- `cleanup:` (right under the `# Title`) lists files the member creates during the chapter. **Reset chapter** deletes them.
- A check is a script with `static func run(scene_root: Node, ctx: Dictionary) -> Dictionary`. It returns `{"passed": bool, "message": String}`. `ctx` holds `selected` (the selected nodes), `playing_scene` and, for `run: true` steps, `output`. Look at `addons/godot_tutor/checks/` for examples.
- **Start copies:** every practice scene needs an untouched copy in a `start/` folder next to it. For `res://lessons/scenes/room.tscn`, that is `res://lessons/scenes/start/room.tscn`. **Reset chapter** copies it back.

More detail is in `PLAN.md`.

## Run the tests

```
godot --headless --path . -s tests/run_tests.gd
```

It prints `All tests passed.` and exits with code 0 on success. To check that the project opens cleanly:

```
godot --headless --path . --editor --quit
```

## Contributing and license

See `CONTRIBUTING.md`. Licensed under the MIT license (`LICENSE`), which covers the code and the lesson text.

Made by Sidewalk Snail Games.
