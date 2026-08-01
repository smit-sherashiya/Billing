abstract interface class PdfFolderRepository {
  Future<String> getRootFolder();

  Future<void> setRootFolder(String path);

  Future<String> getDefaultRootFolder();
}
