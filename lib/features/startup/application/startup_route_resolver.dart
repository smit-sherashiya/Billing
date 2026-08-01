import '../../licensing/domain/license_models.dart';

enum StartupDestination {
  splash,
  activation,
  login,
  profileSetup,
  dashboard,
  licenseRestricted,
  startupError,
}

class StartupRouteSnapshot {
  const StartupRouteSnapshot({
    required this.initialized,
    required this.licenseStatus,
    required this.authenticated,
    required this.profileComplete,
    this.hasStartupError = false,
  });

  final bool initialized;
  final LicenseStatus licenseStatus;
  final bool authenticated;
  final bool profileComplete;
  final bool hasStartupError;
}

class StartupRouteResolver {
  const StartupRouteResolver();

  StartupDestination resolve(StartupRouteSnapshot state) {
    if (!state.initialized) {
      return StartupDestination.splash;
    }
    if (state.hasStartupError) {
      return StartupDestination.startupError;
    }
    if (state.licenseStatus == LicenseStatus.notActivated) {
      return StartupDestination.activation;
    }
    if (state.licenseStatus != LicenseStatus.active) {
      return StartupDestination.licenseRestricted;
    }
    if (!state.authenticated) {
      return StartupDestination.login;
    }
    if (!state.profileComplete) {
      return StartupDestination.profileSetup;
    }
    return StartupDestination.dashboard;
  }

  String locationFor(StartupDestination destination) {
    return switch (destination) {
      StartupDestination.splash => '/startup',
      StartupDestination.activation => '/activate',
      StartupDestination.login => '/login',
      StartupDestination.profileSetup => '/setup',
      StartupDestination.dashboard => '/transactions',
      StartupDestination.licenseRestricted => '/license-restricted',
      StartupDestination.startupError => '/startup-error',
    };
  }
}
