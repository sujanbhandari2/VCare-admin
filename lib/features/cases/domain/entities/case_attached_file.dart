/// Minimal shape shared by [CaseFile] and [CaseNoteFile] for view/download.
abstract interface class CaseAttachedFileLike {
  String get id;
  String get name;
  String? get storageUrl;
  String? get previewLink;
}