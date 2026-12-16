import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:visualschedule/schedule.dart';

void main() {
  final rawCards = jsonDecode(File('assets/cards.json').readAsStringSync())
      as Map<String, dynamic>;
  final rawRoutines = jsonDecode(File('assets/routines.json').readAsStringSync())
      as Map<String, dynamic>;
  final cards = [
    for (final c in (rawCards['cards'] as List))
      PictureCard.fromJson(c as Map<String, dynamic>),
  ];
  final routines = [
    for (final r in (rawRoutines['routines'] as List))
      Routine.fromJson(r as Map<String, dynamic>),
  ];
  final pairs = [
    for (final f in (rawRoutines['firstThen'] as List))
      FirstThen.fromJson(f as Map<String, dynamic>),
  ];
  final library = Library(cards: cards, routines: routines, firstThen: pairs);

  group('content', () {
    test('has the number of cards and routines the listing claims', () {
      expect(cards.length, greaterThanOrEqualTo(363));
      expect(routines.length, greaterThanOrEqualTo(23));
      expect(pairs.length, greaterThanOrEqualTo(30));
    });

    test('every card carries both languages', () {
      for (final c in cards) {
        expect(c.en.trim(), isNotEmpty, reason: c.id);
        expect(c.ar.trim(), isNotEmpty, reason: c.id);
      }
    });

    test('every routine step resolves to a card', () {
      for (final r in routines) {
        expect(r.steps, isNotEmpty, reason: r.id);
        for (final id in r.steps) {
          expect(library.card(id), isNotNull, reason: '${r.id} -> $id');
        }
      }
    });

    test('every first-then pair resolves to two cards', () {
      for (final p in pairs) {
        expect(library.card(p.first), isNotNull, reason: p.id);
        expect(library.card(p.then), isNotNull, reason: p.id);
      }
    });

    test('card ids are unique', () {
      expect(cards.map((c) => c.id).toSet().length, cards.length);
    });
  });

  group('board', () {
    final routine = routines.first;
    final steps = library.stepsOf(routine);
    final day = DateTime(2026, 1, 12);

    test('a routine resolves its steps in order', () {
      expect(steps.length, routine.steps.length);
      expect(steps.first.id, routine.steps.first);
    });

    test('now moves forward as cards are ticked', () {
      var state = const BoardState();
      expect(state.nowCard(day, steps)!.id, steps.first.id);
      expect(state.nextCard(day, steps)!.id, steps[1].id);
      state = state.withDone(steps.first.id, day);
      expect(state.nowCard(day, steps)!.id, steps[1].id);
      expect(state.doneCount(day, steps), 1);
    });

    test('ticks belong to their own day', () {
      final state = const BoardState().withDone(steps.first.id, day);
      expect(state.isDone(steps.first.id, day), isTrue);
      expect(state.isDone(steps.first.id, DateTime(2026, 1, 13)), isFalse);
    });

    test('a tick can be taken back', () {
      final state = const BoardState()
          .withDone(steps.first.id, day)
          .withUndone(steps.first.id, day);
      expect(state.isDone(steps.first.id, day), isFalse);
    });

    test('the streak continues a day later and restarts after a gap', () {
      final base = const BoardState(streak: 3, lastDay: 10);
      expect(base.withDone('c001', DateTime(1970, 1, 12)).streak, 4);
      expect(base.withDone('c001', DateTime(1970, 1, 11)).streak, 3);
      expect(base.withDone('c001', DateTime(1970, 1, 15)).streak, 1);
    });

    test('favourites toggle', () {
      final state = const BoardState().withFavourite('c002');
      expect(state.favourites, {'c002'});
      expect(state.withFavourite('c002').favourites, isEmpty);
    });

    test('saved boards add and remove', () {
      const pair = FirstThen(id: 'b1', first: 'c001', then: 'c002');
      final state = const BoardState().withBoard(pair);
      expect(state.boards.length, 1);
      expect(state.withoutBoard('b1').boards, isEmpty);
    });

    test('resetting the day clears today only', () {
      final state = const BoardState()
          .withDone('c001', day)
          .withDone('c002', DateTime(2026, 1, 11))
          .resetDay(day);
      expect(state.doneOn(day), isEmpty);
      expect(state.doneOn(DateTime(2026, 1, 11)), contains('c002'));
    });

    test('survives a save and a load', () {
      final state = const BoardState(childName: 'Adam', onboarded: true)
          .withRoutine('bedtime')
          .withDone('c001', day)
          .withFavourite('c003')
          .withBoard(const FirstThen(id: 'b1', first: 'c001', then: 'c002'));
      final back = BoardState.decode(state.encode());
      expect(back.childName, 'Adam');
      expect(back.routineId, 'bedtime');
      expect(back.doneOn(day), {'c001'});
      expect(back.favourites, {'c003'});
      expect(back.boards.single.then, 'c002');
    });
  });
}
