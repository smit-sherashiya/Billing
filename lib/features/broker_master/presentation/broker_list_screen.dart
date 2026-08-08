import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers.dart';
import '../../../core/models/active_status_filter.dart';
import '../../../shared/presentation/design_system/design_system.dart';
import '../../../shared/presentation/desktop_shell.dart';
import '../application/broker_list_controller.dart';
import '../domain/broker.dart';

class BrokerListScreen extends ConsumerStatefulWidget {
  const BrokerListScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<BrokerListScreen> createState() => _BrokerListScreenState();
}

class _BrokerListScreenState extends ConsumerState<BrokerListScreen> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    final initialQuery = widget.initialQuery ?? '';
    _searchController = TextEditingController(text: initialQuery);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = ref.read(brokerListControllerProvider);
      initialQuery.isEmpty
          ? controller.load()
          : controller.setQuery(initialQuery);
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = SpeedyLayout.pageGutterFor(constraints.maxWidth);
          return Padding(
            padding: EdgeInsets.all(gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpeedyPageHeader(
                  title: 'Broker Master',
                  subtitle:
                      'Maintain broker contact details for Challan selection.',
                  actions: [
                    SpeedyButton.primary(
                      key: const Key('add-broker-action'),
                      label: 'Add Broker',
                      icon: Icons.add,
                      onPressed: () => context.go('/brokers/new'),
                    ),
                  ],
                ),
                const SizedBox(height: SpeedySpacing.md),
                SurfacePanel(
                  padding: const EdgeInsets.all(SpeedySpacing.sm),
                  child: LayoutBuilder(
                    builder: (context, toolbarConstraints) => Wrap(
                      spacing: SpeedySpacing.xs,
                      runSpacing: SpeedySpacing.xs,
                      children: [
                        SizedBox(
                          key: const Key('broker-search'),
                          width: toolbarConstraints.maxWidth < 720
                              ? toolbarConstraints.maxWidth
                              : 340,
                          child: SpeedySearchField(
                            controller: _searchController,
                            hintText: 'Search Broker, contact, or mobile',
                            semanticLabel: 'Search brokers',
                            onChanged: _search,
                          ),
                        ),
                        SizedBox(
                          width: 176,
                          child: DropdownButtonFormField<ActiveStatusFilter>(
                            key: ValueKey(
                              'broker-status-${controller.status.name}',
                            ),
                            initialValue: controller.status,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                            ),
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
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: SpeedySpacing.md),
                Expanded(child: _content(controller)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _content(BrokerListController controller) {
    if (controller.loading) {
      return const SpeedyLoadingState(message: 'Loading brokers…');
    }
    if (controller.errorMessage case final message?) {
      return SpeedyErrorState(
        title: 'Brokers could not be loaded',
        message: message,
        onAction: controller.load,
      );
    }
    if (controller.brokers.isEmpty) {
      final filtered = controller.query.isNotEmpty;
      return SpeedyEmptyState(
        key: const Key('broker-empty-state'),
        icon: filtered ? Icons.search_off_outlined : Icons.handshake_outlined,
        title: filtered
            ? 'No matching brokers'
            : 'No ${_statusLabel(controller.status)} brokers',
        message: filtered
            ? 'Try a different broker name, contact, or mobile number.'
            : 'Add a Broker to begin maintaining the Broker Master.',
        actionLabel: filtered ? 'Clear search' : 'Add Broker',
        onAction: filtered
            ? () {
                _searchController.clear();
                ref.read(brokerListControllerProvider).setQuery('');
              }
            : () => context.go('/brokers/new'),
      );
    }
    return Column(
      children: [
        const _MasterListHeader(),
        Expanded(
          child: ListView.builder(
            key: const Key('broker-list'),
            itemCount: controller.brokers.length,
            itemBuilder: (context, index) {
              final broker = controller.brokers[index];
              final details = broker.details;
              return SpeedyMasterRecordRow(
                key: ValueKey('broker-row-${broker.id}'),
                moreMenuKey: ValueKey('broker-more-${broker.id}'),
                title: details.brokerName,
                metadata:
                    [
                          details.contactPersonName,
                          details.mobileNumber,
                          details.city,
                        ]
                        .whereType<String>()
                        .where((value) => value.isNotEmpty)
                        .toList(),
                isActive: broker.isActive,
                onView: () => context.go('/brokers/${broker.id}'),
                onEdit: () => context.go('/brokers/${broker.id}/edit'),
                onToggleActive: () => _changeActiveState(broker),
              );
            },
          ),
        ),
      ],
    );
  }

  String _statusLabel(ActiveStatusFilter status) => switch (status) {
    ActiveStatusFilter.active => 'active',
    ActiveStatusFilter.inactive => 'inactive',
    ActiveStatusFilter.all => 'saved',
  };
}

class _MasterListHeader extends StatelessWidget {
  const _MasterListHeader();

  @override
  Widget build(BuildContext context) => Container(
    height: 36,
    padding: const EdgeInsets.symmetric(horizontal: SpeedySpacing.md),
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: Row(
      children: [
        Expanded(
          child: Text('BROKER', style: Theme.of(context).textTheme.labelSmall),
        ),
        Text('STATUS / ACTIONS', style: Theme.of(context).textTheme.labelSmall),
      ],
    ),
  );
}
