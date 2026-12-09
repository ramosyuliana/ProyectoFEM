import 'package:flutter/foundation.dart';
import '../services/ApiClient.dart';

/// Estado común de todos los providers: cargando + error.
///
/// Regla de uso (la misma en todo el proyecto):
///  * CONSULTAS (listar, cargar...): usan [consultar]. El error se guarda en [error] y la
///    pantalla lo pinta en línea (con botón "Reintentar"). NO lanzan excepción.
///  * ACCIONES (crear, firmar, generar nómina...): LANZAN la excepción. La pantalla hace
///    try/catch y muestra mensajeError(e) en un SnackBar. Así el usuario ve el mensaje exacto
///    de la regla de negocio ("Código vencido", "Supera la capacidad de endeudamiento"...).
abstract class BaseProvider extends ChangeNotifier {
  bool cargando = false;
  String? error;

  /// Ejecuta una consulta controlando cargando/error. Devuelve true si salió bien.
  Future<bool> consultar(Future<void> Function() accion) async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      await accion();
      return true;
    } catch (e) {
      error = mensajeError(e);
      return false;
    } finally {
      cargando = false;
      notifyListeners();
    }
  }
}
