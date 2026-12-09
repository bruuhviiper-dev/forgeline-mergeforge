import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:open_file/open_file.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/recent_file.dart';

class ResultScreen extends StatelessWidget {
  final RecentFile result;

  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = File(result.path);
    final exists = file.existsSync();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Done'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 96, height: 96,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.circleCheck, size: 48,
                  color: AppColors.accent),
            ),
            const SizedBox(height: 28),
            Text(
              _operationLabel(result.operation),
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(result.name,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(
              '${result.pageCount} page${result.pageCount == 1 ? '' : 's'}  ·  ${result.sizeLabel}',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 48),
            if (exists) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _share(result.path, result.name),
                  icon: const Icon(LucideIcons.share2),
                  label: const Text('Share PDF'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => OpenFile.open(result.path),
                  icon: const Icon(LucideIcons.fileText),
                  label: const Text('Open PDF'),
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Back to Home'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _share(String path, String name) async {
    await Share.shareXFiles([XFile(path)], subject: name);
  }

  String _operationLabel(String op) => switch (op) {
    'merge'   => 'PDFs Merged!',
    'split'   => 'Pages Extracted!',
    'reorder' => 'Pages Reordered!',
    'remove'  => 'Pages Removed!',
    _         => 'Done!',
  };
}
