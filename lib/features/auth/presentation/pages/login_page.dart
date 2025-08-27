import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../shared/router/app_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    AppLogger.ui('LoginPage initialized');
  }

  @override
  void dispose() {
    AppLogger.ui('LoginPage disposed');
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            AppLogger.navigation('Login successful, navigating to dashboard');
            context.go(AppRouter.dashboard);
          } else if (state is AuthError) {
            AppLogger.error('Login error: ${state.message}');
            String userFriendlyMessage = _getUserFriendlyErrorMessage(
              state.message,
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(userFriendlyMessage),
                backgroundColor: AppColors.error,
                duration: const Duration(seconds: 4),
              ),
            );
          }
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo/Title Section
                    const Icon(
                      Icons.business_center,
                      size: 80,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppConstants.appName,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headline1.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Manage your leads efficiently',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyText1.copyWith(
                        color: AppColors.grey,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Demo Info Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.0),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Demo Information',
                                style: AppTextStyles.bodyText1.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Create a new account using the "Register" button below, or if you already have an account, enter your credentials to login.',
                            style: AppTextStyles.bodyText2.copyWith(
                              color: AppColors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Login Form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              hintText: 'Enter your email',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your email';
                              }
                              if (!RegExp(
                                r'^[^@]+@[^@]+\.[^@]+',
                              ).hasMatch(value)) {
                                return 'Please enter a valid email';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              hintText: 'Enter your password',
                              prefixIcon: const Icon(Icons.lock_outlined),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              return CustomButton(
                                text: 'Login',
                                isLoading: state is AuthLoading,
                                onPressed: state is AuthLoading
                                    ? null
                                    : _handleLogin,
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Register Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don\'t have an account? ',
                          style: AppTextStyles.bodyText2.copyWith(
                            color: AppColors.grey,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            AppLogger.navigation('Navigating to register page');
                            context.go(AppRouter.register);
                          },
                          child: Text(
                            'Register',
                            style: AppTextStyles.bodyText2.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // Demo credentials info
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppBorderRadius.md),
                        border: Border.all(
                          color: AppColors.info.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: AppColors.info,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                'Demo Credentials',
                                style: AppTextStyles.bodyText2.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.info,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Use any email and password (minimum 6 characters) to login',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.info,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin() {
    AppLogger.ui('Login form submitted');
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();
      AppLogger.auth('Attempting login for email: $email');
      context.read<AuthBloc>().add(
        LoginRequested(email: email, password: _passwordController.text),
      );
    } else {
      AppLogger.warning('Login form validation failed');
    }
  }

  String _getUserFriendlyErrorMessage(String errorMessage) {
    AppLogger.debug('Processing error message: $errorMessage');

    if (errorMessage.toLowerCase().contains('invalid email or password') ||
        errorMessage.toLowerCase().contains('invalid-credential') ||
        errorMessage.toLowerCase().contains('wrong-password') ||
        errorMessage.toLowerCase().contains('user-not-found')) {
      return 'Invalid email or password. Please check your credentials and try again.';
    } else if (errorMessage.toLowerCase().contains(
          'too many failed attempts',
        ) ||
        errorMessage.toLowerCase().contains('too-many-requests')) {
      return 'Too many failed login attempts. Please wait a few minutes before trying again.';
    } else if (errorMessage.toLowerCase().contains(
          'user account has been disabled',
        ) ||
        errorMessage.toLowerCase().contains('user-disabled')) {
      return 'This account has been disabled. Please contact support.';
    } else if (errorMessage.toLowerCase().contains('invalid email')) {
      return 'Please enter a valid email address.';
    } else if (errorMessage.toLowerCase().contains(
          'authentication service temporarily unavailable',
        ) ||
        errorMessage.toLowerCase().contains('pigeonuserdetails') ||
        errorMessage.toLowerCase().contains('type cast')) {
      return 'Authentication service is temporarily unavailable. Please try again in a moment.';
    } else if (errorMessage.toLowerCase().contains('network') ||
        errorMessage.toLowerCase().contains('connection')) {
      return 'Network connection error. Please check your internet connection and try again.';
    }

    // Return the original message if no specific pattern matches
    return errorMessage;
  }
}
