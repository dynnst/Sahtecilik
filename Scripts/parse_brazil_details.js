const fs = require('fs');
const path = require('path');

const docIds = ['9842', '10019', '6594', '10279', '3724', '8895', '10021', '3725', '5760'];

for (const id of docIds) {
  const htmlPath = path.join(__dirname, 'temp_' + id, `doc_${id}.html`);
  if (!fs.existsSync(htmlPath)) continue;
  const html = fs.readFileSync(htmlPath, 'utf8');

  console.log(`\n======================================================`);
  console.log(`Document ID: ${id}`);
  console.log(`======================================================`);

  const titleM = html.match(/setDocumentTitle',\s*'([^']+)'/);
  console.log('Code:', titleM ? titleM[1] : '');

  const parts = [...html.matchAll(/<div class="document-part-wrapper[^"]*"[\s\S]*?<img src="([^"]+)"[\s\S]*?<span class="font-small">([\s\S]*?)<\/span>/g)];
  console.log(`Parts (${parts.length}):`);
  for (const p of parts) {
    const filename = path.basename(p[1]);
    const label = p[2].replace(/<[^>]+>/g, '').trim();
    console.log(`  - ${filename} : ${label}`);
  }

  const dts = [...html.matchAll(/<dt[^>]*>([\s\S]*?)<\/dt>\s*<dd[^>]*>([\s\S]*?)<\/dd>/g)];
  for (const dt of dts) {
    const key = dt[1].replace(/<[^>]+>/g, '').trim();
    const val = dt[2].replace(/<[^>]+>/g, '').trim();
    console.log(`  ${key}: ${val}`);
  }
}
