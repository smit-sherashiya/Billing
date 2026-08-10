import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/bills/presentation/bill_details_screen.dart';
import '../../features/bills/presentation/bill_editor_screen.dart';
import '../../features/broker_master/presentation/broker_details_screen.dart';
import '../../features/broker_master/presentation/broker_editor_screen.dart';
import '../../features/broker_master/presentation/broker_list_screen.dart';
import '../../features/broker_master/application/broker_list_controller.dart';
import '../../features/business_profile/presentation/business_profile_settings_screen.dart';
import '../../features/challans/presentation/bill_pending_screen.dart';
import '../../features/challans/presentation/challan_details_screen.dart';
import '../../features/challans/presentation/challan_editor_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/history/presentation/revision_history_screen.dart';
import '../../features/party_master/presentation/party_details_screen.dart';
import '../../features/party_master/presentation/party_editor_screen.dart';
import '../../features/party_master/presentation/party_list_screen.dart';
import '../../features/party_master/application/party_list_controller.dart';
import '../../features/quality_master/presentation/quality_master_screen.dart';
import '../../features/quality_master/presentation/quality_details_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/transactions/presentation/transaction_details_screen.dart';
import '../../features/transactions/presentation/yearly_transactions_screen.dart';
import '../../features/transactions/domain/document_transaction.dart';
import '../../features/transactions/domain/document_transaction_repository.dart';
import '../../features/user_profile/presentation/user_profile_screen.dart';
import '../../shared/presentation/desktop_shell.dart';
import '../app_branding.dart';
import '../providers.dart';
import '../theme.dart';
import 'preview_fakes.dart';
import 'preview_gallery.dart';

class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key, this.initialLocation = '/preview'});

  final String initialLocation;

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  late final GoRouter _router = _buildPreviewRouter(widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: '${AppBranding.applicationName} UI Preview',
      debugShowCheckedModeBanner: true,
      theme: SpeedyBillTheme.light.copyWith(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.windows: _PreviewNoPageTransitionsBuilder(),
          },
        ),
      ),
      routerConfig: _router,
    );
  }
}

class _PreviewNoPageTransitionsBuilder extends PageTransitionsBuilder {
  const _PreviewNoPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

GoRouter _buildPreviewRouter(String initialLocation) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: '/preview', builder: (context, state) => const PreviewHome()),
    ShellRoute(
      pageBuilder: (context, state, child) => NoTransitionPage<void>(
        key: const ValueKey('preview-desktop-shell'),
        child: PreviewRouteFrame(
          child: DesktopShellHost(
            routeContext: DesktopRouteContext.fromLocation(
              _canonicalPreviewLocation(state.uri.path),
            ),
            child: child,
          ),
        ),
      ),
      routes: [
        GoRoute(
          path: '/shell',
          builder: (context, state) => const DesktopShell(
            selectedIndex: null,
            title: 'Application Shell Preview',
            child: Center(
              child: PreviewUnavailableScreen(
                title: 'Desktop shell canvas',
                reason:
                    'Use the preview destinations to place representative '
                    'production screens inside this protected shell.',
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/components',
          builder: (context, state) => const PreviewComponentGallery(),
        ),
        GoRoute(
          path: '/transactions',
          builder: (context, state) => const YearlyTransactionsScreen(),
        ),
        GoRoute(
          path: '/transactions-empty',
          builder: (context, state) => ProviderScope(
            overrides: [
              documentTransactionRepositoryProvider.overrideWithValue(
                const _EmptyPreviewTransactionRepository(),
              ),
            ],
            child: const YearlyTransactionsScreen(),
          ),
        ),
        GoRoute(
          path: '/transactions-no-results',
          builder: (context, state) => const YearlyTransactionsScreen(
            initialQuery: 'No matching Party 99999',
          ),
        ),
        GoRoute(
          path: '/transactions-export-idle',
          builder: (context, state) => const _PreviewSalesRegisterRoute(),
        ),
        GoRoute(
          path: '/transactions-export-generating',
          builder: (context, state) => const _PreviewSalesRegisterRoute(
            mode: PreviewSalesRegisterMode.slow,
          ),
        ),
        GoRoute(
          path: '/transactions-export-success',
          builder: (context, state) => const _PreviewSalesRegisterRoute(),
        ),
        GoRoute(
          path: '/transactions-export-blocked',
          builder: (context, state) => const _PreviewSalesRegisterRoute(
            mode: PreviewSalesRegisterMode.validationBlocked,
          ),
        ),
        GoRoute(
          path: '/transactions-export-error',
          builder: (context, state) => const _PreviewSalesRegisterRoute(
            mode: PreviewSalesRegisterMode.failed,
          ),
        ),
        GoRoute(
          path: '/transactions/:challanId',
          builder: (context, state) => TransactionDetailsScreen(
            challanId: int.parse(state.pathParameters['challanId']!),
          ),
        ),
        GoRoute(
          path: '/parties',
          builder: (context, state) => const PartyListScreen(),
        ),
        GoRoute(
          path: '/parties-empty',
          builder: (context, state) => ProviderScope(
            overrides: [
              partyListControllerProvider.overrideWith(
                (ref) => PartyListController(PreviewPartyRepository(const [])),
              ),
            ],
            child: const PartyListScreen(),
          ),
        ),
        GoRoute(
          path: '/parties-no-results',
          builder: (context, state) =>
              const PartyListScreen(initialQuery: 'No matching Party 99999'),
        ),
        GoRoute(
          path: '/parties/new',
          builder: (context, state) => const PartyEditorScreen(),
        ),
        GoRoute(
          path: '/parties/:partyId/edit',
          builder: (context, state) => PartyEditorScreen(
            partyId: int.parse(state.pathParameters['partyId']!),
          ),
        ),
        GoRoute(
          path: '/parties/:partyId/challans/new',
          builder: (context, state) => ChallanEditorScreen(
            partyId: int.parse(state.pathParameters['partyId']!),
          ),
        ),
        GoRoute(
          path: '/parties/:partyId',
          builder: (context, state) => PartyDetailsScreen(
            partyId: int.parse(state.pathParameters['partyId']!),
          ),
        ),
        GoRoute(
          path: '/brokers',
          builder: (context, state) => const BrokerListScreen(),
        ),
        GoRoute(
          path: '/brokers-empty',
          builder: (context, state) => ProviderScope(
            overrides: [
              brokerListControllerProvider.overrideWith(
                (ref) =>
                    BrokerListController(PreviewBrokerRepository(const [])),
              ),
            ],
            child: const BrokerListScreen(),
          ),
        ),
        GoRoute(
          path: '/brokers-no-results',
          builder: (context, state) =>
              const BrokerListScreen(initialQuery: 'No matching Broker 99999'),
        ),
        GoRoute(
          path: '/brokers/new',
          builder: (context, state) => const BrokerEditorScreen(),
        ),
        GoRoute(
          path: '/brokers/:brokerId/edit',
          builder: (context, state) => BrokerEditorScreen(
            brokerId: int.parse(state.pathParameters['brokerId']!),
          ),
        ),
        GoRoute(
          path: '/brokers/:brokerId',
          builder: (context, state) => BrokerDetailsScreen(
            brokerId: int.parse(state.pathParameters['brokerId']!),
          ),
        ),
        GoRoute(
          path: '/challans/:challanId/edit',
          builder: (context, state) => ChallanEditorScreen(
            challanId: int.parse(state.pathParameters['challanId']!),
          ),
        ),
        GoRoute(
          path: '/challans/:challanId/bill-pending',
          builder: (context, state) => BillPendingScreen(
            challanId: int.parse(state.pathParameters['challanId']!),
          ),
        ),
        GoRoute(
          path: '/challans/:challanId/bill',
          builder: (context, state) => BillEditorScreen(
            challanId: int.parse(state.pathParameters['challanId']!),
          ),
        ),
        GoRoute(
          path: '/challans/:challanId',
          builder: (context, state) => ChallanDetailsScreen(
            challanId: int.parse(state.pathParameters['challanId']!),
          ),
        ),
        GoRoute(
          path: '/bills/:billId/edit',
          builder: (context, state) => BillEditorScreen(
            billId: int.parse(state.pathParameters['billId']!),
          ),
        ),
        GoRoute(
          path: '/bills/:billId',
          builder: (context, state) => BillDetailsScreen(
            billId: int.parse(state.pathParameters['billId']!),
          ),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const HistoryScreen(),
        ),
        GoRoute(
          path: '/history-empty',
          builder: (context, state) => ProviderScope(
            overrides: [
              documentTransactionRepositoryProvider.overrideWithValue(
                const _EmptyPreviewTransactionRepository(),
              ),
            ],
            child: const HistoryScreen(),
          ),
        ),
        GoRoute(
          path: '/history-no-results',
          builder: (context, state) =>
              const HistoryScreen(initialQuery: 'No matching document 99999'),
        ),
        GoRoute(
          path: '/history/transactions/:challanId',
          builder: (context, state) => TransactionRevisionHistoryScreen(
            challanId: int.parse(state.pathParameters['challanId']!),
          ),
        ),
        GoRoute(
          path: '/history/challans/:challanId/revisions/:revisionNumber',
          builder: (context, state) => RevisionSnapshotScreen(
            documentType: RevisionDocumentType.challan,
            documentId: int.parse(state.pathParameters['challanId']!),
            revisionNumber: int.parse(state.pathParameters['revisionNumber']!),
          ),
        ),
        GoRoute(
          path: '/history/bills/:billId/revisions/:revisionNumber',
          builder: (context, state) => RevisionSnapshotScreen(
            documentType: RevisionDocumentType.bill,
            documentId: int.parse(state.pathParameters['billId']!),
            revisionNumber: int.parse(state.pathParameters['revisionNumber']!),
          ),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/settings/business-profile',
          builder: (context, state) => const BusinessProfileSettingsScreen(),
        ),
        GoRoute(
          path: '/settings/business-profile/edit',
          builder: (context, state) =>
              const BusinessProfileSettingsScreen(initiallyEditing: true),
        ),
        GoRoute(
          path: '/settings/qualities',
          builder: (context, state) => const QualityMasterScreen(),
        ),
        GoRoute(
          path: '/settings/qualities-empty',
          builder: (context, state) => ProviderScope(
            overrides: [
              qualityRepositoryProvider.overrideWithValue(
                PreviewQualityRepository(const []),
              ),
            ],
            child: const QualityMasterScreen(),
          ),
        ),
        GoRoute(
          path: '/settings/qualities-no-results',
          builder: (context, state) => const QualityMasterScreen(
            initialQuery: 'No matching Quality 99999',
          ),
        ),
        GoRoute(
          path: '/settings/qualities/new',
          builder: (context, state) => const _PreviewQualityEditorLauncher(),
        ),
        GoRoute(
          path: '/settings/qualities/:qualityId/edit',
          builder: (context, state) => _PreviewQualityEditorLauncher(
            qualityId: int.parse(state.pathParameters['qualityId']!),
          ),
        ),
        GoRoute(
          path: '/settings/qualities/:qualityId',
          builder: (context, state) => QualityDetailsScreen(
            qualityId: int.parse(state.pathParameters['qualityId']!),
          ),
        ),
        GoRoute(
          path: '/settings/restore',
          builder: (context, state) => const PreviewUnavailableScreen(
            title: 'Restore is intentionally unavailable',
            reason:
                'Preview Mode never performs backup or restore operations and '
                'never opens the production backup store.',
          ),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const UserProfileScreen(),
        ),
        GoRoute(
          path: '/profile/edit',
          builder: (context, state) =>
              const UserProfileScreen(initiallyEditing: true),
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(
      child: PreviewUnavailableScreen(
        title: 'Preview route unavailable',
        reason: state.error?.toString() ?? state.uri.toString(),
      ),
    ),
  ),
);

String _canonicalPreviewLocation(String location) {
  for (final module in ['transactions', 'parties', 'brokers', 'history']) {
    if (location == '/$module' || location.startsWith('/$module/')) {
      return location;
    }
    if (location.startsWith('/$module-')) return '/$module';
  }
  if (location.startsWith('/settings/qualities-')) {
    return '/settings/qualities';
  }
  return location;
}

class _EmptyPreviewTransactionRepository
    implements DocumentTransactionRepository {
  const _EmptyPreviewTransactionRepository();

  @override
  Future<List<DocumentTransaction>> listForFinancialYear(
    String financialYear, {
    DocumentTransactionStatus? status,
  }) async => const [];

  @override
  Future<List<String>> listFinancialYears() async => ['2026-27'];

  @override
  Future<DocumentTransaction?> getByChallanId(int challanId) async => null;

  @override
  Future<List<DocumentTransaction>> listHistory({
    String query = '',
    String? financialYear,
    DocumentTransactionStatus? status,
  }) async => const [];
}

class _PreviewSalesRegisterRoute extends StatelessWidget {
  const _PreviewSalesRegisterRoute({
    this.mode = PreviewSalesRegisterMode.success,
  });

  final PreviewSalesRegisterMode mode;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      overrides: [
        salesRegisterRepositoryProvider.overrideWithValue(
          PreviewSalesRegisterRepository(mode: mode),
        ),
        salesRegisterFileServiceProvider.overrideWithValue(
          PreviewSalesRegisterFileService(),
        ),
      ],
      child: const YearlyTransactionsScreen(),
    );
  }
}

class _PreviewQualityEditorLauncher extends ConsumerStatefulWidget {
  const _PreviewQualityEditorLauncher({this.qualityId});

  final int? qualityId;

  @override
  ConsumerState<_PreviewQualityEditorLauncher> createState() =>
      _PreviewQualityEditorLauncherState();
}

class _PreviewQualityEditorLauncherState
    extends ConsumerState<_PreviewQualityEditorLauncher> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  Future<void> _open() async {
    final qualityId = widget.qualityId;
    final quality = qualityId == null
        ? null
        : await ref.read(qualityRepositoryProvider).getById(qualityId);
    if (!mounted) return;
    await showQualityEditorDialog(context, quality: quality);
    if (!mounted) return;
    context.go(
      qualityId == null
          ? '/settings/qualities'
          : '/settings/qualities/$qualityId',
    );
  }

  @override
  Widget build(BuildContext context) => const DesktopShell(
    selectedIndex: null,
    title: 'Quality Editor',
    child: Center(child: Text('Opening Quality editor...')),
  );
}
