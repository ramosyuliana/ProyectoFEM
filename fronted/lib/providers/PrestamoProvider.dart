import 'dart:async';
import '../models/PlanPago.dart';
import '../models/Prestamo.dart';
import '../models/Simulacion.dart';
import '../models/SolicitudPrestamo.dart';
import '../services/ApiClient.dart';
import '../services/PrestamoService.dart';
import 'BaseProvider.dart';

/// Regla de oro: la cuota, el plan y la capacidad SIEMPRE las calcula el backend;
/// aquí solo se guardan y se muestran.
class PrestamoProvider extends BaseProvider {
  final _servicio = PrestamoService();

  // ---- lista y filtros
  List<Prestamo> prestamos = [];
  String? filtroEstado;
  int? filtroEmpleado;

  // ---- detalle y plan de pagos
  Prestamo? seleccionado;
  List<PlanPago> plan = [];

  // ---- vista previa (simulación)
  Simulacion? simulacion;
  bool simulando = false;
  String? errorSimulacion;
  Timer? _pausa;
  int _ticket = 0;

  Future<void> cargar() => consultar(() async {
        prestamos = await _servicio.listar(estado: filtroEstado, empleadoId: filtroEmpleado);
      });

  /// Pasar null quita el filtro.
  Future<void> filtrarPorEstado(String? estado) {
    filtroEstado = estado;
    return cargar();
  }

  Future<void> filtrarPorEmpleado(int? idEmpleado) {
    filtroEmpleado = idEmpleado;
    return cargar();
  }

  Future<void> seleccionar(int id) => consultar(() async {
        seleccionado = await _servicio.obtener(id);
        plan = await _servicio.planPago(id);
      });


  Future<void> cargarPlan(int id) => consultar(() async {
        plan = await _servicio.planPago(id);
      });

  // ------------------------------------------------------------------ simulación en vivo

  /// Llamar en cada cambio de monto, plazo o tipo. Espera [pausa] sin cambios antes de consultar
  /// (no satura el backend) y descarta respuestas que lleguen tarde. Pasar null limpia la vista previa.
  void simularConPausa(SolicitudPrestamo? s,
      {Duration pausa = const Duration(milliseconds: 400)}) {
    _pausa?.cancel();
    if (s == null) {
      _ticket++; // invalida cualquier respuesta en camino
      simulacion = null;
      errorSimulacion = null;
      simulando = false;
      notifyListeners();
      return;
    }
    _pausa = Timer(pausa, () => _simular(s));
  }

  Future<void> _simular(SolicitudPrestamo s) async {
    final mio = ++_ticket;
    simulando = true;
    errorSimulacion = null;
    notifyListeners();
    try {
      final r = await _servicio.simular(s);
      if (mio != _ticket) return; // llegó tarde: ya hay una consulta más nueva
      simulacion = r;
    } catch (e) {
      if (mio != _ticket) return;
      simulacion = null;
      errorSimulacion = mensajeError(e); // p. ej. "El monto solicitado supera el máximo..."
    }
    simulando = false;
    notifyListeners();
  }

  /// true si hay vista previa y la capacidad de endeudamiento se cumple.
  bool get puedeSolicitar => simulacion?.capacidad.cumple ?? false;

  // ------------------------------------------------------------------ acciones

  ///  El backend valida  y responde con el mensaje exacto si falla.
  Future<Prestamo> solicitar(SolicitudPrestamo s) async {
    final p = await _servicio.solicitar(s);
    simularConPausa(null);
    await cargar();
    return p;
  }


  Future<Prestamo> cambiarDescuentoNomina(int id, bool descuenta) async {
    final p = await _servicio.cambiarDescuentoNomina(id, descuenta);
    seleccionado = p;
    await cargar();
    return p;
  }

  @override
  void dispose() {
    _pausa?.cancel();
    super.dispose();
  }
}
