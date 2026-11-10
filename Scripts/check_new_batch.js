const fs = require('fs');
const https = require('https');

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

function request(url) {
  return new Promise((resolve, reject) => {
    const u = new URL(url);
    const reqOptions = {
      hostname: u.hostname,
      port: 443,
      path: u.pathname + u.search,
      method: 'GET',
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Cookie': getCookieHeader(),
        'X-Requested-With': 'XMLHttpRequest'
      }
    };
    const req = https.request(reqOptions, (res) => {
      parseCookies(res.headers);
      const chunks = [];
      res.on('data', chunk => chunks.push(chunk));
      res.on('end', () => {
        if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
          let nextUrl = res.headers.location;
          if (!nextUrl.startsWith('http')) {
            nextUrl = new URL(nextUrl, `https://${u.hostname}${u.pathname}`).href;
          }
          return resolve(request(nextUrl));
        }
        resolve({ status: res.statusCode, headers: res.headers, body: Buffer.concat(chunks).toString('utf8') });
      });
    });
    req.on('error', reject);
    req.end();
  });
}

async function main() {
  await request('https://www.edisontd.nl/about');

  console.log('--- Checking 563 ---');
  const res563 = await request('https://www.edisontd.nl/document-type-browser/563');
  console.log('563 status:', res563.status, 'body len:', res563.body.length);
  const matches563 = [...res563.body.matchAll(/\/document-details\/(\d+)/g)].map(m => m[1]);
  console.log('Doc IDs found in 563:', [...new Set(matches563)]);
  const title563 = res563.body.match(/<title>([^<]+)<\/title>/);
  console.log('563 Title:', title563 ? title563[1].trim() : 'no title');

  const testIds = ['7915', '5437', '6396', '7453', '10259', '7892'];
  for (const id of testIds) {
    const res = await request(`https://www.edisontd.nl/document-details/${id}`);
    const countryM = res.body.match(/data-testid="sidebar-country"[^>]*>([\s\S]*?)<\/div>/);
    const docTitleM = res.body.match(/setDocumentTitle',\s*'([^']+)'/);
    const breadcrumbM = res.body.match(/<div class="breadcrumb document-type[^"]*">([\s\S]*?)<\/div>/);
    console.log(id, '->', countryM ? countryM[1].replace(/<[^>]+>/g, '').trim() : '?', docTitleM ? docTitleM[1] : '?', breadcrumbM ? breadcrumbM[1].replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim() : '');
  }
}

main().catch(console.error);
