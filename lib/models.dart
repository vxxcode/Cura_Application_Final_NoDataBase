import 'util.dart';

class Status {
  static const pending = 'Pending';
  static const approved = 'Approved';
  static const rejected = 'Rejected';
  static const changes = 'Changes Requested';
  static const sold = 'Sold';
}

class AppUser {
  final String id, fullName, username, phone, role;
  String passHash;
  bool darkMode, twoFactor;
  AppUser({
    required this.id,
    required this.fullName,
    required this.username,
    required this.phone,
    required this.passHash,
    required this.role,
    this.darkMode = false,
    this.twoFactor = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'username': username,
        'phone': phone,
        'passHash': passHash,
        'role': role,
        'darkMode': darkMode,
        'twoFactor': twoFactor,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        fullName: j['fullName'] as String,
        username: j['username'] as String,
        phone: (j['phone'] as String?) ?? '',
        passHash: j['passHash'] as String,
        role: j['role'] as String,
        darkMode: (j['darkMode'] as bool?) ?? false,
        twoFactor: (j['twoFactor'] as bool?) ?? true,
      );
}

class AppNotification {
  final String id, userId, title, body, kind;
  final int ts;
  bool read;
  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.kind,
    required this.ts,
    this.read = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': body,
        'kind': kind,
        'ts': ts,
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        userId: j['userId'] as String,
        title: j['title'] as String,
        body: j['body'] as String,
        kind: (j['kind'] as String?) ?? 'info',
        ts: j['ts'] as int,
        read: (j['read'] as bool?) ?? false,
      );
}

class Charity {
  final String id, name, cause, description;
  final double goal;
  final bool verified;
  Charity({
    required this.id,
    required this.name,
    required this.cause,
    required this.description,
    required this.goal,
    required this.verified,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'cause': cause,
        'description': description,
        'goal': goal,
        'verified': verified,
      };

  factory Charity.fromJson(Map<String, dynamic> j) => Charity(
        id: j['id'] as String,
        name: j['name'] as String,
        cause: j['cause'] as String,
        description: j['description'] as String,
        goal: (j['goal'] as num).toDouble(),
        verified: j['verified'] as bool,
      );
}

class Product {
  final String id;
  String name, description, category, condition, location;
  String sellerId, sellerName, charityId, status, adminNote;
  double price, sellerRating;
  int pct, iconKey, createdAt;
  String? imagePath;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.condition,
    required this.location,
    required this.sellerId,
    required this.sellerName,
    required this.charityId,
    required this.status,
    required this.price,
    required this.sellerRating,
    required this.pct,
    required this.iconKey,
    required this.createdAt,
    this.adminNote = '',
    this.imagePath,
  });

  double get charityAmount => Donation.charityShare(price, pct);
  double get sellerAmount => Donation.sellerShare(price, pct);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'category': category,
        'condition': condition,
        'location': location,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'charityId': charityId,
        'status': status,
        'adminNote': adminNote,
        'price': price,
        'sellerRating': sellerRating,
        'pct': pct,
        'iconKey': iconKey,
        'createdAt': createdAt,
        'imagePath': imagePath,
      };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        category: j['category'] as String,
        condition: j['condition'] as String,
        location: j['location'] as String,
        sellerId: j['sellerId'] as String,
        sellerName: j['sellerName'] as String,
        charityId: j['charityId'] as String,
        status: j['status'] as String,
        adminNote: (j['adminNote'] as String?) ?? '',
        price: (j['price'] as num).toDouble(),
        sellerRating: (j['sellerRating'] as num).toDouble(),
        pct: j['pct'] as int,
        iconKey: j['iconKey'] as int,
        createdAt: j['createdAt'] as int,
        imagePath: j['imagePath'] as String?,
      );
}

class OrderItem {
  final String productId, name, charityId, charityName, sellerName;
  final double price, charityAmount, sellerAmount;
  final int pct;
  OrderItem({
    required this.productId,
    required this.name,
    required this.charityId,
    required this.charityName,
    required this.sellerName,
    required this.price,
    required this.charityAmount,
    required this.sellerAmount,
    required this.pct,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'charityId': charityId,
        'charityName': charityName,
        'sellerName': sellerName,
        'price': price,
        'charityAmount': charityAmount,
        'sellerAmount': sellerAmount,
        'pct': pct,
      };

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        productId: j['productId'] as String,
        name: j['name'] as String,
        charityId: j['charityId'] as String,
        charityName: j['charityName'] as String,
        sellerName: j['sellerName'] as String,
        price: (j['price'] as num).toDouble(),
        charityAmount: (j['charityAmount'] as num).toDouble(),
        sellerAmount: (j['sellerAmount'] as num).toDouble(),
        pct: j['pct'] as int,
      );
}

class CuraOrder {
  final String id, userId, customerName, address, phone, payment;
  final int date;
  final List<OrderItem> items;
  String status;
  CuraOrder({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.address,
    required this.phone,
    required this.payment,
    required this.date,
    required this.items,
    required this.status,
  });

  double get total => items.fold(0.0, (s, i) => s + i.price);
  double get charityTotal => items.fold(0.0, (s, i) => s + i.charityAmount);
  double get sellerTotal => items.fold(0.0, (s, i) => s + i.sellerAmount);

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'customerName': customerName,
        'address': address,
        'phone': phone,
        'payment': payment,
        'date': date,
        'status': status,
        'items': items.map((i) => i.toJson()).toList(),
      };

  factory CuraOrder.fromJson(Map<String, dynamic> j) => CuraOrder(
        id: j['id'] as String,
        userId: j['userId'] as String,
        customerName: j['customerName'] as String,
        address: j['address'] as String,
        phone: j['phone'] as String,
        payment: j['payment'] as String,
        date: j['date'] as int,
        status: j['status'] as String,
        items: (j['items'] as List)
            .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class Contribution {
  final String orderId, charityId, sellerName, productName;
  final double amount;
  final int date;
  Contribution({
    required this.orderId,
    required this.charityId,
    required this.sellerName,
    required this.productName,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'orderId': orderId,
        'charityId': charityId,
        'sellerName': sellerName,
        'productName': productName,
        'amount': amount,
        'date': date,
      };

  factory Contribution.fromJson(Map<String, dynamic> j) => Contribution(
        orderId: j['orderId'] as String,
        charityId: j['charityId'] as String,
        sellerName: j['sellerName'] as String,
        productName: j['productName'] as String,
        amount: (j['amount'] as num).toDouble(),
        date: j['date'] as int,
      );
}

class Payout {
  final String id, charityId;
  double amount;
  int date;
  String status; // Scheduled | Sent
  String proof;
  Payout({
    required this.id,
    required this.charityId,
    required this.amount,
    required this.date,
    required this.status,
    this.proof = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'charityId': charityId,
        'amount': amount,
        'date': date,
        'status': status,
        'proof': proof,
      };

  factory Payout.fromJson(Map<String, dynamic> j) => Payout(
        id: j['id'] as String,
        charityId: j['charityId'] as String,
        amount: (j['amount'] as num).toDouble(),
        date: j['date'] as int,
        status: j['status'] as String,
        proof: (j['proof'] as String?) ?? '',
      );
}

class AuditLog {
  final int ts;
  final String actor, action, details;
  AuditLog({
    required this.ts,
    required this.actor,
    required this.action,
    required this.details,
  });

  Map<String, dynamic> toJson() =>
      {'ts': ts, 'actor': actor, 'action': action, 'details': details};

  factory AuditLog.fromJson(Map<String, dynamic> j) => AuditLog(
        ts: j['ts'] as int,
        actor: j['actor'] as String,
        action: j['action'] as String,
        details: j['details'] as String,
      );
}
