// ot_music_check.js: checks the Web build's songs on demand (DECISIONS Q1-Q2) in headless Chromium.
// Usage: NODE_PATH=$(npm root -g) node tools/ot_music_check.js <build_dir> <W>x<H>[t] [--block-music[=404]]
//   e.g. node tools/ot_music_check.js build/web 844x390t
// Loads the page with ?ot_flags=--autoplay=12 (the bot plays waves 1-11, crossing the Graveyard ->
// Crimson March boundary at wave 11, then hands the screen back), taps Play, and prints every music/*.ogg
// request (time, status, bytes), the game's "[audio] song" lines, the AudioContext state and the output
// RMS (an AnalyserNode tapped on every connect() to the destination) once the screen is idle at wave 12
// (only the song is playing then), and the level every 30 s while waiting. --block-music aborts every music/ request (Playwright route); --block-music=404 answers 404 (a missing folder).
// Exits 0; prints console errors / page errors and their count.
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const args = process.argv.slice(2);
const block = args.find((a) => a.startsWith('--block-music')) || '';  // '' | '--block-music' (abort) | '--block-music=404'.
const [buildDir, size] = args.filter((a) => !a.startsWith('--block-music'));
const T = { '.html': 'text/html', '.js': 'application/javascript', '.wasm': 'application/wasm', '.png': 'image/png', '.ogg': 'audio/ogg' };
const server = http.createServer((q, r) => {
  const u = decodeURIComponent(q.url.split('?')[0]);
  const f = path.join(buildDir, u === '/' ? 'index.html' : u);
  fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); return; } r.writeHead(200, { 'Content-Type': T[path.extname(f)] || 'application/octet-stream' }); r.end(d); });
});
// Taps an AnalyserNode onto every node connected to an AudioContext's destination.
const TAP = `(() => {
  const C = window.AudioContext || window.webkitAudioContext;
  const conn = AudioNode.prototype.connect;
  AudioNode.prototype.connect = function (dst, ...rest) {
    const out = conn.call(this, dst, ...rest);
    if (dst instanceof AudioDestinationNode) {
      const ctx = this.context;
      if (!ctx.__an) { ctx.__an = ctx.createAnalyser(); ctx.__an.fftSize = 2048; window.__ctx = ctx; }
      conn.call(this, ctx.__an);
    }
    return out;
  };
})();`;
(async () => {
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const touch = size.endsWith('t');
  const [w, h] = size.replace('t', '').split('x').map(Number);
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
  const ctx = await browser.newContext({ viewport: { width: w, height: h }, hasTouch: touch, isMobile: touch, deviceScaleFactor: touch ? 2 : 1 });
  const page = await ctx.newPage();
  await page.addInitScript(TAP);
  if (block) await page.route('**/music/**', (r) => (block.endsWith('=404') ? r.fulfill({ status: 404, body: '' }) : r.abort()));
  const t0 = Date.now();
  const sec = () => ((Date.now() - t0) / 1000).toFixed(1);
  let errors = 0;
  page.on('console', (m) => {
    const t = m.text();
    if (m.type() === 'error' || /SCRIPT ERROR|ERROR:|WARNING:/.test(t)) { errors++; console.log(`${sec()}s CONSOLE ${m.type()}: ${t.slice(0, 200)}`); }
    if (t.startsWith('[audio] song')) console.log(`${sec()}s ${t}`);
  });
  page.on('pageerror', (e) => { errors++; console.log(`${sec()}s PAGEERROR ${e.message}`); });
  let asked = 0;  // music/ requests seen.
  page.on('request', (q) => { if (q.url().includes('/music/')) asked++, console.log(`${sec()}s request ${path.basename(q.url())}`); });
  page.on('requestfailed', (q) => { if (q.url().includes('/music/')) console.log(`${sec()}s failed ${path.basename(q.url())} (${q.failure() && q.failure().errorText})`); });
  page.on('response', async (r) => { if (r.url().includes('/music/')) console.log(`${sec()}s response ${r.status()} ${path.basename(r.url())} ${(await r.body().catch(() => Buffer.alloc(0))).length} B`); });
  await page.goto(`http://127.0.0.1:${server.address().port}/index.html?ot_flags=--autoplay=12`);
  const play = page.locator('#status-play');
  await play.waitFor({ state: 'visible', timeout: 300000 }).catch(() => {});
  if (touch) await play.tap().catch(() => {}); else await play.click().catch(() => {});
  // The title menu opens over the board; its first button (Continue) sits at layout y 301 in the middle.
  await page.waitForTimeout(15000);
  const rms = () => page.evaluate(() => new Promise((res) => {
    const c = window.__ctx;
    if (!c) { res({ state: 'none', rms: 0 }); return; }
    const buf = new Float32Array(c.__an.fftSize); let peak = 0; let n = 0;
    const id = setInterval(() => { c.__an.getFloatTimeDomainData(buf); let s = 0; for (const v of buf) s += v * v; peak = Math.max(peak, Math.sqrt(s / buf.length)); if (++n >= 20) { clearInterval(id); res({ state: c.state, rms: peak }); } }, 100);
  }));
  const m = await rms();  // Under the title menu only the song can sound.
  console.log(`${sec()}s title menu: audio state=${m.state} output_rms_peak=${m.rms.toFixed(4)}`);
  const [cx, cy] = [w / 2, 301 * Math.min(w / 1280, h / 720)];
  if (touch) await page.touchscreen.tap(cx, cy); else await page.mouse.click(cx, cy);
  await page.waitForTimeout(3000);
  await page.keyboard.press('Escape');  // A fresh save's Continue opens the Loadout: Back to the board.
  // Waits for the second song request (the stage change at wave 11) + SETTLE_S (the bot finishes wave 11 and
  // idles at 12, so only the song plays), or WAIT_S in all.
  const end = Date.now() + Number(process.env.WAIT_S || 600) * 1000;
  let next = Date.now() + 30000;  // When the next level line prints.
  while (Date.now() < end && asked < 2) {
    await page.waitForTimeout(1000);
    if (Date.now() > next) { const r = await rms(); console.log(`${sec()}s audio state=${r.state} output_rms_peak=${r.rms.toFixed(4)}`); next = Date.now() + 30000; }
  }
  await page.waitForTimeout(Number(process.env.SETTLE_S || 30) * 1000);
  const a = await rms();
  console.log(`${sec()}s audio state=${a.state} output_rms_peak=${a.rms.toFixed(4)} errors=${errors}`);
  await page.screenshot({ path: path.join(process.env.SHOT_DIR || '/tmp', `music_${w}x${h}${block ? '_blocked' : ''}.png`) });
  await browser.close(); server.closeAllConnections(); server.close();
  process.exit(0);
})();
