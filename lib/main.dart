import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'router/app_router.dart';
import 'theme/maca_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: MacaColors.obsidian,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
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
