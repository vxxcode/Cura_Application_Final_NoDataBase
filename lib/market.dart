import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'charity.dart';
import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  static const _sorts = [
    'Newest',
    'Lowest price',
    'Highest price',
    'Highest charity contribution',
  ];

  String _q = '';
  String? _category;
  String? _condition;
  String? _charityId;
  double? _maxPrice;
  String _sort = 'Newest';

  bool get _filtersActive =>
      _condition != null ||
      _charityId != null ||
      _maxPrice != null ||
      _sort != 'Newest';

  List<Product> _filtered() {
    final q = _q.trim().toLowerCase();
    final list = store.approvedProducts.where((p) {
      if (q.isNotEmpty &&
          !'${p.name} ${p.description} ${p.sellerName}'
              .toLowerCase()
              .contains(q)) {
        return false;
      }
      if (_category != null && p.category != _category) return false;
      if (_condition != null && p.condition != _condition) return false;
      if (_charityId != null && p.charityId != _charityId) return false;
      final mp = _maxPrice;
      if (mp != null && p.price > mp) return false;
      return true;
    }).toList();
    switch (_sort) {
      case 'Lowest price':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Highest price':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'Highest charity contribution':
        list.sort((a, b) => b.charityAmount.compareTo(a.charityAmount));
        break;
      default:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return list;
  }

  Future<void> _openFilters() async {
    String sort = _sort;
    String? cond = _condition;
    String? ch = _charityId;
    final maxCtl = TextEditingController(
        text: _maxPrice == null ? '' : _maxPrice!.toStringAsFixed(0));
    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Filters & sort', style: serif(size: 22)),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: sort,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Sort by'),
                  items: [
                    for (final s in _sorts)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => setSheet(() => sort = v ?? sort),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: cond,
                  decoration: const InputDecoration(labelText: 'Condition'),
                  items: [
                    const DropdownMenuItem<String?>(
                        value: null, child: Text('Any condition')),
                    for (final c in conditions)
                      DropdownMenuItem<String?>(value: c, child: Text(c)),
                  ],
                  onChanged: (v) => setSheet(() => cond = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: ch,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Charity'),
                  items: [
                    const DropdownMenuItem<String?>(
                        value: null, child: Text('All charities')),
                    for (final c in store.charities)
                      DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(c.name, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setSheet(() => ch = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: maxCtl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Maximum price (₱)',
                    hintText: 'No limit',
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          sort = 'Newest';
                          cond = null;
                          ch = null;
                          maxCtl.text = '';
                          Navigator.pop(ctx, true);
                        },
                        child: const Text('Reset'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (applied == true && mounted) {
      setState(() {
        _sort = sort;
        _condition = cond;
        _charityId = ch;
        _maxPrice = double.tryParse(maxCtl.text.trim());
      });
    }
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        selectedColor: Cura.teal,
        backgroundColor: dark ? null : Colors.white,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : (dark ? null : Cura.ink),
        ),
        shape: const StadiumBorder(side: BorderSide(color: Color(0x332F6B4C))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = _filtered();
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            title: Text('Marketplace', style: serif(size: 28)),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        onChanged: (v) => setState(() => _q = v),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Search for items...',
                          prefixIcon: const Icon(Icons.search),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide:
                                const BorderSide(color: Color(0x332F6B4C)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide:
                                const BorderSide(color: Color(0x332F6B4C)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(
                                color: Cura.teal, width: 1.6),
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Filters',
                      onPressed: _openFilters,
                      icon: Badge(
                        isLabelVisible: _filtersActive,
                        smallSize: 8,
                        child: const Icon(Icons.tune),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip('All', _category == null,
                        () => setState(() => _category = null)),
                    for (final c in categories)
                      _chip(c, _category == c, () => setState(() => _category = c)),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'No items found',
                        message: 'Try a different search or clear your filters.',
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        gridDelegate:
                            SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisExtent: ProductCard.heightFor(context),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: items.length,
                        itemBuilder: (_, i) => ProductCard(product: items[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProductDetailsScreen extends StatelessWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});

  Widget _roundButton(IconData icon, VoidCallback onTap,
      {Color? color, String? tooltip}) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(235),
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                  color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2)),
            ],
          ),
          child: Icon(icon, color: color ?? Cura.ink),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final p = store.product(productId);
        if (p == null || !store.canView(p)) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
              icon: Icons.error_outline,
              title: 'Product not found',
              message: 'This listing no longer exists.',
            ),
          );
        }
        final charity = store.charity(p.charityId);
        final wished = store.isWished(p.id);
        final available = p.status == Status.approved;
        final mine = p.sellerId == store.user?.id;
        final width = MediaQuery.sizeOf(context).width;
        final imageHeight = math.min(width * 0.85, 340.0);

        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                Stack(
                  children: [
                    ProductImage(product: p, height: imageHeight),
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _roundButton(Icons.arrow_back_ios_new,
                          () => Navigator.pop(context),
                          tooltip: 'Back'),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: _roundButton(
                        wished ? Icons.favorite : Icons.favorite_border,
                        () => store.toggleWishlist(p.id),
                        color: wished ? const Color(0xFFD64545) : Cura.ink,
                        tooltip: 'Wishlist',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(p.name, style: serif(size: 22, weight: FontWeight.w700)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(peso(p.price),
                            style: const TextStyle(
                                fontSize: 30, fontWeight: FontWeight.w900)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Cura.yellow,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(p.condition,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: Cura.tealDark)),
                    ),
                    const Spacer(),
                    if (!available) StatusChip(p.status),
                  ],
                ),
                const SizedBox(height: 12),
                CardBox(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  onTap: () async {
                    final t = await promptText(context,
                        title: 'Message ${p.sellerName}',
                        hint: 'Is this still available?');
                    if (t == null || !context.mounted) return;
                    store.sendMessage(p.id, t);
                    snack(context, 'Message sent to ${p.sellerName}');
                  },
                  child: Row(
                    children: [
                      const CircleAvatar(
                          radius: 22,
                          backgroundColor: Cura.yellow,
                          foregroundColor: Cura.tealDark,
                          child: Icon(Icons.person)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('by ${p.sellerName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Row(
                              children: [
                                const Icon(Icons.star,
                                    size: 15, color: Colors.amber),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                      '${p.sellerRating.toStringAsFixed(1)} (${store.salesBySeller(p.sellerName)} sold)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (charity != null)
                  CardBox(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    color: const Color(0x1ADCE5A3),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              CharityDetailsScreen(charityId: charity.id)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(iconForCause(charity.cause),
                              color: causeColor(charity.cause)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Supports: ${charity.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700)),
                              Text(charity.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                Text('Donation Allocation',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                DonationBar(pct: p.pct, price: p.price),
                const SizedBox(height: 16),
                Text('About this item', style: serif(size: 18)),
                const SizedBox(height: 6),
                Text(p.description, style: const TextStyle(height: 1.45)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.place_outlined, size: 16),
                    const SizedBox(width: 4),
                    Text('${p.category} • ${p.location}',
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
                if (p.adminNote.isNotEmpty && mine) ...[
                  const SizedBox(height: 12),
                  CardBox(
                    color: const Color(0x33DCE5A3),
                    child: Text('Admin note: ${p.adminNote}'),
                  ),
                ],
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      final t = await promptText(context,
                          title: 'Report listing',
                          hint: 'What is wrong with this listing?');
                      if (t == null || !context.mounted) return;
                      store.reportListing(p.id, t);
                      snack(context, 'Thanks, the report was sent to admins.');
                    },
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: const Text('Report listing'),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Cura.tealDark),
                onPressed: !available || mine
                    ? null
                    : () {
                        final err = store.addToCart(p.id);
                        snack(context, err ?? 'Added to cart');
                      },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: Text(mine
                    ? 'This is your listing'
                    : available
                        ? 'Add to Cart'
                        : 'Not available'),
              ),
            ),
          ),
        );
      },
    );
  }
}
