import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/auth/auth_controller.dart';
import 'core/auth/auth_session.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/client/client_shell.dart';
import 'features/fellah/fellah_shell.dart';
import 'shared/widgets/app_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = AuthSession();
  await session.load();
  ApiClient.instance.attachSession(session);
  runApp(FellahMobileApp(session: session));
}

class FellahMobileApp extends StatelessWidget {
  const FellahMobileApp({super.key, required this.session});

  final AuthSession session;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthController(session)..bootstrap(),
      child: MaterialApp(
        title: 'FELLah Mobile',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const RootGate(),
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (auth.bootstrapping) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppLogo(),
              SizedBox(height: 20),
              CircularProgressIndicator(),
            ],
          ),
        ),
      );
    }

    if (!auth.session.isAuthenticated) return const AuthScreen();
    if (auth.session.isFellah) return const FellahShell();
    return const ClientShell();
  }
}
