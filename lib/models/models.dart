import 'package:flutter/material.dart';

/// Word difficulty. Affects imposter blending challenge.
enum Difficulty { easy, medium, hard }

/// One secret-word entry inside a category.
@immutable
class WordEntry {
  const WordEntry(this.title, this.hint, this.difficulty);

  /// Secret word shown to crewmates.
  final String title;

  /// Vague clue shown to imposters so they can blend in.
  final String hint;
  final Difficulty difficulty;
}

/// A themed word pack.
@immutable
class GameCategory {
  const GameCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.words,
  });

  final String id;
  final String name;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final List<WordEntry> words;
}

/// Assigned role for one round.
enum Role { crewmate, imposter }

/// A participant. Immutable; copyWith for updates.
@immutable
class Player {
  const Player({required this.id, required this.name, this.role = Role.crewmate, this.votes = 0});

  final String id;
  final String name;
  final Role role;
  final int votes;

  bool get isImposter => role == Role.imposter;

  Player copyWith({String? name, Role? role, int? votes}) =>
      Player(id: id, name: name ?? this.name, role: role ?? this.role, votes: votes ?? this.votes);
}

/// Where we are in a round.
enum GamePhase { idle, reveal, discussion, voting, results }

/// Who won.
enum Winner { crew, imposters }
