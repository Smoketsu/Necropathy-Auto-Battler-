// ot_web_shot.js: drives the exported Web build in headless Chromium and saves screenshots (look checks;
// DECISIONS W8, X2). Adapted from Gravewatch's gw_menu_shot.js.
// Usage: NODE_PATH=$(npm root -g) node tools/ot_web_shot.js <build_dir> <out_dir> <W>x<H>[t] "<name>|<ot_flags>[|<steps>]" ...
//   e.g. node tools/ot_web_shot.js build/web /tmp/shots 844x390t "demo|--screen-demo=endgame|until:DEMO done"
// "t" = touch (a phone in landscape, device scale 2). <ot_flags> goes to ?ot_flags= (MainScreen.launch_flags():
// --autoplay=N, --screen-demo=ID, --seed=N). Every "DEMO at <shot>" console line (a demo's shot step on the Web)
// saves <name>_<shot>.png at once. <steps> (";"-separated) run after Play:
//   tap:x,y (viewport px) / key:Name (Playwright key) / wait:ms / shot:name / reload (same page, saves kept: it
//   taps Play again) / goto:<ot_flags> (the same page reopened with other flags, saves kept) /
//   until:<console text> (waits up to 15 min for a console line containing it).
// Console lines with ERROR / SCRIPT / WARNING and page errors are printed. Playwright comes from NODE_PATH.
const http = require('http'), fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
const [buildDir, outDir, size, ...jobs] = process.argv.slice(2);
const T = { '.html': 'text/html', '.js': 'application/javascript', '.wasm': 'application/wasm', '.png': 'image/png', '.pck': 'application/octet-stream' };
const server = http.createServer((q, r) => {
  const u = decodeURIComponent(q.url.split('?')[0]);
  const f = path.join(buildDir, u === '/' ? 'index.html' : u);
  fs.readFile(f, (e, d) => { if (e) { r.writeHead(404); r.end(); return; } r.writeHead(200, { 'Content-Type': T[path.extname(f)] || 'application/octet-stream' }); r.end(d); });
});
(async () => {
  fs.mkdirSync(outDir, { recursive: true });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const touch = size.endsWith('t');
  const [w, h] = size.replace('t', '').split('x').map(Number);
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  for (const j of jobs) {
    const [name, flags, steps] = j.split('|');
    const ctx = await browser.newContext({ viewport: { width: w, height: h }, hasTouch: touch, isMobile: touch, deviceScaleFactor: touch ? 2 : 1 });
    const page = await ctx.newPage();
    let vw = w, vh = h;  // Viewport now (resize: changes it).
    const css = (x, y) => {  // Layout px -> viewport px (canvas_items / expand; the design size follows the orientation).
      const [dw, dh] = vh > vw ? [720, 1280] : [1280, 720];
      const k = Math.min(vw / dw, vh / dh);
      return [x * k, y * k];
    };
    const cdp = touch ? await ctx.newCDPSession(page) : null;
    const touchAt = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' ? [] : [{ x, y }] });
    const lines = [];
    page.on('console', async (m) => {
      const t = m.text();
      lines.push(t);
      if (/ERROR|SCRIPT|WARNING/.test(t) || m.type() === 'error') console.log('CONSOLE', m.type(), t.slice(0, 300));
      const at = t.match(/^DEMO at (\S+)/);
      if (at) { await page.screenshot({ path: path.join(outDir, `${name}_${at[1]}.png`) }).catch(() => {}); console.log('shot', `${name}_${at[1]}`); }
      else if (/^DEMO (done|timeout)/.test(t)) console.log(t);
    });
    page.on('pageerror', (e) => console.log('PAGEERROR', e.message));
    const play = async () => {
      const b = page.locator('#status-play');
      await b.waitFor({ state: 'visible', timeout: 180000 }).catch(() => {});
      if (touch) await b.tap().catch(() => {}); else await b.click().catch(() => {});
      await page.waitForTimeout(5000);
    };
    await page.goto(`http://127.0.0.1:${server.address().port}/index.html?ot_flags=${flags || ''}`);
    await play();
    for (const s of (steps || '').split(';').filter(Boolean)) {
      const i = s.indexOf(':');
      const [op, arg] = i < 0 ? [s, ''] : [s.slice(0, i), s.slice(i + 1)];
      if (op === 'tap') { const [x, y] = arg.split(',').map(Number); if (touch) await page.touchscreen.tap(x, y); else await page.mouse.click(x, y); await page.waitForTimeout(700); }
      else if (op === 'ltap') { const [x, y] = css(...arg.split(',').map(Number)); if (touch) await page.touchscreen.tap(x, y); else await page.mouse.click(x, y); await page.waitForTimeout(700); }
      else if (op === 'ldrag') {
        const v = arg.split(',').map(Number); const [x1, y1] = css(v[0], v[1]); const [x2, y2] = css(v[2], v[3]);
        if (touch) {
          await touchAt('touchStart', x1, y1);
          for (let i = 1; i <= 16; i++) { await touchAt('touchMove', x1 + (x2 - x1) * i / 16, y1 + (y2 - y1) * i / 16); await page.waitForTimeout(30); }
          await touchAt('touchEnd', x2, y2);
        } else {
          await page.mouse.move(x1, y1); await page.mouse.down();
          for (let i = 1; i <= 16; i++) { await page.mouse.move(x1 + (x2 - x1) * i / 16, y1 + (y2 - y1) * i / 16); await page.waitForTimeout(30); }
          await page.mouse.up();
        }
        await page.waitForTimeout(700);
      }
      else if (op === 'resize') { [vw, vh] = arg.split('x').map(Number); await page.setViewportSize({ width: vw, height: vh }); await page.waitForTimeout(1500); }
      else if (op === 'key') { await page.keyboard.press(arg); await page.waitForTimeout(300); }
      else if (op === 'wait') await page.waitForTimeout(Number(arg));
      else if (op === 'shot') await page.screenshot({ path: path.join(outDir, `${name}_${arg}.png`) });
      else if (op === 'reload') { await page.reload(); await play(); }
      else if (op === 'goto') { await page.goto(`http://127.0.0.1:${server.address().port}/index.html?ot_flags=${arg}`); await play(); }
      else if (op === 'until') {
        const t0 = Date.now();
        while (!lines.some((l) => l.includes(arg)) && Date.now() - t0 < 900000) await page.waitForTimeout(500);
      }
    }
    await page.screenshot({ path: path.join(outDir, `${name}.png`) });
    console.log('saved', name, 'console errors:', lines.filter((l) => /ERROR|SCRIPT/.test(l)).length);
    await ctx.close();
  }
  await browser.close(); server.close();
})();
