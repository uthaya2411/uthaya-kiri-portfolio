import 'dart:js_interop';
import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

/// Downloads the bundled PDF resume directly in the browser via Blob anchor.
Future<bool> downloadResumePdfAsset({
  String assetPath = 'assets/documents/Uthaya_Kiri_Resume.pdf',
  String downloadFileName = 'Uthaya_Kiri_Resume.pdf',
}) async {
  final data = await rootBundle.load(assetPath);
  final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'application/pdf'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement;
  anchor
    ..href = url
    ..download = downloadFileName
    ..click();
  Future.delayed(
    const Duration(seconds: 1),
    () => web.URL.revokeObjectURL(url),
  );
  return true;
}
