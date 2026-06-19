import 'dart:async';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';

/// Reusable list controller: search (debounced), infinite-scroll pagination,
/// pull-to-refresh and a shared loading/error state. Each list screen extends
/// this with its concrete [repository].
abstract class PaginatedListController<T> extends GetxController {
  BaseRepository<T> get repository;

  /// Extra query params (e.g. a shop or status filter). Override as needed.
  Map<String, dynamic> get queryExtra => const {};

  final items = <T>[].obs;
  final isLoading = false.obs; // initial / full reload
  final isLoadingMore = false.obs; // next page
  final error = RxnString();
  final searchTerm = ''.obs;
  final totalCount = 0.obs; // total matching records across all pages

  // --- Date-range filter (opt-in per screen) -------------------------------
  /// Whether this screen offers a From/To date filter. Override to `true`.
  bool get supportsDateFilter => false;
  final dateFrom = Rxn<DateTime>();
  final dateTo = Rxn<DateTime>();

  static final _dateFmt = DateFormat('yyyy-MM-dd');
  String? get fromParam =>
      dateFrom.value == null ? null : _dateFmt.format(dateFrom.value!);
  String? get toParam =>
      dateTo.value == null ? null : _dateFmt.format(dateTo.value!);

  /// Apply a new range and reload (and any dependent stats — see
  /// [onDateRangeChanged]).
  void setDateRange(DateTime? from, DateTime? to) {
    dateFrom.value = from;
    dateTo.value = to;
    onDateRangeChanged();
    refreshList();
  }

  /// Hook for subclasses to reload aggregate stats when the range changes.
  void onDateRangeChanged() {}

  /// Query params merged into every list call: screen extras + the date range.
  Map<String, dynamic> get _query => {
        ...queryExtra,
        'from': ?fromParam,
        'to': ?toParam,
      };

  int _page = 1;
  bool _hasNext = true;
  Timer? _debounce;

  bool get canLoadMore => _hasNext && !isLoadingMore.value && !isLoading.value;

  @override
  void onInit() {
    super.onInit();
    refreshList();
  }

  /// Debounced search entry point, wired to the search field's onChanged.
  void onSearchChanged(String term) {
    searchTerm.value = term;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), refreshList);
  }

  Future<void> refreshList() async {
    _page = 1;
    _hasNext = true;
    isLoading.value = true;
    error.value = null;
    try {
      final res = await repository.list(
        search: searchTerm.value,
        page: _page,
        extra: _query,
      );
      items.assignAll(res.results);
      _hasNext = res.hasNext;
      totalCount.value = res.count;
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'failed'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!canLoadMore) return;
    isLoadingMore.value = true;
    try {
      final res = await repository.list(
        search: searchTerm.value,
        page: _page + 1,
        extra: _query,
      );
      _page += 1;
      items.addAll(res.results);
      _hasNext = res.hasNext;
    } catch (_) {
      // Keep the existing list; a transient page error shouldn't wipe it.
    } finally {
      isLoadingMore.value = false;
    }
  }

  /// DELETE then drop locally. Returns true on success.
  Future<bool> deleteItem(String id) async {
    try {
      await repository.destroy(id);
      await refreshList();
      return true;
    } on ApiException {
      return false;
    }
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
