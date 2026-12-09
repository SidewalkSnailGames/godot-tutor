# Godot Tutor: plan

Source of truth for anyone (or any agent) working on this repo.

## What this is

A Godot **editor plugin** plus the core lessons for teaching complete beginners Godot and GDScript. A panel in the editor shows a lesson step. The member does the task in the real editor and clicks **Check**. Checks are **deterministic code** (no AI). Each pass is saved locally.

**Wording:** the member sees **chapters** (one `.md` file each) made of **lessons** (one `## Step:` section each), numbered like 4.2; each chapter's intro is 4.0. Code, file names and this plan still say lesson and step.

Projects can add their own chapters in `res://lessons/`. The core chapters ship inside the addon.

## Environment

- A Godot **4.7** executable (`godot` below). The project follows new engine releases.
- Branch `main`. Do not push until the owner has reviewed.

## Rules for all code

- GDScript 2 for Godot 4.7, static types where practical (`var x: int`, `-> void`).
- Plugin scripts that run in the editor need `@tool`.
- Keep files small and readable: new contributors may read this code later.
- Every check is testable **headless, without the editor**.
- Lesson text is for absolute beginners: short sentences, define every term the first time.
- **Teach before use.** A step may use only ideas taught in an earlier lesson, or earlier in the same lesson (its intro or an earlier step). This covers words, editor actions and code (`$`, `get_node()`, `pass`, ...). The only exception is chapter 1, an ungraded quiz whose questions may use untaught words. `docs/concepts.md` is the concept map (a Mermaid graph and a per-lesson table). Update it in the same commit as any lesson change, and check that every arrow points to the same or a later lesson.
- Lesson text stays general: no names of a particular game, company or team, and no local paths.

## Layout

```
project.godot                    # name "Godot Tutor"; plugin enabled
addons/godot_tutor/
  plugin.cfg, plugin.gd          # EditorPlugin: adds/removes the dock
  dock.tscn, dock.gd             # the panel UI
  lesson_loader.gd               # parses lesson Markdown; loads the core and project folders
  progress_store.gd              # local progress in user://godot_tutor_progress.json
  answer_check.gd                # answer matching (node paths, quotes)
  scene_runner.gd                # runs a scene headless and returns its output
  scene_tree_text.gd             # a scene's node tree as text, without running it
  lesson_reset.gd                # Reset chapter: restore practice scenes, delete made files
  checks/                        # one script per checked step
  lessons/core/                  # the core chapters (1-5 now, 6-9 later)
    01_game_dev_ideas.md ... 05_node_paths.md
    scenes/                      # practice scenes
    scenes/start/                # untouched start copies
tests/run_tests.gd, tests/fixtures/
docs/concepts.md, docs/manual-test.md
README.md, LICENSE, CONTRIBUTING.md, PLAN.md, CLAUDE.md, .gitignore
```

## Lessons from two places

`lesson_loader.gd` reads `res://addons/godot_tutor/lessons/core/*.md` first, then the project's own `res://lessons/*.md` if that folder exists. Each set is in file order, and all appear in one dropdown.

- `load_all(dir)` reads one folder (a missing folder gives an empty list). `load_sets(dirs)` reads several in order; tests pass fixture folders.
- A chapter's id is its file base name. If two chapters share an id, the later one becomes an error lesson whose message names both files. The dock shows that message.
- Start-up rules work across both sets: reopen the last chapter the member opened (saved with `set_project_metadata("godot_tutor", "last_lesson", id)`), else the first chapter with an unpassed step.
- **Start copies:** the untouched copy of `<dir>/<name>.tscn` is `<dir>/start/<name>.tscn`, for core and project lessons alike.

## Lesson format (Markdown, read directly by the plugin: no build step)

```markdown
# Chapter title
cleanup: res://lessons/scenes/made.gd | res://lessons/scenes/other.tscn

Intro text, shown before step 1.

## Step: add-flashlight
type: task
check: res://addons/godot_tutor/checks/add_flashlight.gd
scene: res://addons/godot_tutor/lessons/core/scenes/03_nodes.tscn

Instructions (Markdown body).

## Step: path-to-camera
type: question
answers: $Head/Camera3D
tree: res://addons/godot_tutor/lessons/core/scenes/05_paths.tscn
from: Player
explain: Shown after a correct answer.
hint: Shown after a wrong one.

Question text.

## Step: what-is-a-frame
type: choice
choices: One picture the game draws | A box around the screen | A saved game
answer: One picture the game draws
```

- `## Step: <id>` starts a step; the `key: value` lines right after it are metadata until the first blank line; the rest is the body. The same holds for chapter-level lines right after `# Title` (only `cleanup:`, a list of `res://` files the member creates, split on ` | `).
- `task` needs `check:`; optional `scene:` (the "Open scene" button and the wrong-scene guard) and `run: true` (run step, see Checks).
- `question` needs `answers:` (alternatives split on ` | `). Matching trims whitespace, treats `'` and `"` as equal, and turns every node-path spelling (`$Path`, `$"Path"`, `get_node("Path")`, the same with `%Name`, one trailing `;`) into one form. A chapter lists one form and every equivalent spelling passes.
- `choice` needs `choices:` (2 or more) and `answer:` (one of them exactly). The dock shuffles the buttons each time a step is shown.
- Optional on any step: `title:`, `explain:`, `hint:`, `tree:` (shows that scene's node tree in monospace above the text, built from `PackedScene.get_state()` so no script runs, with `%` before unique-name nodes), `from:`.
- Unknown keys are ignored. A malformed chapter shows a clear error in the panel instead of crashing.
- Body: minimal Markdown to BBCode (paragraphs, `**bold**`, `*italic*`, `` `code` ``, headings, nested lists, fenced code blocks with GDScript colours, and collapsible `<details>` sections). Links, tables and images show as typed.

## Checks

```gdscript
extends RefCounted
static func run(scene_root: Node, ctx: Dictionary) -> Dictionary:
    # return {"passed": bool, "message": String}
```

- The dock calls it with `EditorInterface.get_edited_scene_root()`. If the step has a `scene:` and it is not the open one, the dock says so and does not call the check. Without `scene:`, the check gets whatever is open, or `null`, and must handle `null` kindly.
- `ctx["selected"]` is the selected nodes, `ctx["playing_scene"]` the path of the running scene (`""` if none), and for `run: true` steps `ctx["output"]` is what the scene printed.
- **Run steps:** the dock says "Running your scene…", saves the open scene, refuses (kindly) if a script differs from its file on disk, then calls `scene_runner.gd` (`run_scene(path, frames)` runs the scene headless and returns `{"ok", "exit_code", "output"}`) and passes the output to the check.
- Messages are specific and kind: say what was found and what is expected.

## Dock behaviour

- Chapter and lesson pickers with previous/next, a title, the step text, then: **Open scene**, an answer box or choice buttons, **Check**, a result label (green pass, orange fail), **Next** (enabled after a pass), **Back**, **Reset chapter** (asks first).
- A pass is saved to `progress_store` (`{"lesson_id": {"step_id": "<ISO time>"}}`). Later steps stay locked until the earlier ones pass.
- **Reset chapter** clears progress, copies each start copy over the chapter's practice scenes, deletes its `cleanup:` files, rescans the filesystem and reloads open scenes. The file work is in `lesson_reset.gd`, so tests can run it in a temp folder.

## Tests

`godot --headless --path . -s tests/run_tests.gd` prints "All tests passed." and exits 0. It covers the loader (both folders, duplicate ids, errors), Markdown conversion, answer matching, every check (pass and each failure message), the scene runner end to end, tree text, Reset and the start-copy rule, and the content of every shipped chapter (files exist, start copies match, path puzzles are correct against the real scenes, choice answers are among the choices).

Also smoke-test that the project opens: `godot --headless --path . --editor --quit` must print no `SCRIPT ERROR` or `Parse Error` lines.

`docs/manual-test.md` lists what headless tests cannot reach (buttons, selection, running a scene, dialogs).

## Roadmap: more core chapters

Chapters are taken in order. Each is tried by real beginners before the next one starts, and counts as done only after at least one has tried it.

| Chapter | What they learn | What Check verifies |
|---|---|---|
| 0. Setup check | Installing Godot, Git and Blender comes first, from the README's "Getting started" (the panel cannot run before Godot is installed). This chapter confirms the tools work | Git and Blender found and recent enough (`git --version`, Blender path and version); Godot version |
| 1-5 (done) | Game dev ideas, editor tour, nodes and scenes, first script, node paths | Questions, scene tree, script output |
| 6. Input and movement | Moving a character with WASD | Headless run: pressing right moves it right |
| 7. Collision and signals | Areas, bodies, `body_entered` | Signal connected and firing |
| 8. Blender basics | Moving around, modelling a simple prop, exporting `.glb` | Headless Blender: object named, polygon limit, scale applied, file exported |
| 9. Prop into Godot | Importing the `.glb`, adding collision | Prop in the scene with a collision shape |
| 10. Git basics | Commit, branch, merge, push and a pull request, on a practice copy | Git state on a pretend remote on the member's own computer (nothing reaches GitHub): commits, branch, merge look right |

- **README "Getting started"** (write before chapter 0): make a GitHub account; install Godot 4.7, Git and Blender (with links and the options to pick); clone this repo; open it in Godot and enable the plugin. Written for absolute beginners, like the chapters.
- Chapter 10 stays general (plain `git` commands). A project may add its own workflow chapter on top, in its `res://lessons/`.

- Checks may inspect: the open scene's nodes, project files, the game run headless, and Blender files (`blender --background file.blend --python check.py`).
- Node-path puzzles take their trees from real `.tscn` files, not screenshots.
- Possible later addition: optional `teaches:` and `uses:` keys plus a test that enforces "teach before use". Until then `docs/concepts.md` is kept up to date by hand.
- AI, if ever added, is an optional hint button. It never decides pass or fail.
