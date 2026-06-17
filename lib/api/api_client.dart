import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient()
      : dio = Dio(
          BaseOptions(
            baseUrl: const String.fromEnvironment(
              'SAN3A_API_BASE_URL',
              defaultValue: 'http://10.0.2.2:8080/api/v1',
            ),
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

  final Dio dio;
  String? _token;

  void setToken(String? token) {
    _token = token?.trim().isEmpty == true ? null : token?.trim();
  }

  Options _options([Options? options]) {
    final headers = <String, dynamic>{
      if (_token != null) 'Authorization': 'Bearer $_token',
      ...?options?.headers,
    };

    return (options ?? Options()).copyWith(headers: headers);
  }

  Future<dynamic> get(String path, {Options? options}) async {
    return _send(() => dio.get(path, options: _options(options)));
  }

  Future<dynamic> post(
    String path, {
    Object? data,
    Options? options,
  }) async {
    return _send(() => dio.post(path, data: data, options: _options(options)));
  }

  Future<dynamic> patch(
    String path, {
    Object? data,
    Options? options,
  }) async {
    return _send(() => dio.patch(path, data: data, options: _options(options)));
  }

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data;
    } on DioException catch (error) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;
      throw ApiException(_extractErrorMessage(data, error), statusCode: statusCode);
    }
  }

  String _extractErrorMessage(dynamic data, DioException error) {
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) return value;
      }
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'تعذر الاتصال بالخادم. تأكد أن الباك إند يعمل وأن عنوان API صحيح.';
    }

    return error.message ?? 'حدث خطأ أثناء الاتصال بالخادم.';
  }
}

final apiClient = ApiClient();

dynamic unwrapApiData(dynamic value) {
  if (value is Map && value.containsKey('data')) {
    return value['data'];
  }
  return value;
}

String? readString(Map<dynamic, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is num) return value.toString();
  }
  return null;
}

int? readInt(Map<dynamic, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
  }
  return null;
}
