import 'package:flutter/material.dart';

import '../shell/ide_shell.dart';
import '../theme/app_theme.dart';

class VSxoidApp extends StatelessWidget {
  const VSxoidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VSxoid',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const IdeShell(),
    );
  }
}
