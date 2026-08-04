import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_board/core/theme/logos/themed_logo.dart';
import 'package:game_board/core/theme/theme_cubit.dart';
import 'package:game_board/core/theme/theme_model.dart';
import 'package:game_board/shared/widgets/player_banner.dart';
import 'package:game_board/shared/widgets/robot_head.dart';

/// Largeur de référence des petits écrans ciblés.
const Size _smallPhone = Size(375, 667);

/// Enveloppe le widget testé dans un MaterialApp + ThemeCubit, contraint
/// à la largeur d'un petit téléphone.
Widget _wrap(Widget child) {
  return BlocProvider<ThemeCubit>(
    create: (_) => ThemeCubit(),
    child: MaterialApp(
      home: Scaffold(
        body: Center(child: child),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  setUpAll(() {
    // Toute exception de layout (dont l'overflow) fait échouer le test.
    FlutterError.onError = (details) => FlutterError.presentError(details);
  });

  group('rendu à 375 px de large', () {
    testWidgets('ThemedLogo tient dans la largeur pour chaque thème',
        (tester) async {
      tester.view.physicalSize = _smallPhone;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final theme in AppThemeType.values) {
        await tester.pumpWidget(
          _wrap(
            const FittedBox(
              fit: BoxFit.scaleDown,
              child: ThemedLogo(),
            ),
          ),
        );
        // Laisse démarrer les animations en boucle.
        await tester.pump(const Duration(milliseconds: 100));

        final size = tester.getSize(find.byType(ThemedLogo));
        expect(
          size.width,
          lessThanOrEqualTo(375),
          reason: 'logo trop large pour le thème ${theme.name}',
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('PlayerBanner bot avec bulle ne déborde pas', (tester) async {
      tester.view.physicalSize = _smallPhone;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 375 - 40, // marges horizontales de l'écran de jeu
            child: PlayerBanner(
              pseudo: 'Bot (Difficile)',
              avatarInitial: 'B',
              score: 12,
              isActive: true,
              isBot: true,
              isBotThinking: true,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(RobotHead), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('PlayerBanner humain avec pseudo très long reste contenu',
        (tester) async {
      tester.view.physicalSize = _smallPhone;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrap(
          const SizedBox(
            width: 375 - 40,
            child: PlayerBanner(
              pseudo: 'UnPseudoVraimentTresTresLongQuiDoitEtreTronque',
              avatarInitial: 'U',
              score: 3,
              isActive: false,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(RobotHead), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
