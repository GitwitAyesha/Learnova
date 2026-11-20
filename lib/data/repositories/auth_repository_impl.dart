
import '../../core/services/api_endpoints.dart';
import '../../core/services/api_service.dart';

class AuthRepositoryImpl {
  final ApiServices apiServices = ApiServices();

  //~~~~~~~~ REGISTER API ~~~~~~~~//
  Future<dynamic> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    return await apiServices.postMethod(
      ApiEndpoints.register,
      {
        "full_name": fullName.trim(),
        "email": email.trim(),
        "phone": phone.trim(),
        "password": password,
        "role": role,
      },
    );
  }

  //~~~~~~~~ LOGIN API ~~~~~~~~//
  Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    return await apiServices.postMethod(
      ApiEndpoints.login,
      {
        "email": email.trim(),
        "password": password,
      },
    );
  }

  //~~~~~~~~ CURRENT USER API ~~~~~~~~//
  Future<dynamic> getProfile() async {
    return await apiServices.getMethod(
      ApiEndpoints.profile,
      isAccessToken: true,
    );
  }
}
