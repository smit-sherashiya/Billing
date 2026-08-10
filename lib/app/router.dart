import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/authentication/presentation/login_screen.dart';
import '../features/backup/presentation/restore_data_screen.dart';
import '../features/bills/presentation/bill_details_screen.dart';
import '../features/bills/presentation/bill_editor_screen.dart';
import '../features/broker_master/presentation/broker_details_screen.dart';
import '../features/broker_master/presentation/broker_editor_screen.dart';
import '../features/broker_master/presentation/broker_list_screen.dart';
import '../features/business_profile/presentation/business_profile_settings_screen.dart';
import '../features/business_profile/presentation/business_profile_setup_screen.dart';
import '../features/challans/presentation/bill_pending_screen.dart';
import '../features/challans/presentation/challan_details_screen.dart';
import '../features/challans/presentation/challan_editor_screen.dart';
import '../features/history/presentation/history_screen.dart';
import '../features/history/presentation/revision_history_screen.dart';
import '../features/licensing/presentation/license_screens.dart';
import '../features/party_master/presentation/party_details_screen.dart';
import '../features/party_master/presentation/party_editor_screen.dart';
import '../features/party_master/presentation/party_list_screen.dart';
import '../features/quality_master/presentation/quality_master_screen.dart';
import '../features/quality_master/presentation/quality_details_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/startup/application/startup_route_resolver.dart';
import '../features/startup/presentation/startup_screens.dart';
import '../features/transactions/presentation/yearly_transactions_screen.dart';
import '../features/transactions/presentation/transaction_details_screen.dart';
import '../features/user_profile/presentation/user_profile_screen.dart';
import '../shared/presentation/desktop_shell.dart';
import 'providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final coordinator = ref.read(appCoordinatorProvider);
  const resolver = StartupRouteResolver();
  final router = GoRouter(
    initialLocation: '/startup',
    refreshListenable: coordinator,
    redirect: (context, state) {
      final destination = resolver.resolve(coordinator.routeSnapshot);
      final requiredLocation = resolver.locationFor(destination);
      final current = state.matchedLocation;
      if (destination == StartupDestination.dashboard &&
          _isAuthenticatedRoute(current)) {
        return null;
      }
      return current == requiredLocation ? null : requiredLocation;
    },
    routes: [
      GoRoute(
        path: '/startup',
        builder: (context, state) => const StartupScreen(),
      ),
      GoRoute(
        path: '/startup-error',
        builder: (context, state) => const StartupErrorScreen(),
      ),
      GoRoute(
        path: '/activate',
        builder: (context, state) => const LicenseActivationScreen(),
      ),
      GoRoute(
        path: '/license-restricted',
        builder: (context, state) => const LicenseRestrictedScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/setup',
        builder: (context, state) => const BusinessProfileSetupScreen(),
      ),
      ShellRoute(
        pageBuilder: (context, state, child) => NoTransitionPage<void>(
          key: const ValueKey('authenticated-desktop-shell'),
          child: DesktopShellHost(
            routeContext: DesktopRouteContext.fromLocation(
              state.uri.toString(),
            ),
            child: child,
          ),
        ),
        routes: [
          GoRoute(
            path: '/transactions',
            pageBuilder: (context, state) =>
                _desktopPage(state, const YearlyTransactionsScreen()),
          ),
          GoRoute(
            path: '/transactions/:challanId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              TransactionDetailsScreen(
                challanId: int.parse(state.pathParameters['challanId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/parties',
            pageBuilder: (context, state) =>
                _desktopPage(state, const PartyListScreen()),
          ),
          GoRoute(
            path: '/parties/new',
            pageBuilder: (context, state) =>
                _desktopPage(state, const PartyEditorScreen()),
          ),
          GoRoute(
            path: '/parties/:partyId/edit',
            pageBuilder: (context, state) => _desktopPage(
              state,
              PartyEditorScreen(
                partyId: int.parse(state.pathParameters['partyId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/parties/:partyId/challans/new',
            pageBuilder: (context, state) => _desktopPage(
              state,
              ChallanEditorScreen(
                partyId: int.parse(state.pathParameters['partyId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/parties/:partyId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              PartyDetailsScreen(
                partyId: int.parse(state.pathParameters['partyId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/brokers',
            pageBuilder: (context, state) =>
                _desktopPage(state, const BrokerListScreen()),
          ),
          GoRoute(
            path: '/brokers/new',
            pageBuilder: (context, state) =>
                _desktopPage(state, const BrokerEditorScreen()),
          ),
          GoRoute(
            path: '/brokers/:brokerId/edit',
            pageBuilder: (context, state) => _desktopPage(
              state,
              BrokerEditorScreen(
                brokerId: int.parse(state.pathParameters['brokerId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/brokers/:brokerId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              BrokerDetailsScreen(
                brokerId: int.parse(state.pathParameters['brokerId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/history',
            pageBuilder: (context, state) =>
                _desktopPage(state, const HistoryScreen()),
          ),
          GoRoute(
            path: '/history/transactions/:challanId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              TransactionRevisionHistoryScreen(
                challanId: int.parse(state.pathParameters['challanId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/history/challans/:challanId/revisions/:revisionNumber',
            pageBuilder: (context, state) => _desktopPage(
              state,
              RevisionSnapshotScreen(
                documentType: RevisionDocumentType.challan,
                documentId: int.parse(state.pathParameters['challanId']!),
                revisionNumber: int.parse(
                  state.pathParameters['revisionNumber']!,
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/history/bills/:billId/revisions/:revisionNumber',
            pageBuilder: (context, state) => _desktopPage(
              state,
              RevisionSnapshotScreen(
                documentType: RevisionDocumentType.bill,
                documentId: int.parse(state.pathParameters['billId']!),
                revisionNumber: int.parse(
                  state.pathParameters['revisionNumber']!,
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/challans/:challanId/edit',
            pageBuilder: (context, state) => _desktopPage(
              state,
              ChallanEditorScreen(
                challanId: int.parse(state.pathParameters['challanId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/challans/:challanId/bill-pending',
            pageBuilder: (context, state) => _desktopPage(
              state,
              BillPendingScreen(
                challanId: int.parse(state.pathParameters['challanId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/challans/:challanId/bill',
            pageBuilder: (context, state) => _desktopPage(
              state,
              BillEditorScreen(
                challanId: int.parse(state.pathParameters['challanId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/challans/:challanId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              ChallanDetailsScreen(
                challanId: int.parse(state.pathParameters['challanId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/bills/:billId/edit',
            pageBuilder: (context, state) => _desktopPage(
              state,
              BillEditorScreen(
                billId: int.parse(state.pathParameters['billId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/bills/:billId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              BillDetailsScreen(
                billId: int.parse(state.pathParameters['billId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) =>
                _desktopPage(state, const SettingsScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                _desktopPage(state, const UserProfileScreen()),
          ),
          GoRoute(
            path: '/settings/business-profile',
            pageBuilder: (context, state) =>
                _desktopPage(state, const BusinessProfileSettingsScreen()),
          ),
          GoRoute(
            path: '/settings/qualities',
            pageBuilder: (context, state) =>
                _desktopPage(state, const QualityMasterScreen()),
          ),
          GoRoute(
            path: '/settings/qualities/:qualityId',
            pageBuilder: (context, state) => _desktopPage(
              state,
              QualityDetailsScreen(
                qualityId: int.parse(state.pathParameters['qualityId']!),
              ),
            ),
          ),
          GoRoute(
            path: '/settings/restore',
            pageBuilder: (context, state) =>
                _desktopPage(state, const RestoreDataScreen()),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

NoTransitionPage<void> _desktopPage(GoRouterState state, Widget child) =>
    NoTransitionPage<void>(key: state.pageKey, child: child);

bool _isAuthenticatedRoute(String location) {
  return location == '/transactions' ||
      location.startsWith('/transactions/') ||
      location == '/history' ||
      location.startsWith('/history/') ||
      location.startsWith('/settings') ||
      location == '/profile' ||
      location == '/parties' ||
      location.startsWith('/parties/') ||
      location == '/brokers' ||
      location.startsWith('/brokers/') ||
      location.startsWith('/challans/') ||
      location.startsWith('/bills/');
}
