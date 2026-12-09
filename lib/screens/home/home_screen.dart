import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/recent_file.dart';
import '../../data/repositories/recent_files_repository.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = RecentFilesRepository();
  List<RecentFile> _recentFiles = [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    final files = await _repo.getAll(limit: 5);
    if (mounted) setState(() => _recentFiles = files);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('MergeForge'),
        actions: [
          if (!appState.isPro)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () => context.push('/paywall'),
                icon: const Icon(LucideIcons.crown, size: 16),
                label: const Text('Pro'),
                style: TextButton.styleFrom(foregroundColor: AppColors.accent),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadRecent,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (!appState.isPro) _FreeBanner(appState: appState),
            if (!appState.isPro) const SizedBox(height: 20),
            _ToolCard(
              icon: LucideIcons.filePlus2,
              title: 'Merge PDFs',
              subtitle: 'Combine multiple PDFs into one file',
              color: AppColors.accent,
              onTap: () => context.push('/merge'),
            ),
            const SizedBox(height: 12),
            _ToolCard(
              icon: LucideIcons.scissors,
              title: 'Split PDF',
              subtitle: 'Extract pages or ranges from a PDF',
              color: const Color(0xFF0F766E),
              onTap: () => context.push('/split'),
            ),
            const SizedBox(height: 12),
            _ToolCard(
              icon: LucideIcons.layoutList,
              title: 'Reorder Pages',
              subtitle: 'Drag pages to rearrange your PDF',
              color: const Color(0xFF0E7490),
              onTap: () => context.push('/reorder'),
            ),
            const SizedBox(height: 12),
            _ToolCard(
              icon: LucideIcons.fileX2,
              title: 'Remove Pages',
              subtitle: 'Delete unwanted pages from a PDF',
              color: const Color(0xFF7C3AED),
              onTap: () => context.push('/remove'),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent Files',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
                if (_recentFiles.isNotEmpty)
                  TextButton(
                    onPressed: _loadRecent,
                    child: const Text('Refresh'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_recentFiles.isEmpty)
              const _EmptyRecent()
            else
              ..._recentFiles.map((f) => _RecentFileCard(
                file: f,
                onDelete: () async {
                  if (f.id != null) await _repo.delete(f.id!);
                  _loadRecent();
                },
              )),
          ],
        ),
      ),
    );
  }
}

class _FreeBanner extends StatelessWidget {
  final AppState appState;
  const _FreeBanner({required this.appState});

  @override
  Widget build(BuildContext context) {
    final remaining = appState.mergesRemaining;
    return GestureDetector(
      onTap: () => context.push('/paywall'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.zap, size: 20, color: AppColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$remaining merge${remaining == 1 ? '' : 's'} remaining today  ·  Upgrade for unlimited',
                style: const TextStyle(fontSize: 13, color: AppColors.accent,
                    fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ToolCard({
    required this.icon, required this.title, required this.subtitle,
    required this.color, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18,
                  color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentFileCard extends StatelessWidget {
  final RecentFile file;
  final VoidCallback onDelete;

  const _RecentFileCard({required this.file, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final exists = File(file.path).existsSync();
    return Card(
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: _opColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_opIcon, color: _opColor, size: 20),
        ),
        title: Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${file.pageCount} pages  ·  ${file.sizeLabel}  ·  $_opLabel',
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (exists)
              IconButton(
                icon: const Icon(LucideIcons.share2, size: 18),
                onPressed: () => context.push('/result', extra: file),
              ),
            IconButton(
              icon: const Icon(LucideIcons.trash2, size: 18,
                  color: AppColors.textSecondary),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }

  IconData get _opIcon => switch (file.operation) {
    'merge'   => LucideIcons.filePlus2,
    'split'   => LucideIcons.scissors,
    'reorder' => LucideIcons.layoutList,
    'remove'  => LucideIcons.fileX2,
    _         => LucideIcons.fileText,
  };

  Color get _opColor => switch (file.operation) {
    'merge'   => AppColors.accent,
    'split'   => const Color(0xFF0F766E),
    'reorder' => const Color(0xFF0E7490),
    'remove'  => const Color(0xFF7C3AED),
    _         => AppColors.accent,
  };

  String get _opLabel => switch (file.operation) {
    'merge'   => 'Merged',
    'split'   => 'Extracted',
    'reorder' => 'Reordered',
    'remove'  => 'Trimmed',
    _         => file.operation,
  };
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Icon(LucideIcons.folderOpen, size: 48,
              color: AppColors.textSecondary.withValues(alpha: 0.4)),
          const SizedBox(height: 12),
          const Text('No recent files',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
        ],
      ),
    );
  }
}
