extends Node

## Normalizes touch, keyboard, and gamepad into one intent stream that gameplay code reads.
##
## Gameplay never calls [method Input.is_action_pressed] directly — it asks the router. That is what
## lets the dynamic virtual joystick, the customizable touch layout, hold-vs-toggle block, and
## desktop testing all coexist without branching in the player controller.
##
## Also owns: active input device detection (swaps HUD prompts), safe-area insets from
## [method DisplayServer.get_display_safe_area], and haptics — which fire on parry, poise break,
## and level-up only.
##
## Populated in Phase 1.
