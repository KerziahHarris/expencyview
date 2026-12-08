/// Encrypted export / import (see PLAN.md "Export / import").
///
/// File: JSON text `{format, v, kdf, iterations, salt, iv, data}` where
/// `data` is AES-256-GCM ciphertext + 16-byte tag (base64). The key comes
/// from the passphrase with PBKDF2-HMAC-SHA256 and a random salt. The
/// passphrase is never stored anywhere.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'migration.dart';
import 'store.dart';
import 'strings.dart';

const backupFormat = 'expencyview-backup';
const encryptedFormat = 'expencyview-encrypted';
const encryptedVersion = 1;
const minPassphraseLength = 8;

/// OWASP's current PBKDF2-HMAC-SHA256 recommendation.
const defaultIterations = 600000;

/// Files outside this range are refused (too weak, or a stall attack).
const _minIterations = 1000;
const _maxIterations = 5000000;

enum BackupProblem {
  notBackup,
  newerApp,
  wrongPassphrase,
  corrupt,
  weakPassphrase,
}

class BackupException implements Exception {
  BackupException(this.problem);
  final BackupProblem problem;

  /// What to tell the user.
  String get message => switch (problem) {
    BackupProblem.notBackup => L.errNotBackup,
    BackupProblem.newerApp => L.errNewerApp,
    BackupProblem.wrongPassphrase => L.errWrongPass,
    BackupProblem.corrupt => L.errCorrupt,
    BackupProblem.weakPassphrase => L.errWeakPass(minPassphraseLength),
  };

  @override
  String toString() => message;
}

final _random = Random.secure();
Uint8List _randomBytes(int n) =>
    Uint8List.fromList(List.generate(n, (_) => _random.nextInt(256)));

Future<SecretKey> _deriveKey(
  String passphrase,
  List<int> salt,
  int iterations,
) => Pbkdf2(
  macAlgorithm: Hmac.sha256(),
  iterations: iterations,
  bits: 256,
).deriveKeyFromPassword(password: passphrase, nonce: salt);

/// The plain backup (what gets encrypted).
Map<String, dynamic> buildBackup(ExpenseStore store, {DateTime? now}) => {
  'format': backupFormat,
  'schema': currentSchema,
  'appVersion': appVersion,
  'exportedAt': (now ?? DateTime.now()).toUtc().toIso8601String(),
  'data': store.backupData(),
};

/// Encrypts the store's data into the text of a backup file.
Future<String> exportEncrypted(
  ExpenseStore store,
  String passphrase, {
  int iterations = defaultIterations,
}) async {
  if (passphrase.length < minPassphraseLength) {
    throw BackupException(BackupProblem.weakPassphrase);
  }
  if (store.isDemo) throw StateError('Export is off in demo mode');
  final salt = _randomBytes(16);
  final iv = _randomBytes(12);
  final key = await _deriveKey(passphrase, salt, iterations);
  final plain = utf8.encode(jsonEncode(buildBackup(store)));
  final box = await AesGcm.with256bits().encrypt(
    plain,
    secretKey: key,
    nonce: iv,
  );
  return jsonEncode({
    'format': encryptedFormat,
    'v': encryptedVersion,
    'kdf': 'PBKDF2-HMAC-SHA256',
    'iterations': iterations,
    'salt': base64Encode(salt),
    'iv': base64Encode(iv),
    'data': base64Encode([...box.cipherText, ...box.mac.bytes]),
  });
}

/// What a checked backup holds, before anything is replaced.
class BackupPreview {
  BackupPreview(this.data, this.scratch, this.exportedAt, this.appVersion);

  /// The inner `data`, migrated to the current schema; pass to
  /// [ExpenseStore.restoreBackup].
  final Map<String, dynamic> data;

  /// The backup loaded into a throwaway store, for the summary.
  final ExpenseStore scratch;
  final DateTime? exportedAt;
  final String? appVersion;

  int get folderCount => scratch.folders.length;
  int get itemCount => scratch.folders.fold(0, (n, f) => n + f.files.length);
  bool get hasBusiness => !scratch.business.isEmpty;
}

/// Decrypts and fully checks a backup file. Throws [BackupException];
/// changes nothing.
Future<BackupPreview> readEncrypted(String fileText, String passphrase) async {
  // 1. Outer file.
  final Map<String, dynamic> outer;
  try {
    outer = jsonDecode(fileText) as Map<String, dynamic>;
  } catch (_) {
    throw BackupException(BackupProblem.notBackup);
  }
  if (outer['format'] != encryptedFormat) {
    throw BackupException(BackupProblem.notBackup);
  }
  final v = (outer['v'] as num?)?.toInt() ?? 0;
  if (v > encryptedVersion) throw BackupException(BackupProblem.newerApp);
  final List<int> salt, iv, data;
  final int iterations;
  try {
    salt = base64Decode(outer['salt'] as String);
    iv = base64Decode(outer['iv'] as String);
    data = base64Decode(outer['data'] as String);
    iterations = (outer['iterations'] as num).toInt();
  } catch (_) {
    throw BackupException(BackupProblem.corrupt);
  }
  if (v != encryptedVersion ||
      outer['kdf'] != 'PBKDF2-HMAC-SHA256' ||
      salt.length < 16 ||
      iv.length != 12 ||
      data.length < 17 ||
      iterations < _minIterations ||
      iterations > _maxIterations) {
    throw BackupException(BackupProblem.corrupt);
  }

  // 2. Decrypt; a failed tag means a wrong passphrase or a changed file.
  final List<int> plain;
  try {
    final key = await _deriveKey(passphrase, salt, iterations);
    plain = await AesGcm.with256bits().decrypt(
      SecretBox(
        data.sublist(0, data.length - 16),
        nonce: iv,
        mac: Mac(data.sublist(data.length - 16)),
      ),
      secretKey: key,
    );
  } on SecretBoxAuthenticationError {
    throw BackupException(BackupProblem.wrongPassphrase);
  }

  // 3. Inner backup: format, schema, and a test load into a scratch store.
  try {
    final inner = jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
    if (inner['format'] != backupFormat) {
      throw BackupException(BackupProblem.notBackup);
    }
    final raw = Map<String, dynamic>.from(inner['data'] as Map);
    final migrated = migrate(raw);
    final scratch = ExpenseStore.validateBackup(migrated);
    return BackupPreview(
      migrated,
      scratch,
      DateTime.tryParse(inner['exportedAt'] as String? ?? ''),
      inner['appVersion'] as String?,
    );
  } on BackupException {
    rethrow;
  } on NewerSchemaException {
    throw BackupException(BackupProblem.newerApp);
  } catch (_) {
    throw BackupException(BackupProblem.corrupt);
  }
}
