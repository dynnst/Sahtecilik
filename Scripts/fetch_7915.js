const fs = require('fs');
const https = require('https');
const path = require('path');
const docHtml = fs.readFileSync('Scripts/temp_7915/doc_7915.html', 'utf8');

const imgRegex = /src="(\/media\/[^"?]+)/g;
let match;
const imageUrls = [];
while ((match = imgRegex.exec(docHtml)) !== null) {
  if (!imageUrls.includes(match[1])) imageUrls.push(match[1]);
}
const viewerRegex = /href="(\/media\/[^"?]+)/g;
while ((match = viewerRegex.exec(docHtml)) !== null) {
  if (!imageUrls.includes(match[1])) imageUrls.push(match[1]);
}

console.log('Found 7915 image URLs:', imageUrls);

function downloadFile(url, dest) {
  return new Promise((resolve, reject) => {
    const file = fs.createWriteStream(dest);
    https.get(url, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        return resolve(downloadFile(res.headers.location, dest));
      }
      res.pipe(file);
      file.on('finish', () => file.close(resolve));
    }).on('error', (err) => {
      fs.unlink(dest, () => {});
      reject(err);
    });
  });
}

async function run() {
  const downloaded = [];
  for (const imgUrl of imageUrls) {
    const filename = path.basename(imgUrl);
    const dest = path.join('Scripts/temp_7915', filename);
    process.stdout.write(`Downloading ${filename}... `);
    await downloadFile(`https://www.edisontd.nl${imgUrl}`, dest);
    console.log(`OK (${fs.statSync(dest).size} bytes)`);
    downloaded.push(filename);
  }

  const meta = {
    docId: '7915',
    country: 'Bosnia-Herzegovina',
    docType: 'National Passport',
    model: '010 - e-Passport model 2014',
    docCode: '563.NAP.010.S.0',
    dateOfIssue: '2014',
    validity: '10 years',
    size: '125 x 88 mm (ID-3)',
    pages: '34 pages',
    features: [],
    downloadedImages: downloaded
  };
  fs.writeFileSync('Scripts/temp_7915/metadata.json', JSON.stringify(meta, null, 2), 'utf8');
}
run();
