import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String mobile,
    required String password,
    required String country,
    required String customerType,
    String? email,
    String? companyName,
    String? commercialRegistrationNo,
    String? taxRegistrationNo,
    required String language,
  }) =>
      _api.post('auth.register', body: {
        'full_name': fullName,
        'mobile': mobile,
        'password': password,
        'country': country,
        'customer_type': customerType,
        'email': email,
        'company_name': companyName,
        'commercial_registration_no': commercialRegistrationNo,
        'tax_registration_no': taxRegistrationNo,
        'language': language,
      });

  Future<void> requestOtp(String identifier, String purpose) =>
      _api.post('auth.request_otp', body: {'identifier': identifier, 'purpose': purpose});

  /// Returns a login payload (token + user) or `{reset_token}` for password reset.
  Future<Map<String, dynamic>> verifyOtp(String identifier, String code, String purpose) =>
      _api.post('auth.verify_otp', body: {'identifier': identifier, 'code': code, 'purpose': purpose});

  Future<void> resetPassword(String resetToken, String newPassword) =>
      _api.post('auth.reset_password', body: {'reset_token': resetToken, 'new_password': newPassword});
}

final authRepositoryProvider = Provider((ref) => AuthRepository(ref.read(apiClientProvider)));
