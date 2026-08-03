import 'package:dreamt_billing/features/licensing/domain/license_models.dart';
import 'package:dreamt_billing/features/startup/application/startup_route_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const resolver = StartupRouteResolver();

  StartupRouteSnapshot snapshot({
    bool initialized = true,
    LicenseStatus licenseStatus = LicenseStatus.active,
    bool authenticated = false,
    bool profileComplete = false,
  }) {
    return StartupRouteSnapshot(
      initialized: initialized,
      licenseStatus: licenseStatus,
      authenticated: authenticated,
      profileComplete: profileComplete,
    );
  }

  test('startup check selects splash before initialization', () {
    expect(
      resolver.resolve(snapshot(initialized: false)),
      StartupDestination.splash,
    );
  });

  test('unactivated licence routes to activation', () {
    expect(
      resolver.resolve(snapshot(licenseStatus: LicenseStatus.notActivated)),
      StartupDestination.activation,
    );
  });

  test('active licence routes to login before authentication', () {
    expect(resolver.resolve(snapshot()), StartupDestination.login);
  });

  test('revoked licence routes to restricted access', () {
    expect(
      resolver.resolve(snapshot(licenseStatus: LicenseStatus.revoked)),
      StartupDestination.licenseRestricted,
    );
  });

  test('suspended licence routes to restricted access', () {
    expect(
      resolver.resolve(snapshot(licenseStatus: LicenseStatus.suspended)),
      StartupDestination.licenseRestricted,
    );
  });

  test('invalid and device-mismatch licences route to restricted access', () {
    for (final status in [
      LicenseStatus.invalid,
      LicenseStatus.deviceMismatch,
    ]) {
      expect(
        resolver.resolve(snapshot(licenseStatus: status)),
        StartupDestination.licenseRestricted,
      );
    }
  });

  test('network-unavailable licence routes to restricted access', () {
    expect(
      resolver.resolve(
        snapshot(licenseStatus: LicenseStatus.networkUnavailable),
      ),
      StartupDestination.licenseRestricted,
    );
  });

  test('authenticated user with incomplete profile routes to setup', () {
    expect(
      resolver.resolve(snapshot(authenticated: true)),
      StartupDestination.profileSetup,
    );
  });

  test('all startup controls passing routes to dashboard', () {
    expect(
      resolver.resolve(snapshot(authenticated: true, profileComplete: true)),
      StartupDestination.dashboard,
    );
  });
}
