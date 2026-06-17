import '../screens/booking_store.dart';
import 'api_client.dart';
import 'catalog_api.dart';

class RequestsApi {
  Future<BookingRecord> createUserRequest({
    required String serviceName,
    required String providerName,
    required String address,
    required DateTime scheduledAt,
    required String scheduleLabel,
    required String paymentLabel,
    required String note,
    required List<ApiServiceItem> services,
  }) async {
    final service = _findService(serviceName, services);
    final description = note.trim().isEmpty ? serviceName : note.trim();

    if (service?.id == null) {
      throw const ApiException('لم يتم العثور على الخدمة في كتالوج الخادم.');
    }

    final response = await apiClient.post(
      '/requests/user',
      data: {
        'serviceId': service!.id,
        'location': address,
        'description': description,
        'scheduledAt': scheduledAt.toIso8601String(),
      },
    );

    return bookingFromApi(
      response,
      fallbackServiceName: serviceName,
      fallbackProviderName: providerName,
      fallbackScheduleLabel: scheduleLabel,
      fallbackAddress: address,
      fallbackPaymentLabel: paymentLabel,
      fallbackNote: note,
    );
  }

  Future<List<BookingRecord>> getMyUserRequests() async {
    final response = await apiClient.get('/requests/user/me');
    return _parseBookingList(response);
  }

  Future<List<BookingRecord>> getMyTaskerRequests() async {
    final response = await apiClient.get('/requests/tasker/me');
    return _parseBookingList(response);
  }

  Future<void> acceptTaskerRequest(Object requestId) async {
    await apiClient.patch('/requests/tasker/$requestId/accept');
  }

  Future<void> updateTaskerStatus({
    required Object requestId,
    required String status,
  }) async {
    await apiClient.patch(
      '/requests/tasker/$requestId/status',
      data: {'status': status},
    );
  }

  List<BookingRecord> _parseBookingList(dynamic response) {
    final data = unwrapApiData(response);
    final list = data is List
        ? data
        : data is Map && data['content'] is List
            ? data['content'] as List
            : data is Map && data['requests'] is List
                ? data['requests'] as List
                : const [];

    return list.whereType<Map>().map(bookingFromApi).toList();
  }

  ApiServiceItem? _findService(String serviceName, List<ApiServiceItem> services) {
    final normalized = _normalize(serviceName);
    for (final service in services) {
      final name = _normalize(service.name);
      if (name == normalized || name.contains(normalized) || normalized.contains(name)) {
        return service;
      }
    }
    return services.isEmpty ? null : services.first;
  }

  String _normalize(String value) {
    return value.trim().toLowerCase();
  }
}

final requestsApi = RequestsApi();
