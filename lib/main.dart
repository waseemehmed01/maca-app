import 'package:flutter/material.dart';
import 'router/app_router.dart';
import 'theme/maca_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MacaApp());
}

class MacaApp extends StatelessWidget {
  const MacaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Maca',
      debugShowCheckedModeBanner: false,
      theme: MacaTheme.darkTheme,
      routerConfig: appRouter,
    );
  }
}
