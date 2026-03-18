import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_app/screens/login_screen.dart';
import 'package:task_app/screens/home_screen.dart';
import 'package:task_app/services/api_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ApiService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: Consumer<ApiService>(
        builder: (context, api, _) {
          return api.isAuthenticated ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}
