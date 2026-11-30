// node render_card.cjs <card.html> <out.png>   1200x675 at deviceScaleFactor 2 (X/Twitter large image card)
const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1200, height: 675 }, deviceScaleFactor: 2 });
  await p.goto('file://' + require('path').resolve(process.argv[2]));
  await p.screenshot({ path: process.argv[3] });
  await b.close();
})();
