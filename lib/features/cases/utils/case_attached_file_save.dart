import 'dart:io';

import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:vcare_admin/features/clients/data/mappers/client_mapper_utils.dart';
import 'package:vcare_admin/shared/utils/logger.dart';

const _publicDownloadsChannel = MethodChannel(
  'com.vitafy.vcare.admin/public_downloads',
);

/// A file written to the device by [saveCaseAttachedFileBytes].
class SavedCaseAttachedFile {
  const SavedCaseAttachedFile({
    required this.path,
    required this.mimeType,
    this.contentUri,
  });

  /// Absolute path (e.g. `/storage/emulated/0/Download/report.pdf`).
  final String path;
  final String mimeType;

  /// Android MediaStore `content://` URI when saved through MediaStore.
  final String? contentUri;

  String get fileName => p.basename(path);
}

String _safeFileName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return 'attachment';
  return trimmed.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
}

String _uniquePath(Directory dir, String fileName) {
  final base = p.basenameWithoutExtension(fileName);
  final ext = p.extension(fileName);
  var candidate = p.join(dir.path, fileName);
  var counter = 1;
  while (File(candidate).existsSync()) {
    candidate = p.join(dir.path, '$base ($counter)$ext');
    counter++;
  }
  return candidate;
}

Future<SavedCaseAttachedFile?> _saveToAndroidPublicDownloads(
  String fileName,
  Uint8List bytes,
  String mimeType,
) async {
  try {
    final result = await _publicDownloadsChannel.invokeMapMethod<String, Object?>(
      'save',
      {'name': fileName, 'bytes': bytes, 'mimeType': mimeType},
    );
    final path = result?['path'] as String?;
    if (path == null || path.isEmpty) return null;
    return SavedCaseAttachedFile(
      path: path,
      mimeType: mimeType,
      contentUri: result?['uri'] as String?,
    );
  } catch (error) {
    Logger.logRaw('Could not save $fileName to public Downloads: $error');
    return null;
  }
}

Future<Directory> _fallbackDirectory() async {
  if (Platform.isAndroid) {
    final appExternal = await getExternalStorageDirectory();
    if (appExternal != null) return appExternal;
  } else if (Platform.isIOS || Platform.isMacOS) {
    return getApplicationDocumentsDirectory();
  } else {
    final downloads = await getDownloadsDirectory();
    if (downloads != null) return downloads;
  }
  return getTemporaryDirectory();
}

/// Writes [bytes] to the device. On Android the file goes to the public
/// `Download` folder; elsewhere to the app's documents/downloads folder.
Future<SavedCaseAttachedFile> saveCaseAttachedFileBytes({
  required String fileName,
  required Uint8List bytes,
}) async {
  final safeName = _safeFileName(fileName);
  final mimeType = mimeTypeFromFileName(safeName);

  if (Platform.isAndroid) {
    final saved = await _saveToAndroidPublicDownloads(safeName, bytes, mimeType);
    if (saved != null) return saved;
  }

  final dir = await _fallbackDirectory();
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final outPath = _uniquePath(dir, safeName);
  await File(outPath).writeAsBytes(bytes, flush: true);
  return SavedCaseAttachedFile(path: outPath, mimeType: mimeType);
}

enum CaseAttachedFileOpenResult { opened, savedNoApp, failed }

Future<CaseAttachedFileOpenResult> openSavedCaseAttachedFile(
  SavedCaseAttachedFile file,
) async {
  final contentUri = file.contentUri;
  if (Platform.isAndroid && contentUri != null && contentUri.isNotEmpty) {
    try {
      final result = await _publicDownloadsChannel.invokeMethod<String>(
        'open',
        {'uri': contentUri, 'mimeType': file.mimeType},
      );
      return result == 'done'
          ? CaseAttachedFileOpenResult.opened
          : CaseAttachedFileOpenResult.savedNoApp;
    } catch (error) {
      Logger.logRaw('Could not open $contentUri: $error');
      return CaseAttachedFileOpenResult.savedNoApp;
    }
  }

  if (file.path.trim().isEmpty || !await File(file.path).exists()) {
    return CaseAttachedFileOpenResult.failed;
  }

  try {
    final result = await OpenFilex.open(file.path, type: file.mimeType);
    return switch (result.type) {
      ResultType.done => CaseAttachedFileOpenResult.opened,
      _ => CaseAttachedFileOpenResult.savedNoApp,
    };
  } catch (error) {
    Logger.logRaw('Could not open saved file ${file.path}: $error');
    return CaseAttachedFileOpenResult.savedNoApp;
  }
}
