/// One side of the memory game: a calm, recognizable figure.
class MemoryPair {
  const MemoryPair({
    required this.id,
    required this.label,
    required this.assetPath,
  });

  final String id;
  final String label;
  final String assetPath;
}

/// The six figures of "Encontre os Pares". The deck size derives from this
/// catalog, never from a fixed number in the game logic.
const List<MemoryPair> memoryPairs = <MemoryPair>[
  MemoryPair(id: 'sol', label: 'Sol', assetPath: 'assets/images/memory/sol.svg'),
  MemoryPair(
    id: 'gato',
    label: 'Gato',
    assetPath: 'assets/images/memory/gato.svg',
  ),
  MemoryPair(
    id: 'peixe',
    label: 'Peixe',
    assetPath: 'assets/images/memory/peixe.svg',
  ),
  MemoryPair(
    id: 'maca',
    label: 'Maçã',
    assetPath: 'assets/images/memory/maca.svg',
  ),
  MemoryPair(
    id: 'casa',
    label: 'Casa',
    assetPath: 'assets/images/memory/casa.svg',
  ),
  MemoryPair(
    id: 'flor',
    label: 'Flor',
    assetPath: 'assets/images/memory/flor.svg',
  ),
];
