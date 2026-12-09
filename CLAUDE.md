# Godot Tutor

A Godot 4.7 editor plugin plus core lessons that teach beginners Godot and GDScript, with deterministic checks (no AI). **`PLAN.md` is the source of truth**: read it before any work.

## Boundaries

- Keep everything general. No names of a particular game, company or team (except the README credit line and the LICENSE), no local paths, no secrets, no private links.
- Push to GitHub only after the owner has reviewed the change.

## Workflow

- One change at a time. Small commits.
- Run the tests and the editor smoke run before handing over.
- Update `docs/concepts.md` in the same commit as any lesson change ("teach before use").
- Report as brief bullets, with the owner's to-dos first.

## Tools

- A Godot 4.7 executable (`godot`).
- Tests: `godot --headless --path . -s tests/run_tests.gd` must print "All tests passed." and exit 0.
- Smoke run: `godot --headless --path . --editor --quit` must print no `SCRIPT ERROR` or `Parse Error`.
- Checks are deterministic code, never AI.
