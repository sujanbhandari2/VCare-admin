import 'package:vcare_admin/core/config/api_endpoints.dart';
import 'package:vcare_admin/core/deep_linking/tagged_note_context.dart';
import 'package:vcare_admin/core/services/network/api_client.dart';
import 'package:vcare_admin/core/services/network/http_response_validator.dart';
import 'package:vcare_admin/core/services/network/typedefs/response_or_exception.dart';

/// Fetches tagged-note email-link context (unauthenticated).
class TaggedNoteContextRepository {
  const TaggedNoteContextRepository(this.apiClient);

  final ApiClient apiClient;

  Future<EitherResponseOrException<TaggedNoteContext>> fetchContext({
    required String token,
  }) {
    return safeNetworkCall(() async {
      final response = await apiClient.get(
        ApiEndpoints.taggedNotesContext,
        queryParameters: {'token': token},
        isAuthenticated: false,
        forceRefresh: true,
      );

      return ResponseValidator.parse(
        response,
        (data) {
          final map = Map<String, dynamic>.from(data as Map);
          return TaggedNoteContext(
            caseId: map['caseId']?.toString().trim() ?? '',
            entryNoteId: map['entryNoteId']?.toString().trim() ?? '',
            caseNumber: map['caseNumber']?.toString().trim() ?? '',
            maskedEmail: map['maskedEmail']?.toString().trim() ?? '',
          );
        },
        dataValidator: (data) =>
            data is Map &&
            (data['caseId']?.toString().trim().isNotEmpty ?? false) &&
            (data['entryNoteId']?.toString().trim().isNotEmpty ?? false),
      );
    });
  }
}
