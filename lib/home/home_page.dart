import 'package:flutter/material.dart';
import '../shared/utils.dart' as utils;
import '../shared/score_storage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScoreStorage _storage = ScoreStorage();
  late Future<Map<String, int>> _records;

  @override
  void initState() {
    super.initState();
    _records = _storage.getAllHighScores();
  }

  Future<void> _openLevel(String level) async {
    await Navigator.pushNamed(context, 'theme', arguments: {'level': level});
    if (!mounted) return;
    setState(() => _records = _storage.getAllHighScores());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: utils.blueColor,
        appBar: AppBar(
          backgroundColor: utils.blueColor,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
                icon: const Icon(Icons.question_mark_rounded),
                onPressed: () => Navigator.pushNamed(context, 'info'))
          ],
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset('assets/images/Memories.png', height: 140),
                  const SizedBox(height: 16),
                  const Text('Récords por dificultad',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  FutureBuilder<Map<String, int>>(
                    future: _records,
                    builder: (context, snapshot) => Column(children: [
                      for (final level in ScoreStorage.levels)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.emoji_events,
                                color: Colors.amber),
                            title: Text(ScoreStorage.labels[level]!),
                            subtitle: Text(snapshot.hasError
                                ? 'Récord no disponible'
                                : snapshot.hasData
                                    ? 'Récord: ${snapshot.data![level]} pts.'
                                    : 'Cargando récord…'),
                            trailing: const Icon(Icons.play_arrow),
                            onTap: () => _openLevel(level),
                          ),
                        ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
