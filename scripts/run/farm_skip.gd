## FarmSkip: "Skip animations" for Farm mode (GDD §5.4; DECISIONS L5). Resolves
## farm fights headless, a slice at a time: each advance(max_ticks) steps the
## current BattleSim at most `max_ticks` ticks (a fight spans frames), finishes
## every fight that ends through Descent.finish() (Bone, the farm ring of the
## offline estimate, automation: the same path as a watched fight) and begins
## the next while the run is still farming. The caller (the screen) owns the
## time budget: it measures its frame and picks max_ticks; nothing here reads a
## clock, so the fights are exactly Descent.play()'s, whatever the slicing.
class_name FarmSkip
extends RefCounted

## The descent being farmed.
var run: RunState = null
## The fight in progress (null = none begun, or stopped).
var sim: BattleSim = null
## Fights finished by this skipper (>= 0).
var fights: int = 0
## Why it stopped ("" = still farming; "pushed" = the run left Farm mode;
## "reckon" = Auto-Reckon wants a Reckoning, the caller does it; "stopped" = stop() was called).
var stopped: String = ""


## A skipper for run `s` (it farms only while s.farm is true).
static func of(s: RunState) -> FarmSkip:
	var f := FarmSkip.new()
	f.run = s
	return f


## Stops skipping after the fight in progress: that fight is played to its
## end headless and applied (Descent.finish()), so no fight is left half-run
## (call it before a push or when the player goes back to watching). Returns
## its result ([] when none was in progress).
func stop() -> Array:
	var out: Array = []
	if sim != null:
		sim.run()
		out.append(Descent.finish(run, sim))
		fights += 1
		sim = null
	if stopped == "":
		stopped = "stopped"
	return out


## Steps at most `max_ticks` sim ticks (>= 1); returns the results of the fights
## finished in this slice (Descent.finish() Dictionaries, in order).
func advance(max_ticks: int) -> Array:
	var out: Array = []
	var left := maxi(1, max_ticks)  # Ticks still allowed in this slice.
	while left > 0 and stopped == "":
		if not run.farm:  # Pushed without stop(): the unfinished farm fight is dropped, nothing applied.
			if sim != null:
				sim.release()
				sim = null
			stopped = "pushed"
			break
		if sim == null:
			sim = Descent.begin(run)
		while left > 0 and not sim.done:
			sim.step()
			left -= 1
		if not sim.done:
			break
		out.append(Descent.finish(run, sim))
		fights += 1
		sim = null
		if Automation.wants_reckon(run):
			stopped = "reckon"
	return out
