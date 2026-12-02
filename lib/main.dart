
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations;
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/watchlist_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => WatchlistProvider(),
        ),
      ],
      child: const CineTrackApp(),
    ),
  );
}

class CineTrackApp extends StatelessWidget {
  const CineTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CineTrack',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101014),
        primaryColor: const Color(0xFFE50914),
        useMaterial3: true,
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
      ],
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _lastAuthState;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isInitializing) {
      return const Scaffold(
        backgroundColor: Color(0xFF101014),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFE50914),
          ),
        ),
      );
    }

    final isAuthenticated = authProvider.isAuthenticated;

    if (_lastAuthState != isAuthenticated) {
      _lastAuthState = isAuthenticated;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final currentAuthState =
            context.read<AuthProvider>().isAuthenticated;

        if (currentAuthState == isAuthenticated) {
          context
              .read<WatchlistProvider>()
              .setAuthenticated(isAuthenticated);
        }
      });
    }

    if (isAuthenticated) {
      return const HomeScreen();
    }

    return const LoginScreen();
  }
}
