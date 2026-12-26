import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import '../shared/score_storage.dart';
import '../shared/utils.dart' as utils;
import 'game_logic.dart';

class Game extends StatefulWidget {
  const Game({super.key});

  @override
  State<Game> createState() => _GameState();
}

class _GameState extends State<Game> {
  final GameLogic _game = GameLogic();
  final AudioPlayer _audioPlayer = AudioPlayer();
  final ScoreStorage _storage = ScoreStorage();
  Timer? _timer;
  int _highScore = 0;
  int _tries = 0;
  int _score = 0;
  int _seconds = 60;
  int _complete = 0;
  bool _initialized = false;
  bool _finished = false;
  bool _exitDialogOpen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _game.initGame(context);
    _initialized = true;
    _loadHighScore();
    _startTimer();
  }

  Future<void> _loadHighScore() async {
    try {
      final score = await _storage.getHighScore(_game.level);
      if (!mounted || _finished) return;
      setState(() => _highScore = score);
    } catch (e) {
      debugPrint('Error al cargar récord: $e');
    }
  }

  void _startTimer() {
    if (_finished) return;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _finished) {
        timer.cancel();
        return;
      }
      if (_seconds > 0) setState(() => _seconds--);
      if (_seconds == 0) _finishGame('Tiempo agotado');
    });
  }

  Future<void> _playMatchSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/match.wav'));
    } catch (e) {
      debugPrint('Error al reproducir el sonido: $e');
    }
  }

  void _onCardTap(int index) {
    if (_finished ||
        _exitDialogOpen ||
        _seconds <= 0 ||
        _game.cardsImg![index] != _game.hiddenCard ||
        _game.matchCheck.length >= 2) {
      return;
    }

    bool matched = false;
    bool mismatch = false;
    bool won = false;
    setState(() {
      _tries++;
      final image = _game.cardList[index];
      _game.cardsImg![index] = image;
      _game.matchCheck.add({index: image});
      if (_game.matchCheck.length != 2) return;
      if (_game.matchCheck[0].values.first ==
          _game.matchCheck[1].values.first) {
        _score += 100;
        _complete++;
        matched = true;
        _game.matchCheck.clear();
        won = _complete * 2 == _game.cardCount;
      } else {
        mismatch = true;
      }
    });
    if (matched) _playMatchSound();
    if (won) {
      _finishGame('¡Has ganado!');
    } else if (mismatch) {
      _hideUnmatchedCards();
    }
  }

  Future<void> _hideUnmatchedCards() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted || _finished) return;
    setState(() {
      for (final card in _game.matchCheck) {
        _game.cardsImg![card.keys.first] = _game.hiddenCard;
      }
      _game.matchCheck.clear();
    });
  }

  Future<void> _finishGame(String title) async {
    if (_finished) return;
    setState(() => _finished = true);
    _timer?.cancel();
    bool newRecord = false;
    String storageMessage = '';
    int record = _highScore;
    try {
      newRecord = await _storage.saveIfRecord(_game.level, _score);
      record = newRecord ? _score : await _storage.getHighScore(_game.level);
    } catch (e) {
      debugPrint('Error al guardar récord: $e');
      storageMessage = 'No se pudo actualizar el récord.';
    }
    if (!mounted) return;
    setState(() => _highScore = record);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ResultDialog(
        title: title,
        level: ScoreStorage.labels[_game.level]!,
        score: _score,
        highScore: _highScore,
        newRecord: newRecord,
        storageMessage: storageMessage,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _confirmExit() async {
    if (_exitDialogOpen || _finished) return;
    _exitDialogOpen = true;
    _timer?.cancel();
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Salir de la partida'),
        content: const Text('¿Seguro que quieres abandonar la partida?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Continuar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Salir')),
        ],
      ),
    );
    if (!mounted) return;
    _exitDialogOpen = false;
    if (leave == true) {
      Navigator.of(context).pop();
    } else {
      _startTimer();
    }
  }

  Widget _buildStat(String title, String value) => Expanded(
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
              color: utils.whiteColor, borderRadius: BorderRadius.circular(12)),
          child: Column(children: [
            FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold))),
            const SizedBox(height: 6),
            Text(value,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ]),
        ),
      );

  Widget _buildGameBoard() => Expanded(
        child: LayoutBuilder(builder: (context, constraints) {
          final columns = _game.axiCount;
          final rows = (_game.cardCount / columns).ceil();
          const spacing = 8.0;
          const padding = 16.0;
          final cardSize = math.min(
            (constraints.maxWidth - padding * 2 - (columns - 1) * spacing) /
                columns,
            (constraints.maxHeight - padding * 2 - (rows - 1) * spacing) / rows,
          );
          if (cardSize <= 0) return const SizedBox.shrink();
          return Center(
              child: SizedBox(
            width: cardSize * columns + (columns - 1) * spacing,
            height: cardSize * rows + (rows - 1) * spacing,
            child: GridView.builder(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _game.cardsImg!.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing),
              itemBuilder: (context, index) => GestureDetector(
                onTap: () => _onCardTap(index),
                child: Container(
                    decoration: BoxDecoration(
                  color: utils.whiteColor,
                  borderRadius: BorderRadius.circular(10),
                  image: DecorationImage(
                      image: AssetImage(_game.cardsImg![index]),
                      fit: BoxFit.contain),
                )),
              ),
            ),
          ));
        }),
      );

  @override
  Widget build(BuildContext context) => PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _confirmExit();
        },
        child: Scaffold(
          backgroundColor: utils.redColor,
          appBar: AppBar(
            backgroundColor: utils.redColor,
            foregroundColor: Colors.white,
            title: Text('Memory Game · ${ScoreStorage.labels[_game.level]}'),
            leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _finished ? null : _confirmExit),
          ),
          body: SafeArea(
              child: Column(children: [
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(children: [
                  _buildStat('Tiempo', '$_seconds'),
                  _buildStat('Puntos', '$_score'),
                  _buildStat('Movimientos', '$_tries'),
                ])),
            Padding(
                padding: const EdgeInsets.all(8),
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 28),
                  const SizedBox(width: 8),
                  Text(
                      'Récord ${ScoreStorage.labels[_game.level]}: $_highScore',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ])),
            _buildGameBoard(),
          ])),
        ),
      );

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}

class _ResultDialog extends StatefulWidget {
  final String title;
  final String level;
  final int score;
  final int highScore;
  final bool newRecord;
  final String storageMessage;
  const _ResultDialog(
      {required this.title,
      required this.level,
      required this.score,
      required this.highScore,
      required this.newRecord,
      required this.storageMessage});

  @override
  State<_ResultDialog> createState() => _ResultDialogState();
}

class _ResultDialogState extends State<_ResultDialog> {
  late final ConfettiController _confetti;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    if (widget.newRecord) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _confetti.play();
      });
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
        canPop: false,
        child: Stack(alignment: Alignment.center, children: [
          AlertDialog(
            title: Text(widget.newRecord ? '¡Nuevo récord!' : widget.title,
                textAlign: TextAlign.center),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(widget.newRecord ? Icons.emoji_events : Icons.sports_esports,
                  color: widget.newRecord ? Colors.amber : Colors.blue,
                  size: 64),
              const SizedBox(height: 12),
              Text(widget.title),
              Text('Dificultad: ${widget.level}'),
              Text('Puntuación: ${widget.score}'),
              Text('Récord ${widget.level}: ${widget.highScore}',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              if (widget.storageMessage.isNotEmpty) Text(widget.storageMessage),
            ]),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Volver al inicio'))
            ],
          ),
          if (widget.newRecord)
            Align(
                alignment: Alignment.center,
                child: IgnorePointer(
                    child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  shouldLoop: false,
                  numberOfParticles: 25,
                  emissionFrequency: 0.05,
                  gravity: 0.15,
                  maxBlastForce: 30,
                  minBlastForce: 10,
                ))),
        ]),
      );

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }
}
