import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'core/di/injection_container.dart' as di;
import 'core/utils/app_logger.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/leads/presentation/bloc/leads_bloc.dart';
import 'features/reports/presentation/bloc/reports_bloc.dart';
import 'shared/theme/app_theme.dart';
import 'shared/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.info('🚀 Starting Tisser Technologies App');

  try {
    // Initialize Firebase
    AppLogger.info('🔥 Initializing Firebase...');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppLogger.info('✅ Firebase initialized successfully');

    // Initialize dependency injection
    AppLogger.info('💉 Initializing dependency injection...');
    await di.init();
    AppLogger.info('✅ Dependency injection initialized successfully');

    AppLogger.info('🎯 Running app...');
    runApp(const MyApp());
  } catch (e, stackTrace) {
    AppLogger.fatal('💥 Failed to initialize app', e, stackTrace);
    rethrow;
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    AppLogger.info('🎨 Building MyApp widget');

    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) {
            AppLogger.auth('Creating AuthBloc');
            return AuthBloc(
              loginUseCase: di.sl(),
              registerUseCase: di.sl(),
              logoutUseCase: di.sl(),
              getCurrentUserUseCase: di.sl(),
            )..add(CheckAuthStatus());
          },
        ),
        BlocProvider<LeadsBloc>(
          create: (context) {
            AppLogger.leads('Creating LeadsBloc');
            return LeadsBloc(
              getLeadsUseCase: di.sl(),
              createLeadUseCase: di.sl(),
              updateLeadUseCase: di.sl(),
              deleteLeadUseCase: di.sl(),
              getLeadByIdUseCase: di.sl(),
            );
          },
        ),
        BlocProvider<ReportsBloc>(
          create: (context) {
            AppLogger.reports('Creating ReportsBloc');
            return ReportsBloc(
              generatePdfReportUseCase: di.sl(),
              generateCsvReportUseCase: di.sl(),
            );
          },
        ),
      ],
      child: MaterialApp.router(
        title: 'Tisser Technologies',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: AppRouter.router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
