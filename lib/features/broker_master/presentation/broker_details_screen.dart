import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/detail_field.dart';
import '../domain/broker.dart';

class BrokerDetailsScreen extends ConsumerStatefulWidget {
  const BrokerDetailsScreen({required this.brokerId, super.key});

  final int brokerId;

  @override
  ConsumerState<BrokerDetailsScreen> createState() =>
      _BrokerDetailsScreenState();
}

class _BrokerDetailsScreenState extends ConsumerState<BrokerDetailsScreen> {
  late Future<Broker?> _broker;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _broker = ref.read(brokerRepositoryProvider).getById(widget.brokerId);
  }

  Future<void> _toggleActive(Broker broker) async {
    if (broker.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate broker?'),
          content: Text(
            '${broker.details.brokerName} will remain stored locally.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await ref
        .read(brokerRepositoryProvider)
        .setActive(broker.id, !broker.isActive);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 2,
      title: 'Broker Details',
      child: FutureBuilder<Broker?>(
        future: _broker,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final broker = snapshot.data;
          if (snapshot.hasError || broker == null) {
            return const Center(child: Text('Broker details are unavailable.'));
          }
          final details = broker.details;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          details.brokerName,
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                        Chip(
                          label: Text(broker.isActive ? 'Active' : 'Inactive'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.go('/brokers/${broker.id}/edit'),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _toggleActive(broker),
                          icon: Icon(
                            broker.isActive
                                ? Icons.pause_circle_outline
                                : Icons.play_circle_outline,
                          ),
                          label: Text(
                            broker.isActive ? 'Deactivate' : 'Activate',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    DetailField(
                      label: 'Internal Broker ID',
                      value: '${broker.id}',
                    ),
                    DetailField(
                      label: 'Contact person',
                      value: details.contactPersonName,
                    ),
                    DetailField(label: 'Mobile', value: details.mobileNumber),
                    DetailField(
                      label: 'Alternate mobile',
                      value: details.alternateMobileNumber,
                    ),
                    DetailField(label: 'Email', value: details.email),
                    DetailField(
                      label: 'Address line 1',
                      value: details.addressLine1,
                    ),
                    DetailField(
                      label: 'Address line 2',
                      value: details.addressLine2,
                    ),
                    DetailField(label: 'City', value: details.city),
                    DetailField(label: 'State', value: details.state),
                    DetailField(label: 'PIN code', value: details.pinCode),
                    DetailField(label: 'Notes', value: details.notes),
                    DetailField(
                      label: 'Created',
                      value: DateFormat(
                        'dd MMM yyyy, HH:mm',
                      ).format(broker.createdAt.toLocal()),
                    ),
                    DetailField(
                      label: 'Updated',
                      value: DateFormat(
                        'dd MMM yyyy, HH:mm',
                      ).format(broker.updatedAt.toLocal()),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
