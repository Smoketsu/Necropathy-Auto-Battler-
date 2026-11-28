# Songs on demand in the Web build (Nov 2026, DECISIONS Q1-Q2)

The 45 stage songs no longer sit in `index.pck`: they ship beside the page as
`music/<stage>.ogg` and the game fetches a stage's song when the board reaches it
(Gravewatch's approach, its commit 32af9ac). Desktop builds, headless and `--autotest`
are unchanged (seed 1 `checksum=1259972472`; `--screen-check=45 --meta-save`
`matches_bot=yes`, `checksum=3371753483`).

Build: export, `python3 tools/patch_web_audio.py build/web/index.js`, then
`sh tools/web_music.sh build/web`. **Publish all of `build/web/` (a recursive copy:
`index.*` and the `music/` folder).**

## Numbers

| | before (songs packed) | after (songs fetched) |
|---|---|---|
| `index.pck` | 36.6 MB | 7.3 MB |
| `build/web/` total | 72.4 MB | 71.1 MB (43.0 MB of page files + `music/` 28.1 MB, fetched one song at a time) |
| Download before the first stage plays | 72.4 MB | 43.0 MB + 0.7 MB (the Graveyard song) |

## Request log (`tools/ot_music_check.js`, headless Chromium, software GL, local HTTP)

`?ot_flags=--autoplay=12`: the bot plays waves 1-11 (Graveyard -> Crimson March at wave 11).

| Case | 1280 x 720 | 844 x 390 touch (DPR 2) |
|---|---|---|
| First load | 3.7 s `graveyard.ogg` 200, 726 KB, on the player 1.7 s later | 4.6 s, same |
| Stage change (wave 11) | 36.3 s `crimson_march.ogg` 200, 576 KB | 42.6 s, same |
| Repeats | none (two requests in all; the top bar asks on every refresh) | none |
| AudioContext / output | running; output RMS peak 0.003-0.014 | running; 0.005-0.008 |
| Console errors | 0 | 0 |
| `music/` aborted (route abort) | - | game plays on to wave 12, silent; per stage one `[audio] song ... not fetched` line, and the browser's `Failed to load resource` + the engine's fetch wrapper `TypeError: Failed to fetch` (index.js, not game code) |
| `music/` missing (404) | game plays on, silent; per stage the browser's 404 line + one `[audio] song ... not fetched` line | - |

The output level comes from an AnalyserNode tapped onto every connection to the
destination: it proves signal reaches the output (under the title menu, where only the
song sounds), not that it sounds right; nobody listened. In software GL the level drops
to 0 for stretches (the audio worklet starves at a few fps), so it is sampled every 30 s.

## Not checked

- A cached song being reused (a Reckoning back to the Graveyard needs wave 25; the bot
  walls near 15): only reasoned from the code (`Sfx._cache`, last 3 songs).
- A real phone, real network latency, GitHub Pages.
