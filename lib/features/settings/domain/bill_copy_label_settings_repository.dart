abstract interface class BillCopyLabelSettingsRepository {
  Future<bool> areCopyLabelsEnabled();

  Future<void> setCopyLabelsEnabled(bool enabled);
}
