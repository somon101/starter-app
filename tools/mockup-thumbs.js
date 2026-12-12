// Картинки-превью макетов для карточек Студии: mockups/<id>/thumb.jpg и thumb.sha.
// Карточка показывает картинку (мгновенно), а не запускает отдельный браузер на каждый макет.
// thumb.sha — sha1 файла index.html, по которому снята картинка: если index.html поменялся,
// программа видит, что картинка устарела, и показывает макет вживую, пока картинку не переснимут.
// sha считается по тексту с переносами строк \n (на Windows git может отдать \r\n).
// Запуск: node tools/mockup-thumbs.js [--all]   (нужен пакет playwright и chromium)
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');
const { chromium } = require('playwright');

const root = path.join(__dirname, '..', 'mockups');
const all = process.argv.includes('--all');
const shaOf = (f) => crypto.createHash('sha1').update(fs.readFileSync(f, 'utf8').replace(/\r\n/g, '\n')).digest('hex');

(async () => {
  const ids = fs.readdirSync(root).filter((id) => !id.startsWith('_') && fs.existsSync(path.join(root, id, 'index.html')));
  const todo = ids.filter((id) => {
    const sha = shaOf(path.join(root, id, 'index.html'));
    const shaFile = path.join(root, id, 'thumb.sha');
    const ok = fs.existsSync(path.join(root, id, 'thumb.jpg')) && fs.existsSync(shaFile) && fs.readFileSync(shaFile, 'utf8').trim() === sha;
    return all || !ok;
  });
  if (!todo.length) return console.log('Картинки макетов свежие');
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 0.6 });
  for (const id of todo) {
    const dir = path.join(root, id);
    const sha = shaOf(path.join(dir, 'index.html'));
    const p = await ctx.newPage();
    try {
      await p.goto('file://' + path.join(dir, 'index.html'), { waitUntil: 'load', timeout: 20000 }).catch(() => {});
      await p.waitForTimeout(600);
      await p.screenshot({ path: path.join(dir, 'thumb.jpg'), type: 'jpeg', quality: 80 });
      fs.writeFileSync(path.join(dir, 'thumb.sha'), sha + '\n');
      console.log('Снята картинка:', id);
    } catch (e) {
      console.log('Не получилось:', id, e.message);
    }
    await p.close();
  }
  await b.close();
})();
