extends Node

## Authoritative runtime state for the current run: player stats, Embers, world flags,
## boss defeat records, active Wayshrine, bloodstain location.
##
## Owns the in-memory model only. Serialization is [code]SaveSystem[/code]'s job; this node hands
## it a plain [Dictionary] and takes one back. Keeping the two apart is what makes save migration
## testable headless.
##
## Populated in Phase 3.
