import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/categories_data.dart';
import '../../models/models.dart';

const _uuid = Uuid();

/// Full round state. Immutable; controller emits copies.
@immutable
class GameState {
  const GameState({
    this.players = const [],
    this.imposterCount = 1,
    this.selectedCategoryIds = const {},
    this.phase = GamePhase.idle,
    this.word,
    this.category,
    this.revealIndex = 0,
    this.cardRevealed = false,
    this.winner,
  });

  final List<Player> players;
  final int imposterCount;

  /// Empty set = "Mixed" (all categories).
  final Set<String> selectedCategoryIds;
  final GamePhase phase;
  final WordEntry? word;
  final GameCategory? category;
  final int revealIndex;
  final bool cardRevealed;
  final Winner? winner;

  Player get currentPlayer => players[revealIndex];
  bool get isLastReveal => revealIndex == players.length - 1;
  List<Player> get imposters => players.where((p) => p.isImposter).toList();
  bool get canStart => players.length >= 3 && imposterCount < players.length;

  GameState copyWith({
    List<Player>? players,
    int? imposterCount,
    Set<String>? selectedCategoryIds,
    GamePhase? phase,
    WordEntry? word,
    GameCategory? category,
    int? revealIndex,
    bool? cardRevealed,
    Winner? winner,
    bool clearWinner = false,
  }) =>
      GameState(
        players: players ?? this.players,
        imposterCount: imposterCount ?? this.imposterCount,
        selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
        phase: phase ?? this.phase,
        word: word ?? this.word,
        category: category ?? this.category,
        revealIndex: revealIndex ?? this.revealIndex,
        cardRevealed: cardRevealed ?? this.cardRevealed,
        winner: clearWinner ? null : (winner ?? this.winner),
      );
}

class GameController extends StateNotifier<GameState> {
  GameController() : super(GameState(players: _defaultPlayers()));

  final _rng = Random();

  static List<Player> _defaultPlayers() => List.generate(
        4,
        (i) => Player(id: _uuid.v4(), name: 'Player ${i + 1}'),
      );

  // ------------------------------------------------------------ setup

  void addPlayer() {
    if (state.players.length >= 20) return;
    state = state.copyWith(players: [
      ...state.players,
      Player(id: _uuid.v4(), name: 'Player ${state.players.length + 1}'),
    ]);
  }

  void removePlayer(String id) {
    if (state.players.length <= 3) return;
    final players = state.players.where((p) => p.id != id).toList();
    state = state.copyWith(
      players: players,
      imposterCount: min(state.imposterCount, max(1, players.length - 1)),
    );
  }

  void renamePlayer(String id, String name) {
    if (name.trim().isEmpty) return;
    state = state.copyWith(
      players: [
        for (final p in state.players) p.id == id ? p.copyWith(name: name.trim()) : p,
      ],
    );
  }

  void setImposterCount(int count) {
    state = state.copyWith(imposterCount: count.clamp(1, 3));
  }

  /// Toggles a category. Empty selection means "Mixed".
  void toggleCategory(String id) {
    final ids = {...state.selectedCategoryIds};
    ids.contains(id) ? ids.remove(id) : ids.add(id);
    state = state.copyWith(selectedCategoryIds: ids);
  }

  void selectMixed() => state = state.copyWith(selectedCategoryIds: {});

  // ------------------------------------------------------------ round flow

  /// Shuffle roles, pick word, enter reveal phase.
  void startGame() {
    if (!state.canStart) return;

    final pool = state.selectedCategoryIds.isEmpty
        ? allCategories
        : allCategories.where((c) => state.selectedCategoryIds.contains(c.id)).toList();
    final category = pool[_rng.nextInt(pool.length)];
    final word = category.words[_rng.nextInt(category.words.length)];

    // Assign imposters by shuffled index.
    final indices = List<int>.generate(state.players.length, (i) => i)..shuffle(_rng);
    final imposterIndices = indices.take(state.imposterCount).toSet();
    final players = [
      for (var i = 0; i < state.players.length; i++)
        state.players[i].copyWith(
          role: imposterIndices.contains(i) ? Role.imposter : Role.crewmate,
          votes: 0,
        ),
    ];

    state = state.copyWith(
      players: players,
      category: category,
      word: word,
      phase: GamePhase.reveal,
      revealIndex: 0,
      cardRevealed: false,
      clearWinner: true,
    );
  }

  void revealCard() => state = state.copyWith(cardRevealed: true);

  /// Hide card; advance to next player or to discussion.
  void hideAndNext() {
    if (state.isLastReveal) {
      state = state.copyWith(phase: GamePhase.discussion, cardRevealed: false);
    } else {
      state = state.copyWith(revealIndex: state.revealIndex + 1, cardRevealed: false);
    }
  }

  void goToVoting() => state = state.copyWith(phase: GamePhase.voting);

  void vote(String playerId, {int delta = 1}) {
    state = state.copyWith(players: [
      for (final p in state.players)
        p.id == playerId ? p.copyWith(votes: max(0, p.votes + delta)) : p,
    ]);
  }

  /// Crew wins if an imposter (co-)holds the highest vote count.
  void finishVoting() {
    final maxVotes = state.players.map((p) => p.votes).fold(0, max);
    final topVoted = state.players.where((p) => p.votes == maxVotes && maxVotes > 0);
    final caught = topVoted.any((p) => p.isImposter);
    state = state.copyWith(
      phase: GamePhase.results,
      winner: caught ? Winner.crew : Winner.imposters,
    );
  }

  /// Same players and settings, new word and roles.
  void playAgain() => startGame();

  /// Back to setup; keep players.
  void resetToIdle() => state = state.copyWith(phase: GamePhase.idle, clearWinner: true);
}

final gameProvider = StateNotifierProvider<GameController, GameState>((ref) => GameController());
