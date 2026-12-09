import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/recent_file.dart';
import '../../data/repositories/recent_files_repository.dart';
import '../../services/pdf_service.dart';
import '../../shared/widgets/page_thumbnail.dart';

class ReorderScreen extends StatefulWidget {
  const ReorderScreen({super.key});

  @override
  State<ReorderScreen> createState() => _ReorderScreenState();
}

class _ReorderScreenState extends State<ReorderScreen> {
  final _svc  = PdfService();
  final _repo = RecentFilesRepository();

  String? _filePath;
  Uint8List? _pdfBytes;
  List<int> _order = [];
  bool _loading = false;
  bool _saving = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.first.path == null) return;
    final path = result.files.first.path!;
    setState(() => _loading = true);
    final bytes = await File(path).readAsBytes();
    final count = await _svc.getPageCount(path);
    setState(() {
      _filePath = path;
      _pdfBytes = bytes;
      _order = List.generate(count, (i) => i);
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (_filePath == null) return;
    setState(() => _saving = true);
    try {
      final name = PdfService.generateName('reordered');
      final outputPath = await _svc.reorderPages(_filePath!, _order, name);
      final stat = await File(outputPath).stat();
      final pageCount = await _svc.getPageCount(outputPath);
      final recent = RecentFile(
        path: outputPath,
        name: '$name.pdf',
        sizeBytes: stat.size,
        pageCount: pageCount,
        operation: 'reorder',
        createdAt: DateTime.now(),
      );
      await _repo.insert(recent);
      if (!mounted) return;
      context.pushReplacement('/result', extra: recent);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reorder Pages'),
        actions: [
          if (_order.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _saving
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : FilledButton(
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
            ),
        ],
      ),
      body: _filePath == null
          ? _PickPrompt(onPick: _pickFile)
          : _loading
              ? const Center(child: CircularProgressIndicator())
              : _ReorderList(
                  pdfBytes: _pdfBytes!,
                  order: _order,
                  onReorder: (oldI, newI) {
                    setState(() {
                      final p = _order.removeAt(oldI);
                      _order.insert(newI, p);
                    });
                  },
                ),
    );
  }
}

class _PickPrompt extends StatelessWidget {
  final VoidCallback onPick;
  const _PickPrompt({required this.onPick});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.layoutList, size: 64,
                color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 20),
            Text('Drag pages to rearrange your PDF',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(LucideIcons.folderOpen),
              label: const Text('Open PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReorderList extends StatelessWidget {
  final Uint8List pdfBytes;
  final List<int> order;
  final void Function(int, int) onReorder;

  const _ReorderList({
    required this.pdfBytes,
    required this.order,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'Hold and drag to reorder pages',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: order.length,
            onReorderItem: onReorder,
            itemBuilder: (_, i) {
              final pageIndex = order[i];
              return Card(
                key: ValueKey(i),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      const Icon(Icons.drag_handle,
                          color: AppColors.textSecondary),
                      const SizedBox(width: 12),
                      PageThumbnail(
                        pdfBytes: pdfBytes, pageIndex: pageIndex,
                        width: 56, height: 76,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Page ${pageIndex + 1}',
                              style: const TextStyle(fontWeight: FontWeight.w500)),
                            Text('Position ${i + 1}',
                              style: const TextStyle(fontSize: 12,
                                  color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
