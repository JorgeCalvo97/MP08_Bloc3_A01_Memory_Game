import 'package:flutter/material.dart';
import '../shared/utils.dart' as utils;

class ThemePage extends StatelessWidget {
  const ThemePage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final level = args['level'] as String;
    const themes = {
      'videogames': 'Videojuegos',
      'animals': 'Animales',
      'space': 'Espacio'
    };
    return Scaffold(
      backgroundColor: utils.blueColor,
      appBar: AppBar(
          title: const Text('Elige una temática'),
          backgroundColor: utils.blueColor,
          foregroundColor: Colors.white),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in themes.entries)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, 'game',
                        arguments: {'level': level, 'theme': entry.key}),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Image.asset('assets/images/${entry.key}/back.png',
                          width: 52, height: 52),
                      const SizedBox(width: 12),
                      Text(entry.value, style: const TextStyle(fontSize: 20)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
