import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/theme/app_colors.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  static const _features = [
    'Unlimited PDF merges per day',
    'Merge unlimited files at once',
    'Batch split & reorder operations',
    'No watermarks on exported PDFs',
    'Priority file processing',
  ];

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<PurchaseService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.x),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Upgrade to Pro'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            width: 80, height: 80,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha:0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(LucideIcons.crown, size: 40, color: AppColors.accent),
          ),
          Text('MergeForge Pro',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Everything you need to manage PDFs professionally',
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 28),
          ..._features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.accent, shape: BoxShape.circle),
                  child: const Icon(LucideIcons.check, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(child: Text(f, style: theme.textTheme.bodyMedium)),
              ],
            ),
          )),
          const SizedBox(height: 28),
          if (svc.loading)
            const Center(child: CircularProgressIndicator())
          else if (svc.proPlan != null) ...[
            FilledButton(
              onPressed: svc.buyPro,
              child: Text('Start 7-Day Free Trial\n${svc.proPlan!.price}/year after trial',
                textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            if (svc.lifetimePlan != null)
              OutlinedButton(
                onPressed: svc.buyLifetime,
                child: Text('Buy Lifetime — ${svc.lifetimePlan!.price}'),
              ),
          ] else ...[
            const Text(
              'Connect to the internet to view pricing.\nAll free features work offline.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 20),
          Center(
            child: TextButton(
              onPressed: () => context.read<PurchaseService>()
                  .restore(context.read()),
              child: const Text('Restore Purchases'),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Subscriptions renew automatically. Cancel anytime in Google Play.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
