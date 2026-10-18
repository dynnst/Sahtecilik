import '../models/mrz_models.dart';

class MrzCalculatorService {
  static const List<int> _weights = [7, 3, 1];

  static int charToValue(String char) {
    if (char.isEmpty) return 0;
    final code = char.codeUnitAt(0);
    if (code >= 48 && code <= 57) {
      return code - 48; // '0'-'9' -> 0-9
    }
    if (code >= 65 && code <= 90) {
      return code - 55; // 'A'-'Z' -> 10-35
    }
    if (code >= 97 && code <= 122) {
      return code - 87; // 'a'-'z' -> 10-35
    }
    return 0; // '<' or other chars are 0
  }

  static int computeCheckDigit(String input) {
    int sum = 0;
    for (int i = 0; i < input.length; i++) {
      final val = charToValue(input[i]);
      final w = _weights[i % 3];
      sum += val * w;
    }
    return sum % 10;
  }

  static MrzValidationResult validateMrz(String rawMrz) {
    final clean = rawMrz.replaceAll('\r', '').trim();
    final lines = clean
        .split('\n')
        .map((l) => l.trim().toUpperCase())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.isEmpty) {
      return MrzValidationResult(
        isValid: false,
        scorePercent: 0,
        checkType: 'mrz',
        title: 'MRZ Doğrulama',
        statusLabel: 'Metin Girilmedi',
        badgeColor: 'red',
        checks: [],
        findings: ['Doğrulanacak MRZ metni bulunamadı.'],
      );
    }

    if (lines.length == 2 && lines[0].length >= 40 && lines[1].length >= 40) {
      return _validateTd3(lines[0], lines[1]);
    } else if (lines.length == 3 && lines[0].length >= 28) {
      return _validateTd1(lines[0], lines[1], lines[2]);
    } else if (lines.length == 2 && lines[0].length >= 34) {
      return _validateTd2(lines[0], lines[1]);
    } else {
      return _validateFallback(lines);
    }
  }

  static MrzValidationResult _validateTd3(String l1, String l2) {
    final docType = l1.substring(0, 2).replaceAll('<', '');
    final country = l1.length >= 5 ? l1.substring(2, 5).replaceAll('<', '') : '';

    final docNum = l2.length >= 9 ? l2.substring(0, 9).replaceAll('<', '') : '';
    final docNumCheck = l2.length >= 10 ? l2.substring(9, 10) : '';

    final birth = l2.length >= 19 ? l2.substring(13, 19) : '';
    final birthCheck = l2.length >= 20 ? l2.substring(19, 20) : '';

    final expiry = l2.length >= 27 ? l2.substring(21, 27) : '';
    final expiryCheck = l2.length >= 28 ? l2.substring(27, 28) : '';

    final compCheck = l2.length >= 44 ? l2.substring(43, 44) : '';

    final checks = <MrzCheckItem>[];
    final findings = <String>[];

    // 1. Doc Number
    final expDocNumCheck = computeCheckDigit(docNum).toString();
    final isDocNumOk = docNumCheck == expDocNumCheck;
    checks.add(MrzCheckItem(
      name: 'Pasaport / Belge Numarası',
      sourceValue: docNum,
      expected: expDocNumCheck,
      actual: docNumCheck,
      isValid: isDocNumOk,
      detail: isDocNumOk ? 'Kontrol hanesi geçerli.' : 'Hesaplanan ($expDocNumCheck) ile uyuşmuyor.',
    ));
    if (!isDocNumOk) findings.add('Belge numarası kontrol hanesi geçersiz.');

    // 2. Birth Date
    final expBirthCheck = computeCheckDigit(birth).toString();
    final isBirthOk = birthCheck == expBirthCheck;
    checks.add(MrzCheckItem(
      name: 'Doğum Tarihi (YYMMDD)',
      sourceValue: birth,
      expected: expBirthCheck,
      actual: birthCheck,
      isValid: isBirthOk,
      detail: isBirthOk ? 'Kontrol hanesi geçerli.' : 'Hesaplanan ($expBirthCheck) ile uyuşmuyor.',
    ));
    if (!isBirthOk) findings.add('Doğum tarihi kontrol hanesi geçersiz.');

    // 3. Expiry Date
    final expExpiryCheck = computeCheckDigit(expiry).toString();
    final isExpiryOk = expiryCheck == expExpiryCheck;
    checks.add(MrzCheckItem(
      name: 'Son Geçerlilik Tarihi (YYMMDD)',
      sourceValue: expiry,
      expected: expExpiryCheck,
      actual: expiryCheck,
      isValid: isExpiryOk,
      detail: isExpiryOk ? 'Kontrol hanesi geçerli.' : 'Hesaplanan ($expExpiryCheck) ile uyuşmuyor.',
    ));
    if (!isExpiryOk) findings.add('Son geçerlilik tarihi kontrol hanesi geçersiz.');

    // 4. Composite
    if (l2.length >= 44 && compCheck.isNotEmpty && compCheck != '<') {
      final compSource = l2.substring(0, 10) + l2.substring(13, 20) + l2.substring(21, 43);
      final expComp = computeCheckDigit(compSource).toString();
      final isCompOk = compCheck == expComp;
      checks.add(MrzCheckItem(
        name: 'Genel Sağlama (Composite)',
        sourceValue: 'MRZ Satır 2',
        expected: expComp,
        actual: compCheck,
        isValid: isCompOk,
        detail: isCompOk ? 'Genel kontrol hanesi geçerli.' : 'Hesaplanan ($expComp) ile uyuşmuyor.',
      ));
      if (!isCompOk) findings.add('Genel kompozit kontrol hanesi geçersiz.');
    }

    final validCount = checks.where((c) => c.isValid).length;
    final score = checks.isNotEmpty ? (validCount / checks.length) * 100.0 : 0.0;
    final allPassed = validCount == checks.length;

    if (allPassed) {
      findings.insert(0, '✓ Tüm ICAO Doc 9303 TD3 kontrol haneleri tam uyumludur.');
    }

    return MrzValidationResult(
      isValid: allPassed,
      scorePercent: score,
      checkType: 'TD3 (Pasaport)',
      title: 'ICAO Doc 9303 TD3 Pasaport Doğrulama',
      statusLabel: allPassed ? 'GEÇERLİ' : (score >= 50 ? 'KISMİ UYUM / ŞÜPHELİ' : 'GEÇERSİZ'),
      badgeColor: allPassed ? 'green' : (score >= 50 ? 'yellow' : 'red'),
      checks: checks,
      findings: findings,
      documentNumber: docNum,
      birthDate: birth,
      expiryDate: expiry,
      country: country,
      documentType: docType,
    );
  }

  static MrzValidationResult _validateTd1(String l1, String l2, String l3) {
    final docType = l1.substring(0, 2).replaceAll('<', '');
    final country = l1.length >= 5 ? l1.substring(2, 5).replaceAll('<', '') : '';
    final docNum = l1.length >= 14 ? l1.substring(5, 14).replaceAll('<', '') : '';
    final docNumCheck = l1.length >= 15 ? l1.substring(14, 15) : '';

    final birth = l2.length >= 6 ? l2.substring(0, 6) : '';
    final birthCheck = l2.length >= 7 ? l2.substring(6, 7) : '';

    final expiry = l2.length >= 14 ? l2.substring(8, 14) : '';
    final expiryCheck = l2.length >= 15 ? l2.substring(14, 15) : '';

    final checks = <MrzCheckItem>[];
    final findings = <String>[];

    // Doc Num
    final expDoc = computeCheckDigit(docNum).toString();
    final isDocOk = docNumCheck == expDoc;
    checks.add(MrzCheckItem(
      name: 'Belge Numarası',
      sourceValue: docNum,
      expected: expDoc,
      actual: docNumCheck,
      isValid: isDocOk,
      detail: isDocOk ? 'Kontrol hanesi geçerli.' : 'Hesaplanan ($expDoc) ile uyuşmuyor.',
    ));
    if (!isDocOk) findings.add('Belge no kontrol hanesi geçersiz.');

    // Birth
    final expBirth = computeCheckDigit(birth).toString();
    final isBirthOk = birthCheck == expBirth;
    checks.add(MrzCheckItem(
      name: 'Doğum Tarihi',
      sourceValue: birth,
      expected: expBirth,
      actual: birthCheck,
      isValid: isBirthOk,
      detail: isBirthOk ? 'Kontrol hanesi geçerli.' : 'Hesaplanan ($expBirth) ile uyuşmuyor.',
    ));
    if (!isBirthOk) findings.add('Doğum tarihi kontrol hanesi geçersiz.');

    // Expiry
    final expExp = computeCheckDigit(expiry).toString();
    final isExpOk = expiryCheck == expExp;
    checks.add(MrzCheckItem(
      name: 'Son Geçerlilik Tarihi',
      sourceValue: expiry,
      expected: expExp,
      actual: expiryCheck,
      isValid: isExpOk,
      detail: isExpOk ? 'Kontrol hanesi geçerli.' : 'Hesaplanan ($expExp) ile uyuşmuyor.',
    ));
    if (!isExpOk) findings.add('Son geçerlilik kontrol hanesi geçersiz.');

    final validCount = checks.where((c) => c.isValid).length;
    final score = checks.isNotEmpty ? (validCount / checks.length) * 100.0 : 0.0;
    final allPassed = validCount == checks.length;

    if (allPassed) {
      findings.insert(0, '✓ Tüm ICAO Doc 9303 TD1 kimlik kontrol haneleri tam uyumludur.');
    }

    return MrzValidationResult(
      isValid: allPassed,
      scorePercent: score,
      checkType: 'TD1 (Kimlik Kartı)',
      title: 'ICAO Doc 9303 TD1 Kimlik Kartı Doğrulama',
      statusLabel: allPassed ? 'GEÇERLİ' : 'GEÇERSİZ',
      badgeColor: allPassed ? 'green' : 'red',
      checks: checks,
      findings: findings,
      documentNumber: docNum,
      birthDate: birth,
      expiryDate: expiry,
      country: country,
      documentType: docType,
    );
  }

  static MrzValidationResult _validateTd2(String l1, String l2) {
    return _validateTd3(l1, l2);
  }

  static MrzValidationResult _validateFallback(List<String> lines) {
    return MrzValidationResult(
      isValid: false,
      scorePercent: 30,
      checkType: 'Bilinmeyen Format',
      title: 'Standart Dışı MRZ Metni',
      statusLabel: 'EKSİK VEYA BOZUK FORMAT',
      badgeColor: 'yellow',
      checks: [],
      findings: ['MRZ satır uzunlukları standart ICAO Doc 9303 (TD1/TD2/TD3) ile uyuşmuyor. Satır sayısı: ${lines.length}'],
    );
  }

  static MrzValidationResult validateTckn(String tckn) {
    final clean = tckn.trim();
    final checks = <MrzCheckItem>[];
    final findings = <String>[];

    if (clean.length != 11 || !RegExp(r'^[1-9][0-9]{10}$').hasMatch(clean)) {
      return MrzValidationResult(
        isValid: false,
        scorePercent: 0,
        checkType: 'TCKN',
        title: 'T.C. Kimlik Numarası Doğrulama',
        statusLabel: 'GEÇERSİZ FORMAT',
        badgeColor: 'red',
        checks: [],
        findings: ['T.C. Kimlik Numarası 11 haneli olmalı ve sıfır ile başlayamaz.'],
      );
    }

    final digits = clean.split('').map(int.parse).toList();
    final oddSum = digits[0] + digits[2] + digits[4] + digits[6] + digits[8];
    final evenSum = digits[1] + digits[3] + digits[5] + digits[7];

    final exp10 = ((oddSum * 7) - evenSum) % 10;
    final is10Ok = digits[9] == exp10;

    checks.add(MrzCheckItem(
      name: '10. Hane Algoritma Kontrolü',
      sourceValue: clean.substring(0, 9),
      expected: exp10.toString(),
      actual: digits[9].toString(),
      isValid: is10Ok,
      detail: is10Ok ? '10. hane matematiksel formülü doğrulandı.' : '10. hane formülü tutmuyor.',
    ));

    final totalFirst10 = digits.take(10).reduce((a, b) => a + b);
    final exp11 = totalFirst10 % 10;
    final is11Ok = digits[10] == exp11;

    checks.add(MrzCheckItem(
      name: '11. Hane Toplam Kontrolü',
      sourceValue: clean.substring(0, 10),
      expected: exp11.toString(),
      actual: digits[10].toString(),
      isValid: is11Ok,
      detail: is11Ok ? '11. hane toplam formülü doğrulandı.' : '11. hane formülü tutmuyor.',
    ));

    final allOk = is10Ok && is11Ok;
    if (allOk) {
      findings.add('✓ T.C. Kimlik Numarası algoritması başarıyla doğrulandı.');
    } else {
      findings.add('✗ T.C. Kimlik Numarası kontrol haneleri uyuşmuyor.');
    }

    return MrzValidationResult(
      isValid: allOk,
      scorePercent: allOk ? 100 : 0,
      checkType: 'TCKN',
      title: 'T.C. Kimlik No Doğrulama',
      statusLabel: allOk ? 'GEÇERLİ TCKN' : 'GEÇERSİZ TCKN',
      badgeColor: allOk ? 'green' : 'red',
      checks: checks,
      findings: findings,
      personalNumber: clean,
    );
  }
}
