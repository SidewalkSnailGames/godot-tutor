# Manual test (things headless tests cannot reach)

Open the project in Godot 4.7 with the Godot Tutor panel visible.

- Start-up: close and reopen the editor after passing all of lesson 1 only. The panel opens lesson 2 (the first unfinished lesson).
- Choice buttons (lesson 1, any step): click **Check** with nothing selected. It says "Pick an answer first."
- Choice buttons: click one choice, then another. Only one stays pressed. Go Back and Next: the choices appear in a new order. A wrong one says "Not quite, try again." plus the hint. The right one passes and enables **Next**.
- Lesson 2, `open-tour`: with no scene open, click **Check**. It says no scene is open. Double-click `02_tour.tscn` in FileSystem, then **Check** passes.
- Lesson 2, `select-lantern`: click **Check** with nothing selected, with `Crate` selected, with two nodes selected (Ctrl+click), then with only `Lantern`. Each gives its own message and the last passes.
- Lesson 2, `run-scene`: click **Check** before running (says no game is running). Press F6, keep the game window open, click **Check**. It passes.
- Lesson 5, tree picture: in lesson 5, steps with a tree show the node tree in monospace above the text. After **Access as Unique Name** on `ScoreLabel` and Ctrl+S (the picture reads the saved file), the `unique-path` picture shows `%ScoreLabel`.
- Lesson 3, `move-player`: open `03_nodes.tscn`. You should see a floor, a capsule (Player) and a sphere (Enemy) to its right. Click **Check** before moving: it says Player has not moved yet. Select `Player`, press W, drag the red arrow: watch Position x change in the Inspector. The capsule and Flashlight move too. Click **Check**: it passes. Undo, select `MeshInstance3D` under Player, move it, **Check**: it says you moved MeshInstance3D, not Player.
- Lesson 3, `save-ghost-scene` and `reuse-ghost`: do both steps as written. Both pass.
- Lesson 4, `attach-script`: attach the script with the defaults. **Check** passes and `addons/godot_tutor/lessons/core/scenes/beetle.gd` exists.
- Lesson 4, `hello-ready`: click **Check**. The panel shows "Running your scene…" for a moment, then the result.
- Lesson 4, unsaved-script guard: edit `beetle.gd` (add `print("Hello, Beetle!")`), do NOT press Ctrl+S, click **Check**. It says "Save your script first (Ctrl+S), then click Check again." Save, **Check** again: it passes.
- Lesson 4, `tick-process`: add `print("tick")` to `_process`, save, **Check** passes.
- Reset: in lesson 4, click **Reset lesson**. A dialog asks "Start this lesson again?" Cancel changes nothing.
- Reset: click **Reset lesson** and OK. Progress clears, `beetle.gd` is deleted from FileSystem, and `04_script.tscn` has no script on `Beetle` (reloaded if it was open).
- Reset (lesson 3): after saving a ghost scene, **Reset lesson** and OK. `ghost.tscn` is gone and `03_nodes.tscn` is back to `Enemy`.
- Lesson 2, `look-around`: try each 3D view control the step lists, once with a mouse (default Navigation Scheme "Godot") and once on a touchpad with "Tablet/Trackpad". Note any that do not work as written.
- Lesson reopen: open lesson 3 from the dropdown, close and reopen the editor. The panel opens lesson 3 (the last one you opened), even if lesson 1 is not finished. Choose **Reset lesson** and OK: it still stays on lesson 3.
- Project lessons: make a folder `res://lessons/` with a short chapter (see the README), reopen the project. The dropdown lists the five core chapters first, then yours. A second file with an existing chapter id shows a chapter problem message that names both files.
- Project practice scenes: give your chapter a scene and an untouched copy in `start/` next to it, change the scene, click **Reset chapter** and OK. The scene is back to the copy.
