import 'api_client.dart';

class ApiServiceItem {
  final int? id;
  final String name;
  final String description;

  const ApiServiceItem({
    required this.id,
    required this.name,
    required this.description,
  });

  factory ApiServiceItem.fromJson(Map<dynamic, dynamic> json) {
    return ApiServiceItem(
      id: readInt(json, const ['id', 'serviceId']),
      name: readString(json, const ['name', 'title', 'serviceName']) ?? '',
      description: readString(json, const ['description', 'details']) ?? '',
    );
  }
}

class CatalogApi {
  Future<List<ApiServiceItem>> getServices() async {
    final response = await apiClient.get('/services');
    final data = unwrapApiData(response);
    final list = data is List
        ? data
        : data is Map && data['content'] is List
            ? data['content'] as List
            : data is Map && data['services'] is List
                ? data['services'] as List
                : const [];

    return list
        .whereType<Map>()
        .map(ApiServiceItem.fromJson)
        .where((item) => item.name.isNotEmpty)
        .toList();
  }
}

final catalogApi = CatalogApi();
