import 'package:flutter/material.dart';
import 'config/theme.dart';
import 'config/routes.dart';

class NachoPosApp extends StatelessWidget {
  const NachoPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NachoPOS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
