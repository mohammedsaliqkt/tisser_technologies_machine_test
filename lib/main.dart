import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart' as di;
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/leads/presentation/bloc/leads_bloc.dart';
import 'features/reports/presentation/bloc/reports_bloc.dart';
import 'shared/theme/app_theme.dart';
import 'shared/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection
  await di.init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(
            loginUseCase: di.sl(),
            logoutUseCase: di.sl(),
            getCurrentUserUseCase: di.sl(),
          )..add(CheckAuthStatus()),
        ),
        BlocProvider<LeadsBloc>(
          create: (context) => LeadsBloc(
            getLeadsUseCase: di.sl(),
            createLeadUseCase: di.sl(),
            updateLeadUseCase: di.sl(),
            deleteLeadUseCase: di.sl(),
            getLeadByIdUseCase: di.sl(),
          ),
        ),
        BlocProvider<ReportsBloc>(
          create: (context) => ReportsBloc(
            generatePdfReportUseCase: di.sl(),
            generateCsvReportUseCase: di.sl(),
          ),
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
