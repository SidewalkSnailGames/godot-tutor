# Concept map

Which lesson teaches each idea, and which ideas it needs first. An arrow `A --> B` means "B needs A". Every arrow must point to the same lesson or a later one. Then the graph has no loops (it is a DAG), and no lesson uses an idea before teaching it.

**Rule:** a step may use only ideas taught in an earlier lesson, or earlier in the same lesson (its intro or an earlier step). Lesson 1 is the one exception: it is an ungraded quiz, so its questions may use words it has not taught yet (such as *node*), and members learn by guessing.

When you add or change a lesson, update this file in the same commit.

```mermaid
flowchart LR
  subgraph L1["1 · Game dev ideas (quiz)"]
    frame[frame] --> loop[game loop] --> fps[60 frames per second]
    coords[coordinates] --> axis["axis: X, Y up, Z"] --> dims[2D vs 3D]
    sceneIdea[scene: a saved group of things]
  end
  subgraph L2["2 · Editor tour"]
    panel[panel]
    node0[node: one piece of a scene]
    scenePanel[Scene panel]
    fs[FileSystem panel]
    inspector[Inspector]
    view3d[3D view]
    orbit[orbit, fly, pan]
    select[select a node]
    prop["property (Energy)"]
    run[run a scene]
  end
  subgraph L3["3 · Nodes and scenes"]
    tree[parent, child, tree]
    addChild[Add Child Node]
    rename[rename a node]
    position[position: X, Y, Z]
    moveTool[Move tool, W, axis arrows]
    transform[Transform in the Inspector]
    follow[children go with their parent]
    branch[branch]
    saveBranch[Save Branch as Scene]
    reuse[reuse a saved scene]
  end
  subgraph L4["4 · First script"]
    script[script, GDScript]
    attach[attach a script]
    output[Output panel]
    print["print()"]
    func[function]
    pass[pass]
    ready["_ready()"]
    process["_process(delta)"]
    delta[delta]
  end
  subgraph L5["5 · Node paths"]
    path[node path]
    dollar["$Name and /"]
    dotdot[".."]
    getnode["get_node()"]
    returns[return a value]
    getparent["get_parent()"]
    unique["unique name, %Name"]
  end

  sceneIdea --> node0
  panel --> scenePanel & fs & inspector & view3d
  node0 --> scenePanel
  view3d --> orbit
  scenePanel --> select --> inspector --> prop
  fs --> run
  node0 --> tree
  scenePanel --> addChild & rename
  tree --> addChild
  axis --> position
  select --> moveTool
  inspector --> transform
  position --> moveTool & transform
  tree --> follow
  moveTool --> follow --> branch --> saveBranch
  fs --> reuse
  saveBranch --> reuse
  node0 --> script --> attach
  select --> attach
  output --> print
  func --> pass & ready & process
  frame --> process
  fps --> delta
  process --> delta
  tree --> path
  script --> path
  path --> dollar --> getnode
  tree --> dotdot
  path --> dotdot
  func --> returns --> getparent
  tree --> getparent
  path --> unique
  select --> unique
```

## Lesson by lesson

| Lesson | Teaches | Needs from earlier lessons |
|---|---|---|
| 1. Game dev ideas | frame, game loop, frames per second, coordinates, axis (Y up), 2D vs 3D, scene | nothing (quiz: may use untaught words) |
| 2. Editor tour | panel, node (short), Scene, FileSystem, Inspector, 3D view, orbit/fly/pan, select, property, run a scene | scene |
| 3. Nodes and scenes | parent, child, tree, Add Child Node, rename, position, Move tool (W, red/green/blue arrows), Transform in the Inspector, children go with their parent (seen by moving), branch, Save Branch as Scene, reuse a scene | node, Scene panel, FileSystem, open a scene, axis (X, Y up, Z) and coordinates (lesson 1), select a node and the Inspector (lesson 2), moving a node (this lesson) |
| 4. First script | script, GDScript, attach, Output panel, `print`, function, `pass`, text in quotes, `_ready`, `_process`, `delta` | node, select, frame, frames per second, Ctrl+S |
| 5. Node paths | node path, `$`, `/`, `..`, `get_node()`, return a value, `get_parent()`, unique name, `%` | tree, parent, child, script, attach, function |

## Fixed in this pass

- Lesson 3, step 3 (`path-to-navagent`) asked for a GDScript path. It needed *script* and *attach* (lesson 4) and `$`, `get_node()` and `..` (lesson 5). It is now `children-follow`, a choice about what happens to `NavAgent` if `Ghost` is deleted. That step prepares *branch* for step 4. Lesson 5's `up-and-over` already tests the same path skill.
- Lesson 2 used *node* (Scene panel, `select-lantern`, "Select a node and press F") without defining it. Its intro now gives a short definition.
- Lesson 3 used *branch* ("Save Branch as Scene") without defining it. `save-ghost-scene` now defines it.
- Lesson 4 told members to replace `pass` without saying what it is, and did not say what the quotes in `print("Hello, Beetle!")` do. `hello-ready` now explains both.
- Lesson 5 accepted `get_node()` answers but never taught `get_node()`, and used *returns* without explaining it. Its intro now covers both.
- Lesson 3 never taught moving a node, and its scene had nothing visible. It now has `move-player` (position, Move tool, Transform), and the scene shows a floor, a capsule and a sphere. "Children go with their parent" is seen by moving `Player` before `children-follow` asks about it.
