import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/entities/activity.dart';
import '../models/entities/activity_session.dart';
import '../models/entities/memory_card_state.dart';
import '../models/entities/memory_pair.dart';
import '../models/entities/sensory_preferences.dart';
import '../models/repositories/activity_repository.dart';
import '../models/repositories/activity_session_repository.dart';

enum ActivitySessionStatus {
  idle,
  loading,
  preview,
  ready,
  completed,
  notFound,
  failure,
}

/// Feedback shown after two cards are turned in the memory game.
enum MemoryFeedbackKind { none, match, mismatch }

/// Loads the route's activity through `ActivityRepository` and owns one session's steps.
///
/// The "Encontre os Pares" activity (`activityId == 'pares'`) is a memory
/// game instead of a step flow: progress counts found pairs, and the session
/// records attempts and correct answers (variant B, PRODUCT.md §11.5).
class ActivitySessionViewModel extends ChangeNotifier {
  ActivitySessionViewModel({
    required this.activityRepository,
    required this.activityId,
    this.activitySessionRepository,
    DateTime Function()? now,
    Random? random,
    Future<void> Function(Duration)? delay,
  }) : _now = now ?? (() => DateTime.now().toUtc()),
       _random = random ?? Random(),
       _delay = delay ?? Future.delayed;

  final ActivityRepository activityRepository;
  final String activityId;

  /// Optional persistence for finished sessions (ADR-0014). The contract,
  /// never the implementation, is injected so tests can use a fake.
  final ActivitySessionRepository? activitySessionRepository;
  final DateTime Function() _now;
  final Random _random;
  final Future<void> Function(Duration) _delay;

  ActivitySessionStatus _status = ActivitySessionStatus.idle;
  Activity? _activity;
  ActivitySession? _session;
  String? _errorMessage;
  int _completedSteps = 0;
  DateTime? _startedAt;
  bool _disposed = false;
  int _loadGeneration = 0;

  AnimationMode _animationMode = AnimationMode.reduced;
  List<MemoryCardState> _deck = const <MemoryCardState>[];
  int _matchedPairs = 0;
  int _attempts = 0;
  int _correctAnswers = 0;
  int? _firstFlippedIndex;
  String? _lastMatchedPairId;
  bool _isComparing = false;
  bool _isPreviewCountingDown = false;
  MemoryFeedbackKind _feedbackKind = MemoryFeedbackKind.none;

  ActivitySessionStatus get status => _status;
  Activity? get activity => _activity;
  ActivitySession? get session => _session;
  String? get errorMessage => _errorMessage;

  /// True only for the memory game; every other activity keeps the step flow.
  bool get isMemoryGame => _activity?.id == 'pares';

  /// Steps mean pairs in the memory game, instructions elsewhere.
  int get completedSteps => isMemoryGame ? _matchedPairs : _completedSteps;
  int get totalSteps => isMemoryGame ? totalPairs : _activity?.instructions.length ?? 0;
  bool get isLastStep =>
      !isMemoryGame && totalSteps > 0 && _completedSteps == totalSteps - 1;
  double get progress => totalSteps == 0 ? 0 : completedSteps / totalSteps;

  List<MemoryCardState> get deck => List<MemoryCardState>.unmodifiable(_deck);
  int get totalPairs => memoryPairs.length;
  int get matchedPairs => _matchedPairs;
  int get attempts => _attempts;
  int get correctAnswers => _correctAnswers;
  bool get isComparing => _isComparing;
  bool get isPreviewCountingDown => _isPreviewCountingDown;
  MemoryFeedbackKind get feedbackKind => _feedbackKind;
  AnimationMode get animationMode => _animationMode;

  String? get feedbackMessage {
    return switch (_feedbackKind) {
      MemoryFeedbackKind.match => _matchMessage,
      MemoryFeedbackKind.mismatch =>
        'São diferentes. Tudo bem, vamos tentar de novo.',
      MemoryFeedbackKind.none => null,
    };
  }

  String? get _matchMessage {
    final pairId = _lastMatchedPairId;
    if (pairId == null) return null;
    final pair = memoryPairs
        .where((candidate) => candidate.id == pairId)
        .firstOrNull;
    if (pair == null) return null;
    return 'Você encontrou um par! É o ${pair.label}.';
  }

  /// Flip animation length for the effective animation mode.
  Duration get flipDuration {
    return switch (_animationMode) {
      AnimationMode.normal => const Duration(milliseconds: 300),
      AnimationMode.reduced => const Duration(milliseconds: 150),
      AnimationMode.disabled => Duration.zero,
    };
  }

  /// Still time after two different cards, before they turn back down.
  Duration get mismatchPause {
    return switch (_animationMode) {
      AnimationMode.normal => const Duration(milliseconds: 900),
      AnimationMode.reduced => const Duration(milliseconds: 600),
      AnimationMode.disabled => const Duration(milliseconds: 700),
    };
  }

  Duration get elapsed {
    final startedAt = _startedAt;
    if (startedAt == null) return Duration.zero;
    return (_session?.finishedAt ?? _now()).difference(startedAt);
  }

  String? get currentInstruction {
    final instructions = _activity?.instructions;
    if (instructions == null || instructions.isEmpty) return null;
    if (isMemoryGame) return instructions.first;
    if (_completedSteps >= instructions.length) return null;
    return instructions[_completedSteps];
  }

  void setAnimationMode(AnimationMode mode) {
    if (mode == _animationMode) return;
    _animationMode = mode;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    final generation = ++_loadGeneration;
    _status = ActivitySessionStatus.loading;
    _errorMessage = null;
    _session = null;
    _completedSteps = 0;
    _startedAt = null;
    _resetGame();
    notifyListeners();

    try {
      final activity = await activityRepository.getActivityById(activityId);
      if (!_isCurrent(generation)) return;
      if (activity == null || activity.instructions.isEmpty) {
        _activity = null;
        _status = ActivitySessionStatus.notFound;
        notifyListeners();
        return;
      }
      _activity = activity;
      if (isMemoryGame) {
        _buildDeck();
        _status = ActivitySessionStatus.preview;
      } else {
        _startedAt = _now();
        _status = ActivitySessionStatus.ready;
      }
    } catch (_) {
      if (!_isCurrent(generation)) return;
      _activity = null;
      _status = ActivitySessionStatus.failure;
      _errorMessage = 'Ops, não conseguimos preparar a atividade. Tente novamente em instantes.';
      notifyListeners();
      return;
    }
    notifyListeners();
  }

  void startAfterPreview() {
    if (_disposed || _status != ActivitySessionStatus.preview ||
        _isPreviewCountingDown) {
      return;
    }
    final generation = _loadGeneration;
    _isPreviewCountingDown = true;
    notifyListeners();
    unawaited(_delay(const Duration(seconds: 3)).then((_) {
      if (_isCurrent(generation)) startMemoryGame();
    }));
  }

  void startMemoryGame() {
    if (_disposed || _status != ActivitySessionStatus.preview) return;
    _deck = List.unmodifiable(
      _deck.map((card) => card.copyWith(isFaceUp: false)),
    );
    _isPreviewCountingDown = false;
    _startedAt = _now();
    _status = ActivitySessionStatus.ready;
    notifyListeners();
  }

  void advanceStep() {
    if (isMemoryGame) return;
    if (_status != ActivitySessionStatus.ready || _session != null) return;
    final instructions = _activity?.instructions;
    if (instructions == null || _completedSteps >= instructions.length) return;

    _completedSteps += 1;
    if (_completedSteps >= instructions.length) _completeSession();
    notifyListeners();
  }

  /// Turns one card. Ignored unless the game is ready for a new flip.
  void flipCard(int index) {
    if (_status != ActivitySessionStatus.ready) return;
    if (!isMemoryGame || _isComparing) return;
    if (index < 0 || index >= _deck.length) return;
    final card = _deck[index];
    if (card.isFaceUp || card.isMatched) return;
    if (_firstFlippedIndex == index) return;

    _turnFaceUp(index);
    final firstIndex = _firstFlippedIndex;
    if (firstIndex == null) {
      _firstFlippedIndex = index;
      _feedbackKind = MemoryFeedbackKind.none;
      notifyListeners();
      return;
    }

    _attempts += 1;
    final firstCard = _deck[firstIndex];
    if (firstCard.pairId == card.pairId) {
      _markMatched(firstIndex, index);
      if (_matchedPairs == totalPairs) {
        _completeSession();
      }
      notifyListeners();
      return;
    }

    _isComparing = true;
    _feedbackKind = MemoryFeedbackKind.mismatch;
    notifyListeners();
    final generation = _loadGeneration;
    unawaited(
      _delay(mismatchPause).then((_) {
        if (!_isCurrent(generation)) return;
        _turnFaceDown(firstIndex);
        _turnFaceDown(index);
        _firstFlippedIndex = null;
        _isComparing = false;
        _feedbackKind = MemoryFeedbackKind.none;
        notifyListeners();
      }),
    );
  }

  void _turnFaceUp(int index) {
    _deck = _replaceCard(index, _deck[index].copyWith(isFaceUp: true));
  }

  void _turnFaceDown(int index) {
    _deck = _replaceCard(index, _deck[index].copyWith(isFaceUp: false));
  }

  List<MemoryCardState> _replaceCard(int index, MemoryCardState card) {
    final deck = List<MemoryCardState>.of(_deck);
    deck[index] = card;
    return List<MemoryCardState>.unmodifiable(deck);
  }

  void _markMatched(int firstIndex, int secondIndex) {
    _deck = _replaceCard(
      firstIndex,
      _deck[firstIndex].copyWith(isMatched: true),
    );
    _deck = _replaceCard(
      secondIndex,
      _deck[secondIndex].copyWith(isMatched: true),
    );
    _matchedPairs += 1;
    _correctAnswers += 1;
    _lastMatchedPairId = _deck[firstIndex].pairId;
    _feedbackKind = MemoryFeedbackKind.match;
    _firstFlippedIndex = null;
  }

  void _buildDeck() {
    final cards = <MemoryCardState>[];
    for (final pair in memoryPairs) {
      cards.add(MemoryCardState(pairId: pair.id, position: cards.length));
      cards.add(MemoryCardState(pairId: pair.id, position: cards.length));
    }
    cards.shuffle(_random);
    _deck = List<MemoryCardState>.unmodifiable(
      cards.indexed.map((entry) {
        final card = entry.$2;
        return MemoryCardState(
          pairId: card.pairId,
          position: entry.$1,
          isFaceUp: true,
        );
      }).toList(),
    );
  }

  void _resetGame() {
    _deck = const <MemoryCardState>[];
    _matchedPairs = 0;
    _attempts = 0;
    _correctAnswers = 0;
    _firstFlippedIndex = null;
    _lastMatchedPairId = null;
    _isComparing = false;
    _isPreviewCountingDown = false;
    _feedbackKind = MemoryFeedbackKind.none;
  }

  void _completeSession() {
    final startedAt = _startedAt ?? _now();
    _session = ActivitySession(
      activity: _activity!,
      startedAt: startedAt,
      finishedAt: _now(),
      totalSteps: totalSteps,
      completedSteps: completedSteps,
      attempts: isMemoryGame ? _attempts : null,
      correctAnswers: isMemoryGame ? _correctAnswers : null,
      totalQuestions: isMemoryGame ? totalPairs : null,
    );
    _status = ActivitySessionStatus.completed;
    // Fire-and-forget: persisting never changes the status and never
    // shows an error; a failed save must not regress the flow.
    final repository = activitySessionRepository;
    if (repository != null) {
      unawaited(
        repository.save(_session!).catchError((Object _) {}),
      );
    }
  }

  bool _isCurrent(int generation) =>
      !_disposed && generation == _loadGeneration;
}
