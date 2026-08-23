import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../bills/domain/bill.dart';
import '../../challans/domain/challan.dart';
import '../domain/document_transaction.dart';

class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({required this.challanId, super.key});

  final int challanId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DesktopShell(
      selectedIndex: 0,
      title: 'Transaction Details',
      child: FutureBuilder<DocumentTransaction?>(
        future: ref
            .read(documentTransactionRepositoryProvider)
            .getByChallanId(challanId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final transaction = snapshot.data;
          if (transaction == null) {
            return const Center(child: Text('Transaction not found.'));
          }
          final bill = transaction.bill;
          return DesktopBreadcrumbOverride(
            segments: [
              'Transactions',
              'Document ${transaction.documentNumber}',
            ],
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        transaction.partyName,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Document ${transaction.documentNumber} - '
                        '${transaction.status.label}',
                      ),
                      const SizedBox(height: 20),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.local_shipping_outlined),
                          title: Text('Challan ${transaction.documentNumber}'),
                          subtitle: Text(
                            '${transaction.totalTaka} Taka - '
                            '${transaction.totalMetres} MTR',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(
                            '/challans/${transaction.challan.id}',
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.receipt_long_outlined),
                          title: Text(
                            bill == null
                                ? 'Create Bill ${transaction.documentNumber}'
                                : 'Bill ${transaction.documentNumber}',
                          ),
                          subtitle: Text(bill?.status.label ?? 'Bill Pending'),
                          trailing: const Icon(Icons.chevron_right),
                          enabled:
                              transaction.challan.status !=
                              ChallanStatus.cancelled,
                          onTap:
                              transaction.challan.status ==
                                  ChallanStatus.cancelled
                              ? null
                              : () => context.pushReplacement(
                                  bill == null
                                      ? '/challans/$challanId/bill'
                                      : bill.status == BillStatus.draft
                                      ? '/bills/${bill.id}/edit'
                                      : '/bills/${bill.id}',
                                ),
                        ),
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
