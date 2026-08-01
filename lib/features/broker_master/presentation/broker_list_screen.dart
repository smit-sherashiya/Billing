import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../../../shared/presentation/intentional_empty_state.dart';
import '../application/broker_list_controller.dart';
import '../domain/broker.dart';

class BrokerListScreen extends ConsumerStatefulWidget {
  const BrokerListScreen({super.key});

  @override
  ConsumerState<BrokerListScreen> createState() => _BrokerListScreenState();
}

class _BrokerListScreenState extends ConsumerState<BrokerListScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(brokerListControllerProvider).load();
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
      ref.read(brokerListControllerProvider).setQuery(value);
    });
  }

  Future<void> _changeActiveState(Broker broker) async {
    final next = !broker.isActive;
    if (!next) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate broker?'),
          content: Text(
            '${broker.details.brokerName} will remain stored locally and can '
            'be reactivated later.',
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
    await ref.read(brokerListControllerProvider).setActive(broker, next);
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(brokerListControllerProvider);
    return DesktopShell(
      selectedIndex: 2,
      title: 'Broker Master',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 16),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final narrow = constraints.maxWidth < 720;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: narrow ? constraints.maxWidth : 380,
                      child: TextField(
                        key: const Key('broker-search'),
                        controller: _searchController,
                        onChanged: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search broker, contact or mobile',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 170,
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
                                .read(brokerListControllerProvider)
                                .setStatus(value);
                          }
                        },
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => context.go('/brokers/new'),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Broker'),
                    ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _content(controller)),
        ],
      ),
    );
  }

  Widget _content(BrokerListController controller) {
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
              onPressed: controller.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      );
    }
    if (controller.brokers.isEmpty) {
      return IntentionalEmptyState(
        icon: Icons.handshake_outlined,
        title: controller.query.isEmpty
            ? 'No ${controller.status == ActiveStatusFilter.inactive ? 'inactive' : 'active'} brokers'
            : 'No matching brokers',
        message: controller.query.isEmpty
            ? 'Add the first broker to begin maintaining the local Broker Master.'
            : 'Try a different broker name, contact, or mobile number.',
      );
    }
    return ListView.builder(
      key: const Key('broker-list'),
      itemCount: controller.brokers.length,
      itemExtent: 78,
      itemBuilder: (context, index) {
        final broker = controller.brokers[index];
        final contact = [
          broker.details.contactPersonName,
          broker.details.mobileNumber,
          broker.details.city,
        ].whereType<String>().where((value) => value.isNotEmpty).join(' · ');
        return Material(
          color: Colors.white,
          child: InkWell(
            onTap: () => context.go('/brokers/${broker.id}'),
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
                          broker.details.brokerName,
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
                  Chip(label: Text(broker.isActive ? 'Active' : 'Inactive')),
                  IconButton(
                    tooltip: 'View broker details',
                    onPressed: () => context.go('/brokers/${broker.id}'),
                    icon: const Icon(Icons.visibility_outlined),
                  ),
                  IconButton(
                    tooltip: 'Edit broker',
                    onPressed: () => context.go('/brokers/${broker.id}/edit'),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: broker.isActive
                        ? 'Deactivate broker'
                        : 'Activate broker',
                    onPressed: () => _changeActiveState(broker),
                    icon: Icon(
                      broker.isActive
                          ? Icons.pause_circle_outline
                          : Icons.play_circle_outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
