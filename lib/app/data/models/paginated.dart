/// DRF page-number pagination envelope: `{ count, next, previous, results }`.
/// See `apps/common/pagination.py` (PAGE_SIZE = 25).
class Paginated<T> {
  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  const Paginated({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  bool get hasNext => next != null;

  factory Paginated.fromJson(
    dynamic json,
    T Function(Map<String, dynamic>) fromItem,
  ) {
    // Some list endpoints are not paginated and return a bare array.
    if (json is List) {
      return Paginated<T>(
        count: json.length,
        results: json
            .map((e) => fromItem((e as Map).cast<String, dynamic>()))
            .toList(),
      );
    }
    final map = (json as Map).cast<String, dynamic>();
    final list = (map['results'] as List? ?? const []);
    return Paginated<T>(
      count: map['count'] as int? ?? list.length,
      next: map['next'] as String?,
      previous: map['previous'] as String?,
      results: list
          .map((e) => fromItem((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}
