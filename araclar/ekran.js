// Web sürümünü başsız tarayıcıda açar, senaryoyu oynatır, ekran görüntüsü alır.
// Kullanım: node araclar/ekran.js <senaryo> [cikti_klasoru]
const { chromium } = require('playwright');
const path = require('path');
const senaryo = process.argv[2] || 'acilis';
const cikti = process.argv[3] || '/tmp/ekran';
require('fs').mkdirSync(cikti, { recursive: true });
(async () => {
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const mobil = senaryo.startsWith('mobil');
  const ctx = await b.newContext(mobil ? { viewport: { width: 844, height: 390 }, hasTouch: true, isMobile: true } : { viewport: { width: 1280, height: 720 } });
  const p = await ctx.newPage();
  const kayit = [];
  p.on('console', m => { const t = m.text(); if (!t.includes('GL Driver') && !t.includes('ReadPixels')) kayit.push(m.type() + ': ' + t); });
  p.on('pageerror', e => kayit.push('SAYFA HATASI ' + e.message));
  const cek = async ad => { await p.screenshot({ path: path.join(cikti, ad + '.png') }); };
  const bekle = ms => p.waitForTimeout(ms);
  await p.goto('http://localhost:8765/index.html' + (senaryo === 'acilis' || mobil ? '' : senaryo === 'vitrin' ? '?oto&vitrin=' + (process.argv[4] || '2.5') : senaryo === 'savas' ? '?oto&adim=2' : senaryo === 'bengu' ? '?oto&adim=4' : '?oto'));
  await bekle(9000);
  if (senaryo === 'acilis') {
    await cek('acilis');
  } else if (senaryo === 'surus') {
    await cek('s0');
    await p.keyboard.down('KeyW'); await bekle(4000); await cek('s1');
    await p.keyboard.down('ShiftLeft'); await bekle(5000); await cek('s2');
    await p.keyboard.down('KeyD'); await bekle(2500); await cek('s3');
    await p.keyboard.up('KeyD'); await p.keyboard.up('ShiftLeft');
    await p.keyboard.down('Space'); await bekle(1500); await cek('s4');
    await p.keyboard.up('Space'); await bekle(600); await cek('s5');
    await p.keyboard.up('KeyW');
  } else if (senaryo === 'vitrin') {
    await bekle(1500); await cek('k_' + (process.argv[4] || '2.5'));
    await p.keyboard.down('Space'); await bekle(3000); await cek('kn_' + (process.argv[4] || '2.5'));
    await p.keyboard.up('Space');
  } else if (senaryo === 'bengu') {
    await bekle(1500); await cek('b0'); await bekle(9000); await cek('b1'); await bekle(11000); await cek('b2');
  } else if (senaryo === 'savas') {
    await p.keyboard.down('KeyW');
    for (let i = 0; i < 14; i++) {
      await bekle(1800);
      await p.keyboard.down('Space'); await bekle(1100);
      if (i % 2 === 0) await cek('v' + i);
      await p.keyboard.up('Space'); await bekle(300);
      if (i % 3 === 0) await cek('w' + i);
    }
    await p.keyboard.up('KeyW');
  } else if (mobil) {
    await cek('m0');
    await p.touchscreen.tap(422, 215); await bekle(2500); await cek('m1');
  }
  console.log(kayit.slice(0, 25).join('\n'));
  await b.close();
})();
