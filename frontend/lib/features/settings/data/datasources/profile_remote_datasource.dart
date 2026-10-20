import '../../../../constants/enums/gender.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> getProfile();
  Future<UserProfileModel> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ApiClient _apiClient;

  ProfileRemoteDataSourceImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  @override
  Future<UserProfileModel> getProfile() async {
    final response = await _apiClient.get('/user/profile', requireAuth: true);
    if (response is Map<String, dynamic>) {
      return UserProfileModel.fromJson(response);
    }
    throw Exception('Failed to fetch user profile');
  }

  @override
  Future<UserProfileModel> updateProfile({
    String? name,
    Gender? gender,
    DateTime? dateOfBirth,
    String? country,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (gender != null) body['gender'] = gender.value;
    if (dateOfBirth != null) body['date_of_birth'] = dateOfBirth.toIso8601String();
    if (country != null) body['country'] = country;

    final response = await _apiClient.patch(
      '/user/profile',
      requireAuth: true,
      body: body,
    );

    if (response is Map<String, dynamic>) {
      return UserProfileModel.fromJson(response);
    }
    return await getProfile();
  }
}
