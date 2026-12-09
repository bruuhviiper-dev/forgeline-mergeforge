import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/common/app_state.dart';
import 'core/billing/purchase_service.dart';
import 'core/theme/app_theme.dart';
import 'navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appState),
        ChangeNotifierProvider(create: (_) => PurchaseService()),
      ],
      child: const MergeForgeApp(),
    ),
  );
}

class MergeForgeApp extends StatefulWidget {
  const MergeForgeApp({super.key});

  @override
  State<MergeForgeApp> createState() => _MergeForgeAppState();
}

class _MergeForgeAppState extends State<MergeForgeApp> {
  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    final purchaseSvc = context.read<PurchaseService>();
    purchaseSvc.init(appState);
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<AppState>().themeMode;
    return MaterialApp.router(
      title: 'MergeForge',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
