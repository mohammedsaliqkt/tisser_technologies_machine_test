import 'package:dio/dio.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<void> logout();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<UserModel> login(String email, String password) async {
    try {
      // Mock login - In real app, this would call your authentication API
      // For demo purposes, we'll accept any email/password combination
      if (email.isEmpty || password.isEmpty) {
        throw AuthException('Email and password are required');
      }

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Mock successful login response
      final mockUser = UserModel(
        id: '1',
        email: email,
        name: email.split('@')[0], // Use email prefix as name
        photoUrl: null,
        createdAt: DateTime.now(),
      );

      return mockUser;
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // In real app, this would invalidate the token on the server
      // For now, we just simulate success
    } on DioException catch (e) {
      throw ServerException('Network error: ${e.message}');
    } catch (e) {
      throw ServerException('Logout failed: ${e.toString()}');
    }
  }
}
