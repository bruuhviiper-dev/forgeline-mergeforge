import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset;
import 'package:path_provider/path_provider.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfService {
  Future<String> merge(List<String> inputPaths, String outputName) async {
    final docs = <PdfDocument>[];
    try {
      for (final path in inputPaths) {
        final bytes = await File(path).readAsBytes();
        docs.add(PdfDocument(inputBytes: bytes));
      }
      final out = _buildDoc(_allPageIndices(docs));
      return _save(out, outputName);
    } finally {
      for (final d in docs) {
        d.dispose();
      }
    }
  }

  Future<String> extractPages(
      String inputPath, List<int> pageIndices, String outputName) async {
    final bytes = await File(inputPath).readAsBytes();
    final src = PdfDocument(inputBytes: bytes);
    try {
      final out = PdfDocument();
      for (final i in pageIndices) {
        _copyPage(src, i, out);
      }
      return _save(out, outputName);
    } finally {
      src.dispose();
    }
  }

  Future<String> reorderPages(
      String inputPath, List<int> newOrder, String outputName) async {
    return extractPages(inputPath, newOrder, outputName);
  }

  Future<String> removePages(
      String inputPath, Set<int> pagesToRemove, String outputName) async {
    final bytes = await File(inputPath).readAsBytes();
    final src = PdfDocument(inputBytes: bytes);
    try {
      final kept = List.generate(src.pages.count, (i) => i)
          .where((i) => !pagesToRemove.contains(i))
          .toList();
      final out = PdfDocument();
      for (final i in kept) {
        _copyPage(src, i, out);
      }
      return _save(out, outputName);
    } finally {
      src.dispose();
    }
  }

  Future<int> getPageCount(String path) async {
    final bytes = await File(path).readAsBytes();
    final doc = PdfDocument(inputBytes: bytes);
    final count = doc.pages.count;
    doc.dispose();
    return count;
  }

  static void _copyPage(PdfDocument src, int pageIndex, PdfDocument dst) {
    final srcPage = src.pages[pageIndex];
    dst.pageSettings.size = srcPage.size;
    dst.pageSettings.margins = PdfMargins()..all = 0;
    final dstPage = dst.pages.add();
    final template = srcPage.createTemplate();
    dstPage.graphics.drawPdfTemplate(template, Offset.zero, srcPage.size);
  }

  static List<({PdfDocument doc, int index})> _allPageIndices(
      List<PdfDocument> docs) {
    return [
      for (final doc in docs)
        for (int i = 0; i < doc.pages.count; i++) (doc: doc, index: i),
    ];
  }

  static PdfDocument _buildDoc(List<({PdfDocument doc, int index})> pages) {
    final out = PdfDocument();
    for (final p in pages) {
      _copyPage(p.doc, p.index, out);
    }
    return out;
  }

  Future<String> _save(PdfDocument doc, String name) async {
    final bytes = Uint8List.fromList(await doc.save());
    doc.dispose();
    final dir = await getApplicationDocumentsDirectory();
    final outputDir = Directory('${dir.path}/mergeforge_output');
    await outputDir.create(recursive: true);
    final safeName = name.endsWith('.pdf') ? name : '$name.pdf';
    final filePath = '${outputDir.path}/$safeName';
    await File(filePath).writeAsBytes(bytes);
    return filePath;
  }

  static String generateName(String operation) {
    final ts = DateTime.now();
    final stamp =
        '${ts.year}${_p(ts.month)}${_p(ts.day)}_${_p(ts.hour)}${_p(ts.minute)}';
    return '${operation}_$stamp';
  }

  static String _p(int n) => n.toString().padLeft(2, '0');
}
