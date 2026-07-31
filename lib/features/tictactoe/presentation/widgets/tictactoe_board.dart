import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';

/// Plateau de morpion 3x3, purement visuel : l'état de la grille est fourni
/// par le parent, chaque tap sur une cellule vide est remonté via [onCellTap]
/// (index 0..8, ligne par ligne).
///
/// Style selon le thème :
/// - Cyber : lignes cyan avec glow, symboles néon
/// - Ember : lignes brunes, symboles mats "gravés"
/// - Nova  : lignes dorées, symboles lumineux
class TicTacToeBoard extends StatefulWidget {
  const TicTacToeBoard({
    super.key,
    required this.grid,
    this.winningLine,
    required this.onCellTap,
  });

  /// Grille 3x3 : 'X', 'O' ou null.
  final List<List<String?>> grid;

  /// Indices (0..8) des 3 cellules gagnantes, ou null.
  final List<int>? winningLine;

  final void Function(int index) onCellTap;

  @override
  State<TicTacToeBoard> createState() => _TicTacToeBoardState();
}

class _TicTacToeBoardState extends State<TicTacToeBoard> {
  int? _highlightedCell;
  Timer? _highlightTimer;

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }

  void _onCellTap(int index, String? value) {
    if (value != null) return;
    // Highlight temporaire de la cellule tapée (100 ms).
    _highlightTimer?.cancel();
    setState(() => _highlightedCell = index);
    _highlightTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _highlightedCell = null);
    });
    widget.onCellTap(index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);

        return AspectRatio(
          aspectRatio: 1,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GridPainter(themeType: themeType, colors: colors),
                ),
              ),
              Column(
                children: [
                  for (var row = 0; row < 3; row++)
                    Expanded(
                      child: Row(
                        children: [
                          for (var col = 0; col < 3; col++)
                            Expanded(
                              child: _buildCell(row, col, themeType, colors),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCell(
    int row,
    int col,
    AppThemeType themeType,
    AppColors colors,
  ) {
    final index = row * 3 + col;
    final value = widget.grid[row][col];
    final isWinning = widget.winningLine?.contains(index) ?? false;
    final isHighlighted = _highlightedCell == index;

    Color? background;
    if (isWinning) {
      background = colors.winHighlight.withValues(alpha: 0.25);
    } else if (isHighlighted) {
      background = colors.primary.withValues(alpha: 0.15);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onCellTap(index, value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: background,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          ),
          child: value == null
              ? const SizedBox.expand()
              : Padding(
                  key: ValueKey('$index-$value'),
                  padding: const EdgeInsets.all(14),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _SymbolPainter(
                      symbol: value,
                      themeType: themeType,
                      colors: colors,
                      isWinning: isWinning,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Séparateurs de la grille (2 lignes verticales + 2 horizontales).
class _GridPainter extends CustomPainter {
  const _GridPainter({required this.themeType, required this.colors});

  final AppThemeType themeType;
  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Color lineColor;
    switch (themeType) {
      case AppThemeType.cyber:
        lineColor = colors.primary;
      case AppThemeType.ember:
        lineColor = colors.secondary;
      case AppThemeType.nova:
        lineColor = colors.primary;
    }

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final lines = <List<Offset>>[
      [Offset(size.width / 3, 8), Offset(size.width / 3, size.height - 8)],
      [
        Offset(2 * size.width / 3, 8),
        Offset(2 * size.width / 3, size.height - 8),
      ],
      [Offset(8, size.height / 3), Offset(size.width - 8, size.height / 3)],
      [
        Offset(8, 2 * size.height / 3),
        Offset(size.width - 8, 2 * size.height / 3),
      ],
    ];

    // Glow pour les thèmes lumineux (cyber, nova).
    if (themeType != AppThemeType.ember) {
      final glowPaint = Paint()
        ..color = lineColor.withValues(alpha: 0.5)
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      for (final line in lines) {
        canvas.drawLine(line[0], line[1], glowPaint);
      }
    }

    for (final line in lines) {
      canvas.drawLine(line[0], line[1], paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.themeType != themeType;
}

/// Symbole X ou O, stylé selon le thème (couleurs de camp piece1 / piece2).
class _SymbolPainter extends CustomPainter {
  const _SymbolPainter({
    required this.symbol,
    required this.themeType,
    required this.colors,
    required this.isWinning,
  });

  final String symbol;
  final AppThemeType themeType;
  final AppColors colors;
  final bool isWinning;

  @override
  void paint(Canvas canvas, Size size) {
    final color = isWinning
        ? colors.winHighlight
        : (symbol == 'X' ? colors.piece1 : colors.piece2);

    final stroke = Paint()
      ..color = color
      ..strokeWidth = themeType == AppThemeType.ember ? 7 : 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Glow néon pour cyber et nova ; trait mat "gravé" pour ember.
    if (themeType != AppThemeType.ember) {
      final glow = Paint()
        ..color = color.withValues(alpha: 0.55)
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      _drawSymbol(canvas, size, glow);
    }

    _drawSymbol(canvas, size, stroke);
  }

  void _drawSymbol(Canvas canvas, Size size, Paint paint) {
    if (symbol == 'X') {
      canvas.drawLine(
        Offset(size.width * 0.15, size.height * 0.15),
        Offset(size.width * 0.85, size.height * 0.85),
        paint,
      );
      canvas.drawLine(
        Offset(size.width * 0.85, size.height * 0.15),
        Offset(size.width * 0.15, size.height * 0.85),
        paint,
      );
    } else {
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.shortestSide * 0.35,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SymbolPainter oldDelegate) =>
      oldDelegate.symbol != symbol ||
      oldDelegate.themeType != themeType ||
      oldDelegate.isWinning != isWinning;
}
