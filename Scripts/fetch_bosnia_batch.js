const fs = require('fs');
const https = require('https');
const path = require('path');

const docIds = ['7915', '5437', '6396', '7453', '10259', '7892'];

const cookieJar = {};

function parseCookies(headers) {
  const raw = headers['set-cookie'];
  if (!raw) return;
  for (const c of raw) {
    const parts = c.split(';')[0].split('=');
    cookieJar[parts[0].trim()] = parts.slice(1).join('=');
  }
}

function getCookieHeader() {
  return Object.entries(cookieJar).map(([k, v]) => `${k}=${v}`).join('; ');
}

function request(url, options = {}, postData = null) {
  return new Promise((resolve, reject) => {
    const u = new URL(url);
    const reqOptions = {
      hostname: u.hostname,
      port: 443,
      path: u.pathname + u.search,
      method: options.method || 'GET',
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Cookie': getCookieHeader(),
        'X-Requested-With': 'XMLHttpRequest',
        ...(options.headers || {})
      }
    };

    const req = https.request(reqOptions, (res) => {
      parseCookies(res.headers);
      const chunks = [];
      res.on('data', chunk => chunks.push(chunk));
      res.on('end', () => {
        const body = Buffer.concat(chunks);
        if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
          let nextUrl = res.headers.location;
          if (!nextUrl.startsWith('http')) {
            nextUrl = new URL(nextUrl, `https://${u.hostname}${u.pathname}`).href;
          }
          return resolve(request(nextUrl, { method: 'GET' }));
        }
        resolve({ status: res.statusCode, headers: res.headers, body });
      });
    });
    req.on('error', reject);
    if (postData) req.write(postData);
    req.end();
  });
}

function downloadFile(url, dest) {
  return new Promise((resolve, reject) => {
    const u = new URL(url);
    const reqOptions = {
      hostname: u.hostname,
      port: 443,
      path: u.pathname + u.search,
      method: 'GET',
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Cookie': getCookieHeader()
      }
    };
    const file = fs.createWriteStream(dest);
    https.get(reqOptions, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        let nextUrl = res.headers.location;
        if (!nextUrl.startsWith('http')) nextUrl = new URL(nextUrl, `https://${u.hostname}`).href;
        return resolve(downloadFile(nextUrl, dest));
      }
      res.pipe(file);
      file.on('finish', () => {
        file.close(resolve);
      });
    }).on('error', (err) => {
      fs.unlink(dest, () => {});
      reject(err);
    });
  });
}

async function processDoc(docId) {
  const targetDir = path.join(__dirname, 'temp_' + docId);
  if (!fs.existsSync(targetDir)) {
    fs.mkdirSync(targetDir, { recursive: true });
  }

  console.log(`\n======================================================`);
  console.log(`[*] Fetching document details for ID: ${docId}...`);
  console.log(`======================================================`);

  const res = await request(`https://www.edisontd.nl/document-details/${docId}`);
  const docHtml = res.body.toString('utf8');
  fs.writeFileSync(path.join(targetDir, `doc_${docId}.html`), docHtml);

  // Metadata Extraction
  const countryM = docHtml.match(/data-testid="sidebar-country"[^>]*>([\s\S]*?)<\/div>/);
  const country = countryM ? countryM[1].replace(/<[^>]+>/g, '').trim() : 'Unknown';

  const docTypeM = docHtml.match(/<a[^>]*href="\/document-type-browser\/[^"]*"[^>]*>[\s\S]*?<\/a>\s*<\/div>\s*<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/);
  const docType = docTypeM ? docTypeM[1].replace(/<[^>]+>/g, '').trim() : 'Document';

  const modelM = docHtml.match(/<div class="breadcrumb model[^"]*">[\s\S]*?<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/);
  const model = modelM ? modelM[1].replace(/<[^>]+>/g, '').trim() : '';

  const docTitleM = docHtml.match(/setDocumentTitle',\s*'([^']+)'/);
  const docCode = docTitleM ? docTitleM[1] : '';

  // Dates & specs
  const dateMatch = docHtml.match(/<dt[^>]*>\s*Date of issue\s*<\/dt>\s*<dd[^>]*>\s*([\s\S]*?)\s*<\/dd>/i);
  const dateOfIssue = dateMatch ? dateMatch[1].replace(/<[^>]+>/g, '').trim() : '';

  const validityMatch = docHtml.match(/<dt[^>]*>\s*Validity\s*<\/dt>\s*<dd[^>]*>\s*([\s\S]*?)\s*<\/dd>/i);
  const validity = validityMatch ? validityMatch[1].replace(/<[^>]+>/g, '').trim() : '';

  const sizeMatch = docHtml.match(/<dt[^>]*>\s*Size\s*<\/dt>\s*<dd[^>]*>\s*([\s\S]*?)\s*<\/dd>/i);
  const size = sizeMatch ? sizeMatch[1].replace(/<[^>]+>/g, '').trim() : '';

  const pagesMatch = docHtml.match(/<dt[^>]*>\s*Pages\s*<\/dt>\s*<dd[^>]*>\s*([\s\S]*?)\s*<\/dd>/i);
  const pages = pagesMatch ? pagesMatch[1].replace(/<[^>]+>/g, '').trim() : '';

  console.log(`Country: ${country}`);
  console.log(`Document Type: ${docType}`);
  console.log(`Model: ${model}`);
  console.log(`Code: ${docCode}`);
  console.log(`Date of Issue: ${dateOfIssue}`);
  console.log(`Validity: ${validity}`);
  console.log(`Size: ${size}`);
  console.log(`Pages: ${pages}`);

  // Extract all images
  const imgRegex = /src="(\/media\/[^"]+)"/g;
  let match;
  const imageUrls = [];
  while ((match = imgRegex.exec(docHtml)) !== null) {
    if (!imageUrls.includes(match[1])) imageUrls.push(match[1]);
  }

  // Also check data-original or image viewer links
  const viewerRegex = /href="(\/media\/[^"]+)"/g;
  while ((match = viewerRegex.exec(docHtml)) !== null) {
    if (!imageUrls.includes(match[1])) imageUrls.push(match[1]);
  }

  console.log(`Found ${imageUrls.length} image references.`);

  const downloadedImages = [];
  for (const imgUrl of imageUrls) {
    const filename = path.basename(imgUrl);
    const dest = path.join(targetDir, filename);
    if (!fs.existsSync(dest) || fs.statSync(dest).size === 0) {
      process.stdout.write(`  Downloading ${filename}... `);
      try {
        await downloadFile(`https://www.edisontd.nl${imgUrl}`, dest);
        console.log(`OK (${fs.statSync(dest).size} bytes)`);
      } catch (err) {
        console.log(`FAILED: ${err.message}`);
      }
    } else {
      console.log(`  Already exists: ${filename} (${fs.statSync(dest).size} bytes)`);
    }
    if (fs.existsSync(dest) && fs.statSync(dest).size > 0) {
      downloadedImages.push(filename);
    }
  }

  // Descriptions / Features
  const features = [];
  const featureBlocks = docHtml.match(/<div class="card[^"]*feature-card[^"]*"[\s\S]*?<\/div>\s*<\/div>\s*<\/div>/g) || [];
  for (const block of featureBlocks) {
    const nameM = block.match(/<h5[^>]*>([\s\S]*?)<\/h5>/);
    const descM = block.match(/<p[^>]*class="card-text"[^>]*>([\s\S]*?)<\/p>/);
    if (nameM) {
      features.push({
        name: nameM[1].replace(/<[^>]+>/g, '').trim(),
        description: descM ? descM[1].replace(/<[^>]+>/g, '').trim() : ''
      });
    }
  }

  const meta = {
    docId,
    country,
    docType,
    model,
    docCode,
    dateOfIssue,
    validity,
    size,
    pages,
    features,
    downloadedImages
  };

  fs.writeFileSync(path.join(targetDir, 'metadata.json'), JSON.stringify(meta, null, 2), 'utf8');
  console.log(`Saved metadata.json with ${features.length} features.`);
}

async function main() {
  await request('https://www.edisontd.nl/about');
  for (const id of docIds) {
    await processDoc(id);
  }
  console.log('\nAll 6 documents downloaded and processed!');
}

main().catch(console.error);
