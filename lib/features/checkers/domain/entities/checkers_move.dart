import 'package:equatable/equatable.dart';

class CheckersMove extends Equatable {
  final String fromCell;
  final String toCell;
  final String? capturedCell;

  const CheckersMove({
    required this.fromCell,
    required this.toCell,
    this.capturedCell,
  });

  bool get isCapture => capturedCell != null;

  @override
  List<Object?> get props => [fromCell, toCell, capturedCell];
}
