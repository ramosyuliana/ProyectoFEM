import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'ActualizacionProvider.dart';
import 'AfiliacionProvider.dart';
import 'AporteProvider.dart';
import 'CargoProvider.dart';
import 'EmpleadoProvider.dart';
import 'FirmaProvider.dart';
import 'NominaProvider.dart';
import 'PrestamoProvider.dart';
import 'ReporteProvider.dart';
import 'SesionProvider.dart';
import 'TipoPrestamoProvider.dart';
import 'WhatsAppProvider.dart';

export 'ActualizacionProvider.dart';
export 'AfiliacionProvider.dart';
export 'AporteProvider.dart';
export 'BaseProvider.dart';
export 'CargoProvider.dart';
export 'EmpleadoProvider.dart';
export 'FirmaProvider.dart';
export 'NominaProvider.dart';
export 'PrestamoProvider.dart';
export 'ReporteProvider.dart';
export 'SesionProvider.dart';
export 'TipoPrestamoProvider.dart';
export 'WhatsAppProvider.dart';

/// Todos los providers de la app, para un único MultiProvider en main.dart.
/// Cada pantalla carga lo suyo en initState (los providers se crean vacíos).
final List<SingleChildWidget> todosLosProviders = [
  ChangeNotifierProvider(create: (_) => SesionProvider()),
  ChangeNotifierProvider(create: (_) => CargoProvider()),
  ChangeNotifierProvider(create: (_) => EmpleadoProvider()),
  ChangeNotifierProvider(create: (_) => ActualizacionProvider()),
  ChangeNotifierProvider(create: (_) => AfiliacionProvider()),
  ChangeNotifierProvider(create: (_) => AporteProvider()),
  ChangeNotifierProvider(create: (_) => TipoPrestamoProvider()),
  ChangeNotifierProvider(create: (_) => PrestamoProvider()),
  ChangeNotifierProvider(create: (_) => FirmaProvider()),
  ChangeNotifierProvider(create: (_) => NominaProvider()),
  ChangeNotifierProvider(create: (_) => ReporteProvider()),
  ChangeNotifierProvider(create: (_) => WhatsAppProvider()),
];
