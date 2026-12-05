/// Immutable state of one card in the memory game deck.
class MemoryCardState {
  const MemoryCardState({
    required this.pairId,
    required this.position,
    this.isFaceUp = false,
    this.isMatched = false,
  });

  final String pairId;
  final int position;
  final bool isFaceUp;
  final bool isMatched;

  MemoryCardState copyWith({bool? isFaceUp, bool? isMatched}) {
    return MemoryCardState(
      pairId: pairId,
      position: position,
      isFaceUp: isFaceUp ?? this.isFaceUp,
      isMatched: isMatched ?? this.isMatched,
    );
  }
}
