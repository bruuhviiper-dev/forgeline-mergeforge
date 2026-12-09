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

class SplitScreen extends StatefulWidget {
  const SplitScreen({super.key});

  @override
  State<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  final _svc  = PdfService();
  final _repo = RecentFilesRepository();

  String? _filePath;
  int _pageCount = 0;
  Uint8List? _pdfBytes;
  final _selected = <int>{};
  bool _loading = false;
  bool _extracting = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result == null || result.files.first.path == null) return;
    final path = result.files.first.path!;
    setState(() { _loading = true; _selected.clear(); });
    final bytes = await File(path).readAsBytes();
    final count = await _svc.getPageCount(path);
    setState(() {
      _filePath = path;
      _pdfBytes = bytes;
      _pageCount = count;
      _loading = false;
    });
  }

  Future<void> _extract() async {
    if (_selected.isEmpty || _filePath == null) return;
    setState(() => _extracting = true);
    try {
      final indices = _selected.toList()..sort();
      final name = PdfService.generateName('extracted');
      final outputPath = await _svc.extractPages(_filePath!, indices, name);
      final stat = await File(outputPath).stat();
      final pageCount = await _svc.getPageCount(outputPath);
      final recent = RecentFile(
        path: outputPath,
        name: '$name.pdf',
        sizeBytes: stat.size,
        pageCount: pageCount,
        operation: 'split',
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
      if (mounted) setState(() => _extracting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Split PDF'),
        actions: [
          if (_selected.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _extracting
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)))
                  : FilledButton(
                      onPressed: _extract,
                      child: Text('Extract ${_selected.length}'),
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
                  selected: _selected,
                  onToggle: (i) => setState(() {
                    if (_selected.contains(i)) {
                      _selected.remove(i);
                    } else {
                      _selected.add(i);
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
            Icon(LucideIcons.scissors, size: 64,
                color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 20),
            Text('Select pages to extract into a new PDF',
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
  final Set<int> selected;
  final void Function(int) onToggle;

  const _PageGrid({
    required this.pdfBytes,
    required this.pageCount,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            'Tap pages to select  ·  ${selected.length} selected',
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
              final isSelected = selected.contains(i);
              return Semantics(
                label: 'Page ${i + 1}${isSelected ? ", selected" : ""}',
                button: true,
                child: GestureDetector(
                onTap: () => onToggle(i),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isSelected ? AppColors.accent : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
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
                    if (isSelected)
                      Positioned(
                        top: 4, right: 4,
                        child: Container(
                          width: 22, height: 22,
                          decoration: const BoxDecoration(
                            color: AppColors.accent, shape: BoxShape.circle),
                          child: const Icon(LucideIcons.check, size: 14,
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
