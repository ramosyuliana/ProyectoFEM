import '../models/Afiliacion.dart';
import '../models/EstadoCuenta.dart';
import '../services/AfiliacionService.dart';
import 'BaseProvider.dart';


class AfiliacionProvider extends BaseProvider {
  final _servicio = AfiliacionService();

  List<Afiliacion> afiliaciones = [];
  EstadoCuenta? estadoCuenta;

  bool estaAfiliado(int idEmpleado) => afiliaciones.any((a) => a.empleado.id == idEmpleado);

  Afiliacion? deEmpleado(int idEmpleado) {
    for (final a in afiliaciones) {
      if (a.empleado.id == idEmpleado) return a;
    }
    return null;
  }

  Future<void> cargar() => consultar(() async {
        afiliaciones = await _servicio.listar();
      });

  ///El backend valida: empleado activo, no afiliado antes, y aporte <= 50 % del salario.
  Future<Afiliacion> afiliar(int idEmpleado, double aporteMensual, {DateTime? fecha}) async {
    final a = await _servicio.afiliar(idEmpleado, aporteMensual, fecha: fecha);
    await cargar();
    return a;
  }

  Future<Afiliacion> cambiarAporte(int idEmpleado, double aporteMensual) async {
    final a = await _servicio.cambiarAporte(idEmpleado, aporteMensual);
    await cargar();
    return a;
  }

  ///saldo de ahorro y préstamos vigentes.
  Future<void> cargarEstadoCuenta(int idEmpleado) {
    estadoCuenta = null;
    return consultar(() async {
      estadoCuenta = await _servicio.estadoCuenta(idEmpleado);
    });
  }
}
