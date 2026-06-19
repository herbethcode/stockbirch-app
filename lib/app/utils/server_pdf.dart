import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';

import '../data/providers/api_provider.dart';
import '../global_widgets/snackbars.dart';

/// Fetch a server-generated PDF (receipt, PO, return…) and open a preview that
/// can be printed, shared or saved/downloaded. Mirrors the web admin's
/// `openServerPdf`. [path] is an API path like `/sales/{id}/receipt/`.
Future<void> openServerPdf(String path, {String filename = 'document.pdf'}) async {
  try {
    final bytes = await Get.find<ApiProvider>().getBytes(path);
    await Get.to(() => _PdfPreviewScreen(bytes: bytes, filename: filename));
  } on ApiException catch (e) {
    Snack.error(e.message);
  } catch (_) {
    Snack.error('Could not open the document.'.tr);
  }
}

/// Full-screen PDF preview with the printing package's built-in print and
/// share/download actions.
class _PdfPreviewScreen extends StatelessWidget {
  const _PdfPreviewScreen({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(filename)),
      body: PdfPreview(
        build: (_) => bytes,
        pdfFileName: filename,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        allowPrinting: true,
        allowSharing: true,
      ),
    );
  }
}
