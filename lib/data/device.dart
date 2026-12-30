import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'ledger.dart';

class Preferences {
  const Preferences({
    this.theme = ThemeMode.system,
    this.pin,
    this.biometric = false,
    this.delay = 0,
    this.deferredBudgetMonth,
  });
  final ThemeMode theme;
  final String? pin, deferredBudgetMonth;
  final bool biometric;
  final int delay;
  Preferences copy({
    ThemeMode? theme,
    String? pin,
    bool? biometric,
    int? delay,
    String? deferredBudgetMonth,
    bool disable = false,
  }) => Preferences(
    theme: theme ?? this.theme,
    pin: disable ? null : pin ?? this.pin,
    biometric: disable ? false : biometric ?? this.biometric,
    delay: delay ?? this.delay,
    deferredBudgetMonth: deferredBudgetMonth ?? this.deferredBudgetMonth,
  );
  Map<String, dynamic> toJson() => {
    'theme': theme.name,
    'pin': pin,
    'biometric': biometric,
    'delay': delay,
    if (deferredBudgetMonth != null) 'deferredBudgetMonth': deferredBudgetMonth,
  };
  factory Preferences.fromJson(Map<String, dynamic> j) => Preferences(
    theme: ThemeMode.values.byName(j['theme']),
    pin: j['pin'],
    biometric: j['biometric'],
    delay: j['delay'],
    deferredBudgetMonth: j['deferredBudgetMonth'],
  );
}

typedef Snapshot = ({Ledger book, Preferences prefs});

class Device {
  static const _store = FlutterSecureStorage();
  static const _keyId = 'daily_expense_tracker.v1';
  final _cipher = AesGcm.with256bits();
  final _auth = LocalAuthentication();
  Future<File> get _file async =>
      File('${(await getApplicationSupportDirectory()).path}/ledger.v1');
  Future<SecretKey> _key({bool create = false}) async {
    final raw = await _store.read(key: _keyId);
    if (raw != null) return SecretKey(base64Decode(raw));
    if (!create) throw StateError('Storage key unavailable');
    final key = await _cipher.newSecretKey();
    await _store.write(
      key: _keyId,
      value: base64Encode(await key.extractBytes()),
    );
    return key;
  }

  Future<Snapshot> load(DateTime now) async {
    final file = await _file;
    if (!await file.exists()) {
      return (book: const Ledger(), prefs: const Preferences());
    }
    final box = SecretBox.fromConcatenation(
      await file.readAsBytes(),
      nonceLength: _cipher.nonceLength,
      macLength: _cipher.macAlgorithm.macLength,
    );
    final j = jsonDecode(
      utf8.decode(await _cipher.decrypt(box, secretKey: await _key())),
    );
    return (
      book: Ledger.restore(j['book'], now),
      prefs: Preferences.fromJson(j['prefs']),
    );
  }

  Future<void> save(Snapshot state) async {
    final file = await _file;
    final raw = utf8.encode(
      jsonEncode({'book': state.book.export(), 'prefs': state.prefs}),
    );
    final box = await _cipher.encrypt(
      raw,
      secretKey: await _key(create: !await file.exists()),
    );
    final temp = File('${file.path}.new');
    await temp.writeAsBytes(box.concatenation(), flush: true);
    await temp.rename(file.path);
  }

  Future<bool> identify() async {
    if (!await _auth.canCheckBiometrics ||
        (await _auth.getAvailableBiometrics()).isEmpty) {
      return false;
    }
    return _auth.authenticate(
      localizedReason: 'Unlock Daily Expense Tracker',
      biometricOnly: true,
    );
  }

  Future<String?> pickBackup() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result == null) return null;
    final file = result.files.single;
    if (file.size > 20000000) throw const FormatException('File size');
    return utf8.decode(file.bytes ?? await File(file.path!).readAsBytes());
  }

  Future<bool> export(String name, String source) async {
    final result = await FilePicker.platform.saveFile(
      fileName: name,
      bytes: Uint8List.fromList(utf8.encode(source)),
    );
    return kIsWeb || result != null;
  }
}

// Biometric prompts stay on the device. The verifier lives in the encrypted
// snapshot and is excluded from portable backups.
Future<String> pinVerifier(String digits, {String? saved}) async {
  final salt = saved == null
      ? (await SecretKeyData.random(length: 16).extractBytes())
      : base64Decode(saved.split('.').first);
  final key = await Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  ).deriveKeyFromPassword(password: digits, nonce: salt);
  return '${base64Encode(salt)}.${base64Encode(await key.extractBytes())}';
}
