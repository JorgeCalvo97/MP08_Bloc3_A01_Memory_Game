import 'package:flutter/material.dart';
import '../shared/utils.dart' as utils;

class InfoPage extends StatelessWidget {
  const InfoPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: utils.blueColor,
        appBar: AppBar(
          title: const Text('Información'),
          backgroundColor: utils.blueColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: const Column(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: utils.redColor,
                    child: CircleAvatar(
                      backgroundImage: AssetImage('assets/images/box.png'),
                      radius: 50,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('Memories',
                      style: TextStyle(fontSize: 24, color: Colors.white)),
                  SizedBox(height: 16),
                  Text(
                    'Encuentra todas las parejas antes de que termine el tiempo. '
                    'Cada pareja suma 100 puntos. Hay tres dificultades y tres temáticas. '
                    'Cada dificultad tiene su propio récord y se celebra al superarlo.',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Proyecto original: reto mensual de mayo de 2022 de MoureDev. '
                    'Adaptado para la práctica de programación de dispositivos móviles.',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
