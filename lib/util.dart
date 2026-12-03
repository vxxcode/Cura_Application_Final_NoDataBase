import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';

const List<String> categories = ['Books', 'Clothes', 'Crafts', 'Gadgets'];
const List<String> conditions = ['New', 'Like New', 'Good', 'Fair'];
const List<String> causes = [
  'Education',
  'Health',
  'Environment',
  'Animals',
  'Disaster Relief',
  'Hunger',
];
const List<String> paymentMethods = [
  'Card (simulation)',
  'E-wallet (simulation)',
  'Bank transfer (simulation)',
];

/// Formats an amount as Philippine Peso, e.g. 1234.5 -> ₱1,234.50
String peso(double v) {
  final negative = v < 0;
  final cents = (v.abs() * 100).round();
  final whole = cents ~/ 100;
  final frac = cents % 100;
  final ws = whole.toString();
  final buf = StringBuffer();
  for (var i = 0; i < ws.length; i++) {
    if (i > 0 && (ws.length - i) % 3 == 0) buf.write(',');
    buf.write(ws[i]);
  }
  final f = frac == 0 ? '' : '.${frac.toString().padLeft(2, '0')}';
  return '${negative ? '-' : ''}₱$buf$f';
}

String newId(String prefix) =>
    '$prefix${DateTime.now().microsecondsSinceEpoch}${Random().nextInt(9999)}';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String fmtDate(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${_months[d.month - 1]} ${d.day}, ${d.year}';
}

String fmtDateTime(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '${fmtDate(ms)} $h:$m';
}

/// All donation math lives here so it is consistent everywhere (and testable).
class Donation {
  static const int minPct = 10;
  static const int maxPct = 100;
  static const int step = 5;

  /// Charity share in pesos, rounded to the nearest centavo.
  static double charityShare(double price, int pct) =>
      (price * pct).round() / 100;

  /// Seller earnings = price - charity share (never loses a centavo).
  static double sellerShare(double price, int pct) =>
      ((price * 100).round() - (price * pct).round()) / 100;
}

// ------------------------------------------------------------------ security

const int kPbkdf2Iterations = 20000;

List<int> _pbkdf2(List<int> password, List<int> salt, int iterations) {
  final hmac = Hmac(sha256, password);
  var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
  final t = List<int>.from(u);
  for (var i = 1; i < iterations; i++) {
    u = hmac.convert(u).bytes;
    for (var j = 0; j < t.length; j++) {
      t[j] ^= u[j];
    }
  }
  return t;
}

bool constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// Salted PBKDF2-HMAC-SHA256. Stored as pbkdf2$iterations$salt$hash.
String hashPassword(String password, {int iterations = kPbkdf2Iterations}) {
  final r = Random.secure();
  final salt = List<int>.generate(16, (_) => r.nextInt(256));
  final dk = _pbkdf2(utf8.encode(password), salt, iterations);
  return [
    'pbkdf2',
    '$iterations',
    base64Url.encode(salt),
    base64Url.encode(dk),
  ].join(r'$');
}

bool verifyPassword(String password, String encoded) {
  try {
    final parts = encoded.split(r'$');
    if (parts.length != 4 || parts[0] != 'pbkdf2') return false;
    final iters = int.parse(parts[1]);
    final salt = base64Url.decode(parts[2]);
    final expected = base64Url.decode(parts[3]);
    final dk = _pbkdf2(utf8.encode(password), salt, iters);
    return constantTimeEquals(dk, expected);
  } catch (_) {
    return false;
  }
}

/// Returns a human-readable problem, or null if the password is acceptable.
String? passwordIssue(String pw) {
  if (pw.length < 8) return 'Use at least 8 characters';
  if (pw.length > 64) return 'Use 64 characters or fewer';
  if (!RegExp(r'[a-z]').hasMatch(pw)) return 'Add a lowercase letter';
  if (!RegExp(r'[A-Z]').hasMatch(pw)) return 'Add an uppercase letter';
  if (!RegExp(r'\d').hasMatch(pw)) return 'Add a number';
  return null;
}

/// 0 (empty) to 4 (strong).
int passwordStrength(String pw) {
  if (pw.isEmpty) return 0;
  var s = 0;
  if (pw.length >= 8) s++;
  if (pw.length >= 12) s++;
  if (RegExp(r'[a-z]').hasMatch(pw) &&
      RegExp(r'[A-Z]').hasMatch(pw) &&
      RegExp(r'\d').hasMatch(pw)) {
    s++;
  }
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(pw)) s++;
  return s.clamp(1, 4);
}

/// Trims, collapses whitespace and removes control characters.
String sanitize(String s) => s
    .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Accepts 09XXXXXXXXX, +639XXXXXXXXX or 639XXXXXXXXX. Returns 09XXXXXXXXX.
String? normalizePhone(String raw) {
  final t = raw.replaceAll(RegExp(r'[\s\-()]'), '');
  if (RegExp(r'^09\d{9}$').hasMatch(t)) return t;
  if (RegExp(r'^\+639\d{9}$').hasMatch(t)) return '0${t.substring(3)}';
  if (RegExp(r'^639\d{9}$').hasMatch(t)) return '0${t.substring(2)}';
  return null;
}

String maskPhone(String p) =>
    p.length < 7 ? p : '${p.substring(0, 4)}•••${p.substring(p.length - 3)}';

// --------------------------------------------------------------------- icons

const List<IconData> productIcons = [
  Icons.checkroom,
  Icons.menu_book,
  Icons.shopping_bag,
  Icons.smartphone,
  Icons.school,
  Icons.music_note,
  Icons.lightbulb,
  Icons.rice_bowl,
  Icons.air,
  Icons.child_care,
  Icons.sell,
];

IconData iconFor(int key) => productIcons[key % productIcons.length];

IconData iconForCause(String cause) {
  switch (cause) {
    case 'Education':
      return Icons.menu_book;
    case 'Health':
      return Icons.favorite;
    case 'Environment':
      return Icons.eco;
    case 'Animals':
      return Icons.pets;
    case 'Disaster Relief':
      return Icons.volunteer_activism;
    case 'Hunger':
      return Icons.restaurant;
    default:
      return Icons.volunteer_activism;
  }
}

Color causeColor(String cause) {
  switch (cause) {
    case 'Education':
      return const Color(0xFF2F6B4C);
    case 'Health':
      return const Color(0xFFD64545);
    case 'Environment':
      return const Color(0xFF4F8A3C);
    case 'Animals':
      return const Color(0xFF3B7FD6);
    case 'Disaster Relief':
      return const Color(0xFFE08E0B);
    case 'Hunger':
      return const Color(0xFFC0563B);
    default:
      return const Color(0xFF2F6B4C);
  }
}
