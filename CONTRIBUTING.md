# Contributing

Thank you for helping. Please keep each pull request to one lesson or one fix.

- **Run the tests** before you open a pull request: `godot --headless --path . -s tests/run_tests.gd` must print `All tests passed.`. Also run `godot --headless --path . --editor --quit` and make sure it prints no `SCRIPT ERROR` or `Parse Error`.
- **Teach before use.** A step may only use ideas taught in an earlier lesson, or earlier in the same lesson. `docs/concepts.md` is the concept map. Update it in the same pull request as any lesson change, and check that every arrow points to the same or a later lesson.
- **Write for complete beginners.** Short sentences. Define every term the first time it appears. One action per bullet. Name buttons exactly as they are labelled. Every task step names the scene and nodes it uses.
- **Checks are plain code.** No AI and no network. Every check must be testable headless, with messages that say what was found and what is expected.
- **Practice scenes** need a `Camera3D`, a `DirectionalLight3D` and an untouched copy in a `start/` folder next to them.
- **Code style:** GDScript 2 for Godot 4.7 with static types, `@tool` on scripts that run in the editor, small readable files.
- Walk through `docs/manual-test.md` for anything the headless tests cannot reach, such as buttons and dialogs.
