const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');
const { scrapeAndProcessDoc, request } = require('./build_country_batch');

const batchFile = path.join(__dirname, 'batch_country_docs.json');
const batchData = JSON.parse(fs.readFileSync(batchFile, 'utf8'));

// Database connection helper using PowerShell
function executeSqlBatch(sqlStatements) {
  const tempSqlFile = path.join(__dirname, 'temp_exec.sql');
  fs.writeFileSync(tempSqlFile, sqlStatements, 'utf8');

  try {
    const cmd = `powershell -Command "$conn = New-Object System.Data.SqlClient.SqlConnection('Server=(localdb)\\MSSQLLocalDB;Database=PasaportDB;Integrated Security=True;'); $conn.Open(); $sql = Get-Content -Path '${tempSqlFile}' -Raw -Encoding UTF8; $cmd = $conn.CreateCommand(); $cmd.CommandText = $sql; $cmd.CommandTimeout = 120; $res = $cmd.ExecuteNonQuery(); $conn.Close(); Write-Host 'SQL OK: ' $res;"`;
    const out = execSync(cmd, { encoding: 'utf8' });
    console.log('  [DB]', out.trim());
  } catch (err) {
    console.error('  [DB ERROR]', err.message);
  } finally {
    if (fs.existsSync(tempSqlFile)) fs.unlinkSync(tempSqlFile);
  }
}

function escapeSql(str) {
  if (str === null || str === undefined) return 'NULL';
  return "N'" + String(str).replace(/'/g, "''") + "'";
}

function generateDocumentSql(docData) {
  const { docId, country, docType, desc, webImagePaths, additionalImages, regions } = docData;

  const vis = webImagePaths.visible ? escapeSql(webImagePaths.visible) : 'NULL';
  const uv = webImagePaths.uv ? escapeSql(webImagePaths.uv) : 'NULL';
  const ir = webImagePaths.ir ? escapeSql(webImagePaths.ir) : 'NULL';
  const wm = webImagePaths.watermark ? escapeSql(webImagePaths.watermark) : 'NULL';
  const micro = webImagePaths.micro ? escapeSql(webImagePaths.micro) : 'NULL';

  let sql = `
-- Doc #${docId} (${country} - ${docType})
BEGIN
    DECLARE @docId_${docId} INT;
    SELECT @docId_${docId} = Id FROM ReferenceDocuments WHERE Description LIKE '%No: ${docId}]%' OR Id = ${docId};

    IF @docId_${docId} IS NULL
    BEGIN
        INSERT INTO ReferenceDocuments (DocumentType, Country, Description, VisibleImagePath, UvImagePath, IrImagePath, WatermarkImagePath, MicroPrintImagePath, CreatedBy, CreatedBySicil, CreatedGate, SharingScope, CreatedAt)
        VALUES (${escapeSql(docType)}, ${escapeSql(country)}, ${escapeSql(desc)}, ${vis}, ${uv}, ${ir}, ${wm}, ${micro}, N'Sistem Yöneticisi', N'ADM001', N'GENEL MERKEZ', N'All', GETDATE());
        SET @docId_${docId} = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE ReferenceDocuments SET
            DocumentType = ${escapeSql(docType)},
            Country = ${escapeSql(country)},
            Description = ${escapeSql(desc)},
            VisibleImagePath = ${vis},
            UvImagePath = ${uv},
            IrImagePath = ${ir},
            WatermarkImagePath = ${wm},
            MicroPrintImagePath = ${micro}
        WHERE Id = @docId_${docId};
    END

    -- Bölgeler
    DELETE FROM DocumentRegions WHERE ReferenceDocumentId = @docId_${docId};
`;

  for (const r of regions) {
    sql += `    INSERT INTO DocumentRegions (ReferenceDocumentId, RegionType, CustomRegionName, X, Y, Width, Height) VALUES (@docId_${docId}, ${r.regionType}, ${escapeSql(r.customRegionName)}, ${r.x}, ${r.y}, ${r.width}, ${r.height});\n`;
  }

  sql += `
    -- Ek Katmanlar (AdditionalImages)
    DELETE FROM ReferenceDocumentImages WHERE ReferenceDocumentId = @docId_${docId};
`;

  for (const ai of additionalImages) {
    const angleSql = ai.wavelengthOrAngle ? escapeSql(ai.wavelengthOrAngle) : 'NULL';
    sql += `    INSERT INTO ReferenceDocumentImages (ReferenceDocumentId, ChannelType, Title, ImagePath, Description, WavelengthOrAngle, SortOrder, CreatedAt) VALUES (@docId_${docId}, ${ai.channelType}, ${escapeSql(ai.title)}, ${escapeSql(ai.webImagePath)}, ${escapeSql(ai.description)}, ${angleSql}, ${ai.sortOrder}, GETDATE());\n`;
  }

  sql += `END;\n`;
  return sql;
}

async function processCountry(countryName) {
  const docIds = batchData[countryName];
  if (!docIds || docIds.length === 0) {
    console.log(`[!] Ülke bulunamadı veya belge listesi boş: ${countryName}`);
    return;
  }

  console.log(`\n========================================================================`);
  console.log(`[*] BAŞLATILDI: ${countryName} (${docIds.length} Belge)`);
  console.log(`========================================================================`);

  // Ensure cookies
  await request('https://www.edisontd.nl/');
  await request('https://www.edisontd.nl/about');

  let countrySql = `SET NOCOUNT ON;\n`;
  let processedCount = 0;

  for (let i = 0; i < docIds.length; i++) {
    const docId = docIds[i];
    console.log(`\n[${i + 1}/${docIds.length}] Belge İşleniyor: ID #${docId} (${countryName})...`);
    try {
      const docResult = await scrapeAndProcessDoc(docId, countryName);
      countrySql += generateDocumentSql(docResult);
      processedCount++;
    } catch (err) {
      console.error(`  [!] HATA #${docId}:`, err.message);
    }
  }

  // Save SQL file for this country
  const safeCountry = countryName.toLowerCase().replace(/[^a-z0-9]/g, '_');
  const sqlFile = path.join(__dirname, `insert_${safeCountry}_${processedCount}.sql`);
  fs.writeFileSync(sqlFile, countrySql, 'utf8');
  console.log(`\n[+] SQL Betiği Kaydedildi: ${sqlFile}`);

  // Execute SQL in database
  console.log(`[*] Veritabanına aktarılıyor (PasaportDB)...`);
  executeSqlBatch(countrySql);
  console.log(`[✓] TAMAMLANDI: ${countryName} (${processedCount}/${docIds.length} Belge)`);
}

async function main() {
  const targetCountries = process.argv.slice(2);
  const countriesToProcess = (targetCountries.length > 0 && targetCountries[0] !== 'all')
    ? targetCountries
    : Object.keys(batchData);

  console.log(`İşlenecek Ülke Sayısı: ${countriesToProcess.length}`);
  console.log('Ülkeler:', countriesToProcess.join(', '));

  for (const c of countriesToProcess) {
    await processCountry(c);
  }

  console.log('\n========================================================================');
  console.log('TÜM BELİRTİLEN ÜLKELERİN İŞLEMLERİ BAŞARIYLA TAMAMLANDI!');
  console.log('========================================================================\n');
}

main().catch(console.error);
