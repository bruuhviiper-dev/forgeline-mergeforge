import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/recent_file.dart';
import '../../data/repositories/recent_files_repository.dart';
import '../../services/pdf_service.dart';

class _PdfEntry {
  final String path;
  final String name;
  final int pageCount;
  final int sizeBytes;
  _PdfEntry({required this.path, required this.name,
      required this.pageCount, required this.sizeBytes});
}

class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key});

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends State<MergeScreen> {
  final _svc  = PdfService();
  final _repo = RecentFilesRepository();
  final _files = <_PdfEntry>[];
  bool _merging = false;

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result == null) return;
    for (final f in result.files) {
      if (f.path == null) continue;
      if (_files.any((e) => e.path == f.path)) continue;
      final pageCount = await _svc.getPageCount(f.path!);
      setState(() {
        _files.add(_PdfEntry(
          path: f.path!,
          name: f.name,
          pageCount: pageCount,
          sizeBytes: f.size,
        ));
      });
    }
  }

  Future<void> _merge() async {
    final appState = context.read<AppState>();
    if (!appState.canMerge) {
      context.push('/paywall');
      return;
    }
    setState(() => _merging = true);
    try {
      final paths = _files.map((e) => e.path).toList();
      final name = PdfService.generateName('merged');
      final outputPath = await _svc.merge(paths, name);
      await appState.recordMerge();
      final stat = await File(outputPath).stat();
      final pageCount = await _svc.getPageCount(outputPath);
      final recent = RecentFile(
        path: outputPath,
        name: '$name.pdf',
        sizeBytes: stat.size,
        pageCount: pageCount,
        operation: 'merge',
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
      if (mounted) setState(() => _merging = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final canMerge = appState.canMerge;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Merge PDFs'),
        actions: [
          if (_files.length >= 2)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _merging
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : FilledButton(
                      onPressed: canMerge ? _merge : () => context.push('/paywall'),
                      child: Text(canMerge ? 'Merge' : 'Go Pro'),
                    ),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!appState.isPro && _files.isNotEmpty)
            _FreeBanner(remaining: appState.mergesRemaining),
          Expanded(
            child: _files.isEmpty
                ? _EmptyState(onAdd: _pickFiles)
                : _FileList(
                    files: _files,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        final item = _files.removeAt(oldIndex);
                        _files.insert(newIndex, item);
                      });
                    },
                    onRemove: (i) => setState(() => _files.removeAt(i)),
                  ),
          ),
        ],
      ),
      floatingActionButton: _files.isNotEmpty
          ? FloatingActionButton(
              tooltip: 'Add more PDF files',
              onPressed: _pickFiles,
              child: const Icon(LucideIcons.plus),
            )
          : null,
    );
  }
}

class _FreeBanner extends StatelessWidget {
  final int remaining;
  const _FreeBanner({required this.remaining});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.accent.withValues(alpha: 0.08),
      child: Text(
        '$remaining merge${remaining == 1 ? '' : 's'} remaining today',
        style: const TextStyle(fontSize: 13, color: AppColors.accent,
            fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.filePlus2, size: 64,
                color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 20),
            Text('Add at least 2 PDF files to merge',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(LucideIcons.folderOpen),
              label: const Text('Add PDF Files'),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileList extends StatelessWidget {
  final List<_PdfEntry> files;
  final void Function(int, int) onReorder;
  final void Function(int) onRemove;

  const _FileList({
    required this.files,
    required this.onReorder,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: files.length,
      onReorderItem: onReorder,
      itemBuilder: (_, i) {
        final f = files[i];
        return Card(
          key: ValueKey(f.path),
          child: ListTile(
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.drag_handle, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.accent.withValues(alpha: 0.15),
                  child: Text('${i + 1}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold,
                        color: AppColors.accent)),
                ),
              ],
            ),
            title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('${f.pageCount} pages  ·  ${_sizeLabel(f.sizeBytes)}',
                style: const TextStyle(fontSize: 12,
                    color: AppColors.textSecondary)),
            trailing: IconButton(
              tooltip: 'Remove ${f.name}',
              icon: const Icon(LucideIcons.x, size: 18),
              onPressed: () => onRemove(i),
            ),
          ),
        );
      },
    );
  }

  String _sizeLabel(int bytes) {
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
