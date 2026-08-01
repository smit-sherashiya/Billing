import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/intentional_empty_state.dart';
import '../application/party_list_controller.dart';
import '../domain/party.dart';

class PartyListScreen extends ConsumerStatefulWidget {
  const PartyListScreen({super.key});

  @override
  ConsumerState<PartyListScreen> createState() => _PartyListScreenState();
}

class _PartyListScreenState extends ConsumerState<PartyListScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(partyListControllerProvider).load();
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      ref.read(partyListControllerProvider).setQuery(value);
    });
  }

  Future<void> _changeActiveState(Party party) async {
    final next = !party.isActive;
    if (!next) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate party?'),
          content: Text(
            '${party.details.partyName} will remain in local history but will '
            'not appear in the active-party list.',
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
    await ref.read(partyListControllerProvider).setActive(party, next);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(partyListControllerProvider);
    return DesktopShell(
      selectedIndex: 0,
      title: 'Party Master',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 760;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: narrow ? constraints.maxWidth : 380,
                      child: TextField(
                        key: const Key('party-search'),
                        controller: _searchController,
                        onChanged: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText:
                              'Search name, contact, mobile, GSTIN or PAN',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: narrow ? 190 : 170,
                      child: DropdownButtonFormField<ActiveStatusFilter>(
                        initialValue: controller.status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const [
                          DropdownMenuItem(
                            value: ActiveStatusFilter.active,
                            child: Text('Active'),
                          ),
                          DropdownMenuItem(
                            value: ActiveStatusFilter.inactive,
                            child: Text('Inactive'),
                          ),
                          DropdownMenuItem(
                            value: ActiveStatusFilter.all,
                            child: Text('All'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            ref
                                .read(partyListControllerProvider)
                                .setStatus(value);
                          }
                        },
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => context.go('/parties/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Party'),
                    ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _content(context, controller)),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, PartyListController controller) {
    if (controller.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(controller.errorMessage!),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => ref.read(partyListControllerProvider).load(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }
    final parties = controller.parties;
    if (parties.isEmpty) {
      return IntentionalEmptyState(
        icon: Icons.groups_outlined,
        title: controller.query.isEmpty
            ? 'No ${controller.status == ActiveStatusFilter.inactive ? 'inactive' : 'active'} parties'
            : 'No matching parties',
        message: controller.query.isEmpty
            ? 'Add the first party to begin maintaining the local Party Master.'
            : 'Try a different name, contact, mobile number, GSTIN, or PAN.',
      );
    }
    return ListView.builder(
      key: const Key('party-list'),
      itemCount: parties.length,
      itemExtent: 78,
      itemBuilder: (context, index) {
        final party = parties[index];
        return _PartyListTile(
          party: party,
          onDetails: () => context.go('/parties/${party.id}'),
          onEdit: () => context.go('/parties/${party.id}/edit'),
          onToggleActive: () => _changeActiveState(party),
        );
      },
    );
  }
}

class _PartyListTile extends StatelessWidget {
  const _PartyListTile({
    required this.party,
    required this.onDetails,
    required this.onEdit,
    required this.onToggleActive,
  });

  final Party party;
  final VoidCallback onDetails;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final contact = [
      party.details.contactPersonName,
      party.details.mobileNumber,
      party.details.billingCity,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onDetails,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      party.details.partyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contact.isEmpty ? 'No contact details' : contact,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Chip(label: Text(party.isActive ? 'Active' : 'Inactive')),
              IconButton(
                tooltip: 'View party details',
                onPressed: onDetails,
                icon: const Icon(Icons.visibility_outlined),
              ),
              IconButton(
                tooltip: 'Edit party',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: party.isActive ? 'Deactivate party' : 'Activate party',
                onPressed: onToggleActive,
                icon: Icon(
                  party.isActive
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
