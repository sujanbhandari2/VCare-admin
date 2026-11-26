/// Public context returned by `GET /api/v1/tagged-notes/context`.
class TaggedNoteContext {
  const TaggedNoteContext({
    required this.caseId,
    required this.entryNoteId,
    this.caseNumber = '',
    this.maskedEmail = '',
  });

  final String caseId;
  final String entryNoteId;
  final String caseNumber;
  final String maskedEmail;
}
