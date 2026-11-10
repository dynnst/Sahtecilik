const fs = require('fs');
const https = require('https');
const path = require('path');
const { execSync } = require('child_process');

const repoDir = path.resolve(__dirname, '..');
const desktopPackagesDir = 'C:\\Users\\fb\\Desktop\\SAHTECİLİK PAKETLER';
const offlineRefDir = path.join(repoDir, 'Sahtecilik', 'App_Data', 'OfflineReferenceImages');
const repoPackagesDir = path.join(repoDir, 'Scripts', 'packages');
const webUploadsRefDir = path.join(repoDir, 'Sahtecilik', 'Uploads', 'References');

[desktopPackagesDir, offlineRefDir, repoPackagesDir, webUploadsRefDir].forEach(d => {
  if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
});

// Cookie jar for EdisonTD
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

function request(url, retries = 4) {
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
    https.request(reqOptions, (res) => {
      parseCookies(res.headers);
      const chunks = [];
      res.on('data', chunk => chunks.push(chunk));
      res.on('end', async () => {
        const body = Buffer.concat(chunks);
        if (res.statusCode === 503 && retries > 0) {
          console.log(`  [503 Rate limit] Waiting 3s before retrying ${url} (retries left: ${retries - 1})...`);
          await new Promise(r => setTimeout(r, 3000));
          return resolve(request(url, retries - 1));
        }
        if (res.statusCode >= 300 && res.statusCode < 400 && res.headers.location) {
          let nextUrl = res.headers.location;
          if (!nextUrl.startsWith('http')) {
            nextUrl = new URL(nextUrl, `https://${u.hostname}${u.pathname}`).href;
          }
          return resolve(request(nextUrl, retries));
        }
        resolve({ status: res.statusCode, headers: res.headers, body });
      });
    }).on('error', reject).end();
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
      file.on('finish', () => file.close(resolve));
    }).on('error', (err) => {
      fs.unlink(dest, () => {});
      reject(err);
    });
  });
}

const countryTranslations = {
  'Bulgaria': 'Bulgaristan',
  'Canada': 'Kanada',
  'China': 'Çin',
  'Croatia': 'Hırvatistan',
  'Cyprus': 'Güney Kıbrıs',
  'Czech Republic': 'Çek Cumhuriyeti',
  'Denmark': 'Danimarka',
  'Estonia': 'Estonya',
  'European Union': 'Avrupa Birliği',
  'European Communities': 'Avrupa Topluluğu',
  'Finland': 'Finlandiya',
  'France': 'Fransa',
  'Georgia': 'Gürcistan',
  'Germany': 'Almanya',
  'Greece': 'Yunanistan',
  'Hungary': 'Macaristan',
  'Iceland': 'İzlanda',
  'Interpol': 'İnterpol',
  'Iran': 'İran',
  'Iraq': 'Irak',
  'Ireland': 'İrlanda',
  'Italy': 'İtalya',
  'Kazakhstan': 'Kazakistan',
  'Kosovo': 'Kosova',
  'Kyrgyzstan': 'Kırgızistan',
  'Latvia': 'Letonya',
  'Liechtenstein': 'Lihtenştayn',
  'Lithuania': 'Litvanya',
  'Luxembourg': 'Lüksemburg'
};

const normalizedCountryNames = {
  'bulgaristan': 'Bulgaristan',
  'kanada': 'Kanada',
  'çin': 'Çin',
  'hırvatistan': 'Hırvatistan',
  'güney kıbrıs': 'Güney Kıbrıs',
  'çek cumhuriyeti': 'Çek Cumhuriyeti',
  'danimarka': 'Danimarka',
  'estonya': 'Estonya',
  'european communities': 'Avrupa Topluluğu',
  'european union': 'Avrupa Birliği',
  'finlandiya': 'Finlandiya',
  'fransa': 'Fransa',
  'gürcistan': 'Gürcistan',
  'almanya': 'Almanya',
  'yunanistan': 'Yunanistan',
  'macaristan': 'Macaristan',
  'i̇zlanda': 'İzlanda',
  'izlanda': 'İzlanda',
  'interpol': 'İnterpol',
  'i̇ran': 'İran',
  'iran': 'İran',
  'irak': 'Irak',
  'i̇rlanda': 'İrlanda',
  'irlanda': 'İrlanda',
  'i̇talya': 'İtalya',
  'italya': 'İtalya',
  'kazakistan': 'Kazakistan',
  'kosova': 'Kosova',
  'kırgızistan': 'Kırgızistan',
  'letonya': 'Letonya',
  'lichestain': 'Lihtenştayn',
  'lihtenştayn': 'Lihtenştayn',
  'litvanya': 'Litvanya',
  'lüksemburg': 'Lüksemburg'
};

function normalizeCountry(name) {
  if (!name) return 'Bilinmeyen';
  const lower = name.toLowerCase().trim();
  return normalizedCountryNames[lower] || countryTranslations[name] || name;
}

function translateDocType(rawType) {
  if (!rawType) return 'Referans Belge';
  const t = rawType.toLowerCase();
  if (t.includes('diplomatic passport')) return 'Diplomatik Pasaport';
  if (t.includes('service passport')) return 'Hizmet Pasaportu';
  if (t.includes('official passport')) return 'Resmi Pasaport';
  if (t.includes('emergency passport')) return 'Acil Pasaport';
  if (t.includes('alien') || t.includes("alien's passport")) return 'Yabancılar Pasaportu';
  if (t.includes('passport')) return 'Pasaport';
  if (t.includes('identity card') || t.includes('id card')) return 'Kimlik Kartı';
  if (t.includes('driving licence') || t.includes('driver licence')) return 'Sürücü Belgesi';
  if (t.includes('residence permit') || t.includes('residence card')) return 'İkamet İzni Kartı';
  if (t.includes('travel document')) return 'Seyahat Belgesi';
  if (t.includes('visa')) return 'Vize';
  if (t.includes('seafarer') || t.includes("seaman's book")) return 'Gemiadamı Cüzdanı';
  if (t.includes('laissez-passer')) return 'Geçiş Belgesi (Laissez-Passer)';
  return rawType;
}

function cleanFileName(str) {
  return (str || '')
    .replace(/[ğĞ]/g, 'g')
    .replace(/[üÜ]/g, 'u')
    .replace(/[şŞ]/g, 's')
    .replace(/[ıİ]/g, 'i')
    .replace(/[öÖ]/g, 'o')
    .replace(/[çÇ]/g, 'c')
    .replace(/[^a-zA-Z0-9_\-]/g, '_')
    .replace(/_+/g, '_')
    .replace(/^_|_$/g, '');
}

async function scrapeAndProcessDoc(docId, overrideCountry = null) {
  const tempDir = path.join(__dirname, 'temp_' + docId);
  if (!fs.existsSync(tempDir)) fs.mkdirSync(tempDir, { recursive: true });

  const htmlPath = path.join(tempDir, `doc_${docId}.html`);
  let docHtml = '';
  if (fs.existsSync(htmlPath) && fs.statSync(htmlPath).size > 1000) {
    const cached = fs.readFileSync(htmlPath, 'utf8');
    if (!cached.includes('503 Service Temporarily Unavailable') && !cached.includes('<title>503')) {
      docHtml = cached;
    }
  }
  if (!docHtml) {
    await new Promise(r => setTimeout(r, 1200)); // gentle pacing to avoid 503
    const res = await request(`https://www.edisontd.nl/document-details/${docId}`);
    docHtml = res.body.toString('utf8');
    if (docHtml.length > 1000 && !docHtml.includes('503 Service')) {
      fs.writeFileSync(htmlPath, docHtml, 'utf8');
    }
  }

  // Extract metadata
  const countryM = docHtml.match(/data-testid="sidebar-country"[^>]*>([\s\S]*?)<\/div>/);
  const rawCountry = countryM ? countryM[1].replace(/<[^>]+>/g, '').trim() : (overrideCountry || 'Unknown');
  const country = normalizeCountry(countryTranslations[rawCountry] || overrideCountry || rawCountry);

  const docTypeM = docHtml.match(/<a[^>]*href="\/document-type-browser\/[^"]*"[^>]*>[\s\S]*?<\/a>\s*<\/div>\s*<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/);
  const rawDocType = docTypeM ? docTypeM[1].replace(/<[^>]+>/g, '').trim() : 'Document';
  const docType = translateDocType(rawDocType);

  const modelM = docHtml.match(/<div class="breadcrumb model[^"]*">[\s\S]*?<div class="breadcrumb-item active\s*">\s*([\s\S]*?)\s*<\/div>/);
  const model = modelM ? modelM[1].replace(/<[^>]+>/g, '').trim() : '';

  const docTitleM = docHtml.match(/setDocumentTitle',\s*'([^']+)'/);
  const docCode = docTitleM ? docTitleM[1] : '';

  // Extract parts
  const partsRegex = /<div class="document-part-wrapper[^"]*"[\s\S]*?<img src="([^"]+)"[\s\S]*?<span class="font-small">([\s\S]*?)<\/span>/g;
  const parts = [];
  let pMatch;
  while ((pMatch = partsRegex.exec(docHtml)) !== null) {
    const imgUrl = pMatch[1];
    const filename = path.basename(imgUrl);
    const label = pMatch[2].replace(/<[^>]+>/g, '').trim();
    parts.push({ imgUrl, filename, label });
  }

  // Also collect any other images from HTML carousel if parts were empty
  if (parts.length === 0) {
    const imgRegex = /src="(\/media\/[^"?]+)/g;
    let im;
    while ((im = imgRegex.exec(docHtml)) !== null) {
      if (!parts.some(p => p.imgUrl === im[1])) {
        parts.push({ imgUrl: im[1], filename: path.basename(im[1]), label: 'Belge Katmanı' });
      }
    }
  }

  // Download all images to tempDir
  for (const p of parts) {
    const dest = path.join(tempDir, p.filename);
    if (!fs.existsSync(dest) || fs.statSync(dest).size === 0) {
      try {
        await downloadFile(`https://www.edisontd.nl${p.imgUrl}`, dest);
      } catch (err) {
        console.error(`  [!] Failed downloading ${p.filename}:`, err.message);
      }
    }
  }

  // Spectral mapping
  let visPart = null;
  let uvPart = null;
  let irPart = null;
  let wmPart = null;
  let microPart = null;
  const extraParts = [];

  // Match standard channels
  for (const p of parts) {
    const lbl = p.label.toLowerCase();
    if (!visPart && (lbl.includes('personalisation') || lbl.includes('biodata') || lbl.includes('bio-data') || lbl.includes('front') || lbl.includes('identity page') || lbl.includes('card (front)'))) {
      visPart = p;
    } else if (!uvPart && (lbl.includes('uv') || lbl.includes('ultraviolet') || lbl.includes('fluorescent'))) {
      uvPart = p;
    } else if (!irPart && (lbl.includes('ir') || lbl.includes('infrared') || lbl.includes('kızılötesi'))) {
      irPart = p;
    } else if (!wmPart && (lbl.includes('watermark') || lbl.includes('filigran') || lbl.includes('transmitted'))) {
      wmPart = p;
    } else if (!microPart && (lbl.includes('microtext') || lbl.includes('microprint') || lbl.includes('laminate') || lbl.includes('security feature') || lbl.includes('image of bearer') || lbl.includes('kinegram') || lbl.includes('ovi'))) {
      microPart = p;
    } else {
      extraParts.push(p);
    }
  }

  // Fallbacks if not assigned
  if (!visPart && parts.length > 0) {
    // Pick first part that isn't cover if possible
    const nonCover = parts.find(p => !p.label.toLowerCase().includes('cover'));
    visPart = nonCover || parts[0];
    const idx = extraParts.indexOf(visPart);
    if (idx !== -1) extraParts.splice(idx, 1);
  }

  // Ensure UV fallback if UV was put in extraParts
  if (!uvPart) {
    const uvIdx = extraParts.findIndex(p => p.label.toLowerCase().includes('uv'));
    if (uvIdx !== -1) {
      uvPart = extraParts[uvIdx];
      extraParts.splice(uvIdx, 1);
    }
  }

  // Ensure Watermark fallback if in extraParts
  if (!wmPart) {
    const wmIdx = extraParts.findIndex(p => p.label.toLowerCase().includes('watermark'));
    if (wmIdx !== -1) {
      wmPart = extraParts[wmIdx];
      extraParts.splice(wmIdx, 1);
    }
  }

  // Map extra layers with channel types
  const mappedExtra = [];
  let sortOrder = 6;
  for (const ep of extraParts) {
    const lbl = ep.label.toLowerCase();
    let channelType = 99; // Other
    let channelTypeName = 'Other';
    let title = ep.label;
    let desc = `${country} ${docType} adli detay görseli (${ep.label})`;
    let angle = null;

    if (lbl.includes('cover')) {
      channelType = 12;
      channelTypeName = 'Cover';
      title = `${docType} Dış Kapağı`;
      desc = `Dış kapak, kabartma baskı ve altın/gümüş varak devlet arması`;
    } else if (lbl.includes('rear endpaper') || lbl.includes('back endpaper')) {
      channelType = 13;
      channelTypeName = 'Back';
      title = `Arka Kapak İçi (Rear Endpaper)`;
      desc = `Arka kapak içi emniyet zemini ve giyos desenleri`;
    } else if (lbl.includes('front endpaper')) {
      channelType = 99;
      channelTypeName = 'Other';
      title = `Ön Kapak İçi (Front Endpaper)`;
      desc = `Ön kapak içi güvenlik dalga desenleri ve ultraviyole reaktif zemin`;
    } else if (lbl.includes('rear') || lbl.includes('back') || lbl.includes('card (back)')) {
      channelType = 13;
      channelTypeName = 'Back';
      title = `Belge Arka Yüz (Back / MRZ)`;
      desc = `Belge arka yüzeyi, makine okunabilir ICAO MRZ bandı veya optik unsurlar`;
    } else if (lbl.includes('binding') || lbl.includes('stitch') || lbl.includes('thread')) {
      channelType = 14;
      channelTypeName = 'Binding';
      title = `Cilt Dikiş İpliği`;
      desc = `Özel bükümlü floresan emniyet dikiş ipliği ve menteşe yapısı`;
    } else if (lbl.includes('watermark')) {
      channelType = 5;
      channelTypeName = 'Watermark';
      title = `İkincil Emniyet Filigranı`;
      desc = `Kağıt hamuruna gömülü çok tonlu emniyet filigranı ve güvenlik şeridi`;
      angle = 'İletilen Işık';
    } else if (lbl.includes('uv') || lbl.includes('ultraviolet')) {
      channelType = 1;
      channelTypeName = 'Uv365';
      title = `İkincil UV Emisyonu (365 nm)`;
      desc = `UV-A 365 nm altında floresan güvenlik lifleri ve görünmez baskı detayları`;
      angle = '365 nm';
    } else if (lbl.includes('validity') || lbl.includes('visa')) {
      channelType = 99;
      channelTypeName = 'Other';
      title = `Geçerlilik / Vize Sayfası`;
      desc = `Yetkili makam, vize sayfaları numaralandırması ve arka plan güvenlik zemin deseni`;
    } else if (lbl.includes('bearer') || lbl.includes('portrait') || lbl.includes('photo')) {
      channelType = 99;
      channelTypeName = 'Other';
      title = `Hamili Fotoğrafı ve Biyometri Alanı`;
      desc = `Lazer kazıma portre, gölgeli ikincil fotoğraf ve optik güvenlik elemanı`;
    }

    mappedExtra.push({
      part: ep,
      channelType,
      channelTypeName,
      title,
      desc,
      angle,
      sortOrder: sortOrder++
    });
  }

  // Create description in Turkish
  const desc = `${country} ${docType}${model ? ' (' + model + ')' : ''} [EdisonTD: ${docCode || 'Kod Yok'} - No: ${docId}]. Biyoveri ve kişiselleştirme alanı, ICAO standartlarında güvenlik unsurları, ${uvPart ? 'UV floresan emisyonları, ' : ''}${wmPart ? 'emniyet filigranı, ' : ''}${microPart ? 'mikrobaskı detayları, ' : ''}adli referans belge kaydı.`;

  // Build package folder
  const buildDir = path.join(__dirname, 'build_' + docId + '_refpkg');
  if (fs.existsSync(buildDir)) fs.rmSync(buildDir, { recursive: true, force: true });
  fs.mkdirSync(buildDir, { recursive: true });

  const manifest = {
    packageFormat: 'CEZAM-RefPackage-V1',
    exportedAt: new Date().toISOString(),
    id: parseInt(docId, 10),
    country,
    documentType: docType,
    description: desc,
    createdBy: 'Sistem Yöneticisi',
    createdAt: new Date().toISOString()
  };

  // Copy standard images
  if (visPart && fs.existsSync(path.join(tempDir, visPart.filename))) {
    fs.copyFileSync(path.join(tempDir, visPart.filename), path.join(buildDir, 'vis.jpg'));
    manifest.visibleImage = 'vis.jpg';
  }
  if (uvPart && fs.existsSync(path.join(tempDir, uvPart.filename))) {
    fs.copyFileSync(path.join(tempDir, uvPart.filename), path.join(buildDir, 'uv.jpg'));
    manifest.uvImage = 'uv.jpg';
  }
  if (irPart && fs.existsSync(path.join(tempDir, irPart.filename))) {
    fs.copyFileSync(path.join(tempDir, irPart.filename), path.join(buildDir, 'ir.jpg'));
    manifest.irImage = 'ir.jpg';
  }
  if (wmPart && fs.existsSync(path.join(tempDir, wmPart.filename))) {
    fs.copyFileSync(path.join(tempDir, wmPart.filename), path.join(buildDir, 'watermark.jpg'));
    manifest.watermarkImage = 'watermark.jpg';
  }
  if (microPart && fs.existsSync(path.join(tempDir, microPart.filename))) {
    fs.copyFileSync(path.join(tempDir, microPart.filename), path.join(buildDir, 'microprint.jpg'));
    manifest.microPrintImage = 'microprint.jpg';
  }

  // Copy extra images
  const addImagesArray = [];
  let eIdx = 1;
  for (const me of mappedExtra) {
    const archiveFileName = `extra_${eIdx}_${me.channelTypeName}.jpg`;
    const srcFile = path.join(tempDir, me.part.filename);
    if (fs.existsSync(srcFile)) {
      fs.copyFileSync(srcFile, path.join(buildDir, archiveFileName));
      addImagesArray.push({
        channelType: me.channelType,
        channelTypeName: me.channelTypeName,
        title: me.title,
        archiveFileName,
        description: me.desc,
        wavelengthOrAngle: me.angle,
        sortOrder: me.sortOrder,
        originalFile: me.part.filename
      });
      eIdx++;
    }
  }
  if (addImagesArray.length > 0) {
    manifest.additionalImages = addImagesArray;
  }

  // Regions
  const isCard = docType.toLowerCase().includes('kart') || docType.toLowerCase().includes('card') || docType.toLowerCase().includes('sürücü') || docType.toLowerCase().includes('licence');
  const regions = isCard ? [
    { regionType: 1, regionTypeName: 'Photo', customRegionName: 'Biyometrik Vesikalık Portre', x: 45, y: 75, width: 220, height: 280 },
    { regionType: 2, regionTypeName: 'Mrz', customRegionName: 'ICAO TD1 3-Satırlı MRZ Bandı', x: 30, y: 390, width: 740, height: 110 },
    { regionType: 3, regionTypeName: 'DocumentNumber', customRegionName: 'Seri / Belge Numarası', x: 480, y: 55, width: 280, height: 45 },
    { regionType: 4, regionTypeName: 'PersonalData', customRegionName: 'Hamili Kimlik ve Doğum Bilgileri', x: 290, y: 110, width: 470, height: 190 },
    { regionType: 6, regionTypeName: 'HologramKinegram', customRegionName: 'Optik Değişken Eleman / Kinegram', x: 200, y: 180, width: 140, height: 140 }
  ] : [
    { regionType: 1, regionTypeName: 'Photo', customRegionName: 'Biyometrik Vesikalık Portre', x: 60, y: 150, width: 260, height: 340 },
    { regionType: 2, regionTypeName: 'Mrz', customRegionName: 'ICAO TD3 2-Satırlı MRZ Bandı', x: 40, y: 560, width: 720, height: 100 },
    { regionType: 3, regionTypeName: 'DocumentNumber', customRegionName: 'Pasaport Numarası', x: 500, y: 80, width: 250, height: 50 },
    { regionType: 4, regionTypeName: 'PersonalData', customRegionName: 'Hamili Kimlik ve Uyruk Alanı', x: 340, y: 150, width: 420, height: 260 },
    { regionType: 6, regionTypeName: 'HologramKinegram', customRegionName: 'OVD / Kinegram Güvenlik Yaması', x: 240, y: 260, width: 160, height: 160 }
  ];

  manifest.regions = regions;
  fs.writeFileSync(path.join(buildDir, 'regions.json'), JSON.stringify(regions, null, 2), 'utf8');
  fs.writeFileSync(path.join(buildDir, 'manifest.json'), JSON.stringify(manifest, null, 2), 'utf8');

  // Zip into .refpkg via temp .zip
  const pkgBaseName = `CEZAM_RefPkg_${cleanFileName(country)}_${cleanFileName(docType)}_${docId}.refpkg`;
  const tempZipPath = path.join(__dirname, `temp_${docId}.zip`);
  if (fs.existsSync(tempZipPath)) fs.unlinkSync(tempZipPath);

  execSync(`powershell -Command "Compress-Archive -Path '${buildDir}\\*' -DestinationPath '${tempZipPath}' -Force"`);

  // Distribute .refpkg
  fs.copyFileSync(tempZipPath, path.join(desktopPackagesDir, pkgBaseName));
  fs.copyFileSync(tempZipPath, path.join(offlineRefDir, pkgBaseName));
  fs.copyFileSync(tempZipPath, path.join(repoPackagesDir, pkgBaseName));
  if (fs.existsSync(tempZipPath)) fs.unlinkSync(tempZipPath);

  // Copy images to Sahtecilik/Uploads/References/<docId>/
  const docUploadDir = path.join(webUploadsRefDir, String(docId));
  if (!fs.existsSync(docUploadDir)) fs.mkdirSync(docUploadDir, { recursive: true });

  const webImagePaths = {};
  if (manifest.visibleImage) {
    fs.copyFileSync(path.join(buildDir, 'vis.jpg'), path.join(docUploadDir, 'vis.jpg'));
    webImagePaths.visible = `/Uploads/References/${docId}/vis.jpg`;
  }
  if (manifest.uvImage) {
    fs.copyFileSync(path.join(buildDir, 'uv.jpg'), path.join(docUploadDir, 'uv.jpg'));
    webImagePaths.uv = `/Uploads/References/${docId}/uv.jpg`;
  }
  if (manifest.irImage) {
    fs.copyFileSync(path.join(buildDir, 'ir.jpg'), path.join(docUploadDir, 'ir.jpg'));
    webImagePaths.ir = `/Uploads/References/${docId}/ir.jpg`;
  }
  if (manifest.watermarkImage) {
    fs.copyFileSync(path.join(buildDir, 'watermark.jpg'), path.join(docUploadDir, 'watermark.jpg'));
    webImagePaths.watermark = `/Uploads/References/${docId}/watermark.jpg`;
  }
  if (manifest.microPrintImage) {
    fs.copyFileSync(path.join(buildDir, 'microprint.jpg'), path.join(docUploadDir, 'microprint.jpg'));
    webImagePaths.micro = `/Uploads/References/${docId}/microprint.jpg`;
  }

  // Copy additional images to docUploadDir
  if (manifest.additionalImages) {
    for (const ai of manifest.additionalImages) {
      fs.copyFileSync(path.join(buildDir, ai.archiveFileName), path.join(docUploadDir, ai.archiveFileName));
      ai.webImagePath = `/Uploads/References/${docId}/${ai.archiveFileName}`;
    }
  }

  console.log(`[+] SUCCESS: #${docId} (${country} - ${docType}) -> ${pkgBaseName} [${manifest.additionalImages ? manifest.additionalImages.length : 0} extra images]`);

  return {
    docId,
    country,
    docType,
    docCode,
    desc,
    webImagePaths,
    additionalImages: manifest.additionalImages || [],
    regions
  };
}

module.exports = {
  scrapeAndProcessDoc,
  request
};
