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
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const YearlyTransactionsScreen(),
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
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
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
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const UserProfileScreen(),
      ),
      GoRoute(
        path: '/settings/business-profile',
        builder: (context, state) => const BusinessProfileSettingsScreen(),
      ),
      GoRoute(
        path: '/settings/qualities',
        builder: (context, state) => const QualityMasterScreen(),
      ),
      GoRoute(
        path: '/settings/qualities/:qualityId',
        builder: (context, state) => QualityDetailsScreen(
          qualityId: int.parse(state.pathParameters['qualityId']!),
        ),
      ),
      GoRoute(
        path: '/settings/restore',
        builder: (context, state) => const RestoreDataScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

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
