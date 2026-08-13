extends Node

## Global signal hub. The only sanctioned channel for cross-system communication.
##
## Rules (enforced in review, see [code]CLAUDE.md[/code]):
## [br]- Signals are named [code]<noun>_<past_tense_verb>[/code]: [code]player_died[/code],
##   [code]boss_phase_changed[/code], [code]ember_count_changed[/code].
## [br]- Payloads are typed. Prefer a single Resource/RefCounted argument over four primitives.
## [br]- The bus carries [i]facts about the past[/i], never commands. "Do X" is a direct call on
##   the system that owns X; "X happened" is a bus signal.
## [br]- A system may emit on the bus and listen on the bus, but must never assume another
##   listener exists. No return values, no ordering guarantees.
##
## Signals are declared here as each phase needs them. Phase 0 intentionally declares none.

## Autoload scripts deliberately omit [code]class_name[/code]: a global class sharing a name with
## an autoload singleton is a hard parse error in Godot 4. This is the one documented exception
## to the "class_name on every reusable script" rule.
