import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final orders = store.myOrders;
        return Scaffold(
          appBar: AppBar(title: const Text('My orders')),
          body: orders.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long,
                  title: 'No orders yet',
                  message: 'Your purchases and their charity impact show up here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final o = orders[i];
                    return CardBox(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => OrderDetailsScreen(orderId: o.id)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(o.id,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                              ),
                              StatusChip(o.status),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(fmtDate(o.date),
                              style: const TextStyle(fontSize: 12)),
                          const SizedBox(height: 4),
                          Text(o.items.map((i) => i.name).join(', '),
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                    'To charity: ${peso(o.charityTotal)}',
                                    style: const TextStyle(
                                        fontSize: 12, color: Cura.teal)),
                              ),
                              Text(peso(o.total),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900)),
                            ],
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

class OrderDetailsScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final o = store.order(orderId);
        if (o == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
                icon: Icons.error_outline, title: 'Order not found', message: ''),
          );
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Order details')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  const Text('Status: ',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  StatusChip(o.status),
                ],
              ),
              const SizedBox(height: 12),
              ReceiptBody(order: o),
              if (store.canCancel(o)) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Cancel order'),
                  onPressed: () async {
                    final ok = await confirm(context, 'Cancel this order?',
                        'The items will go back on the marketplace and the charity contribution will be removed.');
                    if (ok) store.cancelOrder(o.id);
                  },
                ),
              ],
              if (store.isAdmin && o.status != 'Cancelled') ...[
                const SectionTitle('Admin: update status'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in const ['Processing', 'Shipped', 'Completed'])
                      ActionChip(
                        label: Text(s),
                        onPressed: () => store.setOrderStatus(o.id, s),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Shared by the Impact Receipt and the order details screen.
class ReceiptBody extends StatelessWidget {
  final CuraOrder order;
  const ReceiptBody({super.key, required this.order});

  String _plainText() {
    final b = StringBuffer()
      ..writeln('CURA IMPACT RECEIPT')
      ..writeln('Order: ${order.id}')
      ..writeln('Date: ${fmtDate(order.date)}')
      ..writeln('');
    for (final i in order.items) {
      b.writeln('- ${i.name}: ${peso(i.price)} '
          '(${peso(i.charityAmount)} to ${i.charityName})');
    }
    b
      ..writeln('')
      ..writeln('Total: ${peso(order.total)}')
      ..writeln('Charity contributions: ${peso(order.charityTotal)}')
      ..writeln('Seller earnings: ${peso(order.sellerTotal)}');
    return b.toString();
  }

  @override
  Widget build(BuildContext context) {
    final byCharity = <String, double>{};
    for (final i in order.items) {
      byCharity[i.charityName] = (byCharity[i.charityName] ?? 0) + i.charityAmount;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _r('Order ID', order.id),
              _r('Date', fmtDate(order.date)),
              _r('Payment', order.payment),
              _r('Ship to', order.address),
            ],
          ),
        ),
        const SectionTitle('Items purchased'),
        CardBox(
          child: Column(
            children: [
              for (final i in order.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(
                                '${peso(i.charityAmount)} (${i.pct}%) to ${i.charityName}',
                                style: const TextStyle(
                                    fontSize: 12, color: Cura.teal)),
                            Text('Seller ${i.sellerName} earns ${peso(i.sellerAmount)}',
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(peso(i.price),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SectionTitle('Your impact'),
        CardBox(
          child: Column(
            children: [
              _r('Total purchase', peso(order.total), bold: true),
              _r('Charity contributions', peso(order.charityTotal)),
              _r('Seller earnings', peso(order.sellerTotal)),
              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Charities supported',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.primary)),
              ),
              for (final e in byCharity.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, size: 14, color: Cura.teal),
                      const SizedBox(width: 6),
                      Expanded(child: Text(e.key)),
                      Text(peso(e.value),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: _plainText()));
            if (context.mounted) snack(context, 'Receipt copied to clipboard');
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copy receipt'),
        ),
      ],
    );
  }

  Widget _r(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(a)),
            Expanded(
              child: Text(b,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
            ),
          ],
        ),
      );
}
