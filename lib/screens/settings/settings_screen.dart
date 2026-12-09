import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (!appState.isPro)
            ListTile(
              leading: const Icon(LucideIcons.crown, color: AppColors.accent),
              title: const Text('Upgrade to Pro',
                style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.accent)),
              subtitle: const Text('Unlimited merges & all features'),
              trailing: const Icon(LucideIcons.chevronRight),
              onTap: () => context.push('/paywall'),
            ),
          const Divider(height: 1),
          _SectionHeader('APPEARANCE'),
          ListTile(
            leading: const Icon(LucideIcons.sun),
            title: const Text('Theme'),
            subtitle: Text(_themeLabel(appState.themeMode)),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => _showThemePicker(context, appState),
          ),
          const Divider(height: 1),
          _SectionHeader('MORE FROM FORGELINE'),
          ..._forgelineApps.map((a) => ListTile(
            leading: Icon(a.icon),
            title: Text(a.name),
            subtitle: Text(a.sub),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () => launchUrl(Uri.parse(
              'https://play.google.com/store/apps/details?id=${a.pkg}')),
          )),
          const Divider(height: 1),
          _SectionHeader('ACCOUNT'),
          ListTile(
            leading: const Icon(LucideIcons.refreshCw),
            title: const Text('Restore Purchases'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(LucideIcons.shieldCheck),
            title: const Text('Privacy Policy'),
            onTap: () => launchUrl(Uri.parse(
              'https://bruuhviiper-dev.github.io/privacidade-mergeforge.html')),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text('MergeForge 1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode m) => switch (m) {
    ThemeMode.light  => 'Light',
    ThemeMode.dark   => 'Dark',
    ThemeMode.system => 'System default',
  };

  void _showThemePicker(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: ThemeMode.values.map((m) => ListTile(
          title: Text(_themeLabel(m)),
          trailing: appState.themeMode == m
              ? const Icon(LucideIcons.check, color: AppColors.accent) : null,
          onTap: () { appState.setThemeMode(m); Navigator.pop(context); },
        )).toList(),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
    child: Text(label,
      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
          color: AppColors.textSecondary, letterSpacing: 0.6)),
  );
}

class _AppInfo {
  final String name, sub, pkg;
  final IconData icon;
  const _AppInfo({required this.name, required this.sub, required this.pkg, required this.icon});
}

const _forgelineApps = [
  _AppInfo(name: 'ScanForge', sub: 'PDF Scanner & OCR',
      pkg: 'com.forgelinelabs.scanforge', icon: LucideIcons.scanLine),
  _AppInfo(name: 'QRForge', sub: 'QR Code Scanner & Generator',
      pkg: 'com.forgelinelabs.qrforge', icon: LucideIcons.qrCode),
  _AppInfo(name: 'PDFForge', sub: 'PDF Reader & Editor',
      pkg: 'com.forgelinelabs.pdfforge', icon: LucideIcons.fileText),
  _AppInfo(name: 'SignForge', sub: 'Document Signing & PDF Signer',
      pkg: 'com.forgelinelabs.signforge', icon: LucideIcons.penLine),
];
