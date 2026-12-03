import 'package:material_ui/material_ui.dart';

import 'charity.dart';
import 'market.dart';
import 'models.dart';
import 'sell.dart';
import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final latest = [...store.approvedProducts]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final top = [...store.charities]..sort((a, b) =>
            store.raisedFor(b.id).compareTo(store.raisedFor(a.id)));
        final first = (store.user?.fullName ?? '').split(' ').first;
        final width = MediaQuery.sizeOf(context).width;
        final headline = (width * 0.06).clamp(19.0, 25.0);
        final scaler = MediaQuery.textScalerOf(context);

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            title: Text('Hello, $first!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: serif(size: 26)),
            actions: const [NotificationBell(), SizedBox(width: 6)],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              // Hero
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFD6E5BC), Color(0xFFA3C48B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -8,
                        bottom: -14,
                        child: Icon(Icons.checkroom,
                            size: 150, color: Cura.tealDark.withAlpha(70)),
                      ),
                      Positioned(
                        right: 26,
                        top: 18,
                        child: Icon(Icons.favorite_border,
                            size: 34, color: Colors.white.withAlpha(200)),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 170),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: 0.64,
                              child: Text(
                                'That old jacket in your closet could help put a child through school.',
                                style: serif(
                                    size: headline,
                                    weight: FontWeight.w700,
                                    color: Cura.ink,
                                    height: 1.18),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Cura.tealDark,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => store.setTab(1),
                      child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Browse Marketplace')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Cura.tealDark,
                        side: const BorderSide(color: Cura.tealDark),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SellScreen()),
                      ),
                      child: const FittedBox(
                          fit: BoxFit.scaleDown, child: Text('Start Selling')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                        icon: Icons.eco,
                        value: peso(store.totalRaised),
                        label: 'Total Raised'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(
                        icon: Icons.groups,
                        value: '${store.supporters}',
                        label: 'Supporters'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MiniStat(
                        icon: Icons.favorite,
                        value: '${store.charities.length}',
                        label: 'Charities'),
                  ),
                ],
              ),
              const SectionTitle('Newly Approved'),
              if (latest.isEmpty)
                const Text('No listings yet.')
              else
                SizedBox(
                  height: 96 + 8 + scaler.scale(20),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: latest.length > 8 ? 8 : latest.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => _Thumb(product: latest[i]),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 6),
                child: Row(
                  children: [
                    Expanded(child: Text('Top Charities', style: serif(size: 20))),
                    TextButton(
                      onPressed: () => store.setTab(2),
                      child: const Text('See all →'),
                    ),
                  ],
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in top.take(4))
                    Expanded(child: _CharityDot(charity: c)),
                ],
              ),
              const SectionTitle('How Cura works'),
              const _Step(
                n: '1',
                title: 'List what you no longer need',
                text:
                    'Post an item, pick a charity and choose how much of the sale to give (10% to 100%).',
              ),
              const SizedBox(height: 10),
              const _Step(
                n: '2',
                title: 'We review every listing',
                text: 'Admins approve listings so buyers can trust what they see.',
              ),
              const SizedBox(height: 10),
              const _Step(
                n: '3',
                title: 'Buyers shop, charities benefit',
                text:
                    'Every purchase generates an Impact Receipt showing exactly where the money goes.',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _MiniStat(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return CardBox(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        children: [
          Icon(icon, color: Cura.sage, size: 22),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final Product product;
  const _Thumb({required this.product});

  @override
  Widget build(BuildContext context) {
    final p = product;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailsScreen(productId: p.id)),
      ),
      child: SizedBox(
        width: 96,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ProductImage(product: p, height: 96, width: 96),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                        color: Color(0xFF1B8A5A), shape: BoxShape.circle),
                    child:
                        const Icon(Icons.check, size: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(peso(p.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14, height: 1.25)),
          ],
        ),
      ),
    );
  }
}

class _CharityDot extends StatelessWidget {
  final Charity charity;
  const _CharityDot({required this.charity});

  @override
  Widget build(BuildContext context) {
    final c = charity;
    final color = causeColor(c.cause);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CharityDetailsScreen(charityId: c.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x262F6B4C)),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 8,
                      offset: Offset(0, 3)),
                ],
              ),
              child: Icon(iconForCause(c.cause), color: color, size: 30),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(c.cause,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String n, title, text;
  const _Step({required this.n, required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return CardBox(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Cura.yellow,
            foregroundColor: Cura.tealDark,
            child: Text(n, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(text, style: const TextStyle(fontSize: 13, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
