const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const rootDir = path.join(__dirname, 'temp_mkd');
const stageRoot = path.join(rootDir, '_stage');
const desktopDir = path.join(process.env.USERPROFILE, 'Desktop', 'Sahtecilik_Paketleri');

const typeMap = {
  '8168': { documentType: 'Umuma Mahsus Pasaport', slug: 'Umuma_Mahsus_Pasaport', booklet: true },
  '5588': { documentType: 'Umuma Mahsus Pasaport', slug: 'Umuma_Mahsus_Pasaport', booklet: true },
  '5586': { documentType: 'Diplomatik Pasaport', slug: 'Diplomatik_Pasaport', booklet: true },
  '7404': { documentType: 'Mülteci Seyahat Belgesi', slug: 'Multeci_Seyahat_Belgesi', booklet: true },
  '7307': { documentType: 'Yabancı Seyahat Belgesi', slug: 'Yabanci_Seyahat_Belgesi', booklet: true },
  '5585': { documentType: 'Hizmet Pasaportu', slug: 'Hizmet_Pasaportu', booklet: true },
  '5287': { documentType: 'Kolektif Pasaport', slug: 'Kolektif_Pasaport', booklet: true },
  '6031': { documentType: 'Oturum İzin Kartı', slug: 'Oturum_Izin_Karti', booklet: false }
};

function stripTags(html) {
  return (html || '')
    .replace(/<sup[\s\S]*?<\/sup>/gi, '')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&#39;/g, "'")
    .replace(/&quot;/g, '"')
    .replace(/\s+/g, ' ')
    .trim();
}

function parsePartHtml(html) {
  const sections = [];
  const secRe = /<h6[^>]*>([\s\S]*?)<\/h6>\s*<table[\s\S]*?<tbody>([\s\S]*?)<\/tbody>/gi;
  let sm;
  while ((sm = secRe.exec(html)) !== null) {
    const name = stripTags(sm[1]);
    const rows = [];
    const rowRe = /<th[^>]*>([\s\S]*?)<\/th>\s*<td[^>]*>([\s\S]*?)<\/td>/gi;
    let rm;
    while ((rm = rowRe.exec(sm[2])) !== null) {
      const key = stripTags(rm[1]).replace(/:$/, '');
      const value = stripTags(rm[2]);
      if (key && value) rows.push({ key, value });
    }
    sections.push({ name, rows });
  }
  return sections;
}

function titleTr(raw) {
  const t = (raw || '').toLowerCase();
  if (t.includes('uv')) return 'Morötesi (UV 365 nm)';
  if (t.includes('biographical')) return 'Biyografik Kimlik Sayfası (VIS)';
  if (t === 'cover' || t.startsWith('cover')) return 'Ön Kapak';
  if (t.includes('front endpaper')) return 'Ön Kapak İçi';
  if (t.includes('rear') || t.includes('back endpaper')) return 'Arka Kapak İçi';
  if (t.includes('image of bearer') || t.includes('photograph')) return 'Belge Sahibi Fotoğrafı';
  if (t.includes('watermark')) return 'Filigran';
  if (t.includes('binding')) return 'Cilt ve Güvenlik Dikişi';
  if (t.includes('security')) return 'Optik Güvenlik Unsurları';
  if (t.includes('laminate')) return 'Laminat / Hologram';
  if (t === 'front' || t.startsWith('front')) return 'Ön Yüz (VIS)';
  if (t === 'back' || t.startsWith('back')) return 'Arka Yüz';
  if (t.includes('validity')) return 'Geçerlilik Bilgileri';
  return raw;
}

function channelFor(raw) {
  const t = (raw || '').toLowerCase();
  if (t.includes('uv')) return { channelType: 1, channelTypeName: 'Uv365', wavelength: '365 nm' };
  if (t.includes('watermark')) return { channelType: 5, channelTypeName: 'Watermark', wavelength: 'İletilen ışık' };
  if (t.includes('binding')) return { channelType: 14, channelTypeName: 'Binding', wavelength: 'Cilt / dikiş' };
  if (t.includes('security') || t.includes('laminate')) return { channelType: 11, channelTypeName: 'OvdAngle', wavelength: 'OVD / değişken mürekkep' };
  if (t.includes('image of bearer') || t.includes('photograph')) return { channelType: 6, channelTypeName: 'Microprint', wavelength: 'Optik büyütme' };
  if (t === 'back' || t.startsWith('back') || t.includes('rear')) return { channelType: 13, channelTypeName: 'Back', wavelength: 'Beyaz ışık' };
  if (t.includes('cover')) return { channelType: 12, channelTypeName: 'Cover', wavelength: 'Beyaz ışık' };
  if (t.includes('biographical') || t === 'front' || t.startsWith('front ') || t.includes('validity')) {
    return { channelType: 0, channelTypeName: 'Visible', wavelength: 'Beyaz ışık' };
  }
  return { channelType: 99, channelTypeName: 'Other', wavelength: 'Beyaz ışık' };
}

function rowsToText(sections) {
  const parts = [];
  for (const s of sections) {
    for (const r of s.rows) parts.push(`${r.key}: ${r.value}`);
  }
  return parts.join('; ');
}

function clip(text, max) {
  if (!text) return '';
  if (text.length <= max) return text;
  return text.slice(0, max - 1).trimEnd() + '…';
}

function findChapter(chapters, pred) {
  return chapters.find(pred) || null;
}

function fileHash(filePath) {
  return crypto.createHash('md5').update(fs.readFileSync(filePath)).digest('hex');
}

function firstUnique(candidates, usedHashes) {
  for (const ch of candidates) {
    if (!ch || !ch.filePath) continue;
    const hash = ch.hash || fileHash(ch.filePath);
    ch.hash = hash;
    if (!usedHashes.has(hash)) return ch;
  }
  return candidates.find(Boolean) || null;
}

function forensicFacts(chapters) {
  const interesting = /watermark|reaction|security|binding|thread|laminate|ovi|page|fibre|fiber|ink|hologram|kinegram|number of pages|depicting|stitch/i;
  const bits = [];
  for (const ch of chapters) {
    for (const s of ch.sections || []) {
      for (const r of s.rows) {
        if (interesting.test(r.key) || interesting.test(r.value)) {
          if (/^none$/i.test(r.value) || /to be determined/i.test(r.value)) continue;
          bits.push(`${r.key}: ${r.value}`);
        }
      }
    }
  }
  return bits;
}

function bookletRegions(watermarkNote, securityNote) {
  return [
    { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Biyometrik Portre Fotoğrafı', x: 40, y: 180, width: 280, height: 360 },
    { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'Belge Numarası', x: 690, y: 65, width: 310, height: 70 },
    { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi', x: 350, y: 310, width: 250, height: 50 },
    { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Son Geçerlilik Tarihi', x: 350, y: 460, width: 250, height: 50 },
    { regionType: 4, regionTypeName: 'SewingThread', customRegionName: 'Cilt Güvenlik Dikişi', x: 5, y: 10, width: 40, height: 720 },
    { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'ICAO 9303 MRZ Bandı', x: 20, y: 580, width: 1000, height: 150 },
    { regionType: 7, regionTypeName: 'Custom', customRegionName: clip(watermarkNote || 'Filigran', 100), x: 700, y: 180, width: 300, height: 360 },
    { regionType: 7, regionTypeName: 'Custom', customRegionName: clip(securityNote || 'Optik değişken mürekkep / hologram', 100), x: 240, y: 200, width: 240, height: 280 }
  ];
}

function cardRegions() {
  return [
    { regionType: 0, regionTypeName: 'Photo', customRegionName: 'Belge Sahibi Fotoğrafı', x: 30, y: 70, width: 260, height: 320 },
    { regionType: 1, regionTypeName: 'PassportNumber', customRegionName: 'İzin / Belge Numarası', x: 320, y: 40, width: 420, height: 70 },
    { regionType: 2, regionTypeName: 'BirthDate', customRegionName: 'Doğum Tarihi', x: 320, y: 180, width: 300, height: 55 },
    { regionType: 3, regionTypeName: 'ExpiryDate', customRegionName: 'Geçerlilik (30 gün)', x: 320, y: 270, width: 300, height: 55 },
    { regionType: 5, regionTypeName: 'MrzLine', customRegionName: 'Makine Okunur Alan', x: 20, y: 480, width: 960, height: 120 },
    { regionType: 7, regionTypeName: 'Custom', customRegionName: 'UV Floresan Güvenlik', x: 40, y: 40, width: 920, height: 420 }
  ];
}

function copyAs(src, dest) {
  fs.copyFileSync(src, dest);
}

function buildOne(docId) {
  const meta = JSON.parse(fs.readFileSync(path.join(rootDir, docId, 'metadata.json'), 'utf8'));
  const spec = typeMap[docId];
  const chapters = meta.chapters.map((ch, i) => {
    const htmlPath = path.join(rootDir, docId, `part_${String(i + 1).padStart(2, '0')}.html`);
    const sections = fs.existsSync(htmlPath) ? parsePartHtml(fs.readFileSync(htmlPath, 'utf8')) : [];
    const filePath = ch.savedFileName ? path.join(rootDir, docId, ch.savedFileName) : null;
    return { ...ch, sections, filePath, text: rowsToText(sections) };
  }).filter(ch => ch.filePath && fs.existsSync(ch.filePath) && fs.statSync(ch.filePath).size > 800);

  chapters.forEach(ch => { ch.hash = fileHash(ch.filePath); });
  const tl = (ch) => (ch.title || '').toLowerCase();
  const vis = findChapter(chapters, ch => tl(ch).includes('biographical') || tl(ch) === 'front')
    || chapters[0];
  const used = new Set([vis.hash]);
  const uvs = chapters.filter(ch => tl(ch).includes('uv'));
  const uv = firstUnique(uvs, used) || vis;
  used.add(uv.hash);
  const ir = firstUnique([
    findChapter(chapters, ch => tl(ch).includes('binding')),
    findChapter(chapters, ch => tl(ch) === 'back'),
    uvs[1]
  ].filter(Boolean), used) || uv;
  used.add(ir.hash);
  const wm = firstUnique([
    findChapter(chapters, ch => tl(ch).includes('watermark')),
    uvs.find(ch => !used.has(ch.hash)),
    findChapter(chapters, ch => tl(ch).includes('endpaper'))
  ].filter(Boolean), used) || ir;
  used.add(wm.hash);
  const photo = findChapter(chapters, ch => tl(ch).includes('photograph') || tl(ch).includes('bearer'));
  const photoUsable = photo && !/position:\s*none/i.test(photo.text || '') && photo.hash !== vis.hash;
  const micro = firstUnique([
    findChapter(chapters, ch => tl(ch).includes('security') || tl(ch).includes('laminate')),
    photoUsable ? photo : null,
    ...uvs,
    ...chapters
  ].filter(Boolean), used) || wm;

  const facts = forensicFacts(chapters).join('; ');
  const description = clip(
    `Makedonya (Kuzey Makedonya, MKD) ${spec.documentType}. EdisonTD #${docId}, model ${meta.model}. Kaynak: ${meta.docType}. ${facts}`,
    500
  );

  const regions = spec.booklet
    ? bookletRegions(
        wm && tl(wm).includes('watermark') ? `Filigran — ${wm.text}` : 'Filigran',
        facts ? `Güvenlik — ${facts}` : 'Optik güvenlik unsuru'
      )
    : cardRegions();

  const stage = path.join(stageRoot, docId);
  fs.rmSync(stage, { recursive: true, force: true });
  fs.mkdirSync(path.join(stage, 'images'), { recursive: true });

  const layerFiles = {
    'vis.jpg': vis.filePath,
    'uv.jpg': uv.filePath,
    'ir.jpg': ir.filePath,
    'watermark.jpg': wm.filePath,
    'microprint.jpg': micro.filePath
  };
  for (const [name, src] of Object.entries(layerFiles)) {
    copyAs(src, path.join(stage, name));
    copyAs(src, path.join(stage, 'images', name));
  }

  const additionalImages = [];
  const titleSeen = {};
  chapters.forEach((ch, idx) => {
    const ext = path.extname(ch.savedFileName) || '.jpg';
    const archiveFileName = `extra_${idx + 1}${ext}`;
    copyAs(ch.filePath, path.join(stage, archiveFileName));
    const chInfo = channelFor(ch.title);
    let title = titleTr(ch.title);
    titleSeen[title] = (titleSeen[title] || 0) + 1;
    if (titleSeen[title] > 1) title = `${title} ${titleSeen[title]}`;
    additionalImages.push({
      channelType: chInfo.channelType,
      channelTypeName: chInfo.channelTypeName,
      title: clip(title, 150),
      archiveFileName,
      description: clip(ch.text || ch.title, 500),
      wavelengthOrAngle: chInfo.wavelength,
      sortOrder: idx + 1
    });
  });

  const manifest = {
    packageFormat: 'CEZAM-RefPackage-V1',
    exportedAt: new Date().toISOString(),
    id: Number(docId),
    country: 'Makedonya',
    documentType: spec.documentType,
    description,
    createdBy: `EdisonTD (${docId})`,
    createdAt: new Date().toISOString(),
    sourceUrl: meta.sourceUrl,
    model: meta.model,
    edisonDocumentType: meta.docType,
    edisonCountry: meta.country,
    visibleImage: 'vis.jpg',
    uvImage: 'uv.jpg',
    irImage: 'ir.jpg',
    watermarkImage: 'watermark.jpg',
    microPrintImage: 'microprint.jpg',
    regions,
    additionalImages
  };

  fs.writeFileSync(path.join(stage, 'manifest.json'), JSON.stringify(manifest, null, 2), 'utf8');
  fs.writeFileSync(path.join(stage, 'regions.json'), JSON.stringify(regions, null, 2), 'utf8');
  fs.writeFileSync(path.join(stage, 'features.json'), JSON.stringify(chapters.map(ch => ({
    title: ch.title,
    titleTr: titleTr(ch.title),
    file: ch.savedFileName,
    sections: ch.sections
  })), null, 2), 'utf8');

  const pkgName = `Makedonya_${spec.slug}_${docId}.refpkg`;
  return { docId, stage, pkgName, documentType: spec.documentType, model: meta.model, parts: chapters.length, description };
}

function main() {
  fs.mkdirSync(desktopDir, { recursive: true });
  const built = [];
  for (const id of Object.keys(typeMap)) {
    built.push(buildOne(id));
  }
  fs.writeFileSync(path.join(rootDir, 'stage_index.json'), JSON.stringify(built, null, 2), 'utf8');
  console.log(JSON.stringify(built.map(b => ({
    file: b.pkgName,
    type: b.documentType,
    model: b.model,
    parts: b.parts,
    descLen: b.description.length
  })), null, 2));
}

main();
