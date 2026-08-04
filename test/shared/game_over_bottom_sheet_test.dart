import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:game_board/core/theme/theme_cubit.dart';
import 'package:game_board/shared/widgets/confetti_rain_painter.dart';
import 'package:game_board/shared/widgets/game_over_bottom_sheet.dart';

/// Petit écran de référence : vérifie l'absence de débordement à 375 px.
const Size _smallPhone = Size(375, 667);

/// Écran factice reproduisant l'usage réel : un State qui fournit le
/// vsync, comme les écrans de partie.
class _Harness extends StatefulWidget {
  const _Harness({required this.winnerName, required this.onReplay});

  final String? winnerName;
  final VoidCallback onReplay;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> with TickerProviderStateMixin {
  void _open() {
    GameOverBottomSheet.show(
      context,
      vsync: this,
      winnerName: widget.winnerName,
      player1Name: 'Alice',
      player2Name: 'Bot (Difficile)',
      score1: 2,
      score2: 1,
      onReplay: widget.onReplay,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(onPressed: _open, child: const Text('plateau')),
      ),
    );
  }
}

/// Monte l'écran factice puis ouvre la feuille de fin de partie.
Future<void> _openSheet(
  WidgetTester tester, {
  required String? winnerName,
  VoidCallback? onReplay,
}) async {
  await tester.pumpWidget(
    BlocProvider<ThemeCubit>(
      create: (_) => ThemeCubit(),
      child: MaterialApp(
        home: _Harness(
          winnerName: winnerName,
          onReplay: onReplay ?? () {},
        ),
      ),
    ),
  );

  await tester.tap(find.text('plateau'));
  await tester.pumpAndSettle();
}

Finder get _confetti => find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is ConfettiRainPainter,
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('victoire : titre, score, boutons et confettis', (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _openSheet(tester, winnerName: 'Alice');

    expect(find.text('Alice a gagné !'), findsOneWidget);
    expect(find.text('Alice 2 — 1 Bot (Difficile)'), findsOneWidget);
    expect(find.text('Rejouer'), findsOneWidget);
    expect(find.text('Menu'), findsOneWidget);
    expect(_confetti, findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('le panneau fait 280 px et laisse le plateau visible',
      (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _openSheet(tester, winnerName: 'Alice');

    // Le panneau opaque occupe 280 px en bas de l'écran.
    final panel = tester.getSize(find.byType(BackdropFilter));
    expect(panel.height, GameOverBottomSheet.panelHeight);
    expect(panel.width, 375);

    // Il est bien collé en bas : le reste de l'écran est libre.
    final topLeft = tester.getTopLeft(find.byType(BackdropFilter));
    expect(topLeft.dy, 667 - GameOverBottomSheet.panelHeight);

    // Le plateau situé au-dessus reste rendu.
    expect(find.text('plateau'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });

  testWidgets('match nul : aucun confetti', (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _openSheet(tester, winnerName: null);

    expect(find.text('Match nul !'), findsOneWidget);
    expect(_confetti, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('glisser vers le bas replie la feuille sans la fermer',
      (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _openSheet(tester, winnerName: 'Alice');

    final panel = find.byType(BackdropFilter);
    final expandedTop = tester.getTopLeft(panel).dy;

    // Geste franc vers le bas sur le panneau.
    await tester.drag(panel, const Offset(0, 200));
    await tester.pumpAndSettle();

    final collapsedTop = tester.getTopLeft(panel).dy;
    expect(collapsedTop, greaterThan(expandedTop));

    // Repliée, mais toujours présente : la poignée reste attrapable.
    expect(find.byType(GameOverBottomSheet), findsOneWidget);
    expect(
      667 - collapsedTop,
      closeTo(GameOverBottomSheet.peekHeight, 1),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('on peut toujours remonter la feuille repliée', (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _openSheet(tester, winnerName: 'Alice');

    final panel = find.byType(BackdropFilter);
    final expandedTop = tester.getTopLeft(panel).dy;

    await tester.drag(panel, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(panel).dy, greaterThan(expandedTop));

    // Retour à l'état déployé en tirant vers le haut. Le geste part de la
    // poignée : c'est la seule zone encore visible une fois repliée.
    await tester.dragFrom(
      const Offset(187, 667 - 30),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(panel).dy, closeTo(expandedTop, 1));

    expect(find.text('Rejouer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('un appui sur la poignée redéploie la feuille', (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await _openSheet(tester, winnerName: 'Alice');

    final panel = find.byType(BackdropFilter);
    final expandedTop = tester.getTopLeft(panel).dy;

    await tester.drag(panel, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(panel).dy, greaterThan(expandedTop));

    // Appui sur la poignée encore visible en bas d'écran.
    await tester.tapAt(const Offset(187, 667 - 20));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(panel).dy, closeTo(expandedTop, 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Rejouer" ferme la feuille et déclenche le rappel',
      (tester) async {
    tester.view.physicalSize = _smallPhone;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    var replayed = false;
    await _openSheet(
      tester,
      winnerName: 'Alice',
      onReplay: () => replayed = true,
    );

    await tester.tap(find.text('Rejouer'));
    await tester.pumpAndSettle();

    expect(replayed, isTrue);
    expect(find.byType(GameOverBottomSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
