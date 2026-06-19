import 'package:get/get.dart';

import '../models/paginated.dart';
import '../providers/api_provider.dart';

/// Generic CRUD repository over a DRF `ModelViewSet` collection.
///
/// Subclass it per resource by supplying the collection [path] (e.g.
/// `/products/`) and a `fromJson` factory. It covers list (paginated + search),
/// retrieve, create, update and delete — the operations every POS screen needs.
abstract class BaseRepository<T> {
  final ApiProvider api = Get.find<ApiProvider>();

  /// Collection path, leading + trailing slash, e.g. `/products/`.
  String get path;

  T fromJson(Map<String, dynamic> json);

  /// GET /collection/?search=&page=&...extra
  Future<Paginated<T>> list({
    String? search,
    int page = 1,
    int? pageSize,
    Map<String, dynamic> extra = const {},
  }) async {
    final query = <String, dynamic>{
      'page': page,
      if (search != null && search.isNotEmpty) 'search': search,
      'page_size': ?pageSize,
      ...extra,
    };
    final data = await api.getJson(path, query: query);
    return Paginated<T>.fromJson(data, fromJson);
  }

  /// GET /collection/{id}/
  Future<T> retrieve(String id) async {
    final data = await api.getJson('$path$id/');
    return fromJson((data as Map).cast<String, dynamic>());
  }

  /// POST /collection/
  Future<T> create(Map<String, dynamic> body) async {
    final data = await api.postJson(path, body);
    return fromJson((data as Map).cast<String, dynamic>());
  }

  /// PATCH /collection/{id}/
  Future<T> update(String id, Map<String, dynamic> body) async {
    final data = await api.patchJson('$path$id/', body);
    return fromJson((data as Map).cast<String, dynamic>());
  }

  /// DELETE /collection/{id}/
  Future<void> destroy(String id) => api.deleteJson('$path$id/');
}
