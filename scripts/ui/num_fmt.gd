## NumFmt: THE one formatter for numbers shown to the player (GDD §10.3):
## under 1000 a whole number, then three significant digits with a short
## suffix (1.2K, 34M, 560B), then scientific notation (1.2e12). Suffixes in
## ScreenData.NUM_SUFFIXES. With the scientific-notation setting on
## (`scientific`, set by Settings) every number from 1000 up is 1.23e4.
## Pure string work, never gameplay.
class_name NumFmt
extends RefCounted

## True = scientific notation from 1000 up (Settings "Scientific"; off by default and under the autotest).
static var scientific: bool = false


## `v` as short text (see the header). Negative values keep their sign.
static func short(v: float) -> String:
	var a := absf(v)  # Magnitude.
	var sign := "-" if v < 0.0 else ""
	if a < 1000.0:
		return sign + str(roundi(a))
	var p := int(floor(log(a) / log(1000.0) + 1e-9))  # Power of 1000 (epsilon: log rounding at exact powers).
	if scientific:
		var se := int(floor(log(a) / log(10.0) + 1e-9))  # Power of ten.
		return sign + "%.2fe%d" % [a / pow(10.0, se), se]
	if p >= ScreenData.NUM_SUFFIXES.size():
		var e := int(floor(log(a) / log(10.0) + 1e-9))  # Power of ten.
		return sign + "%.1fe%d" % [a / pow(10.0, e), e]
	var m := a / pow(1000.0, p)  # Mantissa 1..999.
	return sign + ("%.1f" % m if m < 10.0 else "%.0f" % m) + ScreenData.NUM_SUFFIXES[p]


## Self-check (run by --screen-check): returns "" or the first mismatch.
static func check() -> String:
	var cases := {0.0: "0", 412.4: "412", 1234.0: "1.2K", 34567.0: "35K", 3400000.0: "3.4M", 5.6e9: "5.6B", 1.2e12: "1.2e12"}
	for k: float in cases:
		if short(k) != String(cases[k]):
			return "%s -> %s (want %s)" % [k, short(k), cases[k]]
	var was := scientific
	scientific = true
	var sci := short(12345.0)  # Scientific notation of 12345.
	scientific = was
	if sci != "1.23e4":
		return "scientific 12345 -> %s (want 1.23e4)" % sci
	return ""
