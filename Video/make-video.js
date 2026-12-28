// Makes the installation tutorial of the Download page, in both languages, from video.html.
//   node make-video.js                 the two videos and their covers, into docs/video
//   node make-video.js preview 12 45   only pictures of those seconds, into Video/preview, to check a change
// It needs Node with Playwright (npm install playwright), ffmpeg and internet, for the fonts of the site.
// After making new videos, raise every ?v= of the site.
const { chromium } = require('playwright');
const { spawn } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const docs = path.join(__dirname, '..', 'docs');
const FPS = 30;
const COVER = 2.5; // second of the video used as the cover
const [mode, ...seconds] = process.argv.slice(2);

// video.html uses the icons of the site: this small server shows both
const types = { '.html': 'text/html; charset=utf-8', '.svg': 'image/svg+xml' };
const server = require('http').createServer((request, response) => {
  const name = decodeURIComponent(request.url.split('?')[0]);
  const file = name === '/video.html' ? path.join(__dirname, 'video.html') : path.join(docs, path.normalize(name));
  fs.readFile(file, (error, data) => {
    response.writeHead(error ? 404 : 200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream' });
    response.end(data);
  });
});

async function open(browser, language) {
  const page = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
  page.on('pageerror', (error) => { throw error; });
  await page.goto(`http://127.0.0.1:${server.address().port}/video.html?l=${language}`, { waitUntil: 'networkidle' });
  await page.evaluate(async () => { render(0); await document.fonts.ready; });
  return page;
}

async function shot(page, second, file) {
  await page.evaluate((t) => render(t), second);
  await page.screenshot({ path: file, type: 'jpeg', quality: 94 });
}

const ffmpeg = (...options) => new Promise((resolve, reject) => {
  spawn('ffmpeg', ['-v', 'error', '-y', ...options], { stdio: 'inherit' })
    .on('error', reject)
    .on('exit', (code) => (code ? reject(new Error('ffmpeg: ' + code)) : resolve()));
});

async function make(language) {
  const frames = fs.mkdtempSync(path.join(os.tmpdir(), 'fivemos-video-'));
  const name = (i) => path.join(frames, String(i).padStart(5, '0') + '.jpg');

  // Two browsers for each language, each one with half of the frames
  await Promise.all([0, 1].map(async (half) => {
    const browser = await chromium.launch();
    const page = await open(browser, language);
    const total = Math.round(await page.evaluate(() => DUR) * FPS);
    for (let i = Math.floor(total * half / 2); i < Math.floor(total * (half + 1) / 2); i++) await shot(page, i / FPS, name(i));
    await browser.close();
  }));

  const target = path.join(docs, 'video', 'install-' + language);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  // The color options keep the gray of the site: without them the video comes out a little green
  await ffmpeg('-framerate', FPS, '-i', path.join(frames, '%05d.jpg'),
    '-vf', 'scale=in_range=pc:in_color_matrix=bt601:out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p',
    '-c:v', 'libx264', '-preset', 'medium', '-crf', 21, '-profile:v', 'high', '-level', '4.0', '-g', 60,
    '-color_range', 'tv', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-colorspace', 'bt709',
    '-an', '-movflags', '+faststart', target + '.mp4');
  await ffmpeg('-i', name(Math.round(COVER * FPS)), '-vf', 'scale=1280:-2', '-q:v', 3, target + '.jpg');
  fs.rmSync(frames, { recursive: true });
  console.log('Done: ' + target + '.mp4');
}

async function preview() {
  const folder = path.join(__dirname, 'preview');
  fs.mkdirSync(folder, { recursive: true });
  const browser = await chromium.launch();
  for (const language of ['pt', 'en']) {
    const page = await open(browser, language);
    for (const second of seconds) await shot(page, Number(second), path.join(folder, `${language}-${second}.jpg`));
  }
  await browser.close();
  console.log('Done: ' + folder);
}

server.listen(0, '127.0.0.1', async () => {
  try {
    await (mode === 'preview' ? preview() : Promise.all(['pt', 'en'].map(make)));
  } catch (error) {
    console.error(error);
    process.exitCode = 1;
  }
  server.close();
});
