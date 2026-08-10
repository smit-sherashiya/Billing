import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../domain/challan.dart';
import 'challan_summary.dart';

class BillPendingScreen extends ConsumerWidget {
  const BillPendingScreen({required this.challanId, super.key});

  final int challanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DesktopShell(
      selectedIndex: 0,
      title: 'Bill Pending',
      child: FutureBuilder<Challan?>(
        future: ref.read(challanRepositoryProvider).getById(challanId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final challan = snapshot.data;
          if (challan == null) {
            return const Center(
              child: Text('The saved Challan is unavailable.'),
            );
          }
          return DesktopBreadcrumbOverride(
            segments: [
              'Transactions',
              'Challan ${challan.documentNumber}',
              'Bill pending',
            ],
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 980),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.pending_actions_outlined,
                            size: 36,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Challan saved - Bill Pending',
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Bill No. ${challan.documentNumber} uses this same '
                        'immutable document number. Create the Bill Draft to '
                        'enter its Rate, dates, and Place of Supply.',
                      ),
                      const SizedBox(height: 22),
                      ChallanSummary(challan: challan),
                      const Divider(height: 32),
                      Text(
                        'Future initial Bill Remark',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(challan.remarks ?? 'No Challan Remark'),
                      const SizedBox(height: 16),
                      if (challan.currentPdfPath == null)
                        Card(
                          color: Theme.of(context).colorScheme.errorContainer,
                          child: const Padding(
                            padding: EdgeInsets.all(14),
                            child: Text(
                              'The Challan is safely stored, but its PDF is not '
                              'available. Open the Challan and choose Regenerate PDF.',
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          FilledButton(
                            onPressed: challan.status == ChallanStatus.cancelled
                                ? null
                                : () => context.go(
                                    '/challans/${challan.id}/bill',
                                  ),
                            child: const Text('Create / Open Bill Draft'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                context.go('/challans/${challan.id}'),
                            child: const Text('View Challan'),
                          ),
                          OutlinedButton(
                            onPressed: () => context.go('/transactions'),
                            child: const Text('Go to Transactions'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
