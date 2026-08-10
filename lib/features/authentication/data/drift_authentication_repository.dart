import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/security/password_hasher.dart';
import '../domain/authentication_models.dart';
import '../domain/authentication_repository.dart';
import '../domain/password_policy.dart';

class DriftAuthenticationRepository implements AuthenticationRepository {
  DriftAuthenticationRepository(
    this._database,
    this._passwordHasher, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const maximumAttempts = 5;
  static const lockDuration = Duration(seconds: 30);

  final AppDatabase _database;
  final PasswordHasher _passwordHasher;
  final DateTime Function() _clock;

  @override
  Future<AuthenticationResult> authenticate({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final user =
        await (_database.select(_database.appUsers)..where(
              (row) =>
                  row.username.lower().equals(normalizedUsername) &
                  row.isActive.equals(true),
            ))
            .getSingleOrNull();
    if (user == null) {
      return const AuthenticationResult(
        status: AuthenticationStatus.invalidCredentials,
      );
    }

    final now = _clock().toUtc();
    final lockedUntil = user.lockedUntil;
    if (lockedUntil != null && lockedUntil.isAfter(now)) {
      return AuthenticationResult(
        status: AuthenticationStatus.temporarilyLocked,
        retryAfter: lockedUntil.difference(now),
      );
    }

    final passwordMatches = await _passwordHasher.verify(
      password,
      user.passwordHash,
    );
    if (!passwordMatches) {
      final attempts = user.failedLoginAttempts + 1;
      final shouldLock = attempts >= maximumAttempts;
      final nextLockedUntil = shouldLock ? now.add(lockDuration) : null;
      await (_database.update(
        _database.appUsers,
      )..where((row) => row.id.equals(user.id))).write(
        AppUsersCompanion(
          failedLoginAttempts: Value(shouldLock ? 0 : attempts),
          lockedUntil: Value(nextLockedUntil),
          updatedAt: Value(now),
        ),
      );
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: shouldLock ? 'login_locked' : 'login_failed',
              actorUserId: Value(user.id),
              occurredAt: now,
            ),
          );
      return AuthenticationResult(
        status: shouldLock
            ? AuthenticationStatus.temporarilyLocked
            : AuthenticationStatus.invalidCredentials,
        retryAfter: shouldLock ? lockDuration : null,
      );
    }

    await _database.transaction(() async {
      await (_database.update(
        _database.appUsers,
      )..where((row) => row.id.equals(user.id))).write(
        AppUsersCompanion(
          failedLoginAttempts: const Value(0),
          lockedUntil: const Value(null),
          updatedAt: Value(now),
        ),
      );
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: 'login_succeeded',
              actorUserId: Value(user.id),
              occurredAt: now,
            ),
          );
    });
    return AuthenticationResult(
      status: AuthenticationStatus.success,
      user: AuthenticatedUser(id: user.id, username: user.username),
    );
  }

  @override
  Future<bool> confirmPassword({
    required int userId,
    required String password,
  }) async {
    final user = await (_database.select(
      _database.appUsers,
    )..where((row) => row.id.equals(userId))).getSingleOrNull();
    if (user == null || !user.isActive) {
      return false;
    }
    return _passwordHasher.verify(password, user.passwordHash);
  }

  @override
  Future<bool> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!PasswordPolicy.meetsMinimumLength(newPassword)) {
      throw const FormatException(PasswordPolicy.minimumLengthMessage);
    }
    if (!await confirmPassword(userId: userId, password: currentPassword)) {
      return false;
    }
    final encoded = await _passwordHasher.hash(newPassword);
    final now = _clock().toUtc();
    await _database.transaction(() async {
      final changed =
          await (_database.update(
            _database.appUsers,
          )..where((row) => row.id.equals(userId))).write(
            AppUsersCompanion(
              passwordHash: Value(encoded),
              updatedAt: Value(now),
            ),
          );
      if (changed != 1) throw StateError('The local user was not found.');
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: 'login_password_changed',
              actorUserId: Value(userId),
              occurredAt: now,
            ),
          );
    });
    return true;
  }

  @override
  Future<bool> hasProvisionedUser() async {
    final countExpression = _database.appUsers.id.count();
    final query = _database.selectOnly(_database.appUsers)
      ..addColumns([countExpression])
      ..where(_database.appUsers.isActive.equals(true));
    final result = await query.getSingle();
    return (result.read(countExpression) ?? 0) > 0;
  }

  @override
  Future<AuthenticatedUser> provisionInitialUser({
    required String username,
    required String password,
  }) async {
    if (await hasProvisionedUser()) {
      throw StateError('The local user has already been provisioned.');
    }
    final normalizedUsername = username.trim().toLowerCase();
    if (!RegExp(r'^[a-z0-9._-]{3,64}$').hasMatch(normalizedUsername)) {
      throw const FormatException(
        'Use 3–64 letters, numbers, dots, underscores, or hyphens.',
      );
    }
    if (!PasswordPolicy.meetsMinimumLength(password)) {
      throw const FormatException(PasswordPolicy.minimumLengthMessage);
    }

    final passwordHash = await _passwordHasher.hash(password);
    final now = _clock().toUtc();
    late int userId;
    await _database.transaction(() async {
      userId = await _database
          .into(_database.appUsers)
          .insert(
            AppUsersCompanion.insert(
              username: normalizedUsername,
              passwordHash: passwordHash,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _database
          .into(_database.userProfileRevisions)
          .insert(
            UserProfileRevisionsCompanion.insert(
              userId: userId,
              revisionNumber: 1,
              displayName: normalizedUsername,
              createdAt: now,
            ),
          );
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: 'initial_user_provisioned',
              actorUserId: Value(userId),
              occurredAt: now,
            ),
          );
    });
    return AuthenticatedUser(id: userId, username: normalizedUsername);
  }
}
