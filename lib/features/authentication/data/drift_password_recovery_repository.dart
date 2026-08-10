import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/authentication_models.dart';
import '../domain/password_recovery_models.dart';
import '../domain/username_binding.dart';
import 'password_recovery_grant_verifier.dart';

class DriftPasswordRecoveryRepository {
  DriftPasswordRecoveryRepository(this._database, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final DateTime Function() _clock;

  Future<AuthenticatedUser?> findActiveUser(String normalizedUsername) async {
    final normalized = PasswordRecoveryUsernameBinding.normalize(
      normalizedUsername,
    );
    final user =
        await (_database.select(_database.appUsers)..where(
              (row) =>
                  row.username.lower().equals(normalized) &
                  row.isActive.equals(true),
            ))
            .getSingleOrNull();
    return user == null
        ? null
        : AuthenticatedUser(id: user.id, username: user.username);
  }

  Future<void> replaceCurrentChallenge(
    PasswordRecoveryChallenge challenge,
  ) async {
    await _database.transaction(() async {
      final user =
          await (_database.select(_database.appUsers)..where(
                (row) =>
                    row.id.equals(challenge.userId) &
                    row.username.lower().equals(challenge.normalizedUsername) &
                    row.isActive.equals(true),
              ))
              .getSingleOrNull();
      if (user == null) {
        throw StateError('The recovery user is unavailable.');
      }
      await _database.customStatement(
        'DELETE FROM password_recovery_challenges',
      );
      await _database.customStatement(
        'INSERT INTO password_recovery_challenges '
        '(recovery_request_id, support_reference, user_id, username_binding, '
        'request_nonce, licence_identifier, licence_token_version, '
        'application_version, state, request_expires_at, created_at) '
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?)",
        [
          challenge.recoveryRequestId,
          challenge.supportReference,
          challenge.userId,
          challenge.usernameBinding,
          challenge.requestNonce,
          challenge.licenceIdentifier,
          challenge.licenceTokenVersion,
          challenge.applicationVersion,
          _seconds(challenge.requestExpiresAt),
          _seconds(challenge.createdAt),
        ],
      );
    });
  }

  Future<PasswordRecoveryChallenge?> getCurrentChallenge(
    String recoveryRequestId,
  ) async {
    final row = await _database
        .customSelect(
          'SELECT * FROM password_recovery_challenges '
          "WHERE recovery_request_id = ? AND state = 'pending' LIMIT 1",
          variables: [Variable<String>(recoveryRequestId)],
        )
        .getSingleOrNull();
    if (row == null) return null;
    final userId = row.read<int>('user_id');
    final user =
        await (_database.select(_database.appUsers)..where(
              (item) => item.id.equals(userId) & item.isActive.equals(true),
            ))
            .getSingleOrNull();
    if (user == null) return null;
    return PasswordRecoveryChallenge(
      recoveryRequestId: row.read<String>('recovery_request_id'),
      supportReference: row.read<String>('support_reference'),
      userId: userId,
      normalizedUsername: PasswordRecoveryUsernameBinding.normalize(
        user.username,
      ),
      usernameBinding: row.read<String>('username_binding'),
      requestNonce: row.read<String>('request_nonce'),
      licenceIdentifier: row.read<String>('licence_identifier'),
      licenceTokenVersion: row.read<int>('licence_token_version'),
      applicationVersion: row.read<String>('application_version'),
      requestExpiresAt: _date(row.read<int>('request_expires_at')),
      createdAt: _date(row.read<int>('created_at')),
    );
  }

  Future<void> discardCurrentChallenge(String recoveryRequestId) async {
    await _database.customUpdate(
      'DELETE FROM password_recovery_challenges '
      "WHERE recovery_request_id = ? AND state = 'pending'",
      variables: [Variable<String>(recoveryRequestId)],
    );
  }

  Future<void> applyVerifiedPasswordRecovery({
    required VerifiedRecoveryGrant grant,
    required String replacementPasswordHash,
  }) async {
    if (replacementPasswordHash.isEmpty) {
      throw ArgumentError('A replacement password hash is required.');
    }
    final now = _clock().toUtc();
    await _database.transaction(() async {
      final result = await _database
          .customSelect(
            'SELECT * FROM password_recovery_challenges '
            "WHERE recovery_request_id = ? AND state = 'pending' LIMIT 1",
            variables: [Variable<String>(grant.recoveryRequestId)],
          )
          .getSingleOrNull();
      if (result == null ||
          result.read<int>('user_id') != grant.localUserId ||
          result.read<String>('licence_identifier') !=
              grant.licenceIdentifier ||
          result.read<int>('licence_token_version') !=
              grant.licenceTokenVersion ||
          result.read<String>('username_binding') != grant.usernameBinding ||
          result.read<String>('request_nonce') != grant.requestNonce ||
          now.isAfter(
            _date(
              result.read<int>('request_expires_at'),
            ).add(const Duration(seconds: 5)),
          )) {
        throw StateError('The verified recovery challenge is no longer valid.');
      }

      final user =
          await (_database.select(_database.appUsers)..where(
                (row) =>
                    row.id.equals(grant.localUserId) &
                    row.username.lower().equals(grant.normalizedUsername) &
                    row.isActive.equals(true),
              ))
              .getSingleOrNull();
      if (user == null ||
          PasswordRecoveryUsernameBinding.compute(user.username) !=
              grant.usernameBinding) {
        throw StateError('The verified recovery user is no longer valid.');
      }

      final changed =
          await (_database.update(_database.appUsers)..where(
                (row) => row.id.equals(user.id) & row.isActive.equals(true),
              ))
              .write(
                AppUsersCompanion(
                  passwordHash: Value(replacementPasswordHash),
                  failedLoginAttempts: const Value(0),
                  lockedUntil: const Value(null),
                  updatedAt: Value(now),
                ),
              );
      if (changed != 1) {
        throw StateError('The local recovery update was not applied.');
      }
      final challengeChanged = await _database.customUpdate(
        'UPDATE password_recovery_challenges '
        "SET state = 'completed', completed_at = ? "
        "WHERE recovery_request_id = ? AND state = 'pending'",
        variables: [
          Variable<int>(_seconds(now)),
          Variable<String>(grant.recoveryRequestId),
        ],
      );
      if (challengeChanged != 1) {
        throw StateError('The local recovery challenge was not completed.');
      }
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: 'login_password_recovered',
              actorUserId: Value(user.id),
              redactedDetails: const Value(
                'credential reset through verified online recovery',
              ),
              occurredAt: now,
            ),
          );
    });
  }

  static int _seconds(DateTime value) =>
      value.toUtc().millisecondsSinceEpoch ~/ Duration.millisecondsPerSecond;

  static DateTime _date(int seconds) => DateTime.fromMillisecondsSinceEpoch(
    seconds * Duration.millisecondsPerSecond,
    isUtc: true,
  );
}
