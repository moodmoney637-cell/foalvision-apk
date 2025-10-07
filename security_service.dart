import 'dart:convert';
import 'dart:io';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:crypto/crypto.dart';

class SecurityService {
  final _storage = FlutterSecureStorage();
  static const _masterKeyName = 'fwai_master_hash';

  Future<String> _deriveKey(String password) async {
    var bytes = utf8.encode(password + '_fwai_salt_2025');
    var digest = sha256.convert(bytes);
    return digest.toString().substring(0, 32);
  }

  Future<String> encryptAndSaveReport(Map<String, dynamic> report, String password) async {
    final keyStr = await _deriveKey(password);
    final key = enc.Key.fromUtf8(keyStr);
    final iv = enc.IV.fromLength(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));

    final jsonBytes = utf8.encode(jsonEncode(report));
    final encrypted = encrypter.encryptBytes(jsonBytes, iv: iv);

    final dir = await getApplicationDocumentsDirectory();
    final filename = 'report_${DateTime.now().millisecondsSinceEpoch}.bin';
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(encrypted.bytes);

    final existing = await _storage.read(key: _masterKeyName);
    final masterHash = sha256.convert(utf8.encode(password)).toString();
    if (existing == null) await _storage.write(key: _masterKeyName, value: masterHash);

    return file.path;
  }

  Future<Map<String, dynamic>?> loadAndDecryptReport(String filePath, String password) async {
    final file = File(filePath);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final keyStr = await _deriveKey(password);
    final key = enc.Key.fromUtf8(keyStr);
    final iv = enc.IV.fromLength(16);
    final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.gcm));
    try {
      final decrypted = encrypter.decryptBytes(enc.Encrypted(bytes), iv: iv);
      final jsonStr = utf8.decode(decrypted);
      return jsonDecode(jsonStr);
    } catch (e) {
      throw Exception('Decryption failed: $e');
    }
  }
}