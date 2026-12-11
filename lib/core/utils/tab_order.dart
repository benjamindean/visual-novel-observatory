List<T> applyTabOrder<T extends Object, Id>(
  List<T> tabs,
  Iterable<Id> savedOrder,
  Id Function(T) idOf,
) {
  final remaining = {for (final tab in tabs) idOf(tab): tab};

  return [
    for (final id in savedOrder) ?remaining.remove(id),
    ...remaining.values,
  ];
}
