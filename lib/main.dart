import 'package:flutter/material.dart';
import 'game/game.dart';
import 'home/home_page.dart';
import 'info/info_page.dart';
import 'theme/theme_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Memory Game',
        home: const HomePage(),
        routes: {
          'home': (context) => const HomePage(),
          'theme': (context) => const ThemePage(),
          'game': (context) => const Game(),
          'info': (context) => const InfoPage(),
        },
      );
}
