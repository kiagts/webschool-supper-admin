import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:teraschool/utility/constant.dart';

class SecurityHelper {
  static Map<String, String> encryptData(String text) {
    final key = encrypt.Key.fromUtf8(encryptionKey);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));
    final encrypted = encrypter.encrypt(text, iv: iv);

    return {'iv': iv.base16, 'data': encrypted.base16};
  }

  static String decryptData({required String text, required String iv16}) {
    try {
      final key = encrypt.Key.fromUtf8(encryptionKey);
      final iv = encrypt.IV.fromBase16(iv16);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final decrypted = encrypter.decrypt(encrypt.Encrypted.fromBase16(text), iv: iv);
      return decrypted;
    } catch (error) {
      if (kDebugMode) {
        print('Decryption error: $error');
      }
      return '';
    }
  }
}
