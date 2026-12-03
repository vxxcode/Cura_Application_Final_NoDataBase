import 'package:material_ui/material_ui.dart';

import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _icon(String kind) {
    switch (kind) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'listing':
        return Icons.sell_outlined;
      case 'security':
        return Icons.shield_outlined;
      default:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = store.myNotifications;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (store.unreadCount > 0)
                TextButton(
                  onPressed: store.markAllRead,
                  child: const Text('Mark all read'),
                ),
            ],
          ),
          body: list.isEmpty
              ? const EmptyState(
                  icon: Icons.notifications_off_outlined,
                  title: 'You are all caught up',
                  message: 'Orders, listing reviews and security alerts show up here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final n = list[i];
                    return CardBox(
                      onTap: () => store.markRead(n.id),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Cura.yellow,
                            foregroundColor: Cura.tealDark,
                            child: Icon(_icon(n.kind)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(n.title,
                                    style: TextStyle(
                                        fontWeight: n.read
                                            ? FontWeight.w600
                                            : FontWeight.w800)),
                                const SizedBox(height: 2),
                                Text(n.body,
                                    style: const TextStyle(fontSize: 13)),
                                const SizedBox(height: 4),
                                Text(fmtDateTime(n.ts),
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                          if (!n.read)
                            Container(
                              width: 10,
                              height: 10,
                              margin: const EdgeInsets.only(top: 6),
                              decoration: const BoxDecoration(
                                  color: Cura.teal, shape: BoxShape.circle),
                            ),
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
