// 在無頭 Chromium 與 Firefox 裡跑網頁版的自我測試（web/index.html#selftest），並各存一張剖面截圖。
// Run the web GUI's built-in self-test in headless Chromium and Firefox and save a cut-away screenshot.
//
//   npm install --no-save playwright@1.65.1 && npx playwright install chromium firefox
//   node scripts/web-selftest.mjs [out-dir]
import { chromium, firefox } from 'playwright';
import { mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const root = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const url = pathToFileURL(path.join(root, 'web', 'index.html')).href;
const out = process.argv[2] || path.join(root, 'out');
mkdirSync(out, { recursive: true });

let ok = true;
// CI 沒有 GPU：開啟軟體繪圖，截圖才看得到模型 / CI has no GPU: allow software WebGL for screenshots
const launch = {
  chromium: { args: ['--enable-unsafe-swiftshader', '--use-angle=swiftshader', '--ignore-gpu-blocklist'] },
  firefox: { firefoxUserPrefs: { 'webgl.force-enabled': true } },
};
for (const type of [chromium, firefox]) {
  const name = type.name();
  const browser = await type.launch(launch[name]);
  const page = await browser.newPage({ viewport: { width: 1280, height: 800 } });
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  page.on('console', m => { if (m.type() === 'error') console.log(`${name} console: ${m.text()}`); });
  page.on('worker', w => console.log(`${name}: worker started`));
  try {
    await page.goto(url + '#selftest');
    await page.waitForFunction(() => document.title.startsWith('SELFTEST'), null, { timeout: 180_000 });
    const text = await page.textContent('#selftest');
    console.log(`--- ${name} ---\n${text}`);
    if (!text.startsWith('SELFTEST PASS')) ok = false;

    await page.goto('about:blank');
    await page.goto(url + '#cutaway');
    await page.waitForFunction(() => document.getElementById('status').textContent.startsWith('已更新'), null, { timeout: 60_000 });
    await page.waitForTimeout(500);
    await page.screenshot({ path: path.join(out, `gui-${name}.png`) });
    console.log(`status: ${await page.textContent('#status')}`);
  } catch (e) {
    ok = false;
    console.log(`--- ${name} --- FAILED: ${e.message}\nstatus: ${await page.textContent('#status').catch(() => '?')}`);
  }
  if (errors.length) { ok = false; console.log(`${name} page errors:\n  ${errors.join('\n  ')}`); }
  await browser.close();
}
process.exit(ok ? 0 : 1);
