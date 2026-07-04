import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/pet_provider.dart';
import 'routes/app_router.dart';
import 'theme/app_theme.dart';

/// Punto de entrada de la aplicación PetCare Manager.
///
/// Configura los Providers globales (AuthProvider, PetProvider),
/// aplica el tema Material 3, y usa go_router para la navegación.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PetCareApp());
}

class PetCareApp extends StatelessWidget {
  const PetCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PetProvider()),
      ],
      child: MaterialApp.router(
        title: 'PetCare Manager',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
