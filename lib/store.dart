import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'notifier.dart';
import 'seed.dart';
import 'util.dart';

/// Single app-wide store. Widgets listen with ListenableBuilder(listenable: store).
final AppStore store = AppStore();

/// Lets the store clear the navigation stack on login, logout and timeout.
final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

List<T> _list<T>(dynamic raw, T Function(Map<String, dynamic>) f) =>
    (raw as List).map((e) => f(Map<String, dynamic>.from(e as Map))).toList();

int _now() => DateTime.now().millisecondsSinceEpoch;

// ------------------------------------------------------------------- results

class OtpStart {
  final String id;
  final String maskedPhone;
  final bool viaNotification;

  /// Only set when the system notification could not be shown (demo fallback).
  final String? fallbackCode;
  const OtpStart({
    required this.id,
    required this.maskedPhone,
    required this.viaNotification,
    this.fallbackCode,
  });
}

class AuthResult {
  final String? error;
  final OtpStart? otp;
  const AuthResult({this.error, this.otp});
}

class OtpOutcome {
  final String? error;
  final String? resetToken;
  const OtpOutcome({this.error, this.resetToken});
}

class _Otp {
  final String purpose, phone, codeHash;
  final int expires;
  final Map<String, dynamic> data;
  final bool decoy;
  int attempts, resends, lastSent;
  _Otp({
    required this.purpose,
    required this.phone,
    required this.codeHash,
    required this.expires,
    required this.attempts,
    required this.resends,
    required this.lastSent,
    required this.data,
    this.decoy = false,
  });
}

class AppStore extends ChangeNotifier {
  static const _key = 'cura_db_v2';
  static const maxFails = 5;
  static const lockMs = 5 * 60 * 1000;
  static const otpTtlMs = 5 * 60 * 1000;
  static const otpMaxAttempts = 5;
  static const otpMaxResends = 5;
  static const resendCooldownMs = 30 * 1000;
  static const idleMs = 10 * 60 * 1000;

  List<AppUser> users = [];
  List<Charity> charities = [];
  List<Product> products = [];
  List<String> cart = []; // "userId|productId"
  List<String> wishlist = []; // "userId|productId"
  List<CuraOrder> orders = [];
  List<Contribution> contributions = [];
  List<Payout> payouts = [];
  List<AuditLog> logs = [];
  List<Map<String, dynamic>> messages = [];
  List<AppNotification> notifications = [];
  Map<String, Map<String, dynamic>> _lockouts = {};
  double sponsorRevenue = 0;
  String? session;
  int tab = 0;

  /// One-shot message shown on the login screen (e.g. idle sign-out).
  String? notice;

  // In-memory only: never persisted.
  final Map<String, _Otp> _otp = {};
  final Map<String, String> _resetTokens = {};
  int _lastActive = _now();
  String? _dummyHash;

  // ---------------------------------------------------------------- storage
  Future<void> load() async {
    Map<String, dynamic>? data;
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_key);
      if (raw != null) {
        data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      }
    } catch (_) {
      data = null;
    }
    try {
      _apply(data ?? buildSeedJson());
    } catch (_) {
      data = null;
      _apply(buildSeedJson());
    }
    // A cold start always requires signing in again.
    session = null;
    if (data == null) _commit();
  }

  void _apply(Map<String, dynamic> j) {
    users = _list(j['users'], AppUser.fromJson);
    charities = _list(j['charities'], Charity.fromJson);
    products = _list(j['products'], Product.fromJson);
    orders = _list(j['orders'], CuraOrder.fromJson);
    contributions = _list(j['contributions'], Contribution.fromJson);
    payouts = _list(j['payouts'], Payout.fromJson);
    logs = _list(j['logs'], AuditLog.fromJson);
    notifications = _list(j['notifications'] ?? [], AppNotification.fromJson);
    cart = List<String>.from(j['cart'] as List);
    wishlist = List<String>.from(j['wishlist'] as List);
    messages = (j['messages'] as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final lk = (j['lockouts'] as Map?) ?? {};
    _lockouts = lk.map((k, v) =>
        MapEntry(k as String, Map<String, dynamic>.from(v as Map)));
    sponsorRevenue = (j['sponsorRevenue'] as num).toDouble();
  }

  Map<String, dynamic> toJson() => {
        'users': users.map((e) => e.toJson()).toList(),
        'charities': charities.map((e) => e.toJson()).toList(),
        'products': products.map((e) => e.toJson()).toList(),
        'cart': cart,
        'wishlist': wishlist,
        'orders': orders.map((e) => e.toJson()).toList(),
        'contributions': contributions.map((e) => e.toJson()).toList(),
        'payouts': payouts.map((e) => e.toJson()).toList(),
        'logs': logs.map((e) => e.toJson()).toList(),
        'messages': messages,
        'notifications': notifications.map((e) => e.toJson()).toList(),
        'lockouts': _lockouts,
        'sponsorRevenue': sponsorRevenue,
      };

  void _commit() {
    notifyListeners();
    _persist();
  }

  Future<void> _persist() async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_key, jsonEncode(toJson()));
    } catch (_) {
      // Prototype: ignore storage errors.
    }
  }

  void _log(String action, String details, {String? actor}) {
    logs.add(AuditLog(
      ts: _now(),
      actor: actor ?? user?.fullName ?? 'System',
      action: action,
      details: details,
    ));
  }

  // ------------------------------------------------------------------- UI
  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  /// Theme belongs to the signed-in user. Signed-out screens are always light.
  bool get dark => user?.darkMode ?? false;

  void setDark(bool v) {
    final u = user;
    if (u == null) return;
    u.darkMode = v;
    _commit();
  }

  // ------------------------------------------------------- session / auth
  AppUser? get user {
    final s = session;
    if (s == null) return null;
    for (final u in users) {
      if (u.id == s) return u;
    }
    return null;
  }

  bool get isAdmin => user?.role == 'admin';

  AppUser? _byUsername(String username) {
    final uname = username.trim().toLowerCase();
    for (final u in users) {
      if (u.username.toLowerCase() == uname) return u;
    }
    return null;
  }

  AppUser? _byId(String id) {
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }

  void touch() => _lastActive = _now();

  void enforceIdle() {
    if (user != null && _now() - _lastActive > idleMs) {
      logout(reason: 'You were signed out after 10 minutes of inactivity.');
    }
  }

  void _finishLogin(AppUser u) {
    session = u.id;
    tab = 0;
    notice = null;
    _lastActive = _now();
    _log('Signed in', '@${u.username}', actor: u.fullName);
    _notify(u.id, 'Signed in', 'A new sign-in to your Cura account just happened.',
        kind: 'security');
    _commit();
    navKey.currentState?.popUntil((r) => r.isFirst);
  }

  void logout({String? reason}) {
    final u = user;
    if (u != null) _log('Signed out', reason ?? '@${u.username}', actor: u.fullName);
    session = null;
    tab = 0;
    notice = reason;
    _otp.clear();
    _resetTokens.clear();
    _commit();
    navKey.currentState?.popUntil((r) => r.isFirst);
  }

  void _recordFail(String uname) {
    final rec = _lockouts[uname] ?? {'fails': 0, 'until': 0};
    final fails = (rec['fails'] as int) + 1;
    if (fails >= maxFails) {
      _lockouts[uname] = {'fails': 0, 'until': _now() + lockMs};
      _log('Account locked', '@$uname after $maxFails failed sign-ins',
          actor: 'Security');
    } else {
      _lockouts[uname] = {'fails': fails, 'until': 0};
    }
    _commit();
  }

  /// Step 1 of sign-in. Returns an error, an OTP challenge, or neither
  /// (signed in directly when two-step verification is off).
  Future<AuthResult> login(String username, String password) async {
    final uname = username.trim().toLowerCase();
    final lock = _lockouts[uname];
    final now = _now();
    if (lock != null && (lock['until'] as int) > now) {
      final mins = (((lock['until'] as int) - now) / 60000).ceil();
      return AuthResult(error: 'Too many attempts. Try again in $mins min.');
    }
    final found = _byUsername(username);
    bool ok;
    if (found == null) {
      // Same work as a real check so timing does not reveal valid usernames.
      verifyPassword(password, _dummyHash ??= hashPassword('not-a-real-password'));
      ok = false;
    } else {
      ok = verifyPassword(password, found.passHash);
    }
    if (!ok || found == null) {
      _recordFail(uname);
      return const AuthResult(error: 'Incorrect username or password.');
    }
    _lockouts.remove(uname);
    if (found.twoFactor || found.role == 'admin') {
      final otp = await _startChallenge('login', found.phone, {'userId': found.id});
      return AuthResult(otp: otp);
    }
    _finishLogin(found);
    return const AuthResult();
  }

  Future<AuthResult> beginRegister({
    required String fullName,
    required String username,
    required String phone,
    required String password,
  }) async {
    final name = sanitize(fullName);
    final uname = username.trim();
    final phoneN = normalizePhone(phone);
    if (name.length < 2 || name.length > 60) return const AuthResult(error: 'Enter your full name.');
    if (!RegExp(r'^[A-Za-z0-9_.]{3,20}$').hasMatch(uname)) {
      return const AuthResult(
          error: 'Username must be 3-20 letters, numbers, dots or underscores.');
    }
    if (phoneN == null) {
      return const AuthResult(error: 'Enter a valid PH mobile number (09XXXXXXXXX).');
    }
    final issue = passwordIssue(password);
    if (issue != null) return AuthResult(error: issue);
    if (_byUsername(uname) != null) {
      return const AuthResult(error: 'That username is already taken.');
    }
    if (users.any((u) => u.phone == phoneN)) {
      return const AuthResult(error: 'That mobile number is already registered.');
    }
    final otp = await _startChallenge('register', phoneN, {
      'fullName': name,
      'username': uname,
      'phone': phoneN,
      'passHash': hashPassword(password),
    });
    return AuthResult(otp: otp);
  }

  Future<OtpStart> beginReset(String username) async {
    final u = _byUsername(username);
    if (u == null) {
      // Decoy challenge: the screen looks identical so usernames cannot be probed.
      final id = newId('otp_');
      _otp[id] = _Otp(
        purpose: 'reset',
        phone: '',
        codeHash: 'x',
        expires: _now() + otpTtlMs,
        attempts: 0,
        resends: 0,
        lastSent: _now(),
        data: {},
        decoy: true,
      );
      return OtpStart(
          id: id, maskedPhone: 'your registered number', viaNotification: true);
    }
    return _startChallenge('reset', u.phone, {'userId': u.id},
        maskedOverride: 'your registered number');
  }

  // ------------------------------------------------------------------- OTP
  String _hashCode(String id, String code) =>
      sha256.convert(utf8.encode('$id:$code')).toString();

  Future<OtpStart> _startChallenge(
    String purpose,
    String phone,
    Map<String, dynamic> data, {
    String? reuseId,
    String? maskedOverride,
  }) async {
    final now = _now();
    _otp.removeWhere((_, o) => o.expires < now);
    final id = reuseId ?? newId('otp_');
    final prev = _otp[id];
    final code = (100000 + Random.secure().nextInt(900000)).toString();
    _otp[id] = _Otp(
      purpose: purpose,
      phone: phone,
      codeHash: _hashCode(id, code),
      expires: now + otpTtlMs,
      attempts: 0,
      resends: prev?.resends ?? 0,
      lastSent: now,
      data: data,
    );
    final delivered = await Notifier.show('Cura verification code',
        'Your Cura code is $code. It expires in 5 minutes. Never share it with anyone.');
    return OtpStart(
      id: id,
      maskedPhone: maskedOverride ?? maskPhone(phone),
      viaNotification: delivered,
      fallbackCode: delivered ? null : code,
    );
  }

  /// Seconds until a new code can be requested (0 = now).
  int resendWait(String id) {
    final o = _otp[id];
    if (o == null) return 0;
    final left = o.lastSent + resendCooldownMs - _now();
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  Future<OtpStart?> resendOtp(String id) async {
    final o = _otp[id];
    if (o == null || o.decoy) return null;
    if (o.resends >= otpMaxResends || resendWait(id) > 0) return null;
    o.resends++;
    final start = await _startChallenge(o.purpose, o.phone, o.data,
        reuseId: id,
        maskedOverride: o.purpose == 'reset' ? 'your registered number' : null);
    return start;
  }

  OtpOutcome verifyOtp(String id, String input) {
    final o = _otp[id];
    if (o == null) {
      return const OtpOutcome(error: 'This code is no longer valid. Request a new one.');
    }
    if (_now() > o.expires) {
      _otp.remove(id);
      return const OtpOutcome(error: 'That code has expired. Request a new one.');
    }
    final good = !o.decoy &&
        constantTimeEquals(
            utf8.encode(_hashCode(id, input.trim())), utf8.encode(o.codeHash));
    if (!good) {
      o.attempts++;
      final left = otpMaxAttempts - o.attempts;
      if (left <= 0) {
        _otp.remove(id);
        _log('OTP blocked', 'Too many wrong codes (${o.purpose})', actor: 'Security');
        _commit();
        return const OtpOutcome(error: 'Too many wrong attempts. Please start again.');
      }
      return OtpOutcome(error: 'Wrong code. $left attempt${left == 1 ? '' : 's'} left.');
    }
    _otp.remove(id);
    switch (o.purpose) {
      case 'login':
        final u = _byId(o.data['userId'] as String);
        if (u == null) return const OtpOutcome(error: 'Account not found.');
        _finishLogin(u);
        return const OtpOutcome();
      case 'register':
        final u = AppUser(
          id: newId('u_'),
          fullName: o.data['fullName'] as String,
          username: o.data['username'] as String,
          phone: o.data['phone'] as String,
          passHash: o.data['passHash'] as String,
          role: 'user',
        );
        users.add(u);
        _log('User registered', '@${u.username}', actor: u.fullName);
        _notify(u.id, 'Welcome to Cura',
            'Your account is ready. Browse the marketplace or list your first item.',
            kind: 'info');
        _finishLogin(u);
        return const OtpOutcome();
      case 'reset':
        final token = newId('rst_');
        _resetTokens[token] = o.data['userId'] as String;
        return OtpOutcome(resetToken: token);
    }
    return const OtpOutcome(error: 'Something went wrong. Please start again.');
  }

  String? completeReset(String token, String newPassword) {
    final uid = _resetTokens[token];
    final u = uid == null ? null : _byId(uid);
    if (u == null) return 'This reset link expired. Please start again.';
    final issue = passwordIssue(newPassword);
    if (issue != null) return issue;
    u.passHash = hashPassword(newPassword);
    _resetTokens.remove(token);
    _lockouts.remove(u.username.toLowerCase());
    _log('Password reset', '@${u.username}', actor: 'Security');
    _notify(u.id, 'Password changed', 'Your Cura password was just reset.',
        kind: 'security');
    _commit();
    return null;
  }

  String? changePassword(String current, String next) {
    final u = user;
    if (u == null) return 'Please sign in again.';
    if (!verifyPassword(current, u.passHash)) return 'Current password is wrong.';
    final issue = passwordIssue(next);
    if (issue != null) return issue;
    if (current == next) return 'Choose a different password.';
    u.passHash = hashPassword(next);
    _log('Password changed', '@${u.username}');
    _notify(u.id, 'Password changed', 'Your Cura password was updated.',
        kind: 'security');
    _commit();
    return null;
  }

  void setTwoFactor(bool v) {
    final u = user;
    if (u == null || u.role == 'admin') return; // always on for admins
    u.twoFactor = v;
    _log('Two-step verification', v ? 'Turned on' : 'Turned off');
    _commit();
  }

  // ---------------------------------------------------------- notifications
  void _notify(String userId, String title, String body, {String kind = 'info'}) {
    notifications.add(AppNotification(
      id: newId('n_'),
      userId: userId,
      title: title,
      body: body,
      kind: kind,
      ts: _now(),
    ));
    if (user?.id == userId) {
      Notifier.show(title, body); // fire and forget
    }
  }

  List<AppNotification> get myNotifications {
    final list = notifications.where((n) => n.userId == user?.id).toList();
    list.sort((a, b) => b.ts.compareTo(a.ts));
    return list;
  }

  int get unreadCount =>
      notifications.where((n) => n.userId == user?.id && !n.read).length;

  void markRead(String id) {
    for (final n in notifications) {
      if (n.id == id && n.userId == user?.id) n.read = true;
    }
    _commit();
  }

  void markAllRead() {
    for (final n in notifications) {
      if (n.userId == user?.id) n.read = true;
    }
    _commit();
  }

  // ------------------------------------------------------------- lookups
  Product? product(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Pending and rejected listings are only visible to their owner and admins.
  bool canView(Product p) =>
      p.status == Status.approved ||
      p.status == Status.sold ||
      p.sellerId == user?.id ||
      isAdmin;

  Charity? charity(String id) {
    for (final c in charities) {
      if (c.id == id) return c;
    }
    return null;
  }

  String charityName(String id) => charity(id)?.name ?? 'Unknown charity';

  List<Product> get approvedProducts =>
      products.where((p) => p.status == Status.approved).toList();

  // ---------------------------------------------------------------- cart
  String _k(String pid) => '${user!.id}|$pid';

  List<Product> get cartProducts {
    final u = user;
    if (u == null) return [];
    final out = <Product>[];
    for (final k in cart) {
      if (k.startsWith('${u.id}|')) {
        final p = product(k.substring(u.id.length + 1));
        if (p != null) out.add(p);
      }
    }
    return out;
  }

  int get cartCount => cartProducts.length;

  bool inCart(String pid) => user != null && cart.contains(_k(pid));

  String? addToCart(String pid) {
    if (user == null) return 'Please sign in first.';
    final p = product(pid);
    if (p == null) return 'Product not found.';
    if (p.status != Status.approved) return 'This item is no longer available.';
    if (p.sellerId == user!.id) return "You can't buy your own listing.";
    if (inCart(pid)) return 'Already in your cart.';
    cart.add(_k(pid));
    _commit();
    return null;
  }

  void removeFromCart(String pid) {
    if (user == null) return;
    cart.remove(_k(pid));
    _commit();
  }

  // ------------------------------------------------------------ wishlist
  bool isWished(String pid) => user != null && wishlist.contains(_k(pid));

  void toggleWishlist(String pid) {
    if (user == null) return;
    final k = _k(pid);
    if (!wishlist.remove(k)) wishlist.add(k);
    _commit();
  }

  List<Product> get wishlistProducts {
    final u = user;
    if (u == null) return [];
    final out = <Product>[];
    for (final k in wishlist) {
      if (k.startsWith('${u.id}|')) {
        final p = product(k.substring(u.id.length + 1));
        if (p != null) out.add(p);
      }
    }
    return out;
  }

  // ---------------------------------------------------------- messaging
  void sendMessage(String pid, String text) {
    if (user == null) return;
    final p = product(pid);
    messages.add({
      'ts': _now(),
      'from': user?.id,
      'to': p?.sellerName,
      'productId': pid,
      'text': sanitize(text),
    });
    _log('Message sent', 'To ${p?.sellerName} about ${p?.name}');
    _commit();
  }

  void reportListing(String pid, String reason) {
    if (user == null) return;
    final p = product(pid);
    _log('Listing reported', '${p?.name}: ${sanitize(reason)}');
    _commit();
  }

  // ------------------------------------------------------------- selling
  Product addProduct({
    required String name,
    required String description,
    required String category,
    required String condition,
    required double price,
    required String charityId,
    required int pct,
    String? imagePath,
  }) {
    final u = user!;
    final cleanPct = pct.clamp(Donation.minPct, Donation.maxPct);
    final p = Product(
      id: newId('p_'),
      name: sanitize(name),
      description: sanitize(description),
      category: categories.contains(category) ? category : categories.first,
      condition: conditions.contains(condition) ? condition : conditions[2],
      location: 'Philippines',
      sellerId: u.id,
      sellerName: u.fullName,
      charityId: charityId,
      status: Status.pending,
      price: (price * 100).round() / 100,
      sellerRating: 5.0,
      pct: cleanPct - (cleanPct % Donation.step),
      iconKey: Random().nextInt(productIcons.length),
      createdAt: _now(),
      imagePath: imagePath,
    );
    products.add(p);
    _log('Listing submitted',
        '${p.name} (${peso(p.price)}, ${p.pct}% to ${charityName(charityId)})');
    for (final a in users.where((x) => x.role == 'admin')) {
      _notify(a.id, 'New listing to review', '${p.name} from ${u.fullName}',
          kind: 'listing');
    }
    _commit();
    return p;
  }

  List<Product> get myListings =>
      products.where((p) => p.sellerId == user?.id).toList();

  // ------------------------------------------------------------ checkout
  CuraOrder placeOrder({
    required String name,
    required String address,
    required String phone,
    required String payment,
  }) {
    final u = user!;
    final items = cartProducts;
    if (items.isEmpty) throw 'Your cart is empty.';
    final phoneN = normalizePhone(phone);
    if (phoneN == null) throw 'Enter a valid PH mobile number.';
    if (!paymentMethods.contains(payment)) throw 'Choose a payment method.';
    for (final p in items) {
      if (p.status != Status.approved) {
        cart.remove(_k(p.id));
        _commit();
        throw '${p.name} is no longer available and was removed from your cart.';
      }
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    String id;
    do {
      id = 'CURA-$stamp-${1000 + Random().nextInt(9000)}';
    } while (orders.any((o) => o.id == id));

    final orderItems = items
        .map((p) => OrderItem(
              productId: p.id,
              name: p.name,
              charityId: p.charityId,
              charityName: charityName(p.charityId),
              sellerName: p.sellerName,
              price: p.price,
              charityAmount: p.charityAmount,
              sellerAmount: p.sellerAmount,
              pct: p.pct,
            ))
        .toList();
    final order = CuraOrder(
      id: id,
      userId: u.id,
      customerName: sanitize(name),
      address: sanitize(address),
      phone: phoneN,
      payment: payment,
      date: now.millisecondsSinceEpoch,
      items: orderItems,
      status: 'Paid',
    );
    orders.add(order);
    for (final p in items) {
      p.status = Status.sold;
      contributions.add(Contribution(
        orderId: id,
        charityId: p.charityId,
        sellerName: p.sellerName,
        productName: p.name,
        amount: p.charityAmount,
        date: now.millisecondsSinceEpoch,
      ));
      cart.removeWhere((k) => k.endsWith('|${p.id}'));
      if (users.any((x) => x.id == p.sellerId)) {
        _notify(p.sellerId, 'Your item sold',
            '${p.name} was bought. You earn ${peso(p.sellerAmount)}.',
            kind: 'order');
      }
    }
    _log('Order placed', '$id - ${peso(order.total)}');
    _notify(u.id, 'Order placed',
        '$id: ${peso(order.total)}, with ${peso(order.charityTotal)} going to charity.',
        kind: 'order');
    _commit();
    return order;
  }

  CuraOrder? _orderRaw(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Only the buyer or an admin can open an order.
  CuraOrder? order(String id) {
    final o = _orderRaw(id);
    if (o == null) return null;
    return (o.userId == user?.id || isAdmin) ? o : null;
  }

  List<CuraOrder> get myOrders {
    final list = orders.where((o) => o.userId == user?.id).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  bool canCancel(CuraOrder o) =>
      (o.status == 'Paid' || o.status == 'Processing') &&
      (o.userId == user?.id || isAdmin);

  void cancelOrder(String id) {
    final o = order(id);
    if (o == null || !canCancel(o)) return;
    o.status = 'Cancelled';
    for (final it in o.items) {
      final p = product(it.productId);
      if (p != null && p.status == Status.sold) {
        p.status = Status.approved;
        if (users.any((x) => x.id == p.sellerId)) {
          _notify(p.sellerId, 'Item back on sale',
              '${p.name} is available again because an order was cancelled.',
              kind: 'order');
        }
      }
    }
    contributions.removeWhere((c) => c.orderId == id);
    _log('Order cancelled', id);
    _commit();
  }

  void setOrderStatus(String id, String status) {
    if (!isAdmin) return;
    const allowed = ['Processing', 'Shipped', 'Completed'];
    if (!allowed.contains(status)) return;
    final o = _orderRaw(id);
    if (o == null || o.status == 'Cancelled') return;
    o.status = status;
    _log('Order status', '$id -> $status');
    _notify(o.userId, 'Order $status', 'Your order $id is now $status.',
        kind: 'order');
    _commit();
  }

  // --------------------------------------------------------------- admin
  void reviewListing(Product p, String newStatus, String note) {
    if (!isAdmin) return;
    const allowed = [Status.approved, Status.rejected, Status.changes];
    if (!allowed.contains(newStatus) || p.status == Status.sold) return;
    p.status = newStatus;
    p.adminNote = sanitize(note);
    final label = newStatus == Status.approved
        ? 'Listing approved'
        : newStatus == Status.rejected
            ? 'Listing rejected'
            : 'Changes requested';
    _log(label, p.adminNote.isEmpty ? p.name : '${p.name}: ${p.adminNote}');
    if (users.any((x) => x.id == p.sellerId)) {
      _notify(p.sellerId, label,
          p.adminNote.isEmpty ? p.name : '${p.name}: ${p.adminNote}',
          kind: 'listing');
    }
    _commit();
  }

  double get totalSales => orders
      .where((o) => o.status != 'Cancelled')
      .fold(0.0, (s, o) => s + o.total);
  double get totalRaised => contributions.fold(0.0, (s, c) => s + c.amount);
  int get itemsSold => products.where((p) => p.status == Status.sold).length;
  int get activeUsers => users.length;
  int get supporters => contributions.map((c) => c.sellerName).toSet().length;
  int salesBySeller(String name) =>
      contributions.where((c) => c.sellerName == name).length;
  int get pendingReviews =>
      products.where((p) => p.status == Status.pending).length;

  // ------------------------------------------------------------- charity
  double raisedFor(String id) => contributions
      .where((c) => c.charityId == id)
      .fold(0.0, (s, c) => s + c.amount);

  int salesFor(String id) => contributions.where((c) => c.charityId == id).length;

  double monthRaised(String id) {
    final now = DateTime.now();
    return contributions.where((c) {
      if (c.charityId != id) return false;
      final d = DateTime.fromMillisecondsSinceEpoch(c.date);
      return d.year == now.year && d.month == now.month;
    }).fold(0.0, (s, c) => s + c.amount);
  }

  double distributedFor(String id) => payouts
      .where((p) => p.charityId == id && p.status == 'Sent')
      .fold(0.0, (s, p) => s + p.amount);

  /// Raised money not yet covered by any payout (sent or scheduled).
  double availableFor(String id) {
    final committed = payouts
        .where((p) => p.charityId == id)
        .fold(0.0, (s, p) => s + p.amount);
    final v = raisedFor(id) - committed;
    return v < 0 ? 0.0 : v;
  }

  List<MapEntry<String, double>> topSellers(String id) {
    final m = <String, double>{};
    for (final c in contributions.where((c) => c.charityId == id)) {
      m[c.sellerName] = (m[c.sellerName] ?? 0) + c.amount;
    }
    final list = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return list.take(5).toList();
  }

  // ------------------------------------------------------------- finance
  double get totalCollected => totalRaised;
  double get totalPaidOut => payouts
      .where((p) => p.status == 'Sent')
      .fold(0.0, (s, p) => s + p.amount);
  double get awaitingDistribution => totalCollected - totalPaidOut;

  void markPayoutSent(String id) {
    if (!isAdmin) return;
    for (final p in payouts) {
      if (p.id == id && p.status == 'Scheduled') {
        p.status = 'Sent';
        p.date = _now();
        _log('Payout sent', '${peso(p.amount)} to ${charityName(p.charityId)}');
      }
    }
    _commit();
  }

  void recordPayoutProof(String id, String proof) {
    if (!isAdmin) return;
    for (final p in payouts) {
      if (p.id == id) {
        p.proof = sanitize(proof);
        _log('Payout proof recorded', '${charityName(p.charityId)}: ${p.proof}');
      }
    }
    _commit();
  }

  String? schedulePayout(String charityId) {
    if (!isAdmin) return 'Admins only.';
    final amt = availableFor(charityId);
    if (amt <= 0) return 'Nothing left to schedule for this charity.';
    payouts.add(Payout(
      id: newId('pay_'),
      charityId: charityId,
      amount: amt,
      date: _now() + 5 * 86400000,
      status: 'Scheduled',
    ));
    _log('Payout scheduled', '${peso(amt)} to ${charityName(charityId)}');
    _commit();
    return null;
  }
}
