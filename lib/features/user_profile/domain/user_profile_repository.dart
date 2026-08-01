import 'user_profile.dart';

abstract interface class UserProfileRepository {
  Future<UserProfileRevision?> getCurrent(int userId);

  Future<List<UserProfileRevision>> getHistory(int userId);

  Future<UserProfileRevision> update(int userId, UserProfileData data);

  Future<UserProfileRevision> restore(int userId, int revisionId);
}
