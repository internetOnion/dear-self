import 'package:dear_self/ui/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class JournalApp extends StatelessWidget {
  const JournalApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(debugShowCheckedModeBanner: false, theme: appTheme, routerConfig: router);
  }
}
