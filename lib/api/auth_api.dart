import '../screens/account/account_store.dart';
import 'api_client.dart';

class AuthResult {
  final String token;
  final AccountRole role;
  final String name;
  final String email;
  final String phone;
  final String? specialty;

  const AuthResult({
    required this.token,
    required this.role,
    required this.name,
    required this.email,
    required this.phone,
    this.specialty,
  });
}

class AuthApi {
  Future<AuthResult> login({
    required String email,
    required String password,
    required AccountRole role,
  }) async {
    final response = await apiClient.post(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    return _parseAuthResult(response, fallbackEmail: email, fallbackRole: role);
  }

  Future<AuthResult> register({
    required AccountRole role,
    required String name,
    required String email,
    required String phone,
    required String password,
    String? specialty,
  }) async {
    final response = await apiClient.post(
      role == AccountRole.artisan ? '/auth/register/tasker' : '/auth/register/user',
      data: {
        'name': name,
        'fullName': name,
        'email': email,
        'phone': phone,
        'phoneNumber': phone,
        'password': password,
        if (specialty != null && specialty.trim().isNotEmpty)
          'specialty': specialty.trim(),
      },
    );

    return _parseAuthResult(
      response,
      fallbackName: name,
      fallbackEmail: email,
      fallbackPhone: phone,
      fallbackRole: role,
      fallbackSpecialty: specialty,
    );
  }

  AuthResult _parseAuthResult(
    dynamic response, {
    String? fallbackName,
    required String fallbackEmail,
    String? fallbackPhone,
    required AccountRole fallbackRole,
    String? fallbackSpecialty,
  }) {
    final root = response is Map ? response : <dynamic, dynamic>{};
    final data = unwrapApiData(response);
    final body = data is Map ? data : root;
    final user = body['user'] is Map
        ? body['user'] as Map<dynamic, dynamic>
        : body['account'] is Map
            ? body['account'] as Map<dynamic, dynamic>
            : body;

    final token = readString(body, const [
          'token',
          'accessToken',
          'access_token',
          'jwt',
        ]) ??
        readString(root, const [
          'token',
          'accessToken',
          'access_token',
          'jwt',
        ]);

    if (token == null) {
      throw const ApiException('تم الاتصال بالخادم، لكن لم يرجع token في الرد.');
    }

    final roleText = readString(user, const ['role', 'accountRole', 'type']) ?? '';
    final role = roleText.toUpperCase().contains('TASKER') ||
            roleText.toUpperCase().contains('ARTISAN')
        ? AccountRole.artisan
        : fallbackRole;

    return AuthResult(
      token: token,
      role: role,
      name: readString(user, const ['name', 'fullName', 'username']) ??
          fallbackName ??
          fallbackEmail.split('@').first,
      email: readString(user, const ['email']) ?? fallbackEmail,
      phone: readString(user, const ['phone', 'phoneNumber', 'mobile']) ??
          fallbackPhone ??
          '',
      specialty: readString(user, const ['specialty', 'profession']) ??
          fallbackSpecialty,
    );
  }
}

final authApi = AuthApi();
