import 'dart:math';

import 'models.dart';
import 'util.dart';

/// Builds the first-launch data set. Same JSON shape the store persists.
Map<String, dynamic> buildSeedJson() {
  final now = DateTime.now().millisecondsSinceEpoch;
  const day = 86400000;

  final users = [
    AppUser(
      id: 'u_admin',
      fullName: 'Cura Admin',
      username: 'admin',
      phone: '09170000001',
      passHash: hashPassword('Admin@1234'),
      role: 'admin',
    ),
    AppUser(
      id: 'u_demo',
      fullName: 'Demo User',
      username: 'demo',
      phone: '09170000002',
      passHash: hashPassword('Demo@1234'),
      role: 'user',
    ),
  ];

  final charities = [
    Charity(
      id: 'c1',
      name: 'Batang Bukas Scholarship Fund',
      cause: 'Education',
      description:
          'Pays tuition, uniforms and school supplies for children from low-income families in Mindanao and the Visayas.',
      goal: 150000,
      verified: true,
    ),
    Charity(
      id: 'c2',
      name: 'Kalusugan Para Sa Lahat',
      cause: 'Health',
      description:
          'Funds free medical missions, medicines and checkups for remote barangays.',
      goal: 200000,
      verified: true,
    ),
    Charity(
      id: 'c3',
      name: 'Luntiang Pilipinas Alliance',
      cause: 'Environment',
      description:
          'Mangrove replanting, river clean-ups and community tree nurseries.',
      goal: 120000,
      verified: true,
    ),
    Charity(
      id: 'c4',
      name: 'Tahanan ng Hayop Rescue',
      cause: 'Animals',
      description:
          'Shelter, vaccination and spay/neuter programs for rescued strays. Verification renewal in progress.',
      goal: 80000,
      verified: false,
    ),
    Charity(
      id: 'c5',
      name: 'Bayanihan Relief Network',
      cause: 'Disaster Relief',
      description:
          'Rapid response packs, temporary shelter and rebuilding support after typhoons and earthquakes.',
      goal: 250000,
      verified: true,
    ),
    Charity(
      id: 'c6',
      name: 'Busog Bayan Food Pantry',
      cause: 'Hunger',
      description:
          'Community kitchens and weekly food packs for families facing hunger.',
      goal: 100000,
      verified: true,
    ),
  ];

  Product mk(
    String id,
    String name,
    String desc,
    String cat,
    String cond,
    double price,
    String loc,
    String seller,
    double rating,
    String charity,
    int pct,
    int icon,
    String status,
    int daysAgo,
  ) =>
      Product(
        id: id,
        name: name,
        description: desc,
        category: cat,
        condition: cond,
        location: loc,
        sellerId: 's_${seller.toLowerCase().replaceAll(' ', '_')}',
        sellerName: seller,
        charityId: charity,
        status: status,
        price: price,
        sellerRating: rating,
        pct: pct,
        iconKey: icon,
        createdAt: now - daysAgo * day,
      );

  final products = [
    mk('p1', 'Denim Jacket', 'Classic medium-wash denim jacket, barely worn. Size M, no stains or tears.', 'Clothes', 'Good', 650, 'Davao City', 'Maria Santos', 4.8, 'c1', 20, 0, Status.approved, 2),
    mk('p2', 'Filipino Novel Collection', 'Set of 6 Filipino novels in English and Filipino, including classics. Light shelf wear.', 'Books', 'Good', 900, 'Quezon City', 'Juan dela Cruz', 4.6, 'c1', 30, 1, Status.approved, 3),
    mk('p3', 'Handwoven Abaca Tote', 'Sturdy handwoven abaca tote made by Bicolano weavers. Lined interior with zip pocket.', 'Crafts', 'New', 480, 'Legazpi City', 'Ana Reyes', 4.9, 'c3', 25, 2, Status.approved, 4),
    mk('p4', 'Used Smartphone', 'Android phone, 128GB, works perfectly. Includes charger. Minor scratches on the back.', 'Gadgets', 'Fair', 4500, 'Cebu City', 'Pedro Bautista', 4.2, 'c2', 15, 3, Status.pending, 1),
    mk('p5', 'School Uniform Bundle', 'Two sets of white blouse and navy skirt, size 10-12. Washed and pressed.', 'Clothes', 'Like New', 700, 'Iloilo City', 'Liza Mendoza', 4.7, 'c1', 40, 4, Status.approved, 5),
    mk('p6', 'Acoustic Guitar', 'Full-size acoustic guitar with new strings and a soft case. Great for beginners.', 'Gadgets', 'Good', 3200, 'Manila', 'Pedro Bautista', 4.5, 'c5', 10, 5, Status.pending, 1),
    mk('p7', 'Capiz Shell Lamp', 'Handcrafted capiz shell pendant lamp from Roxas City. Warm, soft glow.', 'Crafts', 'New', 1200, 'Roxas City', 'Ana Reyes', 4.9, 'c4', 35, 6, Status.approved, 6),
    mk('p8', 'College Textbooks', 'Bundle of 5 engineering and accountancy textbooks, 2022 editions.', 'Books', 'Good', 1500, 'Davao City', 'Maria Santos', 4.8, 'c1', 50, 1, Status.approved, 7),
    mk('p9', 'Rice Cooker', '1.8L rice cooker with steamer tray. Works great.', 'Gadgets', 'Good', 850, 'Cagayan de Oro', 'Juan dela Cruz', 4.6, 'c6', 25, 7, Status.sold, 20),
    mk('p10', 'Barong Tagalog', 'Embroidered barong Tagalog, size L. Worn once for a wedding.', 'Clothes', 'Like New', 2800, 'Manila', 'Liza Mendoza', 4.7, 'c5', 20, 0, Status.approved, 8),
    mk('p11', 'Bamboo Wind Chimes', 'Handmade bamboo wind chimes with a mellow tone. Perfect for a porch or garden.', 'Crafts', 'New', 350, 'Baguio City', 'Ana Reyes', 4.9, 'c3', 100, 8, Status.approved, 9),
    mk('p12', "Children's Storybooks", 'Set of 10 illustrated bilingual storybooks for ages 4 to 8.', 'Books', 'Good', 400, 'Cebu City', 'Maria Santos', 4.8, 'c1', 50, 9, Status.sold, 20),
  ];

  // Sample order for the demo user (Rice Cooker + Storybooks).
  final orderItems = <OrderItem>[];
  for (final p in products.where((p) => p.status == Status.sold)) {
    final c = charities.firstWhere((c) => c.id == p.charityId);
    orderItems.add(OrderItem(
      productId: p.id,
      name: p.name,
      charityId: c.id,
      charityName: c.name,
      sellerName: p.sellerName,
      price: p.price,
      charityAmount: p.charityAmount,
      sellerAmount: p.sellerAmount,
      pct: p.pct,
    ));
  }
  const orderId = 'CURA-SEED-1001';
  final orders = [
    CuraOrder(
      id: orderId,
      userId: 'u_demo',
      customerName: 'Demo User',
      address: '123 Rizal St, Davao City',
      phone: '09171234567',
      payment: 'E-wallet (simulation)',
      date: now - 16 * day,
      items: orderItems,
      status: 'Completed',
    ),
  ];

  // Mock contribution history so the Piggy Bank has realistic totals.
  final r = Random(7);
  const sellerNames = [
    'Maria Santos', 'Juan dela Cruz', 'Ana Reyes', 'Pedro Bautista', 'Liza Mendoza', 'Rico Villanueva'
  ];
  const itemNames = [
    'Hardcover books', 'Ukay jacket', 'Handmade basket', 'Kitchen set', 'School bag', 'Desk fan', 'Native bag', 'Board games'
  ];
  final contributions = <Contribution>[];
  for (final c in charities) {
    final n = 7 + r.nextInt(7);
    for (var i = 0; i < n; i++) {
      final amt = (((50 + r.nextInt(900)) / 5).round() * 5).toDouble();
      final ago = i < 3 ? r.nextInt(10) : 10 + r.nextInt(120);
      contributions.add(Contribution(
        orderId: 'CURA-SEED-${c.id}-$i',
        charityId: c.id,
        sellerName: sellerNames[r.nextInt(sellerNames.length)],
        productName: itemNames[r.nextInt(itemNames.length)],
        amount: amt,
        date: now - ago * day,
      ));
    }
  }
  for (final it in orderItems) {
    contributions.add(Contribution(
      orderId: orderId,
      charityId: it.charityId,
      sellerName: it.sellerName,
      productName: it.name,
      amount: it.charityAmount,
      date: now - 16 * day,
    ));
  }

  // Payouts: one Sent per charity, a few Scheduled.
  final payouts = <Payout>[];
  for (var i = 0; i < charities.length; i++) {
    final c = charities[i];
    final total = contributions
        .where((x) => x.charityId == c.id)
        .fold(0.0, (s, x) => s + x.amount);
    final sent = ((total * 0.4) / 100).floor() * 100.0;
    if (sent > 0) {
      payouts.add(Payout(
        id: 'pay_${c.id}_sent',
        charityId: c.id,
        amount: sent,
        date: now - 25 * day,
        status: 'Sent',
        proof: 'Bank transfer ref BDO-${100000 + r.nextInt(899999)}',
      ));
    }
    if (i == 0 || i == 1 || i == 4) {
      final sched = ((total * 0.2) / 50).floor() * 50.0;
      if (sched > 0) {
        payouts.add(Payout(
          id: 'pay_${c.id}_sched',
          charityId: c.id,
          amount: sched,
          date: now + 5 * day,
          status: 'Scheduled',
        ));
      }
    }
  }

  final logs = [
    AuditLog(ts: now - 20 * day, actor: 'Cura Admin', action: 'Listing approved', details: 'Rice Cooker'),
    AuditLog(ts: now - 20 * day, actor: 'Cura Admin', action: 'Listing approved', details: "Children's Storybooks"),
    AuditLog(ts: now - 25 * day, actor: 'Cura Admin', action: 'Payout sent', details: 'Initial payouts to verified charities'),
  ];

  final notifications = [
    AppNotification(
      id: 'n_welcome',
      userId: 'u_demo',
      title: 'Welcome to Cura',
      body: 'Browse the marketplace, or list something to give it a purpose.',
      kind: 'info',
      ts: now - 2 * day,
    ),
    AppNotification(
      id: 'n_order',
      userId: 'u_demo',
      title: 'Order completed',
      body: 'CURA-SEED-1001 was completed. Thanks for caring!',
      kind: 'order',
      ts: now - 10 * day,
      read: true,
    ),
    AppNotification(
      id: 'n_admin',
      userId: 'u_admin',
      title: '2 listings need review',
      body: 'Used Smartphone and Acoustic Guitar are waiting for approval.',
      kind: 'listing',
      ts: now - 1 * day,
    ),
  ];

  return {
    'notifications': notifications.map((e) => e.toJson()).toList(),
    'lockouts': <String, dynamic>{},
    'users': users.map((e) => e.toJson()).toList(),
    'charities': charities.map((e) => e.toJson()).toList(),
    'products': products.map((e) => e.toJson()).toList(),
    'cart': <String>[],
    'wishlist': <String>[],
    'orders': orders.map((e) => e.toJson()).toList(),
    'contributions': contributions.map((e) => e.toJson()).toList(),
    'payouts': payouts.map((e) => e.toJson()).toList(),
    'logs': logs.map((e) => e.toJson()).toList(),
    'messages': <Map<String, dynamic>>[],
    'sponsorRevenue': 25000.0,
    'session': null,
  };
}
