# 24HR LIVE UI redesign pre-implementation rollback

Created: 2026-07-20 19:39:20 America/Los_Angeles

This additive backup was made before the typography and interface implementation began. It preserves the production project files that may participate in the redesign, with their original project-relative paths:

- `project.godot`
- `main.tscn`
- `scripts/main.gd`
- `scripts/player.gd`

`SHA256SUMS.txt` records the exact backup payload. All four copied files were byte-for-byte verified against production immediately after copying.

## Verify

From this backup directory in PowerShell:

```powershell
Get-Content .\SHA256SUMS.txt
Get-FileHash -Algorithm SHA256 .\project.godot,.\main.tscn,.\scripts\main.gd,.\scripts\player.gd
```

Compare the hashes by path. Do not restore a file until the intended target has been confirmed.

## Roll back the complete protected set

Close Godot first. From the repository root (`C:\Users\Admin\Documents\STREAMER GAME`), run:

```powershell
Copy-Item -LiteralPath .\godot\backups\ui_redesign_pre_implementation_20260720\20260720_193920\project.godot -Destination .\godot\project.godot
Copy-Item -LiteralPath .\godot\backups\ui_redesign_pre_implementation_20260720\20260720_193920\main.tscn -Destination .\godot\main.tscn
Copy-Item -LiteralPath .\godot\backups\ui_redesign_pre_implementation_20260720\20260720_193920\scripts\main.gd -Destination .\godot\scripts\main.gd
Copy-Item -LiteralPath .\godot\backups\ui_redesign_pre_implementation_20260720\20260720_193920\scripts\player.gd -Destination .\godot\scripts\player.gd
```

These commands overwrite the four production targets. Restore only after reviewing any later work that would be discarded. Re-open the project and run the UI validation harness after rollback.

## Partial rollback

Because paths are preserved, an individual file can be restored with the corresponding single `Copy-Item` command above. Prefer the smallest rollback that resolves the issue.
