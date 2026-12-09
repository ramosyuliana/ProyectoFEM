import '../models/Actualizacion.dart';
import '../services/ActualizacionService.dart';
import 'BaseProvider.dart';

/// Firma de la actualización de datos del empleado con OTP
/// Flujo: EmpleadoProvider.editar -> iniciar(actualizacion)
class ActualizacionProvider extends BaseProvider {
  final _servicio = ActualizacionService();

  Actualizacion? actual;
  List<Actualizacion> historial = [];

  /// Solo se llena en modo WhatsApp SIMULADO (el backend lo devuelve para pruebas y evidencia).
  String? codigoSimulado;
  String? mensaje;

  bool get hayPendiente => actual?.pendiente ?? false;

  int get _id {
    final a = actual;
    if (a == null) throw StateError('No hay una actualización en curso');
    return a.id;
  }

  /// Registra la actualización recién creada por EmpleadoProvider.editar.
  void iniciar(Actualizacion a) {
    actual = a;
    codigoSimulado = a.codigoSimulado;
    mensaje = a.mensaje;
    notifyListeners();
  }

  void limpiar() {
    actual = null;
    codigoSimulado = null;
    mensaje = null;
    notifyListeners();
  }

  void _aplicar(Actualizacion a) {
    actual = a;
    codigoSimulado = a.codigoSimulado;
    mensaje = a.mensaje;
    notifyListeners();
  }

  Future<void> cargarPorEmpleado(int idEmpleado) => consultar(() async {
        historial = await _servicio.porEmpleado(idEmpleado);
      });

  /// Actualizaciones pendientes de firma de varios empleados (pantalla "Firmas pendientes").
  /// El backend no tiene un listado global: se consulta por empleado en paralelo.
  List<Actualizacion> pendientes = [];

  Future<void> cargarPendientes(List<int> idsEmpleados) => consultar(() async {
        final listas = await Future.wait(idsEmpleados.map(_servicio.porEmpleado));
        pendientes = listas.expand((l) => l).where((a) => a.pendiente).toList()
          ..sort((a, b) => (b.fechaSolicitud ?? DateTime(0)).compareTo(a.fechaSolicitud ?? DateTime(0)));
      });

  /// Firma una actualización de la lista de pendientes.
  Future<Actualizacion> firmarPendiente(Actualizacion a, String codigo) async {
    actual = a;
    final r = await firmar(codigo);
    pendientes.removeWhere((p) => p.id == a.id && !r.pendiente);
    notifyListeners();
    return r;
  }

  /// el empleado ingresa el código; solo entonces el cambio queda aplicado.
  /// Tras firmar, la pantalla debe llamar EmpleadoProvider.cargar() para ver los datos nuevos.
  Future<Actualizacion> firmar(String codigo) async {
    try {
      final a = await _servicio.firmar(_id, codigo);
      _aplicar(a);
      return a;
    } catch (_) {
      // Un código malo cambia el estado en el servidor (intentos, vencido, código reenviado).
      await _refrescarSilencioso();
      rethrow;
    }
  }

  Future<Actualizacion> reenviar() async {
    final a = await _servicio.reenviarCodigo(_id);
    _aplicar(a);
    return a;
  }

  Future<Actualizacion> cancelar() async {
    final a = await _servicio.cancelar(_id);
    _aplicar(a);
    return a;
  }

  Future<void> _refrescarSilencioso() async {
    try {
      final a = await _servicio.obtener(_id);
      actual = a;
      codigoSimulado = null; // el código que había ya no sirve o es otro: se pide con Reenviar
    } catch (_) {}
    notifyListeners();
  }
}
