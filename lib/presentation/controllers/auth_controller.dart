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

  // SAVE TOKEN
  Future<void> saveAccessToken(dynamic response) async {
    if (response is! Map ||
        response['access_token'] is! String ||
        (response['access_token'] as String).isEmpty) {
      throw Exception('Access token missing in API response');
    }

    await LocalStorage.saveToken(
      response['access_token'] as String,
    );

    print('ACCESS TOKEN SAVED SUCCESSFULLY');
  }

  // LOGIN API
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

      await saveAccessToken(response);

      successMessage.value =
      response is Map && response['message'] is String
          ? response['message']
          : 'Login successful';

      print('LOGIN API SUCCESS');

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

  // REGISTER API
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
      // STEP 1: CREATE ACCOUNT
      final response = await authRepository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );

      print('REGISTER API SUCCESS');

      // STEP 2: CHECK REGISTRATION TOKEN
      if (response is Map &&
          response['access_token'] is String &&
          (response['access_token'] as String).isNotEmpty) {
        await saveAccessToken(response);
      } else {
        // IF REGISTER API DOES NOT RETURN TOKEN,
        // LOGIN AUTOMATICALLY
        print('REGISTER TOKEN MISSING - AUTO LOGIN STARTED');

        final loginResponse = await authRepository.login(
          email: email,
          password: password,
        );

        await saveAccessToken(loginResponse);

        print('AUTO LOGIN SUCCESS');
      }

      successMessage.value = 'Account created successfully';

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

  // PROFILE API
  Future<bool> getProfile() async {
    isProfileLoading.value = true;
    errorMessage.value = '';

    try {
      final token = await LocalStorage.getToken();

      if (token == null || token.isEmpty) {
        throw Exception(
          'Access token missing. Please login again.',
        );
      }

      print('PROFILE API REQUEST STARTED');

      final response = await authRepository.getProfile();

      if (response is! Map) {
        throw Exception('Invalid profile response');
      }

      final dynamic profileData =
      response['user'] is Map
          ? response['user']
          : response['data'] is Map
          ? response['data']
          : response;

      userProfile.value =
      Map<String, dynamic>.from(profileData as Map);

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

    errorMessage.value = '';
    successMessage.value = '';

    print('LOGOUT SUCCESS');
  }
}