import 'package:flutter/material.dart';

import 'screens/today_screen.dart';
import 'theme.dart';

void main() => runApp(const HookCastApp());

class HookCastApp extends StatelessWidget {
  const HookCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HookCast',
      debugShowCheckedModeBanner: false,
      theme: hookCastTheme(),
      home: const TodayScreen(),
    );
  }
}
