import 'dart:convert';

import 'package:crypto/crypto.dart';

class SecuriteMotDePasse {
  SecuriteMotDePasse._();

  static String hasher(String motDePasse) {
    final octets = utf8.encode(motDePasse);
    return sha256.convert(octets).toString();
  }

  static bool verifier(String motDePasse, String motDePasseHashe) {
    return hasher(motDePasse) == motDePasseHashe;
  }
}
