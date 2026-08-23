import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/detail_field.dart';
import '../../challans/domain/challan.dart';
import '../domain/party.dart';

class PartyDetailsScreen extends ConsumerStatefulWidget {
  const PartyDetailsScreen({required this.partyId, super.key});

  final int partyId;

  @override
  ConsumerState<PartyDetailsScreen> createState() => _PartyDetailsScreenState();
}

class _PartyDetailsScreenState extends ConsumerState<PartyDetailsScreen> {
  late Future<Party?> _party;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _party = ref.read(partyRepositoryProvider).getById(widget.partyId);
  }

  Future<void> _edit(Party party) async {
    await context.push<Object?>('/parties/${party.id}/edit');
    if (mounted) setState(_reload);
  }

  Future<void> _createChallan(Party party) async {
    await context.push<Object?>('/parties/${party.id}/challans/new');
    if (mounted) setState(_reload);
  }

  Future<void> _toggleActive(Party party) async {
    if (party.isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate party?'),
          content: Text(
            '${party.details.partyName} will be retained locally and can be '
            'reactivated later.',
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
        .read(partyRepositoryProvider)
        .setActive(party.id, !party.isActive);
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) => DesktopShell(
    selectedIndex: 1,
    title: 'Party Details',
    child: FutureBuilder<Party?>(
      future: _party,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SpeedyLoadingState(message: 'Loading Party details…');
        }
        final party = snapshot.data;
        if (snapshot.hasError || party == null) {
          return SpeedyErrorState(
            title: 'Party details are unavailable',
            message: 'The Party could not be loaded from local storage.',
            onAction: () => setState(_reload),
          );
        }
        return _details(context, party);
      },
    ),
  );

  Widget _details(BuildContext context, Party party) {
    final details = party.details;
    return SingleChildScrollView(
      child: SpeedyResponsiveContainer(
        maxWidth: SpeedyLayout.formContentWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SpeedyPageHeader(
              title: details.partyName,
              subtitle: 'Party identity, addresses, tax, and contact details.',
              actions: [
                SpeedyButton.primary(
                  key: const Key('edit-party-action'),
                  label: 'Edit Party',
                  icon: Icons.edit_outlined,
                  onPressed: () => _edit(party),
                ),
                SpeedyButton.secondary(
                  key: const Key('create-challan-action'),
                  label: 'Create Challan',
                  icon: Icons.add,
                  onPressed: party.isActive
                      ? () => _createChallan(party)
                      : null,
                ),
              ],
            ),
            const SizedBox(height: SpeedySpacing.lg),
            SpeedySection(
              title: 'Identity',
              trailing: Wrap(
                spacing: SpeedySpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SpeedyStatusChip(
                    label: party.isActive ? 'Active' : 'Inactive',
                    kind: party.isActive
                        ? SpeedyStatusKind.success
                        : SpeedyStatusKind.neutral,
                  ),
                  SpeedyButton.quiet(
                    label: party.isActive ? 'Deactivate' : 'Activate',
                    onPressed: () => _toggleActive(party),
                  ),
                ],
              ),
              child: _DetailGrid(
                children: [
                  DetailField(label: 'Party name', value: details.partyName),
                  DetailField(label: 'Internal ID', value: '${party.id}'),
                ],
              ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            SpeedySection(
              title: 'Billing address',
              child: _DetailGrid(
                children: [
                  DetailField(
                    label: 'Address line 1',
                    value: details.billingAddressLine1,
                  ),
                  DetailField(
                    label: 'Address line 2',
                    value: details.billingAddressLine2,
                  ),
                  DetailField(label: 'City', value: details.billingCity),
                  DetailField(label: 'State', value: details.billingState),
                  DetailField(
                    label: 'State code',
                    value: details.billingStateCode,
                  ),
                  DetailField(label: 'PIN code', value: details.billingPinCode),
                ],
              ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            SpeedySection(
              title: 'Shipping address',
              subtitle: details.shippingSameAsBilling
                  ? 'Uses the billing address.'
                  : 'Separate default shipping destination.',
              child: details.shippingSameAsBilling
                  ? const Text('Same as billing address')
                  : _DetailGrid(
                      children: [
                        DetailField(
                          label: 'Address line 1',
                          value: details.shippingAddressLine1,
                        ),
                        DetailField(
                          label: 'Address line 2',
                          value: details.shippingAddressLine2,
                        ),
                        DetailField(label: 'City', value: details.shippingCity),
                        DetailField(
                          label: 'State',
                          value: details.shippingState,
                        ),
                        DetailField(
                          label: 'State code',
                          value: details.shippingStateCode,
                        ),
                        DetailField(
                          label: 'PIN code',
                          value: details.shippingPinCode,
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            SpeedySection(
              title: 'Tax and contact information',
              child: _DetailGrid(
                children: [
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
                    label: 'GST registered',
                    value: details.gstRegistered ? 'Yes' : 'No',
                  ),
                  DetailField(label: 'GSTIN', value: details.gstin),
                  DetailField(label: 'PAN', value: details.pan),
                  DetailField(label: 'Notes', value: details.notes),
                  DetailField(
                    label: 'Created',
                    value: _dateTime(party.createdAt),
                  ),
                  DetailField(
                    label: 'Updated',
                    value: _dateTime(party.updatedAt),
                  ),
                ],
              ),
            ),
            const SizedBox(height: SpeedySpacing.md),
            _partyChallans(context, party.id),
          ],
        ),
      ),
    );
  }

  Widget _partyChallans(BuildContext context, int partyId) {
    return SpeedySection(
      title: 'Saved Challans',
      child: FutureBuilder<List<Challan>>(
        future: ref.read(challanRepositoryProvider).listForParty(partyId),
        builder: (context, snapshot) {
          final challans = snapshot.data ?? const [];
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError) {
            return const Text('Saved Challans could not be loaded.');
          }
          if (challans.isEmpty) {
            return const Text('No Challans have been saved for this Party.');
          }
          return Column(
            children: [
              for (final challan in challans)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.description_outlined),
                  title: Text(
                    'Challan ${challan.documentNumber} · '
                    '${challan.status.label}',
                  ),
                  subtitle: Text(
                    '${DateFormat('dd MMM yyyy').format(challan.challanDate.toLocal())}'
                    ' · ${challan.totalTaka} Taka'
                    ' · ${challan.totalMetresFormatted} MTR',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/challans/${challan.id}'),
                ),
            ],
          );
        },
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
