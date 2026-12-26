import 'package:flutter/material.dart';

class GameLogic {
  String hiddenCard = '';
  List<String>? cardsImg;
  String level = '';
  String theme = '';
  final List<String> cardList = [];
  int axiCount = 0;
  int cardCount = 0;
  final List<Map<int, String>> matchCheck = [];

  void initGame(BuildContext context) {
    final arguments = ModalRoute.of(context)!.settings.arguments as Map;
    level = arguments['level'] as String;
    theme = arguments['theme'] as String;
    switch (level) {
      case 'medium':
        cardCount = 24;
        axiCount = 6;
        break;
      case 'hard':
        cardCount = 30;
        axiCount = 6;
        break;
      default:
        cardCount = 16;
        axiCount = 4;
    }
    final imagePath = 'assets/images/$theme';
    hiddenCard = '$imagePath/back.png';
    cardList.clear();
    matchCheck.clear();
    for (int i = 0; i < cardCount ~/ 2; i++) {
      final image = '$imagePath/card_${i % 8 + 1}.png';
      cardList.addAll([image, image]);
    }
    cardList.shuffle();
    cardsImg = List<String>.filled(cardCount, hiddenCard);
  }
}
