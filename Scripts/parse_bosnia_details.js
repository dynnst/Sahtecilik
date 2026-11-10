const fs = require('fs');
const path = require('path');

const docIds = ['7915', '5437', '6396', '7453', '10259', '7892'];

for (const id of docIds) {
  const htmlPath = path.join(__dirname, 'temp_' + id, `doc_${id}.html`);
  if (!fs.existsSync(htmlPath)) continue;
  const html = fs.readFileSync(htmlPath, 'utf8');

  console.log(`\n======================================================`);
  console.log(`Document ID: ${id}`);
  console.log(`======================================================`);

  // Document details / descriptions
  const titleM = html.match(/setDocumentTitle',\s*'([^']+)'/);
  console.log('Code:', titleM ? titleM[1] : '');

  // Look for image descriptions / captions in carousel or parts
  // In edisontd HTML, image carousel items often have captions or tooltips or feature cards
  const parts = [...html.matchAll(/<div class="document-part-wrapper[^"]*"[\s\S]*?<img src="([^"]+)"[\s\S]*?<span class="font-small">([\s\S]*?)<\/span>/g)];
  console.log('Parts:');
  for (const p of parts) {
    const filename = path.basename(p[1]);
    const label = p[2].replace(/<[^>]+>/g, '').trim();
    console.log(`  - ${filename} : ${label}`);
  }

  // Look for feature images and descriptions
  const features = [...html.matchAll(/<div class="card[^"]*feature-card[^"]*"[\s\S]*?<h5[^>]*>([\s\S]*?)<\/h5>[\s\S]*?<p[^>]*class="card-text"[^>]*>([\s\S]*?)<\/p>[\s\S]*?<img[^>]*src="([^"]+)"/g)];
  if (features.length > 0) {
    console.log('Features:');
    for (const f of features) {
      console.log(`  - ${f[1].trim()} (${path.basename(f[3])}): ${f[2].trim()}`);
    }
  }

  // Also check any general text or tables
  const dts = [...html.matchAll(/<dt[^>]*>([\s\S]*?)<\/dt>\s*<dd[^>]*>([\s\S]*?)<\/dd>/g)];
  for (const dt of dts) {
    const key = dt[1].replace(/<[^>]+>/g, '').trim();
    const val = dt[2].replace(/<[^>]+>/g, '').trim();
    console.log(`  ${key}: ${val}`);
  }
}
