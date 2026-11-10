const fs = require('fs');
const path = require('path');

const docIds = ['7915', '5437', '6396', '7453', '10259', '7892'];

for (const id of docIds) {
  const dir = path.join(__dirname, 'temp_' + id);
  const metaPath = path.join(dir, 'metadata.json');
  if (fs.existsSync(metaPath)) {
    const meta = JSON.parse(fs.readFileSync(metaPath, 'utf8'));
    const files = fs.readdirSync(dir).filter(f => f.endsWith('.jpg') || f.endsWith('.png'));
    console.log(`\nDoc ${id} (${meta.docCode}) - ${meta.docType} [${meta.model}]:`);
    console.log(`  Country: ${meta.country}`);
    console.log(`  Images count: ${files.length}`);
    for (const f of files) {
      console.log(`    - ${f} (${fs.statSync(path.join(dir, f)).size} bytes)`);
    }
  } else {
    console.log(`Doc ${id}: NO METADATA!`);
  }
}
