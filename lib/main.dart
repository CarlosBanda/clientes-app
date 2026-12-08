import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/consumo_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/wallet_provider.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';
import 'widgets/app_transitions.dart';

import 'screens/onboarding/onboarding_screen.dart';
import 'screens/login/login_screen.dart';
import 'screens/login/biometric_screen.dart';
import 'screens/register/register_screen.dart';
import 'screens/main_shell.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/plans/plans_screen.dart';
import 'screens/payment/payment_screen.dart';
import 'screens/payment/pin_dialog.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/recovery/recovery_screen.dart';
import 'screens/otp/otp_screen.dart';
import 'screens/wallet/wallet_screen.dart';
import 'screens/history/history_screen.dart';
import 'screens/promotions/promotions_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initializeDateFormatting('es');
  runApp(const ClientesOmvApp());
}

class ClientesOmvApp extends StatelessWidget {
  const ClientesOmvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..init()),
        ChangeNotifierProvider(create: (_) => ConsumoProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Clientes OMV',
            debugShowCheckedModeBanner: false,
            locale: const Locale('es'),
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('es'),
              Locale('en'),
            ],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const SplashScreen(),
            onGenerateRoute: (settings) {
              return _generateRoute(settings);
            },
          );
        },
      ),
    );
  }

  Route<dynamic> _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/onboarding':
        return AppTransitions.fadeIn(const OnboardingScreen());
      case '/login':
        return AppTransitions.fadeIn(const LoginScreen());
      case '/biometric':
        return AppTransitions.fadeIn(const BiometricScreen());
      case '/register':
        return AppTransitions.slideFromRight(const RegisterScreen());
      case '/home':
        return AppTransitions.fadeIn(const MainShell());
      case '/profile':
        return AppTransitions.slideFromRight(const ProfileScreen());
      case '/plans':
        return AppTransitions.slideFromRight(PlansScreen());
      case '/payment':
        return AppTransitions.slideFromBottom(const PaymentScreen());
      case '/settings':
        return AppTransitions.slideFromRight(const SettingsScreen());
      case '/recovery':
        return AppTransitions.slideFromRight(const RecoveryScreen());
      case '/otp':
        return AppTransitions.slideFromRight(const OtpScreen());
      case '/wallet':
        return AppTransitions.slideFromRight(const WalletScreen());
      case '/history':
        return AppTransitions.slideFromRight(const HistoryScreen());
      case '/promotions':
        return AppTransitions.slideFromRight(PromotionsScreen());
      case '/set-pin':
        return AppTransitions.slideFromBottom(const SetPinScreen());
      default:
        return AppTransitions.fadeIn(const LoginScreen());
    }
  }
}

/// Pantalla de inicio que decide a dónde navegar
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Esperar un poco para que se inicialicen los providers
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    final storage = StorageService();
    final onboardingDone = await storage.isOnboardingDone();
    final isLoggedIn = await storage.isLoggedIn();
    final biometricEnabled = await storage.getBiometricEnabled();

    if (!mounted) return;

    if (!onboardingDone) {
      Navigator.pushReplacementNamed(context, '/onboarding');
    } else if (isLoggedIn && biometricEnabled) {
      Navigator.pushReplacementNamed(context, '/biometric');
    } else if (isLoggedIn) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.sim_card,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Clientes OMV',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
