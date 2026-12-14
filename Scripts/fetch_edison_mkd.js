const fs = require('fs');
const https = require('https');
const path = require('path');

const docIds = ['8168', '5588', '5586', '7404', '7307', '5585', '5287', '6031'];
const rootDir = path.join(__dirname, 'temp_mkd');
if (!fs.existsSync(rootDir)) fs.mkdirSync(rootDir, { recursive: true });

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
    const headers = {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36',
      'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,*/*;q=0.8',
      'Cookie': getCookieHeader(),
      ...(options.headers || {})
    };
    const req = https.request({
      hostname: u.hostname,
      port: 443,
      path: u.pathname + u.search,
      method: options.method || 'GET',
      headers
    }, (res) => {
      parseCookies(res.headers);
      const chunks = [];
      res.on('data', chunk => chunks.push(chunk));
      res.on('end', () => {
        const body = Buffer.concat(chunks);
        if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
          let nextUrl = res.headers.location;
          if (!nextUrl.startsWith('http')) nextUrl = new URL(nextUrl, `https://${u.hostname}${u.pathname}`).href;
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
    const file = fs.createWriteStream(dest);
    const req = https.request({
      hostname: u.hostname,
      port: 443,
      path: u.pathname + u.search,
      method: 'GET',
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36',
        'Cookie': getCookieHeader(),
        'Referer': 'https://www.edisontd.nl/'
      }
    }, (res) => {
      if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
        file.close();
        try { fs.unlinkSync(dest); } catch (e) {}
        let nextUrl = res.headers.location;
        if (!nextUrl.startsWith('http')) nextUrl = new URL(nextUrl, `https://${u.hostname}`).href;
        return resolve(downloadFile(nextUrl, dest));
      }
      if (res.statusCode !== 200) {
        file.close();
        try { fs.unlinkSync(dest); } catch (e) {}
        return reject(new Error('HTTP ' + res.statusCode + ' for ' + url));
      }
      res.pipe(file);
      file.on('finish', () => file.close(resolve));
    });
    req.on('error', (err) => {
      try { fs.unlinkSync(dest); } catch (e) {}
      reject(err);
    });
    req.end();
  });
}

function strip(html) {
  return (html || '')
    .replace(/<script[\s\S]*?<\/script>/gi, ' ')
    .replace(/<style[\s\S]*?<\/style>/gi, ' ')
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/(p|div|li|tr|h\d)>/gi, '\n')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&#39;/g, "'")
    .replace(/&quot;/g, '"')
    .replace(/[ \t]+\n/g, '\n')
    .replace(/\n{3,}/g, '\n\n')
    .replace(/[ \t]{2,}/g, ' ')
    .trim();
}

async function acceptDisclaimer() {
  console.log('[1] EdisonTD oturumu ve feragat...');
  let res = await request('https://www.edisontd.nl/about');
  let html = res.body.toString('utf8');
  let m = html.match(/name="csrfmiddlewaretoken"\s+value="([^"]+)"/);
  if (!m) {
    console.log('  csrf bulunamadi, status=' + res.status);
    return;
  }
  const csrf = m[1];
  const postBody = `csrfmiddlewaretoken=${encodeURIComponent(csrf)}`;
  const postRes = await request('https://www.edisontd.nl/about', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Content-Length': Buffer.byteLength(postBody),
      'Referer': 'https://www.edisontd.nl/about',
      'Origin': 'https://www.edisontd.nl'
    }
  }, postBody);
  console.log('  feragat status=' + postRes.status + ' cookies=' + Object.keys(cookieJar).join(','));
}

async function fetchDoc(docId) {
  const targetDir = path.join(rootDir, docId);
  fs.mkdirSync(targetDir, { recursive: true });
  console.log(`\n[doc ${docId}] sayfa aliniyor...`);
  const res = await request(`https://www.edisontd.nl/document-details/${docId}`);
  const docHtml = res.body.toString('utf8');
  fs.writeFileSync(path.join(targetDir, `doc_${docId}.html`), docHtml);
  console.log(`  status=${res.status} html=${docHtml.length}`);

  const countryM = docHtml.match(/data-testid="sidebar-country"[^>]*>([\s\S]*?)<\/div>/);
  const country = countryM ? strip(countryM[1]) : '';

  const docTypeM = docHtml.match(/Document type:[\s\S]*?<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/i)
    || docHtml.match(/document-type-browser\/[^"]*"[\s\S]*?<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/i);
  const docType = docTypeM ? strip(docTypeM[1]) : '';

  const modelM = docHtml.match(/class="breadcrumb model[\s\S]*?<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/i);
  const model = modelM ? strip(modelM[1]) : '';

  const titleM = docHtml.match(/<title>([\s\S]*?)<\/title>/i);
  const pageTitle = titleM ? strip(titleM[1]) : '';

  const chapters = [];
  const partRegex = /<div class="document-part-wrapper[^"]*"[^>]*data-detail-url="([^"]+)"[\s\S]*?<img src="([^"]+)"[\s\S]*?<span class="font-small">([\s\S]*?)<\/span>/g;
  let pMatch;
  while ((pMatch = partRegex.exec(docHtml)) !== null) {
    chapters.push({
      detailUrl: pMatch[1],
      thumbnail: pMatch[2],
      title: strip(pMatch[3])
    });
  }
  console.log(`  country="${country}" type="${docType}" model="${model}" parts=${chapters.length}`);

  if (docHtml.includes('disclaimer') || docHtml.includes('csrfmiddlewaretoken') && chapters.length === 0) {
    console.log('  UYARI: feragat sayfasi donmus olabilir');
  }

  for (let i = 0; i < chapters.length; i++) {
    const ch = chapters[i];
    const chUrl = ch.detailUrl.startsWith('http') ? ch.detailUrl : `https://www.edisontd.nl${ch.detailUrl.split('?')[0]}`;
    console.log(`  [${i + 1}/${chapters.length}] ${ch.title}`);
    try {
      const chRes = await request(chUrl);
      const html = chRes.body.toString('utf8');
      fs.writeFileSync(path.join(targetDir, `part_${String(i + 1).padStart(2, '0')}.html`), html);

      const imgM = html.match(/<img[^>]*id="detail-image"[^>]*src="([^"]+)"/i)
        || html.match(/<img[^>]*class="[^"]*detail[^"]*"[^>]*src="([^"]+)"/i)
        || html.match(/<img[^>]*src="(\/media\/documents\/[^"]+)"/i)
        || html.match(/<img[^>]*src="(\/media\/[^"]+)"/i);
      ch.imageSrc = imgM ? imgM[1] : ch.thumbnail;

      const textBlock = html.match(/<div class="document-part-details[\s\S]*$/i)
        || html.match(/id="part-details[\s\S]*$/i);
      const main = html.match(/<main[\s\S]*?<\/main>/i);
      ch.description = strip((main && main[0]) || html).slice(0, 4000);

      const ext = path.extname((ch.imageSrc || '').split('?')[0]) || '.jpg';
      const cleanTitle = ch.title.toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_|_$/g, '').substring(0, 40) || 'part';
      const fileName = `${String(i + 1).padStart(2, '0')}_${cleanTitle}${ext}`;
      ch.savedFileName = fileName;
      const fullImgUrl = ch.imageSrc.startsWith('http') ? ch.imageSrc : `https://www.edisontd.nl${ch.imageSrc}`;
      await downloadFile(fullImgUrl, path.join(targetDir, fileName));
      const sz = fs.statSync(path.join(targetDir, fileName)).size;
      console.log(`    ${fileName} (${sz} bytes)`);
      if (sz < 800) console.log('    UYARI: dosya cok kucuk');
    } catch (err) {
      console.log('    HATA: ' + err.message);
      ch.error = err.message;
    }
  }

  const meta = { docId, country, docType, model, pageTitle, sourceUrl: `https://www.edisontd.nl/document-details/${docId}`, chapters: chapters.map(c => ({
    title: c.title,
    detailUrl: c.detailUrl,
    thumbnail: c.thumbnail,
    imageSrc: c.imageSrc,
    savedFileName: c.savedFileName,
    description: c.description,
    error: c.error
  })) };
  fs.writeFileSync(path.join(targetDir, 'metadata.json'), JSON.stringify(meta, null, 2), 'utf8');
  return meta;
}

async function run() {
  await acceptDisclaimer();
  const summary = [];
  for (const id of docIds) {
    try {
      const meta = await fetchDoc(id);
      summary.push({ id, country: meta.country, docType: meta.docType, model: meta.model, parts: meta.chapters.length, saved: meta.chapters.filter(c => c.savedFileName).length });
    } catch (err) {
      console.log('DOC HATA ' + id + ': ' + err.message);
      summary.push({ id, error: err.message });
    }
  }
  fs.writeFileSync(path.join(rootDir, 'summary.json'), JSON.stringify(summary, null, 2));
  console.log('\nOZET');
  console.log(JSON.stringify(summary, null, 2));
}

run().catch(err => {
  console.error(err);
  process.exit(1);
});
