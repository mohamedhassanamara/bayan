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
    ..journal = j['journal'] as String? ?? ''
    ..part = j['part'] as int? ?? 0
    ..check = CheckDraft.fromJson(j['check'] as Map<String, dynamic>? ?? const {})
    ..challenged = j['challenged'] as bool? ?? false;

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

  /// Where the learner is inside a stage that shows one thing at a time.
  int part = 0;
  CheckDraft check = CheckDraft();
  bool challenged = false;

  Map<String, dynamic> toJson() => {
    'stage': stage, 'reached': reached, 'round': round, 'placed': placed, 'slips': slips, 'seconds': seconds, 'ordered': ordered, 'level': level,
    'filled': {for (final e in filled.entries) '${e.key}': e.value}, 'levelSlips': levelSlips,
    'ratings': {for (final e in ratings.entries) '${e.key}': e.value.name}, 'prayer': prayer, 'actions': actions, 'journal': journal,
    'part': part, 'check': check.toJson(), 'challenged': challenged,
  };
}

/// The check of one ayah: matching, then choosing the meaning.
class CheckDraft {
  CheckDraft();
  factory CheckDraft.fromJson(Map<String, dynamic> j) => CheckDraft()
    ..attempt = j['attempt'] as int? ?? 0
    ..matched = (j['matched'] as List? ?? const []).cast<int>().toList()
    ..slips = j['slips'] as int? ?? 0
    ..matchDone = j['matchDone'] as bool? ?? false
    ..tried = (j['tried'] as List? ?? const []).cast<int>().toList()
    ..done = j['done'] as bool? ?? false
    ..passed = j['passed'] as bool? ?? false;
  int attempt = 0, slips = 0;
  List<int> matched = [], tried = [];
  bool matchDone = false, done = false, passed = false;

  /// Other questions, from the start.
  void restart() {
    attempt++;
    slips = 0;
    matched = [];
    tried = [];
    matchDone = done = passed = false;
  }

  Map<String, dynamic> toJson() => {'attempt': attempt, 'matched': matched, 'slips': slips, 'matchDone': matchDone, 'tried': tried, 'done': done, 'passed': passed};
}
