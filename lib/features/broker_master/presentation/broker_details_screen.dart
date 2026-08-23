import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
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

  Future<void> _edit(Broker broker) async {
    await context.push<Object?>('/brokers/${broker.id}/edit');
    if (mounted) setState(_reload);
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
  Widget build(BuildContext context) => DesktopShell(
    selectedIndex: 2,
    title: 'Broker Details',
    child: FutureBuilder<Broker?>(
      future: _broker,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SpeedyLoadingState(message: 'Loading Broker details…');
        }
        final broker = snapshot.data;
        if (snapshot.hasError || broker == null) {
          return SpeedyErrorState(
            title: 'Broker details are unavailable',
            message: 'The Broker could not be loaded from local storage.',
            onAction: () => setState(_reload),
          );
        }
        return _details(context, broker);
      },
    ),
  );

  Widget _details(BuildContext context, Broker broker) {
    final details = broker.details;
    return SingleChildScrollView(
      child: SpeedyResponsiveContainer(
        maxWidth: SpeedyLayout.formContentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpeedyPageHeader(
              title: details.brokerName,
              subtitle: 'Broker identity, contact, and address details.',
              actions: [
                SpeedyButton.primary(
                  key: const Key('edit-broker-action'),
                  label: 'Edit Broker',
                  icon: Icons.edit_outlined,
                  onPressed: () => _edit(broker),
                ),
              ],
            ),
            const SizedBox(height: SpeedySpacing.lg),
            SpeedySection(
              title: 'Identity and contact',
              trailing: Wrap(
                spacing: SpeedySpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpeedyStatusChip(
                    label: broker.isActive ? 'Active' : 'Inactive',
                    kind: broker.isActive
                        ? SpeedyStatusKind.success
                        : SpeedyStatusKind.neutral,
                  ),
                  SpeedyButton.quiet(
                    label: broker.isActive ? 'Deactivate' : 'Activate',
                    onPressed: () => _toggleActive(broker),
                  ),
                ],
              ),
              child: _DetailGrid(
                children: [
                  DetailField(label: 'Broker name', value: details.brokerName),
                  DetailField(label: 'Internal ID', value: '${broker.id}'),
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
                ],
              ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            SpeedySection(
              title: 'Address',
              child: _DetailGrid(
                children: [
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
                ],
              ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            SpeedySection(
              title: 'Record information',
              child: _DetailGrid(
                children: [
                  DetailField(label: 'Notes', value: details.notes),
                  DetailField(
                    label: 'Created',
                    value: _dateTime(broker.createdAt),
                  ),
                  DetailField(
                    label: 'Updated',
                    value: _dateTime(broker.updatedAt),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _dateTime(DateTime value) =>
      DateFormat('dd MMM yyyy, HH:mm').format(value.toLocal());
}

class _DetailGrid extends StatelessWidget {
  const _DetailGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth >= 680
          ? (constraints.maxWidth - SpeedySpacing.md) / 2
          : constraints.maxWidth;
      return Wrap(
        spacing: SpeedySpacing.md,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}
