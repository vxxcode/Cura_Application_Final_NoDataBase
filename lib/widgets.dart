import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'market.dart';
import 'models.dart';
import 'notifications.dart';
import 'store.dart';
import 'theme.dart';
import 'util.dart';

void snack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(msg)));
}

class CardBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  const CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = color ?? (dark ? const Color(0xFF1F2B28) : Colors.white);
    return Material(
      color: bg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: dark ? Colors.white12 : const Color(0x1A0E8074),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return CardBox(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Cura.teal, size: 22),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 2),
          // Two lines reserved so every card in a row has the same height.
          SizedBox(
            height: scaler.scale(30),
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, height: 1.25),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 24, bottom: 10),
        child: Text(text, style: serif(size: 20)),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title, message;
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: Cura.teal),
              const SizedBox(height: 12),
              Text(title,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(message, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  Color get _color {
    switch (status) {
      case 'Approved':
      case 'Completed':
      case 'Sent':
        return const Color(0xFF1B8A5A);
      case 'Pending':
      case 'Scheduled':
      case 'Processing':
        return const Color(0xFFC98A00);
      case 'Rejected':
      case 'Cancelled':
        return const Color(0xFFC0392B);
      case 'Changes Requested':
        return const Color(0xFF8E44AD);
      case 'Sold':
        return const Color(0xFF607D8B);
      default:
        return Cura.teal; // Paid, Shipped
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _color.withAlpha(36),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          status,
          style: TextStyle(
              color: _color, fontSize: 12, fontWeight: FontWeight.w700),
        ),
      );
}

class ProductImage extends StatelessWidget {
  final Product product;
  final double height;
  final double? width;
  const ProductImage({
    super.key,
    required this.product,
    this.height = 120,
    this.width,
  });

  static const _palette = [
    Color(0xFF0E8074),
    Color(0xFFE08E0B),
    Color(0xFF3A7CA5),
    Color(0xFF7B5EA7),
    Color(0xFFC0563B),
    Color(0xFF4F8A3C),
  ];

  @override
  Widget build(BuildContext context) {
    final path = product.imagePath;
    Widget child;
    if (!kIsWeb && path != null && File(path).existsSync()) {
      child = Image.file(
        File(path),
        fit: BoxFit.cover,
        width: width ?? double.infinity,
        height: height,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else {
      child = _placeholder();
    }
    return ClipRRect(borderRadius: BorderRadius.circular(14), child: child);
  }

  Widget _placeholder() {
    final c = _palette[product.iconKey % _palette.length];
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c, Color.lerp(c, Colors.white, 0.35)!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(iconFor(product.iconKey),
          size: height * 0.42, color: Colors.white.withAlpha(235)),
    );
  }
}

/// Visual split between the charity share (green) and the seller (lime).
/// Pass [price] to show the peso amounts under the bar.
class DonationBar extends StatelessWidget {
  final int pct;
  final double? price;
  const DonationBar({super.key, required this.pct, this.price});

  @override
  Widget build(BuildContext context) {
    final p = price;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            height: 12,
            width: double.infinity,
            child: Stack(
              children: [
                Container(color: Cura.yellow),
                FractionallySizedBox(
                  widthFactor: pct / 100,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Cura.sage, Cura.teal]),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (p != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                    '$pct% Charity\n(${peso(Donation.charityShare(p, pct))})',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700, height: 1.3)),
              ),
              Expanded(
                child: Text(
                    '${100 - pct}% Seller\n(${peso(Donation.sellerShare(p, pct))})',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700, height: 1.3)),
              ),
            ],
          )
        else
          Row(
            children: [
              Container(width: 10, height: 10, color: Cura.teal),
              const SizedBox(width: 6),
              Text('Charity $pct%', style: const TextStyle(fontSize: 12)),
              const SizedBox(width: 16),
              Container(width: 10, height: 10, color: Cura.yellow),
              const SizedBox(width: 6),
              Text('Seller ${100 - pct}%', style: const TextStyle(fontSize: 12)),
            ],
          ),
      ],
    );
  }
}

/// Marketplace card: big photo, wishlist heart, price, name, approval status.
class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  /// Every card has exactly this height, so grids line up on every phone.
  static double heightFor(BuildContext context) {
    final s = MediaQuery.textScalerOf(context).scale(1.0);
    return (186 + 55 * s).ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final p = product;
    final wished = store.isWished(p.id);
    final approved = p.status == Status.approved;
    const green = Color(0xFF1B8A5A);
    return CardBox(
      padding: const EdgeInsets.all(8),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailsScreen(productId: p.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ProductImage(product: p, height: 150),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => store.toggleWishlist(p.id),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(230),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      wished ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: wished ? const Color(0xFFD64545) : Cura.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(peso(p.price),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 16, height: 1.25)),
          Text(p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, height: 1.3)),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(approved ? Icons.check_circle : Icons.info,
                  size: 14, color: approved ? green : Colors.grey),
              const SizedBox(width: 4),
              Expanded(
                child: Text(p.status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w600,
                        color: approved ? green : Colors.grey)),
              ),
              const Icon(Icons.favorite, size: 11, color: Cura.sage),
              const SizedBox(width: 2),
              Text('${p.pct}%',
                  style: const TextStyle(
                      fontSize: 11, height: 1.3, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final n = store.unreadCount;
        return IconButton(
          tooltip: 'Notifications',
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          ),
          icon: Badge(
            isLabelVisible: n > 0,
            label: Text('$n'),
            child: const Icon(Icons.notifications_none),
          ),
        );
      },
    );
  }
}

/// Strength bar plus the rules a password still has to meet.
class PasswordMeter extends StatelessWidget {
  final String password;
  const PasswordMeter({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final s = passwordStrength(password);
    const labels = ['', 'Weak', 'Fair', 'Good', 'Strong'];
    const colors = [
      Colors.grey,
      Color(0xFFC0392B),
      Color(0xFFE08E0B),
      Color(0xFF5B9A74),
      Color(0xFF1B8A5A),
    ];
    Widget rule(bool ok, String t) => Row(
          children: [
            Icon(ok ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 14, color: ok ? const Color(0xFF1B8A5A) : Colors.grey),
            const SizedBox(width: 6),
            Expanded(child: Text(t, style: const TextStyle(fontSize: 12))),
          ],
        );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: s / 4,
                    minHeight: 6,
                    color: colors[s],
                    backgroundColor: Colors.black12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 48,
                child: Text(labels[s],
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors[s])),
              ),
            ],
          ),
          const SizedBox(height: 6),
          rule(password.length >= 8, 'At least 8 characters'),
          rule(RegExp(r'[a-z]').hasMatch(password) &&
              RegExp(r'[A-Z]').hasMatch(password), 'Upper and lowercase letters'),
          rule(RegExp(r'\d').hasMatch(password), 'At least one number'),
        ],
      ),
    );
  }
}

/// Asks for a line of text (message, reason, note, proof).
Future<String?> promptText(
  BuildContext context, {
  required String title,
  required String hint,
  bool mustFill = true,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PromptDialog(title: title, hint: hint, mustFill: mustFill),
  );
}

class _PromptDialog extends StatefulWidget {
  final String title, hint;
  final bool mustFill;
  const _PromptDialog({
    required this.title,
    required this.hint,
    required this.mustFill,
  });

  @override
  State<_PromptDialog> createState() => _PromptDialogState();
}

class _PromptDialogState extends State<_PromptDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLines: 3,
        decoration: InputDecoration(hintText: widget.hint, errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final t = _c.text.trim();
            if (widget.mustFill && t.isEmpty) {
              setState(() => _error = 'Please enter something.');
              return;
            }
            Navigator.pop(context, t);
          },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}

Future<bool> confirm(BuildContext context, String title, String message) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes')),
      ],
    ),
  );
  return r ?? false;
}
