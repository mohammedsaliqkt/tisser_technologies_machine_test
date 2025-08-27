import 'package:get_it/get_it.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../network/network_info.dart';
import '../constants/app_constants.dart';
import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';

import '../../features/leads/data/datasources/leads_local_data_source.dart';
import '../../features/leads/data/datasources/leads_remote_data_source.dart';
import '../../features/leads/data/repositories/leads_repository_impl.dart';
import '../../features/leads/domain/repositories/leads_repository.dart';
import '../../features/leads/domain/usecases/get_leads_usecase.dart';
import '../../features/leads/domain/usecases/create_lead_usecase.dart';
import '../../features/leads/domain/usecases/update_lead_usecase.dart';
import '../../features/leads/domain/usecases/delete_lead_usecase.dart';
import '../../features/leads/domain/usecases/get_lead_by_id_usecase.dart';

import '../../features/reports/domain/usecases/generate_pdf_report_usecase.dart';
import '../../features/reports/domain/usecases/generate_csv_report_usecase.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External
  sl.registerLazySingleton(() => Connectivity());

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // Firebase
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);

  // Initialize ObjectBox
  // Note: ObjectBox initialization will be implemented in the data sources

  // Dio setup
  final dio = Dio();
  dio.options.baseUrl = AppConstants.baseUrl;
  dio.options.connectTimeout = AppConstants.connectTimeout;
  dio.options.receiveTimeout = AppConstants.receiveTimeout;
  sl.registerLazySingleton(() => dio);

  // Core
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl()),
  );

  sl.registerLazySingleton<LeadsRemoteDataSource>(
    () => LeadsRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<LeadsLocalDataSource>(
    () => LeadsLocalDataSourceImpl(sl()),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<LeadsRepository>(
    () => LeadsRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  sl.registerLazySingleton(() => GetLeadsUseCase(sl()));
  sl.registerLazySingleton(() => CreateLeadUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLeadUseCase(sl()));
  sl.registerLazySingleton(() => DeleteLeadUseCase(sl()));
  sl.registerLazySingleton(() => GetLeadByIdUseCase(sl()));

  sl.registerLazySingleton(() => GeneratePdfReportUseCase(sl()));
  sl.registerLazySingleton(() => GenerateCsvReportUseCase(sl()));
}
