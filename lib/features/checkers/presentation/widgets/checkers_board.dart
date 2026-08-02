import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/theme/theme_model.dart';

/// Plateau de dames, purement visuel : l'état des pièces est fourni par le
/// parent sous forme de map `'r{row}c{col}' -> code`.
///
/// Codes pièce : 'w' / 'b' = pion (piece1 / piece2 du thème),
/// 'W' / 'B' = dame (couronne).
///
/// - Case sélectionnée : bordure accent.
/// - Cases de coup valide : pastille verte semi-transparente.
/// - Pièces de [mandatoryCaptures] : glow accent pulsé (prise obligatoire)
///   tant qu'elles ne sont pas sélectionnées.
/// - Déplacement : AnimatedPositioned 300 ms ; prise : fondu 200 ms.
class CheckersBoard extends StatefulWidget {
  const CheckersBoard({
    super.key,
    required this.pieces,
    this.selectedCell,
    this.validMoves = const [],
    this.mandatoryCaptures = const [],
    required this.onPieceTapped,
    required this.onMoveTapped,
    this.boardSize = 10,
  });

  /// Position -> code pièce ('w', 'b', 'W', 'B').
  final Map<String, String> pieces;

  /// Case de la pièce sélectionnée ('r{row}c{col}'), ou null.
  final String? selectedCell;

  /// Cases de destination valides pour la pièce sélectionnée.
  final List<String> validMoves;

  /// Cases des pièces obligées de manger (glow pulsé).
  final List<String> mandatoryCaptures;

  final void Function(String cell) onPieceTapped;
  final void Function(String cell) onMoveTapped;

  /// Nombre de cases par côté (10 = dames internationales).
  final int boardSize;

  @override
  State<CheckersBoard> createState() => _CheckersBoardState();
}

/// Pièce suivie en interne avec un id stable, pour animer les déplacements
/// (AnimatedPositioned a besoin d'une clé qui survit au changement de case).
class _Piece {
  _Piece({required this.id, required this.cell, required this.code});

  final int id;
  String cell;
  String code;
}

class _CapturedPiece {
  const _CapturedPiece({required this.id, required this.cell, required this.code});

  final int id;
  final String cell;
  final String code;
}

class _CheckersBoardState extends State<CheckersBoard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  final List<_Piece> _pieces = [];
  final List<_CapturedPiece> _captured = [];
  final List<Timer> _timers = [];
  int _nextId = 0;

  @override
  void initState() {
    super.initState();
    // Pulse du glow "prise obligatoire" : 800 ms aller-retour.
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    widget.pieces.forEach((cell, code) {
      _pieces.add(_Piece(id: _nextId++, cell: cell, code: code));
    });
  }

  @override
  void didUpdateWidget(CheckersBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPieces();
  }

  /// Rapproche l'état interne de la nouvelle map :
  /// case disparue + case apparue de même couleur = déplacement (animé),
  /// case disparue seule = prise (fondu), case apparue seule = nouvelle pièce.
  void _syncPieces() {
    final current = {for (final p in _pieces) p.cell: p};
    final removed = <_Piece>[];
    final added = <String>[];

    for (final piece in _pieces) {
      final newCode = widget.pieces[piece.cell];
      if (newCode == null) {
        removed.add(piece);
      } else {
        piece.code = newCode; // promotion éventuelle ('w' -> 'W')
      }
    }
    for (final cell in widget.pieces.keys) {
      if (!current.containsKey(cell)) {
        added.add(cell);
      }
    }

    for (final cell in List<String>.from(added)) {
      final code = widget.pieces[cell]!;
      final matchIndex = removed.indexWhere(
        (p) => p.code.toLowerCase() == code.toLowerCase(),
      );
      if (matchIndex != -1) {
        // Déplacement : la pièce garde son id, AnimatedPositioned anime.
        final piece = removed.removeAt(matchIndex);
        piece.cell = cell;
        piece.code = code;
        added.remove(cell);
      } else {
        _pieces.add(_Piece(id: _nextId++, cell: cell, code: code));
        added.remove(cell);
      }
    }

    // Pièces restantes : prises, animées en fondu puis retirées.
    for (final piece in removed) {
      _pieces.remove(piece);
      final capture = _CapturedPiece(
        id: piece.id,
        cell: piece.cell,
        code: piece.code,
      );
      _captured.add(capture);
      final timer = Timer(const Duration(milliseconds: 220), () {
        if (mounted) setState(() => _captured.remove(capture));
      });
      _timers.add(timer);
    }

    setState(() {});
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _glowController.dispose();
    super.dispose();
  }

  static (int, int) _parseCell(String cell) {
    final match = RegExp(r'^r(\d+)c(\d+)$').firstMatch(cell);
    if (match == null) return (0, 0);
    return (int.parse(match.group(1)!), int.parse(match.group(2)!));
  }

  void _onCellTap(String cell) {
    if (widget.pieces.containsKey(cell)) {
      widget.onPieceTapped(cell);
    } else if (widget.validMoves.contains(cell)) {
      widget.onMoveTapped(cell);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, AppThemeType>(
      builder: (context, themeType) {
        final colors = AppColors.of(themeType);
        final size = widget.boardSize;

        return AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cellSize = constraints.maxWidth / size;

              return Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: colors.boardBorder.withValues(alpha: 0.7),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.15),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Stack(
                    children: [
                      // Damier + interactions par case.
                      Column(
                        children: [
                          for (var row = 0; row < size; row++)
                            Expanded(
                              child: Row(
                                children: [
                                  for (var col = 0; col < size; col++)
                                    Expanded(
                                      child: _buildSquare(row, col, colors),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      // Pièces prises : fondu de disparition (200 ms).
                      for (final capture in _captured)
                        _positioned(
                          capture.cell,
                          cellSize,
                          key: ValueKey('captured-${capture.id}'),
                          animated: false,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 1.0, end: 0.0),
                            duration: const Duration(milliseconds: 200),
                            builder: (context, opacity, child) =>
                                Opacity(opacity: opacity, child: child),
                            child: _PieceDisc(
                              code: capture.code,
                              colors: colors,
                              glow: null,
                            ),
                          ),
                        ),
                      // Pièces en jeu : déplacement animé (300 ms).
                      for (final piece in _pieces)
                        _positioned(
                          piece.cell,
                          cellSize,
                          key: ValueKey('piece-${piece.id}'),
                          animated: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _onCellTap(piece.cell),
                            child: _PieceDisc(
                              code: piece.code,
                              colors: colors,
                              glow: widget.mandatoryCaptures
                                          .contains(piece.cell) &&
                                      widget.selectedCell != piece.cell
                                  ? _glowController
                                  : null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _positioned(
    String cell,
    double cellSize, {
    required Key key,
    required bool animated,
    required Widget child,
  }) {
    final (row, col) = _parseCell(cell);
    final left = col * cellSize;
    final top = row * cellSize;

    if (!animated) {
      return Positioned(
        key: key,
        left: left,
        top: top,
        width: cellSize,
        height: cellSize,
        child: child,
      );
    }
    return AnimatedPositioned(
      key: key,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      left: left,
      top: top,
      width: cellSize,
      height: cellSize,
      child: child,
    );
  }

  Widget _buildSquare(int row, int col, AppColors colors) {
    final cell = 'r${row}c$col';
    final isDark = (row + col).isOdd;
    final isSelected = widget.selectedCell == cell;
    final isValidMove = widget.validMoves.contains(cell);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _onCellTap(cell),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? colors.boardDark : colors.boardLight,
          border: isSelected
              ? Border.all(color: colors.accent, width: 3)
              : null,
        ),
        child: isValidMove
            ? Center(
                child: FractionallySizedBox(
                  widthFactor: 0.35,
                  heightFactor: 0.35,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.55),
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

/// Pion ou dame : cercle ombré piece1/piece2, couronne pour la dame,
/// glow accent pulsé si prise obligatoire.
class _PieceDisc extends StatelessWidget {
  const _PieceDisc({
    required this.code,
    required this.colors,
    required this.glow,
  });

  final String code;
  final AppColors colors;

  /// Animation du pulse "prise obligatoire", ou null si pas de glow.
  final Animation<double>? glow;

  @override
  Widget build(BuildContext context) {
    final isKing = code == code.toUpperCase();
    final color = code.toLowerCase() == 'w' ? colors.piece1 : colors.piece2;

    final disc = Padding(
      padding: const EdgeInsets.all(5),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: isKing
            ? Center(
                child: FractionallySizedBox(
                  widthFactor: 0.6,
                  heightFactor: 0.6,
                  child: FittedBox(
                    child: Icon(
                      Icons.workspace_premium,
                      color: colors.background,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );

    final pulse = glow;
    if (pulse == null) return disc;

    // Glow accent : spreadRadius 0 -> 8, blurRadius 4 -> 16.
    return AnimatedBuilder(
      animation: pulse,
      builder: (context, child) {
        final t = pulse.value;
        return Container(
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: colors.accent.withValues(alpha: 0.6 + 0.3 * t),
                spreadRadius: 8 * t,
                blurRadius: 4 + 12 * t,
              ),
            ],
          ),
          child: child,
        );
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: isKing
            ? Center(
                child: FractionallySizedBox(
                  widthFactor: 0.6,
                  heightFactor: 0.6,
                  child: FittedBox(
                    child: Icon(
                      Icons.workspace_premium,
                      color: colors.background,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
