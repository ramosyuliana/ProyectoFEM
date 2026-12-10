import '../models/Actualizacion.dart';
import '../models/Empleado.dart';
import '../services/EmpleadoService.dart';
import 'BaseProvider.dart';

class EmpleadoProvider extends BaseProvider {
  final _servicio = EmpleadoService();

  List<Empleado> empleados = [];
  String _busqueda = '';
  bool soloActivos = false;

  /// Lo que muestra la lista (respeta el filtro "solo activos").
  List<Empleado> get visibles =>
      soloActivos ? empleados.where((e) => e.activo).toList() : empleados;

  /// Para los selectores de afiliar y de préstamo. OJO: si hay una búsqueda activa, [empleados]
  /// viene filtrado; llame a cargar(q: '') antes de abrir esos formularios.
  List<Empleado> get activos => empleados.where((e) => e.activo).toList();

  String get busqueda => _busqueda;

  /// lista y busca por documento o apellido.
  Future<void> cargar({String? q}) {
    if (q != null) _busqueda = q;
    return consultar(() async {
      empleados = await _servicio.listar(q: _busqueda);
    });
  }

  void alternarSoloActivos() {
    soloActivos = !soloActivos;
    notifyListeners();
  }

  /// el backend rechaza documento o celular repetidos con mensaje en español.
  Future<Empleado> crear(Empleado e) async {
    final nuevo = await _servicio.crear(e);
    await cargar();
    return nuevo;
  }

  /// Normalmente devuelve la [Actualizacion] PENDIENTE DE FIRMA (el empleado NO cambia
  /// todavía). Pásela a ActualizacionProvider.iniciar() y abra la pantalla de código.
  /// Devuelve null solo si el backend está en modo edición directa.
  Future<Actualizacion?> editar(Empleado e, {int? idUsuario}) async {
    final pendiente = await _servicio.editar(e.id!, e, idUsuario: idUsuario);
    await cargar();
    return pendiente;
  }

  /// borrado lógico.
  Future<void> inactivar(int id) async {
    await _servicio.inactivar(id);
    await cargar();
  }

  /// Reactiva un empleado inactivado.
  Future<void> activar(int id) async {
    await _servicio.activar(id);
    await cargar();
  }
}
