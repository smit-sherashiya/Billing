import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/user_profile.dart';
import '../domain/user_profile_repository.dart';
import '../domain/user_profile_validation.dart';

class DriftUserProfileRepository implements UserProfileRepository {
  DriftUserProfileRepository(
    this._database, {
    UserProfileValidation validation = const UserProfileValidation(),
    DateTime Function()? clock,
  }) : _validation = validation,
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final UserProfileValidation _validation;
  final DateTime Function() _clock;

  @override
  Future<UserProfileRevision?> getCurrent(int userId) async {
    final row =
        await (_database.select(_database.userProfileRevisions)
              ..where(
                (item) =>
                    item.userId.equals(userId) & item.isCurrent.equals(true),
              )
              ..orderBy([(item) => OrderingTerm.desc(item.revisionNumber)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _map(row);
  }

  @override
  Future<List<UserProfileRevision>> getHistory(int userId) async {
    final rows =
        await (_database.select(_database.userProfileRevisions)
              ..where((item) => item.userId.equals(userId))
              ..orderBy([(item) => OrderingTerm.desc(item.revisionNumber)]))
            .get();
    return rows.map(_map).toList(growable: false);
  }

  @override
  Future<UserProfileRevision> update(int userId, UserProfileData raw) =>
      _save(userId, raw);

  Future<UserProfileRevision> _save(
    int userId,
    UserProfileData raw, {
    bool force = false,
  }) async {
    final data = raw.normalized();
    final errors = _validation.validate(data);
    if (errors.isNotEmpty) throw UserProfileValidationException(errors);
    return _database.transaction(() async {
      final user = await (_database.select(
        _database.appUsers,
      )..where((item) => item.id.equals(userId))).getSingleOrNull();
      if (user == null) throw StateError('The local user was not found.');
      final current = await getCurrent(userId);
      if (!force && current != null && current.data.sameAs(data)) {
        return current;
      }
      final revision = (current?.revisionNumber ?? 0) + 1;
      final now = _clock().toUtc();
      await (_database.update(_database.userProfileRevisions)
            ..where((item) => item.userId.equals(userId)))
          .write(const UserProfileRevisionsCompanion(isCurrent: Value(false)));
      final id = await _database
          .into(_database.userProfileRevisions)
          .insert(
            UserProfileRevisionsCompanion.insert(
              userId: userId,
              revisionNumber: revision,
              displayName: data.displayName,
              phoneNumber: Value(data.phoneNumber),
              email: Value(data.email),
              photoAssetId: Value(data.photoAssetId),
              createdAt: now,
            ),
          );
      await _database
          .into(_database.auditEvents)
          .insert(
            AuditEventsCompanion.insert(
              eventType: 'user_profile_revision_created',
              actorUserId: Value(userId),
              redactedDetails: Value('revision:$revision'),
              occurredAt: now,
            ),
          );
      return (await (_database.select(
        _database.userProfileRevisions,
      )..where((item) => item.id.equals(id))).getSingle()).let(_map);
    });
  }

  @override
  Future<UserProfileRevision> restore(int userId, int revisionId) async {
    final row =
        await (_database.select(_database.userProfileRevisions)
              ..where(
                (item) =>
                    item.id.equals(revisionId) & item.userId.equals(userId),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      throw StateError('The selected profile revision was not found.');
    }
    return _save(userId, _map(row).data, force: true);
  }

  UserProfileRevision _map(UserProfileRevisionRow row) => UserProfileRevision(
    id: row.id,
    userId: row.userId,
    revisionNumber: row.revisionNumber,
    data: UserProfileData(
      displayName: row.displayName,
      phoneNumber: row.phoneNumber,
      email: row.email,
      photoAssetId: row.photoAssetId,
    ),
    createdAt: row.createdAt,
    isCurrent: row.isCurrent,
  );
}

extension<T> on T {
  R let<R>(R Function(T value) transform) => transform(this);
}
