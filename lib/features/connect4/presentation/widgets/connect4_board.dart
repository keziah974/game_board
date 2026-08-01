import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';

/// Plateau de Puissance 4 (6 lignes x 7 colonnes), purement visuel :
/// l'état de la grille est fourni par le parent, chaque tap sur une colonne
/// est remonté via [onColumnTapped].
///
/// - Cellule : 0 = vide, 1 = piece1, 2 = piece2 (couleurs du thème).
/// - La derniere pièce posée tombe avec un rebond (300 ms, bounceOut).
/// - Une flèche s'affiche brièvement au-dessus de la colonne tappée.
/// - Les 4 cellules gagnantes pulsent en winHighlight.
class Connect4Board extends StatefulWidget {
  const Connect4Board({
    super.key,
    required this.grid,
    this.winningCells,
    required this.onColumnTapped,
  });

  /// Grille 6x7 (lignes de haut en bas).
  final List<List<int>> grid;

  /// Indices (row * 7 + col) des 4 cellules gagnantes, ou null.
  final List<int>? winningCells;

  final void Function(int column) onColumnTapped;

  static const int rows = 6;
  static const int columns = 7;

  @override
  State<Connect4Board> createState() => _Connect4BoardState();
}

class _Connect4BoardState extends State<Connect4Board>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  /// Cellule fraîchement posée (row, col), animée en chute.
  int? _droppedRow;
  int? _droppedCol;
  int _dropCount = 0;

  /// Colonne surmontée de la flèche indicatrice.
  int? _arrowColumn;
  Timer? _arrowTimer;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat(reverse: true);
  }

  @override
  void didUpdateWidget(Connect4Board oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Détecte la pièce ajoutée depuis la dernière grille pour l'animer.
    for (var row = 0; row < Connect4Board.rows; row++) {
      for (var col = 0; col < Connect4Board.columns; col++) {
        if (widget.grid[row][col] != 0 && oldWidget.grid[row][col] == 0) {
          _droppedRow = row;
          _droppedCol = col;
          _dropCount++;
          return;
        }
      }
    }
  }

  @override
  void dispose() {
    _arrowTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _onColumnTap(int column) {
    _arrowTimer?.cancel();
    setState(() => _arrowColumn = column);
    _arrowTimer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _arrowColumn = null);
    });
    widget.onColumnTapped(column);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rangée des flèches indicatrices.
            SizedBox(
              height: 28,
              child: Row(
                children: [
                  for (var col = 0; col < Connect4Board.columns; col++)
                    Expanded(
                      child: AnimatedOpacity(
                        opacity: _arrowColumn == col ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 100),
                        child: Icon(
                          Icons.arrow_drop_down,
                          size: 28,
                          color: colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: Connect4Board.columns / Connect4Board.rows,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: colors.surface,
                  border: Border.all(
                    color: colors.boardBorder.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.15),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    for (var row = 0; row < Connect4Board.rows; row++)
                      Expanded(
                        child: Row(
                          children: [
                            for (var col = 0;
                                col < Connect4Board.columns;
                                col++)
                              Expanded(child: _buildCell(row, col, colors)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCell(int row, int col, AppColors colors) {
    final value = widget.grid[row][col];
    final isWinning =
        widget.winningCells?.contains(row * Connect4Board.columns + col) ??
            false;
    final isDropped = row == _droppedRow && col == _droppedCol;

    Widget cell = Padding(
      padding: const EdgeInsets.all(4),
      child: _Disc(
        value: value,
        isWinning: isWinning,
        pulse: _pulseController,
        colors: colors,
      ),
    );

    // Chute avec rebond de la dernière pièce posée : translation depuis
    // le haut du plateau jusqu'à sa ligne.
    if (isDropped && value != 0) {
      cell = TweenAnimationBuilder<double>(
        key: ValueKey('drop-$_dropCount'),
        tween: Tween(begin: -(row + 1.0), end: 0.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.bounceOut,
        builder: (context, offsetInRows, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              return Transform.translate(
                offset: Offset(0, offsetInRows * constraints.maxHeight),
                child: child,
              );
            },
          );
        },
        child: cell,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onColumnTap(col),
      child: cell,
    );
  }
}

/// Un emplacement du plateau : cercle vide translucide, ou jeton
/// piece1 / piece2, avec pulse winHighlight si gagnant.
class _Disc extends StatelessWidget {
  const _Disc({
    required this.value,
    required this.isWinning,
    required this.pulse,
    required this.colors,
  });

  final int value;
  final bool isWinning;
  final Animation<double> pulse;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    if (value == 0) {
      return SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.background.withValues(alpha: 0.35),
            border: Border.all(
              color: colors.boardBorder.withValues(alpha: 0.4),
              width: 1.5,
            ),
          ),
        ),
      );
    }

    final discColor = value == 1 ? colors.piece1 : colors.piece2;

    if (!isWinning) {
      return SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: discColor,
            boxShadow: [
              BoxShadow(
                color: discColor.withValues(alpha: 0.4),
                blurRadius: 8,
              ),
            ],
          ),
        ),
      );
    }

    return AnimatedBuilder(
      animation: pulse,
      builder: (context, _) {
        final t = pulse.value;
        return Transform.scale(
          scale: 1.0 + 0.08 * t,
          child: SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: discColor,
                border: Border.all(
                  color: colors.winHighlight,
                  width: 3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.winHighlight.withValues(alpha: 0.3 + 0.5 * t),
                    blurRadius: 14 + 8 * t,
                    spreadRadius: 1 + 2 * t,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
