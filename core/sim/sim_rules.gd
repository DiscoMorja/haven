@tool
class_name SimRules
extends RefCounted
## Tunables for a fight. Defaults are the combat v0 rules in docs/combat-rules.md.

## Short loops are padded with idle beats up to this lap length.
var min_lap := 4
## From this beat on, both fighters take rising damage that ignores Shield.
var fatigue_start := 30
## Safety stop. Fatigue should end every fight long before this.
var max_beats := 200
## Bots and balance tools turn this off for speed. Winner and beats are still set.
var record_log := true
