import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/sample_provider.dart';
import 'core/services/api_service.dart';
import 'core/services/mock_api_service.dart';

void main() {
  ApiService.instance = MockApiService();
  runApp(
    ChangeNotifierProvider(
      create: (_) => SampleProvider()..loadCart(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateRoute: AppRouter.generateRoute,
      initialRoute: AppRouter.phone,
      theme: AppTheme.lightTheme,
    );
  }
}