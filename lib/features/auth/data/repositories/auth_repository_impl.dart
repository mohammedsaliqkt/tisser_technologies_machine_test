import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/app_logger.dart';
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
    AppLogger.auth('AuthRepository: Login attempt for $email');

    if (await networkInfo.isConnected) {
      AppLogger.network('Network connected, attempting remote login');
      try {
        final userModel = await remoteDataSource.login(email, password);
        AppLogger.database('Caching user data locally');
        await localDataSource.cacheUser(userModel);
        AppLogger.auth('Login successful for $email');
        return Success(userModel);
      } catch (e) {
        AppLogger.error('Remote login failed: $e');
        return Error(ServerFailure('Login failed: ${e.toString()}'));
      }
    } else {
      AppLogger.warning('No internet connection during login');
      return Error(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Result<User>> register(
    String email,
    String password,
    String name,
  ) async {
    AppLogger.auth('AuthRepository: Registration attempt for $email');

    if (await networkInfo.isConnected) {
      AppLogger.network('Network connected, attempting remote registration');
      try {
        final userModel = await remoteDataSource.register(
          email,
          password,
          name,
        );
        AppLogger.database('Caching registered user data locally');
        await localDataSource.cacheUser(userModel);
        AppLogger.auth('Registration successful for $email');
        return Success(userModel);
      } catch (e) {
        AppLogger.error('Remote registration failed: $e');
        return Error(ServerFailure('Registration failed: ${e.toString()}'));
      }
    } else {
      AppLogger.warning('No internet connection during registration');
      return Error(NetworkFailure('No internet connection'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    AppLogger.auth('AuthRepository: Logout attempt');

    try {
      AppLogger.database('Clearing local cache');
      await localDataSource.clearCache();

      if (await networkInfo.isConnected) {
        AppLogger.network('Network connected, attempting remote logout');
        await remoteDataSource.logout();
      } else {
        AppLogger.warning(
          'No internet connection during logout, only local cache cleared',
        );
      }

      AppLogger.auth('Logout successful');
      return Success(null);
    } catch (e) {
      AppLogger.error('Logout failed: $e');
      return Error(CacheFailure('Logout failed: ${e.toString()}'));
    }
  }

  @override
  Future<Result<User?>> getCurrentUser() async {
    try {
      // Try to get from Firebase first if connected
      if (await networkInfo.isConnected) {
        try {
          final firebaseUser = await remoteDataSource.getCurrentUser();
          if (firebaseUser != null) {
            await localDataSource.cacheUser(firebaseUser);
            return Success(firebaseUser);
          }
        } catch (e) {
          // If Firebase fails, fall back to cached user
        }
      }

      // Fall back to cached user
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
      return Error(
        CacheFailure('Failed to check login status: ${e.toString()}'),
      );
    }
  }
}
