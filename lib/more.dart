import 'package:material_ui/material_ui.dart';

import 'admin.dart';
import 'market.dart';
import 'notifications.dart';
import 'orders.dart';
import 'security.dart';
import 'sell.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _go(BuildContext context, Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final u = store.user;
        return Scaffold(
          appBar: AppBar(title: const Text('More')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              CardBox(
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: Cura.teal,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.person),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u?.fullName ?? '',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 17)),
                          Text('@${u?.username ?? ''}  •  ${store.isAdmin ? 'Admin' : 'Member'}',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _tile(context, Icons.sell, 'Sell an item', const SellScreen()),
              _tile(context, Icons.receipt_long, 'My orders', const OrdersScreen()),
              _tile(context, Icons.favorite, 'Wishlist', const WishlistScreen()),
              _tile(context, Icons.list_alt, 'My listings', const MyListingsScreen()),
              _tile(context, Icons.notifications_none, 'Notifications',
                  const NotificationsScreen()),
              _tile(context, Icons.shield_outlined, 'Security',
                  const SecurityScreen()),
              if (store.isAdmin) ...[
                _tile(context, Icons.admin_panel_settings, 'Admin dashboard',
                    const AdminScreen()),
                _tile(context, Icons.account_balance, 'Finance (charity payouts)',
                    const FinanceScreen()),
              ],
              const SizedBox(height: 6),
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Dark theme'),
                  value: store.dark,
                  onChanged: store.setDark,
                ),
              ),
              const SizedBox(height: 10),
              CardBox(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () async {
                    final ok = await confirm(
                        context, 'Log out?', 'You can log back in anytime.');
                    if (ok) store.logout();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _tile(BuildContext context, IconData icon, String label, Widget page) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: CardBox(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        onTap: () => _go(context, page),
        child: ListTile(
          leading: Icon(icon, color: Cura.teal),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.wishlistProducts;
        return Scaffold(
          appBar: AppBar(title: const Text('Wishlist')),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.favorite_border,
                  title: 'Your wishlist is empty',
                  message: 'Tap the heart on an item to save it here.',
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisExtent: ProductCard.heightFor(context),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) => ProductCard(product: items[i]),
                ),
        );
      },
    );
  }
}

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.myListings;
        return Scaffold(
          appBar: AppBar(title: const Text('My listings')),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.sell_outlined,
                  title: 'No listings yet',
                  message: 'Items you submit will show up here with their review status.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final p = items[i];
                    return CardBox(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailsScreen(productId: p.id)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                                Text('${store.charityName(p.charityId)} • ${p.pct}%',
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          ),
                          StatusChip(p.status),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
