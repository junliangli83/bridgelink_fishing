import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/state/app_state.dart';
import 'core/theme.dart';
import 'features/map/home_screen.dart';
import 'l10n/app_strings.dart';

void main() {
  runApp(const ProviderScope(child: BridgelinkFishingApp()));
}

class BridgelinkFishingApp extends ConsumerWidget {
  const BridgelinkFishingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final strings = AppStrings(locale);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: strings.appTitle,
      theme: buildAppTheme(),
      home: const HomeScreen(),
    );
  }
}
