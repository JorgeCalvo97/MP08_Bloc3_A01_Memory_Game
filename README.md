# Memory Game — MP08_Bloc3_A01 (Actividad 1)

Ampliación del juego de memoria proporcionado por el profesor. Práctica de programación de dispositivos móviles.

## Funcionalidades

- Pantalla intermedia de selección de temática: videojuegos, animales y espacio.
- Imágenes y reversos personalizados; tablero adaptable al tamaño de la ventana.
- Tres dificultades, 60 segundos de partida, 100 puntos por pareja y sonido al acertar.
- Almacenamiento local de la puntuación máxima y confeti cuando se supera.
- Bloqueo de pulsaciones mientras hay dos cartas pendientes de comparar o la partida termina.

## Actividad 3 — Récords independientes por dificultad

El récord global anterior no permitía comparar justamente resultados de niveles con distinto número de parejas. Se sustituye por tres récords persistentes:

| Dificultad | Parejas | Máximo | Clave de almacenamiento |
| --- | ---: | ---: | --- |
| Fácil | 8 | 800 | `high_score_easy` |
| Medio | 12 | 1200 | `high_score_medium` |
| Difícil | 15 | 1500 | `high_score_hard` |

`ScoreStorage` utiliza `SharedPreferencesAsync` y el método `saveIfRecord` compara el resultado con el récord de la dificultad correspondiente. Solo guarda y devuelve `true` si es estrictamente superior. El menú muestra los tres récords y los recarga al regresar de una partida. La pantalla de juego y el diálogo final muestran el récord del nivel actual. El confeti se dispara únicamente al batir ese récord. Se guardan resultados tanto al ganar como al agotarse el tiempo, no al abandonar voluntariamente.

Las temáticas comparten el récord de la misma dificultad. La clave global antigua `high_score` no se migra porque no contiene información fiable sobre la dificultad; se conserva sin modificar. Los tres nuevos récords comienzan en cero si no existen.

## Instalación y ejecución

Desde la carpeta del proyecto:

```bash
flutter pub get
flutter analyze
flutter test test/memory_game_test.dart
flutter run -d chrome
```

Para comprobar que se conservan los récords entre reinicios de la aplicación en el navegador:

```bash
flutter run -d web-server --web-port=8080
```

Abrir `http://localhost:8080` siempre en el mismo navegador y perfil. Las puntuaciones se guardan por origen. Las carpetas de plataforma originales se conservan; el objetivo de ejecución de esta entrega es web. La compilación nativa completa requiere configurar las herramientas de cada plataforma.

## Pruebas

`test/memory_game_test.dart` contiene 17 pruebas: nueve combinaciones de temática y dificultad, reinicio del tablero, carga de recursos y seis comprobaciones de almacenamiento, incluidas independencia entre dificultades, igualdad, puntuaciones inferiores, puntuación cero y dificultad inválida.

Se usa un almacenamiento en memoria durante las pruebas para no alterar los récords reales. La prueba de carga de assets había superado los tests nativos de macOS en la versión anterior, aunque agotaba el tiempo en Chrome. Para esta entrega se recomienda ejecutar los tests nativos con `flutter test`.

Prueba manual adicional: conseguir un récord en difícil, volver al menú y comprobar que fácil y medio siguen en cero; jugar en fácil, guardar su propio récord, igualarlo y comprobar que no aparece confeti de nuevo. Cerrar y abrir la aplicación en el mismo origen para verificar persistencia.

## Archivos principales

| Archivo | Responsabilidad |
| --- | --- |
| `lib/home/home_page.dart` | Selección de dificultad y panel de récords |
| `lib/theme/theme_page.dart` | Selección de temática |
| `lib/game/game_logic.dart` | Generación del tablero y parejas |
| `lib/game/game.dart` | Partida, temporizador, audio, resultado y confeti |
| `lib/shared/score_storage.dart` | Persistencia por dificultad |
| `test/memory_game_test.dart` | Pruebas automatizadas |

## Créditos

Se conserva la información del proyecto original. Consulta `credits/` para las atribuciones y licencias incluidas con las imágenes personalizadas. Los gráficos de videojuegos proceden del proyecto base y sus licencias individuales no han sido verificadas. El sonido de acierto es un recurso generado para esta práctica.

