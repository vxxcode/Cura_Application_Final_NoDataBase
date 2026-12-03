import 'package:material_ui/material_ui.dart';

import 'market.dart';
import 'models.dart';
import 'store.dart';
import 'util.dart';
import 'widgets.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<void> _review(BuildContext context, Product p, String status) async {
    var note = '';
    if (status != Status.approved) {
      final t = await promptText(
        context,
        title: status == Status.rejected ? 'Reject listing' : 'Request changes',
        hint: status == Status.rejected
            ? 'Reason for rejection'
            : 'What should the seller change?',
      );
      if (t == null) return;
      note = t;
    }
    store.reviewListing(p, status, note);
    if (context.mounted) snack(context, '${p.name}: $status');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.isAdmin) {
          return Scaffold(
            appBar: AppBar(title: const Text('Admin')),
            body: const EmptyState(
                icon: Icons.lock,
                title: 'Admins only',
                message: 'You do not have access to this page.'),
          );
        }
        final list =
            store.products.where((p) => p.status != Status.sold).toList()
              ..sort((a, b) {
                int rank(Product p) => p.status == Status.pending ? 0 : 1;
                final r = rank(a).compareTo(rank(b));
                return r != 0 ? r : b.createdAt.compareTo(a.createdAt);
              });
        return Scaffold(
          appBar: AppBar(title: const Text('Admin dashboard')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                      child: StatCard(
                          icon: Icons.payments,
                          label: 'Total sales',
                          value: peso(store.totalSales))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: StatCard(
                          icon: Icons.savings,
                          label: 'Charity funds raised',
                          value: peso(store.totalRaised))),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: StatCard(
                          icon: Icons.people,
                          label: 'Active users',
                          value: '${store.activeUsers}')),
                  const SizedBox(width: 10),
                  Expanded(
                      child: StatCard(
                          icon: Icons.pending_actions,
                          label: 'Pending reviews',
                          value: '${store.pendingReviews}')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const FinanceScreen())),
                      icon: const Icon(Icons.account_balance),
                      label: const Text('Finance'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AuditLogScreen())),
                      icon: const Icon(Icons.history),
                      label: const Text('Audit log'),
                    ),
                  ),
                ],
              ),
              const SectionTitle('Product reviews'),
              for (final p in list) ...[
                CardBox(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailsScreen(productId: p.id)),
                              ),
                              child: Text(p.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16)),
                            ),
                          ),
                          StatusChip(p.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Seller: ${p.sellerName}  •  ${peso(p.price)}',
                          style: const TextStyle(fontSize: 13)),
                      Text(
                          'Charity: ${store.charityName(p.charityId)} (${p.pct}%)',
                          style: const TextStyle(fontSize: 13)),
                      if (p.adminNote.isNotEmpty)
                        Text('Note: ${p.adminNote}',
                            style: const TextStyle(
                                fontSize: 12, fontStyle: FontStyle.italic)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          FilledButton.tonal(
                            onPressed: p.status == Status.approved
                                ? null
                                : () => _review(context, p, Status.approved),
                            child: const Text('Approve'),
                          ),
                          FilledButton.tonal(
                            onPressed: p.status == Status.rejected
                                ? null
                                : () => _review(context, p, Status.rejected),
                            child: const Text('Reject'),
                          ),
                          FilledButton.tonal(
                            onPressed: p.status == Status.changes
                                ? null
                                : () => _review(context, p, Status.changes),
                            child: const Text('Request changes'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

class AuditLogScreen extends StatelessWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final logs = [...store.logs]..sort((a, b) => b.ts.compareTo(a.ts));
        return Scaffold(
          appBar: AppBar(title: const Text('Audit log')),
          body: logs.isEmpty
              ? const EmptyState(
                  icon: Icons.history, title: 'No activity yet', message: '')
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: logs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final l = logs[i];
                    return CardBox(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.action,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          Text(l.details),
                          const SizedBox(height: 2),
                          Text('${l.actor} • ${fmtDateTime(l.ts)}',
                              style: const TextStyle(fontSize: 12)),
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

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  Future<void> _schedule(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        final options =
            store.charities.where((c) => store.availableFor(c.id) > 0).toList();
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Schedule a payout',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                if (options.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                        'Every peso raised is already covered by a payout.'),
                  ),
                for (final c in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(c.name),
                    subtitle:
                        Text('Available: ${peso(store.availableFor(c.id))}'),
                    trailing: const Icon(Icons.add_circle_outline),
                    onTap: () {
                      final err = store.schedulePayout(c.id);
                      Navigator.pop(ctx);
                      if (err != null) snack(context, err);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.isAdmin) {
          return Scaffold(
            appBar: AppBar(title: const Text('Finance')),
            body: const EmptyState(
                icon: Icons.lock,
                title: 'Admins only',
                message: 'You do not have access to this page.'),
          );
        }
        final scheduled = store.payouts
            .where((p) => p.status == 'Scheduled')
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        final sent = store.payouts.where((p) => p.status == 'Sent').toList()
          ..sort((a, b) => b.date.compareTo(a.date));

        return Scaffold(
          appBar: AppBar(title: const Text('Finance')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _schedule(context),
            icon: const Icon(Icons.add),
            label: const Text('Schedule payout'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              Row(
                children: [
                  Expanded(
                      child: StatCard(
                          icon: Icons.savings,
                          label: 'Charity funds collected',
                          value: peso(store.totalCollected))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: StatCard(
                          icon: Icons.send,
                          label: 'Funds paid out',
                          value: peso(store.totalPaidOut))),
                ],
              ),
              const SizedBox(height: 10),
              StatCard(
                  icon: Icons.hourglass_bottom,
                  label: 'Remaining, awaiting distribution',
                  value: peso(store.awaitingDistribution)),
              const SizedBox(height: 10),
              CardBox(
                color: const Color(0x33F6B93B),
                child: Row(
                  children: [
                    const Icon(Icons.business_center),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Sponsor revenue: ${peso(store.sponsorRevenue)}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          const Text(
                              'Tracked separately. Never mixed with charity funds.',
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SectionTitle('Scheduled payouts'),
              if (scheduled.isEmpty) const Text('Nothing scheduled.'),
              for (final p in scheduled) ...[
                _PayoutCard(payout: p),
                const SizedBox(height: 10),
              ],
              const SectionTitle('Payout history'),
              if (sent.isEmpty) const Text('No payouts sent yet.'),
              for (final p in sent) ...[
                _PayoutCard(payout: p),
                const SizedBox(height: 10),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PayoutCard extends StatelessWidget {
  final Payout payout;
  const _PayoutCard({required this.payout});

  @override
  Widget build(BuildContext context) {
    final p = payout;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(store.charityName(p.charityId),
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              StatusChip(p.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
              '${peso(p.amount)}  •  ${p.status == 'Sent' ? 'Sent' : 'Due'} ${fmtDate(p.date)}'),
          Text(p.proof.isEmpty ? 'Proof: none recorded' : 'Proof: ${p.proof}',
              style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              if (p.status == 'Scheduled')
                FilledButton.tonal(
                  onPressed: () {
                    store.markPayoutSent(p.id);
                    snack(context, 'Marked as sent');
                  },
                  child: const Text('Mark as sent'),
                ),
              OutlinedButton(
                onPressed: () async {
                  final t = await promptText(context,
                      title: 'Record payout proof',
                      hint: 'Reference number or receipt note');
                  if (t == null) return;
                  store.recordPayoutProof(p.id, t);
                },
                child: Text(p.proof.isEmpty ? 'Record proof' : 'Update proof'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
