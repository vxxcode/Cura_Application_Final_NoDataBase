import 'package:material_ui/material_ui.dart';

import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'util.dart';
import 'widgets.dart';

class CharityTile extends StatelessWidget {
  final Charity charity;
  final bool monthly;
  const CharityTile({super.key, required this.charity, this.monthly = false});

  @override
  Widget build(BuildContext context) {
    final c = charity;
    final raised = monthly ? store.monthRaised(c.id) : store.raisedFor(c.id);
    final progress = (raised / c.goal).clamp(0.0, 1.0);
    final color = causeColor(c.cause);
    return CardBox(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => CharityDetailsScreen(charityId: c.id)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: color.withAlpha(32),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(iconForCause(c.cause), color: color, size: 32),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                    if (c.verified)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(Icons.verified, color: Cura.teal, size: 16),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(c.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, height: 1.3)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    color: Cura.teal,
                    backgroundColor: const Color(0x262F6B4C),
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text('${peso(raised)} / ${peso(c.goal)}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PiggyBankScreen extends StatefulWidget {
  const PiggyBankScreen({super.key});

  @override
  State<PiggyBankScreen> createState() => _PiggyBankScreenState();
}

class _PiggyBankScreenState extends State<PiggyBankScreen> {
  String? _cause;
  bool _monthly = false;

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
        final list = store.charities
            .where((c) => _cause == null || c.cause == _cause)
            .toList();
        final total = store.charities.fold(
            0.0,
            (s, c) =>
                s + (_monthly ? store.monthRaised(c.id) : store.raisedFor(c.id)));
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 64,
            title: Text('Piggy Bank', style: serif(size: 28)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE9F1C8), Color(0xFFCADD9C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      height: 92,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: const BoxDecoration(
                                color: Color(0x66FFFFFF),
                                shape: BoxShape.circle),
                          ),
                          const Icon(Icons.savings,
                              size: 70, color: Color(0xFFE88E8E)),
                          const Positioned(
                            top: 0,
                            child: Icon(Icons.favorite,
                                size: 22, color: Cura.tealDark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_monthly ? 'Raised this month' : 'Total Raised',
                              style: serif(
                                  size: 18,
                                  weight: FontWeight.w700,
                                  color: Cura.ink)),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(peso(total),
                                style: serif(
                                    size: 36, color: Cura.ink, height: 1.15)),
                          ),
                          const Text('Together, we make an impact!',
                              style: TextStyle(
                                  fontSize: 12, color: Cura.tealDark)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text('Our Causes', style: serif(size: 20))),
                    TextButton.icon(
                      onPressed: () => setState(() => _monthly = !_monthly),
                      icon: const Icon(Icons.swap_vert, size: 18),
                      label: Text(_monthly ? 'This month' : 'All-time'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _chip('All', _cause == null,
                        () => setState(() => _cause = null)),
                    for (final c in causes)
                      _chip(c, _cause == c, () => setState(() => _cause = c)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No charities for this cause yet.',
                      textAlign: TextAlign.center),
                ),
              for (final c in list) ...[
                CharityTile(charity: c, monthly: _monthly),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

class CharityDetailsScreen extends StatelessWidget {
  final String charityId;
  const CharityDetailsScreen({super.key, required this.charityId});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final c = store.charity(charityId);
        if (c == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyState(
                icon: Icons.error_outline,
                title: 'Charity not found',
                message: ''),
          );
        }
        final raised = store.raisedFor(c.id);
        final distributed = store.distributedFor(c.id);
        final progress = (raised / c.goal).clamp(0.0, 1.0);
        final ledger = store.contributions
            .where((x) => x.charityId == c.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final sent = store.payouts
            .where((p) => p.charityId == c.id && p.status == 'Sent')
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final top = store.topSellers(c.id);

        return Scaffold(
          appBar: AppBar(title: Text(c.cause)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(c.name,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(c.verified ? Icons.verified : Icons.hourglass_top,
                      size: 18,
                      color: c.verified ? Cura.teal : const Color(0xFFC98A00)),
                  const SizedBox(width: 6),
                  Text(c.verified ? 'Verified charity' : 'Verification pending'),
                ],
              ),
              const SizedBox(height: 10),
              Text(c.description, style: const TextStyle(height: 1.4)),
              const SizedBox(height: 14),
              CardBox(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 12,
                        color: Cura.teal,
                        backgroundColor: const Color(0x330E8074),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        '${(progress * 100).toStringAsFixed(0)}% of ${peso(c.goal)} goal',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: StatCard(
                          icon: Icons.savings,
                          label: 'Total raised',
                          value: peso(raised))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: StatCard(
                          icon: Icons.send,
                          label: 'Distributed',
                          value: peso(distributed))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: StatCard(
                          icon: Icons.receipt_long,
                          label: 'Sales',
                          value: '${ledger.length}')),
                ],
              ),
              const SectionTitle('Top contributing sellers'),
              if (top.isEmpty) const Text('No contributions yet.'),
              for (var i = 0; i < top.length; i++)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 14,
                    backgroundColor: Cura.yellow,
                    foregroundColor: Cura.ink,
                    child: Text('${i + 1}'),
                  ),
                  title: Text(top[i].key),
                  trailing: Text(peso(top[i].value),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              const SectionTitle('Donation proof records'),
              if (sent.isEmpty) const Text('No payouts sent yet.'),
              for (final p in sent)
                CardBox(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.task_alt, color: Cura.teal),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${peso(p.amount)} sent on ${fmtDate(p.date)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                            Text(p.proof.isEmpty ? 'No proof recorded' : p.proof,
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SectionTitle('Donation ledger'),
              if (ledger.isEmpty) const Text('No contributing sales yet.'),
              for (final x in ledger.take(30))
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(x.productName),
                  subtitle: Text('${x.sellerName} • ${fmtDate(x.date)}'),
                  trailing: Text(peso(x.amount),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: Cura.teal)),
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}
