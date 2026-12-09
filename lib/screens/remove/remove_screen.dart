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

class RemoveScreen extends StatefulWidget {
  const RemoveScreen({super.key});

  @override
  State<RemoveScreen> createState() => _RemoveScreenState();
}

class _RemoveScreenState extends State<RemoveScreen> {
  final _svc  = PdfService();
  final _repo = RecentFilesRepository();

  String? _filePath;
  Uint8List? _pdfBytes;
  int _pageCount = 0;
  final _toRemove = <int>{};
  bool _loading = false;
  bool _saving = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.first.path == null) return;
    final path = result.files.first.path!;
    setState(() { _loading = true; _toRemove.clear(); });
    final bytes = await File(path).readAsBytes();
    final count = await _svc.getPageCount(path);
    setState(() {
      _filePath = path;
      _pdfBytes = bytes;
      _pageCount = count;
      _loading = false;
    });
  }

  bool get _canRemove =>
      _toRemove.isNotEmpty && _toRemove.length < _pageCount;

  Future<void> _remove() async {
    if (!_canRemove || _filePath == null) return;
    setState(() => _saving = true);
    try {
      final name = PdfService.generateName('trimmed');
      final outputPath = await _svc.removePages(_filePath!, _toRemove, name);
      final stat = await File(outputPath).stat();
      final pageCount = await _svc.getPageCount(outputPath);
      final recent = RecentFile(
        path: outputPath,
        name: '$name.pdf',
        sizeBytes: stat.size,
        pageCount: pageCount,
        operation: 'remove',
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
        title: const Text('Remove Pages'),
        actions: [
          if (_canRemove)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _saving
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.error),
                      onPressed: _remove,
                      child: Text('Remove ${_toRemove.length}'),
                    ),
            ),
        ],
      ),
      body: _filePath == null
          ? _PickPrompt(onPick: _pickFile)
          : _loading
              ? const Center(child: CircularProgressIndicator())
              : _PageGrid(
                  pdfBytes: _pdfBytes!,
                  pageCount: _pageCount,
                  toRemove: _toRemove,
                  onToggle: (i) => setState(() {
                    if (_toRemove.contains(i)) {
                      _toRemove.remove(i);
                    } else {
                      _toRemove.add(i);
                    }
                  }),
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
            Icon(LucideIcons.fileX2, size: 64,
                color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 20),
            Text('Select pages to delete from your PDF',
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

class _PageGrid extends StatelessWidget {
  final Uint8List pdfBytes;
  final int pageCount;
  final Set<int> toRemove;
  final void Function(int) onToggle;

  const _PageGrid({
    required this.pdfBytes,
    required this.pageCount,
    required this.toRemove,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'Tap pages to mark for deletion  ·  ${toRemove.length} selected',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.72,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: pageCount,
            itemBuilder: (_, i) {
              final isMarked = toRemove.contains(i);
              return Semantics(
                label: 'Page ${i + 1}${isMarked ? ", marked for deletion" : ""}',
                button: true,
                child: GestureDetector(
                onTap: () => onToggle(i),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isMarked
                              ? AppColors.error : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Opacity(
                          opacity: isMarked ? 0.45 : 1.0,
                          child: Column(
                            children: [
                              Expanded(
                                child: PageThumbnail(
                                  pdfBytes: pdfBytes,
                                  pageIndex: i,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              ),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                color: Theme.of(context)
                                    .colorScheme.surfaceContainerHighest,
                                child: Text('${i + 1}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (isMarked)
                      Positioned(
                        top: 4, right: 4,
                        child: Container(
                          width: 22, height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.error, shape: BoxShape.circle),
                          child: const Icon(LucideIcons.x, size: 14,
                              color: Colors.white),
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
