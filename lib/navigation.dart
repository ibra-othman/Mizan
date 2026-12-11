/// The number of every screen in the prototype.
///
/// `mzScreens` in `main.dart` holds exactly one widget per number below, in
/// this order, and [count] is how many there are. The sidebar, the login screen
/// and every `go(...)` call name a screen from here instead of typing a raw
/// number, so a number can never point past the end of the list. That is what
/// crashed the 12:50 AM build: the settings entry carried 18 while the list of
/// screens ended at 17.
abstract final class MzIdx {
  static const int login = 0;
  static const int dashboard = 1;
  static const int transactions = 2; // add transaction + the ledger
  static const int budget = 3;
  static const int reports = 4;
  static const int investment = 5;
  static const int family = 6;
  static const int voice = 7;
  static const int whatIf = 8;
  static const int business = 9;
  static const int assistant = 10;
  static const int twoAccounts = 11;
  static const int bills = 12;
  static const int goals = 13;
  static const int sharing = 14;
  static const int privacy = 15;
  static const int transfer = 16;
  static const int settings = 17;

  /// One more than the highest valid number: every screen number is < count.
  static const int count = 18;

  /// The six destinations pinned to the top of the sidebar, in display order.
  static const List<int> primary = <int>[
    dashboard,
    transactions,
    budget,
    investment,
    reports,
    settings,
  ];
}
