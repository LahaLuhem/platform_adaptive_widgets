/// What the generator refuses in a table.
enum TableProblem({required final String meaning}) {
  unreadable(meaning: "isn't written as literals the generator can read"),
  borrowedIcon(meaning: 'takes an icon from outside its catalog'),
  unknownIcon(meaning: "names an icon its catalog doesn't have"),
  claimedTwice(meaning: 'shares an icon, in some style or name, with another entry'),
  pairedAndLeftOut(meaning: 'is left out, but paired too, in some style or name'),
  fillIsPlain(meaning: 'fills with its plain icon'),
  repeatsPair(meaning: 'draws what a pair already draws'),
  noRtl(meaning: "doesn't say which looks mirror it in right-to-left"),
}

/// A problem, at the entry it's in.
typedef TableIssue = ({String entry, TableProblem problem});

/// Every problem in a table, so one run names them all.
final class IconTableException(final List<TableIssue> issues) implements Exception {
  @override
  String toString() => issues.map((issue) => '${issue.entry} ${issue.problem.meaning}').join('\n');
}
