// Draws build/preview.json as pictures. An approximation: fonts, light and
// spacing differ from Roblox. Usage: node tools/preview/render.js <three.module.js folder> <output folder>
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
const http = require('http');
const [three, out] = process.argv.slice(2);
const shots = JSON.parse(fs.readFileSync('build/preview.json', 'utf8'));

const page = `<body style="margin:0;font-family:'Baloo 2','Fredoka',Verdana,sans-serif;font-weight:700"><script type="module">
import * as T from '/three.module.js';
const css = c => 'rgb(' + c.map(v => Math.round(v * 255)).join(',') + ')';
window.draw = shot => {
  document.querySelectorAll('.shot').forEach(e => e.remove());
  const root = document.createElement('div'); root.className = 'shot';
  root.style.cssText = 'position:relative;overflow:hidden;width:' + shot.width + 'px;height:' + shot.height + 'px';
  document.body.append(root);
  const gl = new T.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true });
  gl.setPixelRatio(2); gl.setSize(shot.width, shot.height); root.append(gl.domElement);
  const scene = new T.Scene(); scene.background = new T.Color(0x9adcff);
  scene.add(new T.HemisphereLight(0xffffff, 0x9988aa, 2.2));
  const sun = new T.DirectionalLight(0xffffff, 1.4); sun.position.set(6, 14, 12); scene.add(sun);
  const matrix = c => new T.Matrix4().set(c[3],c[4],c[5],c[0], c[6],c[7],c[8],c[1], c[9],c[10],c[11],c[2], 0,0,0,1);
  for (const p of shot.parts) {
    const color = new T.Color().setRGB(...p.color, T.SRGBColorSpace);
    const mesh = new T.Mesh(new T.BoxGeometry(...p.size), p.neon ? new T.MeshBasicMaterial({ color }) : new T.MeshLambertMaterial({ color }));
    mesh.matrixAutoUpdate = false; mesh.matrix.copy(matrix(p.cframe)); scene.add(mesh);
  }
  const camera = new T.PerspectiveCamera(70, shot.width / shot.height, 0.1, 500);
  matrix(shot.camera).decompose(camera.position, camera.quaternion, camera.scale);
  gl.render(scene, camera);
  for (const u of shot.ui) {
    const e = document.createElement('div');
    e.style.cssText = 'position:absolute;box-sizing:border-box;display:flex;align-items:center;justify-content:center;text-align:center;line-height:1.05;left:' + u.x + 'px;top:' + u.y + 'px;width:' + u.w + 'px;height:' + u.h + 'px';
    if (u.background) e.style.background = css(u.background);
    if (u.radius) e.style.borderRadius = u.radius + 'px';
    if (u.stroke && u.background) e.style.outline = u.stroke.width + 'px solid ' + css(u.stroke.color);
    root.append(e);
    if (u.text) {
      const s = document.createElement('span'); s.textContent = u.text; s.style.color = css(u.color); e.append(s);
      if (u.stroke) s.style.cssText += ';-webkit-text-stroke:' + u.stroke.width * 2 + 'px ' + css(u.stroke.color) + ';paint-order:stroke fill';
      let size = u.maxSize || 100;
      do { s.style.fontSize = size + 'px'; size -= 1; } while (size > 5 && (s.offsetHeight > u.h || s.offsetWidth > u.w + 1 || s.scrollWidth > u.w + 1));
    }
  }
};
window.ready = true;
</script></body>`;

(async () => {
  const server = http.createServer((req, res) => {
    if (req.url === '/') { res.setHeader('content-type', 'text/html'); return res.end(page); }
    res.setHeader('content-type', 'text/javascript');
    const file = path.join(three, path.basename(req.url));
    fs.existsSync(file) ? fs.createReadStream(file).pipe(res) : (res.statusCode = 404, res.end());
  }).listen(0);
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  const tab = await browser.newPage({ viewport: { width: 740, height: 330 }, deviceScaleFactor: 2 });
  tab.on('pageerror', e => console.log(String(e)));
  await tab.goto('http://localhost:' + server.address().port + '/');
  await tab.waitForFunction('window.ready');
  fs.mkdirSync(out, { recursive: true });
  for (const shot of shots) {
    await tab.evaluate(s => window.draw(s), shot);
    await tab.screenshot({ path: path.join(out, shot.name + '.png') });
  }
  await browser.close(); server.close();
})();
