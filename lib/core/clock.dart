/// One clock for the whole app.
///
/// The home board asks what today is, and every question it asks - which card is
/// now, how much of the routine is done - comes from that answer. Read straight
/// from DateTime.now() the screen moves with the calendar, so a store frame is a
/// picture of the day it was shot. Reading it here lets a test freeze the day and
/// a capture be the same image every run.
///
/// A timestamp recorded when a card is ticked, a purchase is checked or an ad is
/// shown is a wall-clock fact and stays on DateTime.now(); those cannot move a
/// frame and putting them behind a test seam would make working code depend on
/// test plumbing.
class AppClock {
  AppClock._();

  static DateTime Function() _now = DateTime.now;

  static DateTime now() => _now();

  static void freeze(DateTime value) => _now = () => value;

  static void reset() => _now = DateTime.now;
}
