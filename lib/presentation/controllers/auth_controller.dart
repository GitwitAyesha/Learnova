
import 'package:get/get.dart';

import '../../core/services/local_storage.dart';
import '../../data/repositories/auth_repository_impl.dart';

class AuthController extends GetxController {
  final AuthRepositoryImpl authRepository = AuthRepositoryImpl();

  RxBool isLoading = false.obs;
  RxBool isProfileLoading = false.obs;

  RxString errorMessage = ''.obs;
  RxString successMessage = ''.obs;

  RxMap<String, dynamic> userProfile = <String, dynamic>{}.obs;

  // login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final response = await authRepository.login(
        email: email,
        password: password,
      );

      if (response is! Map ||
          response['access_token'] is! String ||
          (response['access_token'] as String).isEmpty) {
        throw Exception('Access token missing in API response');
      }

      final token = response['access_token'] as String;

      // Save JWT token
      await LocalStorage.saveToken(token);

      successMessage.value = response['message'] is String
          ? response['message']
          : 'Login successful';

      print('LOGIN API SUCCESS');
      print('Response fields: ${response.keys.toList()}');
      print('JWT received and saved: true');

      return true;
    } catch (e) {
      errorMessage.value =
          e.toString().replaceFirst('Exception: ', '');

      print('LOGIN API FAILED: ${errorMessage.value}');

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  //REGISTER
  Future<bool> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    isLoading.value = true;
    errorMessage.value = '';
    successMessage.value = '';

    try {
      final response = await authRepository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );

      if (response is Map &&
          response['access_token'] is String) {
        await LocalStorage.saveToken(
          response['access_token'],
        );
      }

      successMessage.value =
      response is Map && response['message'] is String
          ? response['message']
          : 'Account created successfully';

      print('REGISTER API SUCCESS');

      if (response is Map) {
        print('Response fields: ${response.keys.toList()}');
      }

      return true;
    } catch (e) {
      errorMessage.value =
          e.toString().replaceFirst('Exception: ', '');

      print('REGISTER API FAILED: ${errorMessage.value}');

      return false;
    } finally {
      isLoading.value = false;
    }
  }

  //GET PROFILE
  Future<bool> getProfile() async {
    isProfileLoading.value = true;
    errorMessage.value = '';

    try {
      final response = await authRepository.getProfile();

      if (response is! Map) {
        throw Exception('Invalid profile response');
      }

      userProfile.value = Map<String, dynamic>.from(response);

      print('PROFILE API SUCCESS');
      print('Name: ${userProfile['full_name']}');
      print('Email: ${userProfile['email']}');
      print('Role: ${userProfile['role']}');

      return true;
    } catch (e) {
      errorMessage.value =
          e.toString().replaceFirst('Exception: ', '');

      print('PROFILE API FAILED: ${errorMessage.value}');

      return false;
    } finally {
      isProfileLoading.value = false;
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await LocalStorage.deleteToken();
    userProfile.clear();

    print('LOGOUT SUCCESS');
  }
}
