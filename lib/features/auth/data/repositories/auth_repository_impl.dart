import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_data_source.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<User>> login(String email, String password) async {
    if (await networkInfo.isConnected) {
      try {
        final userModel = await remoteDataSource.login(email, password);
        await localDataSource.cacheUser(userModel);
        return Success(userModel);
      } catch (e) {
        return Error(ServerFailure('Login failed: ${e.toString()}'));
      }
    } else {
      return Error(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await localDataSource.clearCache();
      if (await networkInfo.isConnected) {
        await remoteDataSource.logout();
      }
      return Success(null);
    } catch (e) {
      return Error(CacheFailure('Logout failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    try {
      final user = await localDataSource.getCachedUser();
      return Success(user);
    } catch (e) {
      return Error(CacheFailure('Failed to get current user: ${e.toString()}'));
    }
  }

  @override
  Future<Result<bool>> isUserLoggedIn() async {
    try {
      final isLoggedIn = await localDataSource.isUserLoggedIn();
      return Success(isLoggedIn);
    } catch (e) {
      return Error(CacheFailure('Failed to check login status: ${e.toString()}'));
    }
  }
}
