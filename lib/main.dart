import 'package:flutter/material.dart';
import 'config/server_config.dart';
import 'services/auth_service.dart';
import 'services/grpc_service.dart';
import 'screens/welcome_screen.dart';
import 'screens/server_config_screen.dart';
import 'screens/login_screen.dart';
import 'screens/accounts_screen.dart';
import 'screens/transactions_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatefulWidget {
  const ExpenseTrackerApp({super.key});

  @override
  State<ExpenseTrackerApp> createState() => _ExpenseTrackerAppState();
}

class _ExpenseTrackerAppState extends State<ExpenseTrackerApp> {
  ServerConfig? _config;
  final AuthService _authService = AuthService();
  final GrpcService _grpcService = GrpcService();
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final config = await ServerConfig.load();

    try {
      await _grpcService.connect(config.host, config.grpcPort);
      _isConnected = true;
    } catch (_) {
      _isConnected = false;
    }

    setState(() => _config = config);
  }

  @override
  void dispose() {
    _grpcService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final config = _config;

    if (config == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return MaterialApp(
      title: 'Expense Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF534AB7),
        ),
        useMaterial3: true,
      ),
      home: WelcomeScreen(isConnected: _isConnected),
      routes: {
        '/server-config': (_) => ServerConfigScreen(
              config: config,
              grpcService: _grpcService,
              onSaved: () {
                setState(() => _isConnected = _grpcService.isConnected);
              },
            ),
        '/login': (_) => LoginScreen(
              config: config,
              authService: _authService,
              grpcService: _grpcService,
            ),
        '/accounts': (_) => AccountsScreen(
              grpcService: _grpcService,
              authService: _authService,
            ),
        '/transactions': (_) => TransactionsScreen(
              grpcService: _grpcService,
            ),
      },
    );
  }
}