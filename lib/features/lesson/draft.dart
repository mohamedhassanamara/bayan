import '../../domain/srs.dart';

/// Everything a half-finished lesson needs to continue exactly where it was.
class LessonDraft {
  LessonDraft();
  factory LessonDraft.fromJson(Map<String, dynamic> j) => LessonDraft()
    ..stage = j['stage'] as int? ?? 0
    ..reached = j['reached'] as int? ?? 0
    ..round = j['round'] as int? ?? 0
    ..placed = (j['placed'] as List? ?? const []).cast<int>().toList()
    ..slips = j['slips'] as int? ?? 0
    ..seconds = j['seconds'] as int? ?? 0
    ..ordered = j['ordered'] as bool? ?? false
    ..level = j['level'] as int? ?? 0
    ..filled = {for (final e in (j['filled'] as Map? ?? const {}).entries) int.parse(e.key as String): e.value as int}
    ..levelSlips = j['levelSlips'] as int? ?? 0
    ..ratings = {for (final e in (j['ratings'] as Map? ?? const {}).entries) int.parse(e.key as String): Rating.values.byName(e.value as String)}
    ..prayer = j['prayer'] as String?
    ..actions = (j['actions'] as List? ?? const []).cast<String>().toList()
    ..journal = j['journal'] as String? ?? '';

  int stage = 0, reached = 0;
  int round = 0, slips = 0, seconds = 0;
  List<int> placed = [];
  bool ordered = false;

  /// Index into the four fading levels.
  int level = 0, levelSlips = 0;
  Map<int, int> filled = {};
  Map<int, Rating> ratings = {};
  String? prayer;
  List<String> actions = [];
  String journal = '';

  Map<String, dynamic> toJson() => {
    'stage': stage, 'reached': reached, 'round': round, 'placed': placed, 'slips': slips, 'seconds': seconds, 'ordered': ordered, 'level': level,
    'filled': {for (final e in filled.entries) '${e.key}': e.value}, 'levelSlips': levelSlips,
    'ratings': {for (final e in ratings.entries) '${e.key}': e.value.name}, 'prayer': prayer, 'actions': actions, 'journal': journal,
  };
}
