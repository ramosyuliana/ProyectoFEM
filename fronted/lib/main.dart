import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'providers/Providers.dart';
import 'screens/EntradaScreen.dart';
import 'theme/AppTheme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO');
  runApp(const FemApp());
}

class FemApp extends StatelessWidget {
  const FemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: todosLosProviders,
      child: MaterialApp(
        title: 'FEM · Fondo de Empleados',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.claro,
        locale: const Locale('es', 'CO'),
        supportedLocales: const [Locale('es', 'CO'), Locale('es'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const EntradaScreen(),
      ),
    );
  }
}
