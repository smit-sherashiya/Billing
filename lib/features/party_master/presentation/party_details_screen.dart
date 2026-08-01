import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/providers.dart';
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
    if (mounted) {
      setState(_reload);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DesktopShell(
      selectedIndex: 0,
      title: 'Party Details',
      child: FutureBuilder<Party?>(
        future: _party,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final party = snapshot.data;
          if (snapshot.hasError || party == null) {
            return const Center(child: Text('Party details are unavailable.'));
          }
          return _details(context, party);
        },
      ),
    );
  }

  Widget _details(BuildContext context, Party party) {
    final details = party.details;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    details.partyName,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  Chip(label: Text(party.isActive ? 'Active' : 'Inactive')),
                  OutlinedButton.icon(
                    onPressed: () => context.go('/parties/${party.id}/edit'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _toggleActive(party),
                    icon: Icon(
                      party.isActive
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                    ),
                    label: Text(party.isActive ? 'Deactivate' : 'Activate'),
                  ),
                  FilledButton.icon(
                    key: const Key('create-challan-action'),
                    onPressed: party.isActive
                        ? () => context.go('/parties/${party.id}/challans/new')
                        : null,
                    icon: const Icon(Icons.add),
                    label: const Text('Create Challan'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _section(context, 'Identity and contact', [
                DetailField(label: 'Internal Party ID', value: '${party.id}'),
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
              ]),
              _section(context, 'Billing address', [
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
              ]),
              _section(context, 'Shipping address', [
                DetailField(
                  label: 'Same as billing',
                  value: details.shippingSameAsBilling ? 'Yes' : 'No',
                ),
                if (!details.shippingSameAsBilling) ...[
                  DetailField(
                    label: 'Address line 1',
                    value: details.shippingAddressLine1,
                  ),
                  DetailField(
                    label: 'Address line 2',
                    value: details.shippingAddressLine2,
                  ),
                  DetailField(label: 'City', value: details.shippingCity),
                  DetailField(label: 'State', value: details.shippingState),
                  DetailField(
                    label: 'State code',
                    value: details.shippingStateCode,
                  ),
                  DetailField(
                    label: 'PIN code',
                    value: details.shippingPinCode,
                  ),
                ],
              ]),
              _section(context, 'Tax and record information', [
                DetailField(
                  label: 'GST registered',
                  value: details.gstRegistered ? 'Yes' : 'No',
                ),
                DetailField(label: 'GSTIN', value: details.gstin),
                DetailField(label: 'PAN', value: details.pan),
                DetailField(label: 'Notes', value: details.notes),
                DetailField(
                  label: 'Created',
                  value: DateFormat(
                    'dd MMM yyyy, HH:mm',
                  ).format(party.createdAt.toLocal()),
                ),
                DetailField(
                  label: 'Updated',
                  value: DateFormat(
                    'dd MMM yyyy, HH:mm',
                  ).format(party.updatedAt.toLocal()),
                ),
              ]),
              _partyChallans(context, party.id),
            ],
          ),
        ),
      ),
    );
  }

  Widget _partyChallans(BuildContext context, int partyId) {
    return FutureBuilder<List<Challan>>(
      future: ref.read(challanRepositoryProvider).listForParty(partyId),
      builder: (context, snapshot) {
        final challans = snapshot.data ?? const [];
        return _section(context, 'Saved Challans', [
          if (snapshot.connectionState != ConnectionState.done)
            const LinearProgressIndicator()
          else if (snapshot.hasError)
            const Text('Saved Challans could not be loaded.')
          else if (challans.isEmpty)
            const Text('No Challans have been saved for this Party.')
          else
            for (final challan in challans)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: Text(
                  'Challan ${challan.documentNumber} - ${challan.status.label}',
                ),
                subtitle: Text(
                  '${DateFormat('dd MMM yyyy').format(challan.challanDate.toLocal())}'
                  '  |  ${challan.totalTaka} Taka'
                  '  |  ${challan.totalMetresFormatted} MTR',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go('/challans/${challan.id}'),
              ),
        ]);
      },
    );
  }

  Widget _section(BuildContext context, String title, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }
}
