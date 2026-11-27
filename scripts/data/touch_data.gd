## TouchData: numbers of the phone / tablet support (TouchSupport; trimmed
## from Gravewatch's, which copied Necropathy's). Data only, no logic.
class_name TouchData
extends RefCounted

## JavaScript expression (Web build) that is true on a phone or tablet: the
## primary pointer is a finger (coarse), or the browser reports touch points
## with no fine pointer at all (iPadOS Safari reports a desktop user agent).
const MOBILE_QUERY: String = "(window.matchMedia && (window.matchMedia('(pointer: coarse)').matches || (navigator.maxTouchPoints > 0 && !window.matchMedia('(any-pointer: fine)').matches)))"  # TUNING (not in GDD) mobile
## Margin (layout px) TouchSupport.fit_to_screen() keeps between scaled-down content and the screen edge.
const FIT_MARGIN: float = 6.0  # TUNING (not in GDD) mobile
## Phone Web build: largest device px per CSS px the canvas is drawn at (the shell's
## necroSetCanvasCap(); an iPhone's 3 costs the GPU more than it shows). 0 = no cap.
const CANVAS_DPR_CAP: float = 2.0  # TUNING (not in GDD) mobile
## Minimum height (layout px) of a main-screen button's TAP area on a touch device
## (TouchButton grows its hit rect to this, centred, never past its neighbours' gap
## rule in ScreenData; the drawn button keeps its size). 44 CSS px is the target;
## at 844 x 390 one layout px is 0.54 CSS px. Range 34-90.
const TAP_MIN_H: float = 60.0  # TUNING (not in GDD) DECISIONS V5
