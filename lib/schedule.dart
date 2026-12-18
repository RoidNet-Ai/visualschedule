import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

/// The app's data and its pure rules. No widgets here, so `flutter test` can
/// cover all of it.

int dayNumber(DateTime day) =>
    DateTime(day.year, day.month, day.day).difference(DateTime(1970)).inDays;

class PictureCard {
  const PictureCard({
    required this.id,
    required this.cat,
    required this.icon,
    required this.en,
    required this.ar,
  });

  final String id, cat, icon, en, ar;

  String label(String locale) => locale == 'ar' ? ar : en;

  factory PictureCard.fromJson(Map<String, dynamic> j) => PictureCard(
    id: j['id'] as String,
    cat: j['cat'] as String,
    icon: j['icon'] as String,
    en: j['en'] as String,
    ar: j['ar'] as String,
  );
}

class Routine {
  const Routine({
    required this.id,
    required this.icon,
    required this.en,
    required this.ar,
    required this.noteEn,
    required this.noteAr,
    required this.steps,
  });

  final String id, icon, en, ar, noteEn, noteAr;
  final List<String> steps;

  String title(String locale) => locale == 'ar' ? ar : en;
  String note(String locale) => locale == 'ar' ? noteAr : noteEn;

  factory Routine.fromJson(Map<String, dynamic> j) => Routine(
    id: j['id'] as String,
    icon: j['icon'] as String,
    en: j['en'] as String,
    ar: j['ar'] as String,
    noteEn: j['noteEn'] as String,
    noteAr: j['noteAr'] as String,
    steps: [for (final s in j['steps'] as List) s as String],
  );
}

class FirstThen {
  const FirstThen({required this.id, required this.first, required this.then});
  final String id, first, then;

  factory FirstThen.fromJson(Map<String, dynamic> j) => FirstThen(
    id: j['id'] as String,
    first: j['first'] as String,
    then: j['then'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'first': first, 'then': then};
}

class Library {
  const Library({
    required this.cards,
    required this.routines,
    required this.firstThen,
  });

  final List<PictureCard> cards;
  final List<Routine> routines;
  final List<FirstThen> firstThen;

  PictureCard? card(String? id) {
    for (final c in cards) {
      if (c.id == id) return c;
    }
    return null;
  }

  Routine? routine(String? id) {
    for (final r in routines) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// The cards of a routine, in order. A step that no longer resolves is
  /// dropped rather than crashing the board.
  List<PictureCard> stepsOf(Routine? routine) {
    if (routine == null) return const [];
    return [
      for (final id in routine.steps)
        if (card(id) != null) card(id)!,
    ];
  }

  List<PictureCard> inCategory(String cat) => [
    for (final c in cards)
      if (c.cat == cat) c,
  ];

  /// Free tier rule (Muhammad, 2026-12-18): 35% of every section, rounded
  /// to the nearest whole item inside that section. Routines are one
  /// section (30 of 85), first-then pairs are one section (47 of 133), and
  /// cards are 35% inside each of the 14 groups (228 of 652 in total), so
  /// no group is all-locked. Everything past the free slice is locked
  /// (fail-closed) until Pro or a rewarded unlock opens the library.
  static int freeCount(int total) => (total * 35 + 50) ~/ 100;

  int get freeRoutines => freeCount(routines.length);
  int get freeFirstThen => freeCount(firstThen.length);

  Map<String, int> get freeCardsByCategory => {
    for (final cat in {for (final c in cards) c.cat})
      cat: freeCount(inCategory(cat).length),
  };

  int get freeCards =>
      freeCardsByCategory.values.fold(0, (sum, n) => sum + n);

  bool routineIsFree(Routine routine) =>
      routines.indexOf(routine) < freeRoutines;

  bool cardIsFree(PictureCard card) =>
      inCategory(card.cat).indexOf(card) <
      (freeCardsByCategory[card.cat] ?? 0);

  bool firstThenIsFree(FirstThen pair) =>
      firstThen.indexOf(pair) < freeFirstThen;

  static Future<Library> load(AssetBundle bundle) async {
    final cards = jsonDecode(await bundle.loadString('assets/cards.json'))
        as Map<String, dynamic>;
    final routines = jsonDecode(await bundle.loadString('assets/routines.json'))
        as Map<String, dynamic>;
    return Library(
      cards: [
        for (final c in (cards['cards'] as List))
          PictureCard.fromJson(c as Map<String, dynamic>),
      ],
      routines: [
        for (final r in (routines['routines'] as List))
          Routine.fromJson(r as Map<String, dynamic>),
      ],
      firstThen: [
        for (final f in (routines['firstThen'] as List))
          FirstThen.fromJson(f as Map<String, dynamic>),
      ],
    );
  }
}

/// Everything the parent has set up, kept on the device.
class BoardState {
  const BoardState({
    this.childName = '',
    this.onboarded = false,
    this.routineId,
    this.done = const {},
    this.favourites = const {},
    this.boards = const [],
    this.streak = 0,
    this.lastDay = 0,
  });

  final String childName;
  final bool onboarded;
  final String? routineId;

  /// day number -> the cards ticked that day
  final Map<int, Set<String>> done;
  final Set<String> favourites;
  final List<FirstThen> boards;
  final int streak;
  final int lastDay;

  Set<String> doneOn(DateTime day) => done[dayNumber(day)] ?? const {};

  bool isDone(String cardId, DateTime day) => doneOn(day).contains(cardId);

  int doneCount(DateTime day, List<PictureCard> steps) =>
      steps.where((c) => isDone(c.id, day)).length;

  /// The first step not yet ticked: what the child is doing now.
  PictureCard? nowCard(DateTime day, List<PictureCard> steps) {
    for (final c in steps) {
      if (!isDone(c.id, day)) return c;
    }
    return null;
  }

  PictureCard? nextCard(DateTime day, List<PictureCard> steps) {
    var seenNow = false;
    for (final c in steps) {
      if (!isDone(c.id, day)) {
        if (seenNow) return c;
        seenNow = true;
      }
    }
    return null;
  }

  BoardState copyWith({
    String? childName,
    bool? onboarded,
    String? routineId,
    Map<int, Set<String>>? done,
    Set<String>? favourites,
    List<FirstThen>? boards,
    int? streak,
    int? lastDay,
  }) => BoardState(
    childName: childName ?? this.childName,
    onboarded: onboarded ?? this.onboarded,
    routineId: routineId ?? this.routineId,
    done: done ?? this.done,
    favourites: favourites ?? this.favourites,
    boards: boards ?? this.boards,
    streak: streak ?? this.streak,
    lastDay: lastDay ?? this.lastDay,
  );

  /// Ticking a card moves the streak once per day: a day later continues it,
  /// the same day leaves it, a gap restarts it at one.
  BoardState withDone(String cardId, DateTime now) {
    final today = dayNumber(now);
    final nextStreak = lastDay == today
        ? (streak == 0 ? 1 : streak)
        : (lastDay == today - 1 ? streak + 1 : 1);
    final daySet = {...doneOn(now), cardId};
    return copyWith(
      done: {...done, today: daySet},
      streak: nextStreak,
      lastDay: today,
    );
  }

  BoardState withUndone(String cardId, DateTime now) {
    final today = dayNumber(now);
    final daySet = {...doneOn(now)}..remove(cardId);
    return copyWith(done: {...done, today: daySet});
  }

  BoardState withRoutine(String id) => copyWith(routineId: id, onboarded: true);

  BoardState withFavourite(String cardId) => copyWith(
    favourites: favourites.contains(cardId)
        ? ({...favourites}..remove(cardId))
        : {...favourites, cardId},
  );

  BoardState withBoard(FirstThen board) =>
      copyWith(boards: [...boards, board]);

  BoardState withoutBoard(String id) =>
      copyWith(boards: [for (final b in boards) if (b.id != id) b]);

  BoardState resetDay(DateTime now) =>
      copyWith(done: {...done, dayNumber(now): <String>{}});

  String encode() => jsonEncode({
    'name': childName,
    'onboarded': onboarded,
    'routine': routineId,
    'done': {
      for (final e in done.entries) e.key.toString(): e.value.toList(),
    },
    'fav': favourites.toList(),
    'boards': [for (final b in boards) b.toJson()],
    'streak': streak,
    'lastDay': lastDay,
  });

  factory BoardState.decode(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final done = <int, Set<String>>{};
    final rawDone = j['done'] as Map? ?? const {};
    for (final entry in rawDone.entries) {
      final day = int.tryParse(entry.key.toString());
      if (day == null) continue;
      done[day] = {...(entry.value as List).cast<String>()};
    }
    return BoardState(
      childName: j['name'] as String? ?? '',
      onboarded: j['onboarded'] as bool? ?? false,
      routineId: j['routine'] as String?,
      done: done,
      favourites: {...(j['fav'] as List? ?? const []).cast<String>()},
      boards: [
        for (final b in (j['boards'] as List? ?? const []))
          FirstThen.fromJson(b as Map<String, dynamic>),
      ],
      streak: j['streak'] as int? ?? 0,
      lastDay: j['lastDay'] as int? ?? 0,
    );
  }
}
