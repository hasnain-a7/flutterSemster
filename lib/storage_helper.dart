import 'dart:io';

class StorageHelper {
  static const basePath = '/storage/emulated/0/Download/SharApp';

  static Directory get signatureDir => Directory('$basePath/signatures');

  static Directory get pdfDir => Directory('$basePath/signed_pdfs');

  static Future<void> init() async {
    if (!signatureDir.existsSync()) {
      await signatureDir.create(recursive: true);
    }
    if (!pdfDir.existsSync()) {
      await pdfDir.create(recursive: true);
    }
  }

  static List<File> getSavedSignatures() {
    if (!signatureDir.existsSync()) return [];
    return signatureDir.listSync().whereType<File>().toList();
  }

  static List<File> getSavedPdfs() {
    if (!pdfDir.existsSync()) return [];
    return pdfDir.listSync().whereType<File>().toList();
  }
}
