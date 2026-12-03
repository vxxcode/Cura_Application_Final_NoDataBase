import 'package:material_ui/material_ui.dart';

import 'market.dart';
import 'models.dart';
import 'orders.dart';
import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.cartProducts;
        final total = items.fold(0.0, (s, p) => s + p.price);
        final charity = items.fold(0.0, (s, p) => s + p.charityAmount);
        final seller = items.fold(0.0, (s, p) => s + p.sellerAmount);
        return Scaffold(
          appBar: AppBar(title: const Text('My cart')),
          body: items.isEmpty
              ? const EmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Your cart is empty',
                  message: 'Browse the marketplace and add something you love.',
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => _CartTile(product: items[i]),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Column(
                        children: [
                          CardBox(
                            child: Column(
                              children: [
                                _line('Total cart value', peso(total), bold: true),
                                _line('Total charity contributions', peso(charity)),
                                _line('Total seller earnings', peso(seller)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const CheckoutScreen()),
                              ),
                              child: const Text('Proceed to checkout'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _line(String a, String b, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(child: Text(a)),
            Text(b,
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
                    fontSize: bold ? 18 : 14)),
          ],
        ),
      );
}

class _CartTile extends StatelessWidget {
  final Product product;
  const _CartTile({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return CardBox(
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailsScreen(productId: p.id)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: ProductImage(product: p, height: 84, width: 84),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(peso(p.price),
                    style: const TextStyle(
                        color: Cura.teal, fontWeight: FontWeight.w800)),
                Text('Charity: ${peso(p.charityAmount)} (${p.pct}%)',
                    style: const TextStyle(fontSize: 12)),
                Text('Seller earns: ${peso(p.sellerAmount)}',
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => store.removeFromCart(p.id),
          ),
        ],
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name =
      TextEditingController(text: store.user?.fullName ?? '');
  final _address = TextEditingController();
  final _phone = TextEditingController();
  String _payment = paymentMethods.first;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _place() {
    if (_busy) return;
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final order = store.placeOrder(
        name: _name.text,
        address: _address.text,
        phone: _phone.text,
        payment: _payment,
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => ImpactReceiptScreen(orderId: order.id)),
      );
    } catch (e) {
      setState(() => _busy = false);
      snack(context, e.toString());
      if (store.cartProducts.isEmpty) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = store.cartProducts;
    final total = items.fold(0.0, (s, p) => s + p.price);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'Customer name'),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Shipping address'),
              validator: (v) => (v == null || v.trim().length < 8)
                  ? 'Enter a complete address'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Contact number', hintText: '09XXXXXXXXX'),
              validator: (v) => normalizePhone(v ?? '') == null
                  ? 'Use a PH mobile number (09XXXXXXXXX)'
                  : null,
            ),
            const SectionTitle('Payment method'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in paymentMethods)
                  ChoiceChip(
                    label: Text(m),
                    selected: _payment == m,
                    onSelected: (_) => setState(() => _payment = m),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'This is a simulation. No real payment details are collected.',
              style: TextStyle(fontSize: 12),
            ),
            const SectionTitle('Order summary'),
            CardBox(
              child: Column(
                children: [
                  for (final p in items)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(p.name,
                                  overflow: TextOverflow.ellipsis)),
                          Text(peso(p.price)),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                          child: Text('Total',
                              style: TextStyle(fontWeight: FontWeight.w800))),
                      Text(peso(total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w900, fontSize: 18)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _busy ? null : _place,
              child: Text(_busy ? 'Placing order…' : 'Place order'),
            ),
          ],
        ),
      ),
    );
  }
}

class ImpactReceiptScreen extends StatelessWidget {
  final String orderId;
  const ImpactReceiptScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final o = store.order(orderId);
    return Scaffold(
      appBar: AppBar(title: const Text('Impact receipt')),
      body: o == null
          ? const EmptyState(
              icon: Icons.error_outline,
              title: 'Order not found',
              message: '')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Icon(Icons.check_circle, color: Cura.teal, size: 56),
                const SizedBox(height: 8),
                const Text('Thank you for caring!',
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 14),
                ReceiptBody(order: o),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    Navigator.popUntil(context, (r) => r.isFirst);
                    store.setTab(1);
                  },
                  child: const Text('Keep shopping'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const OrdersScreen()),
                  ),
                  child: const Text('View my orders'),
                ),
              ],
            ),
    );
  }
}
