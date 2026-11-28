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


## `v` as short text (see the header), at any size: a float past int64 is fine,
## infinity reads as the one clamp (EconomyData.NUM_CAP, "1.0e300"), NaN as "0",
## and a mantissa that rounds up to 10 / 1000 moves to the next power (never
## "10.0e15" or "1000K"). Negative values keep their sign.
static func short(v: float) -> String:
	if is_nan(v):
		return "0"
	var a := minf(absf(v), EconomyData.NUM_CAP)  # Magnitude (saturates like the economy).
	var sign := "-" if v < 0.0 else ""
	if a < 999.5:
		return sign + str(roundi(a))
	var e := int(floor(log(a) / log(10.0) + 1e-9))  # Power of ten.
	if scientific:
		return sign + _sci(a, e, 2)
	var p := floori(float(e) / 3.0)  # Power of 1000.
	if p >= ScreenData.NUM_SUFFIXES.size():
		return sign + _sci(a, e, 1)
	var m := a / pow(1000.0, p)  # Mantissa 1..999.
	var txt := "%.1f" % m if m < 9.95 else "%.0f" % m  # Rounded mantissa.
	if txt == "1000":  # 999.6K reads 1.0M.
		return sign + (_sci(a, e, 1) if p + 1 >= ScreenData.NUM_SUFFIXES.size() else "1.0" + ScreenData.NUM_SUFFIXES[p + 1])
	return sign + txt + ScreenData.NUM_SUFFIXES[p]


## `a` (>= 1000) as mantissa e exponent with `digits` decimals, the exponent
## moved up when the mantissa rounds to 10 (9.96e15 -> 1.0e16).
static func _sci(a: float, e: int, digits: int) -> String:
	var fmt := "%." + str(digits) + "f"  # Mantissa format.
	var m := a / pow(10.0, e)
	if float(fmt % m) >= 10.0:
		e += 1
		m = a / pow(10.0, e)
	return (fmt % m) + "e" + str(e)


## Self-check (run by --screen-check): returns "" or the first mismatch.
static func check() -> String:
	var cases := {0.0: "0", 412.4: "412", 1234.0: "1.2K", 34567.0: "35K", 3400000.0: "3.4M", 5.6e9: "5.6B", 1.2e12: "1.2e12",
			999.7: "1.0K", 9960.0: "10K", 999600.0: "1.0M", 9.996e11: "1.0e12", 9.96e15: "1.0e16", 9.2e18: "9.2e18", 1e25: "1.0e25",
			1e300: "1.0e300", INF: "1.0e300", -2.5e20: "-2.5e20"}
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
