import 'business_profile.dart';

abstract interface class BusinessProfileRepository {
  Future<bool> hasCompleteProfile();

  Future<BusinessProfileVersion?> getActive();

  Future<BusinessProfileVersion?> getDraft();

  Future<void> saveDraft(BusinessProfileData data);

  Future<BusinessProfileVersion> completeInitialSetup(BusinessProfileData data);

  Future<BusinessProfileVersion> createNewVersion(BusinessProfileData data);

  Future<List<BusinessProfileVersion>> getVersionHistory();

  Future<BusinessProfileVersion> restoreVersion(int versionId);
}
