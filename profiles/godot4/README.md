# Profile: Godot 4 (Recommended Default)

Starter conventions when **Godot 4** is confirmed during bootstrap:

```text
game/
├── project.godot
├── scenes/          # .tscn scenes grouped by feature/screen
├── scripts/         # GDScript (.gd) or C# (.cs)
├── assets/          # Sprites, audio, shaders, fonts
└── tests/           # Unit / smoke checks
```

Tips for AI-led development:
- Keep scene trees small and composable so diffs stay readable in PRs.
- Use `branding/BRAND.md` RGB values as your shared theme palette.
- Commit `project.godot` and `.import` rules carefully; ignore `.godot/`.
