import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

class PreparedUploadFile {
  const PreparedUploadFile({
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.chunks,
  });

  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final List<String> chunks;
}

/// Cross-platform media compression and chunked Base64 helper matching Android
/// `MediaFileHelper.kt` so iOS and Android share identical Firestore documents.
abstract final class MediaFileHelper {
  /// Keep each Base64 chunk well under Firestore's 1 MiB document size limit.
  static const int chunkCharSize = 500000;
  static const int maxFileBytes = 2000000; // ~2 MB cap
  static const int maxChunks = 8;

  static Future<PreparedUploadFile> prepareImageBytes({
    required Uint8List rawBytes,
    required String originalName,
  }) async {
    return compute(
      _compressImageIsolate,
      _ImagePayload(rawBytes: rawBytes, originalName: originalName),
    );
  }

  static PreparedUploadFile preparePdfBytes({
    required Uint8List bytes,
    required String originalName,
  }) {
    final trimmedName = originalName.trim().isEmpty ? 'homework.pdf' : originalName.trim();
    if (!trimmedName.toLowerCase().endsWith('.pdf')) {
      throw ArgumentError('Please select a valid PDF file (.pdf).');
    }
    if (bytes.isEmpty) {
      throw ArgumentError('Selected PDF file is empty.');
    }
    if (bytes.length > maxFileBytes) {
      throw ArgumentError(
        'PDF exceeds 2 MB limit for direct upload. Please compress it or paste a Drive link below.',
      );
    }
    final chunks = encodeToChunks(bytes);
    if (chunks.length > maxChunks) {
      throw ArgumentError('PDF exceeds maximum chunk capacity.');
    }
    final safeName = trimmedName.length > 140
        ? trimmedName.substring(0, 140)
        : trimmedName;
    return PreparedUploadFile(
      fileName: safeName,
      mimeType: 'application/pdf',
      sizeBytes: bytes.length,
      chunks: chunks,
    );
  }

  static List<String> encodeToChunks(Uint8List bytes) {
    final encoded = base64Encode(bytes);
    final chunks = <String>[];
    for (var i = 0; i < encoded.length; i += chunkCharSize) {
      final end = (i + chunkCharSize).clamp(0, encoded.length);
      chunks.add(encoded.substring(i, end));
    }
    return chunks;
  }

  static Uint8List decodeChunksToBytes(List<String> chunks) {
    final combined = chunks.join();
    return base64Decode(combined);
  }

  /// Writes bytes to a temp directory and opens via QuickLook (iOS) or system viewer (Android).
  static Future<void> openBytesWithSystemViewer({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final hwDir = Directory('${tempDir.path}/homework');
    if (!await hwDir.exists()) {
      await hwDir.create(recursive: true);
    }
    final safeName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9._\-]'), '_');
    final file = File('${hwDir.path}/$safeName');
    await file.writeAsBytes(bytes, flush: true);
    final result = await OpenFilex.open(file.path, type: mimeType);
    if (result.type != ResultType.done) {
      throw StateError(result.message.isNotEmpty
          ? result.message
          : 'No viewer app available for this file.');
    }
  }
}

class _ImagePayload {
  const _ImagePayload({required this.rawBytes, required this.originalName});
  final Uint8List rawBytes;
  final String originalName;
}

PreparedUploadFile _compressImageIsolate(_ImagePayload payload) {
  final decoded = img.decodeImage(payload.rawBytes);
  if (decoded == null) {
    throw ArgumentError('Could not decode selected image.');
  }

  final maxEdge = decoded.width > decoded.height ? decoded.width : decoded.height;
  final resized = maxEdge > 1280
      ? img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? 1280 : null,
          height: decoded.height > decoded.width ? 1280 : null,
        )
      : decoded;

  var quality = 78;
  Uint8List jpegBytes;
  do {
    jpegBytes = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    quality -= 12;
  } while (jpegBytes.length > MediaFileHelper.maxFileBytes && quality >= 30);

  if (jpegBytes.length > MediaFileHelper.maxFileBytes) {
    throw ArgumentError(
      'Image is too large even after compression. Please choose a smaller photo.',
    );
  }

  final rawName =
      payload.originalName.trim().isEmpty ? 'worksheet.jpg' : payload.originalName.trim();
  final lower = rawName.toLowerCase();
  final jpgName = (lower.endsWith('.jpg') || lower.endsWith('.jpeg'))
      ? rawName
      : '${rawName.contains('.') ? rawName.substring(0, rawName.lastIndexOf('.')) : rawName}.jpg';
  final safeName = jpgName.length > 140 ? jpgName.substring(0, 140) : jpgName;

  return PreparedUploadFile(
    fileName: safeName,
    mimeType: 'image/jpeg',
    sizeBytes: jpegBytes.length,
    chunks: MediaFileHelper.encodeToChunks(jpegBytes),
  );
}
