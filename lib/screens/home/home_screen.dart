import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (!appState.isPro) _FreeBanner(appState: appState),
          if (!appState.isPro) const SizedBox(height: 20),
          _ToolCard(
            icon: LucideIcons.filePlus2,
            title: 'Merge PDFs',
            subtitle: 'Combine multiple PDFs into one file',
            color: AppColors.accent,
            onTap: () {
              if (!appState.canMerge) {
                context.push('/paywall');
              } else {
                // Phase 2: navigate to merge screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Merge coming in next phase')),
                );
              }
            },
          ),
          const SizedBox(height: 12),
          _ToolCard(
            icon: LucideIcons.scissors,
            title: 'Split PDF',
            subtitle: 'Extract pages or ranges from a PDF',
            color: const Color(0xFF0F766E),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Split coming in next phase')),
              );
            },
          ),
          const SizedBox(height: 12),
          _ToolCard(
            icon: LucideIcons.layoutList,
            title: 'Reorder Pages',
            subtitle: 'Drag pages to rearrange your PDF',
            color: const Color(0xFF0E7490),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reorder coming in next phase')),
              );
            },
          ),
          const SizedBox(height: 12),
          _ToolCard(
            icon: LucideIcons.fileX2,
            title: 'Remove Pages',
            subtitle: 'Delete unwanted pages from a PDF',
            color: const Color(0xFF7C3AED),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Remove pages coming in next phase')),
              );
            },
          ),
          const SizedBox(height: 32),
          Text('Recent Files',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const _EmptyRecent(),
        ],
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha:0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent.withValues(alpha:0.2)),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.zap, size: 20, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$remaining merge${remaining == 1 ? '' : 's'} remaining today  ·  Upgrade for unlimited',
              style: TextStyle(fontSize: 13, color: AppColors.accent, fontWeight: FontWeight.w500),
            ),
          ),
        ],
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
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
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
                  color: color.withValues(alpha:0.12),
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
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Icon(LucideIcons.chevronRight, size: 18, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Icon(LucideIcons.folderOpen, size: 48, color: AppColors.textSecondary.withValues(alpha:0.4)),
          const SizedBox(height: 12),
          Text('No recent files',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15)),
        ],
      ),
    );
  }
}
