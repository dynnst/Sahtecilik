const fs = require('fs');
const https = require('https');
const path = require('path');

const docId = '9306';
const targetDir = path.join(__dirname, 'temp_' + docId);
if (!fs.existsSync(targetDir)) {
  fs.mkdirSync(targetDir, { recursive: true });
}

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

async function run() {
  console.log(`[1] Connecting to EdisonTD and accepting cookies...`);
  let res = await request('https://www.edisontd.nl/about');
  let html = res.body.toString('utf8');
  let m = html.match(/name="csrfmiddlewaretoken"\s+value="([^"]+)"/);
  if (m) {
    const csrf = m[1];
    const postBody = `csrfmiddlewaretoken=${encodeURIComponent(csrf)}`;
    await request('https://www.edisontd.nl/about', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Content-Length': Buffer.byteLength(postBody),
        'Referer': 'https://www.edisontd.nl/about'
      }
    }, postBody);
  }

  console.log(`[2] Fetching document details for ID: ${docId}...`);
  res = await request(`https://www.edisontd.nl/document-details/${docId}`);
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

  console.log('Document Info:', { country, docType, model, docCode });

  // Main doc image (cover) if any
  const mainImgM = docHtml.match(/<img[^>]*class="document-header-image"[^>]*src="([^"]+)"/i) ||
                   docHtml.match(/<div class="document-image-container"[^>]*>[\s\S]*?<img[^>]*src="([^"]+)"/i) ||
                   docHtml.match(/id="document-image"[^>]*src="([^"]+)"/i);
  let coverUrl = mainImgM ? mainImgM[1] : null;

  // Chapter parts
  const chapters = [];
  const partRegex = /<div class="document-part-wrapper[^"]*"[^>]*data-detail-url="([^"]+)"[^>]*>[\s\S]*?<img src="([^"]+)"[\s\S]*?<span class="font-small">([\s\S]*?)<\/span>/g;
  let pMatch;
  while ((pMatch = partRegex.exec(docHtml)) !== null) {
    chapters.push({
      detailUrl: pMatch[1],
      thumbnail: pMatch[2],
      title: pMatch[3].trim()
    });
  }

  console.log(`Found ${chapters.length} parts/chapters in document ${docId}:`);
  for (let i = 0; i < chapters.length; i++) {
    const ch = chapters[i];
    console.log(`  [${i+1}/${chapters.length}] ${ch.title}`);
    const chUrl = ch.detailUrl.startsWith('http') ? ch.detailUrl : `https://www.edisontd.nl${ch.detailUrl.split('?')[0]}`;
    const chRes = await request(chUrl);
    ch.html = chRes.body.toString('utf8');

    // Extract detail image
    // Typically <img ... class="img-fluid ..." src="/media/..." ...> or id="detail-image"
    const imgM = ch.html.match(/<img[^>]*id="detail-image"[^>]*src="([^"]+)"/i) ||
                 ch.html.match(/<img[^>]*class="[^"]*img-fluid[^"]*"[^>]*src="(\/media\/[^"]+)"/i) ||
                 ch.html.match(/<img[^>]*src="(\/media\/documents\/[^"]+)"/i);
    if (imgM) {
      ch.imageSrc = imgM[1];
    } else {
      ch.imageSrc = ch.thumbnail;
    }

    // Extract description text
    const descM = ch.html.match(/<div class="document-part-description"[^>]*>([\s\S]*?)<\/div>/i) ||
                  ch.html.match(/<div class="description"[^>]*>([\s\S]*?)<\/div>/i) ||
                  ch.html.match(/<div class="col-md-7[^"]*"[^>]*>([\s\S]*?)<\/div>/i);
    ch.description = descM ? descM[1].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim() : '';

    // Download image
    if (ch.imageSrc) {
      let fullImgUrl = ch.imageSrc.startsWith('http') ? ch.imageSrc : `https://www.edisontd.nl${ch.imageSrc}`;
      const ext = path.extname(fullImgUrl.split('?')[0]) || '.jpg';
      const cleanTitle = ch.title.toLowerCase().replace(/[^a-z0-9]/g, '_').replace(/_+/g, '_').substring(0, 40);
      const fileName = `${String(i + 1).padStart(2, '0')}-${cleanTitle}${ext}`;
      ch.savedFileName = fileName;
      console.log(`    Downloading image -> ${fileName}`);
      await downloadFile(fullImgUrl, path.join(targetDir, fileName));
    }
  }

  // If cover not downloaded, use 01 or thumbnail
  if (coverUrl) {
    let fullCoverUrl = coverUrl.startsWith('http') ? coverUrl : `https://www.edisontd.nl${coverUrl}`;
    console.log(`Downloading cover -> cover.jpg`);
    await downloadFile(fullCoverUrl, path.join(targetDir, 'cover.jpg'));
  } else if (chapters.length > 0 && chapters[0].savedFileName) {
    fs.copyFileSync(path.join(targetDir, chapters[0].savedFileName), path.join(targetDir, 'cover.jpg'));
  }

  const metaData = { docId, country, docType, model, docCode, chapters };
  fs.writeFileSync(path.join(targetDir, 'metadata.json'), JSON.stringify(metaData, null, 2), 'utf8');
  console.log(`[✓] Download and parsing completed successfully for ID: ${docId}!`);
}

run().catch(console.error);
