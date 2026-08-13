extends Node

## Slot-based persistence: [code]user://saves/slot_%d.save[/code], JSON body, gzip-compressed,
## with a [code]{"version": N, "checksum": ...}[/code] header.
##
## Hard requirements (Phase 3):
## [br]- Write to a temp file, then [method DirAccess.rename] over the live save. Never write in place.
## [br]- Explicit migration chain [code]migrate_v1_to_v2()[/code], applied in order on load.
## [br]- A save newer than this build fails with a user-facing message, never a crash.
## [br]- Autosave on Wayshrine rest, level-up, boss defeat, and NOTIFICATION_APPLICATION_PAUSED.
##
## Populated in Phase 3.
