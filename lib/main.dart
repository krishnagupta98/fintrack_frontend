import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'network/dio_client.dart';
import 'services/secure_storage_service.dart';
import 'provider/auth_provider.dart';
import 'provider/expense_provider.dart';
import 'provider/notification_provider.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/dashboard/dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SecureStorageService>(
          create: (_) => SecureStorageService(),
        ),
        ProxyProvider<SecureStorageService, DioClient>(
          update: (_, storage, __) => DioClient(storage),
        ),
        ChangeNotifierProxyProvider<DioClient, AuthProvider>(
          create: (context) => AuthProvider(context.read<DioClient>()),
          update: (_, client, prev) => prev ?? AuthProvider(client),
        ),
        ChangeNotifierProxyProvider<DioClient, ExpenseProvider>(
          create: (context) => ExpenseProvider(context.read<DioClient>()),
          update: (_, client, prev) => prev ?? ExpenseProvider(client),
        ),
        ChangeNotifierProxyProvider<DioClient, NotificationProvider>(
          create: (context) => NotificationProvider(context.read<DioClient>()),
          update: (_, client, prev) => prev ?? NotificationProvider(client),
        ),
      ],
      child: MaterialApp(
        title: 'FinTrack',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
        ),
        initialRoute: '/login',
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) => const DashboardScreen(),
        },
      ),
    );
  }
}