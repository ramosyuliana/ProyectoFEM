import '../models/Actualizacion.dart';
import '../models/Empleado.dart';
import 'ApiClient.dart';

class EmpleadoService {
  Future<List<Empleado>> listar({String? q}) async {
    final r = await dio.get('/api/empleados',
        queryParameters: (q == null || q.isEmpty) ? null : {'q': q});
    return (r.data as List).map((j) => Empleado.fromJson(j)).toList();
  }

  Future<Empleado> obtener(int id) async {
    final r = await dio.get('/api/empleados/$id');
    return Empleado.fromJson(r.data);
  }

  Future<Empleado> crear(Empleado e) async {
    final r = await dio.post('/api/empleados', data: e.toRequest());
    return Empleado.fromJson(r.data);
  }

  /// RN-07: con la configuración por defecto del backend, editar NO cambia al empleado:
  /// responde 202 con una actualización PENDIENTE DE FIRMA (y envía el OTP al celular actual).
  /// Devuelve esa [Actualizacion]. Si el backend está con edición directa (200) devuelve null.
  Future<Actualizacion?> editar(int id, Empleado e, {int? idUsuario}) async {
    final r = await dio.put('/api/empleados/$id',
        data: e.toRequest(),
        queryParameters: idUsuario == null ? null : {'idUsuario': idUsuario});
    if (r.statusCode == 202) return Actualizacion.fromJson(r.data);
    return null;
  }

  Future<void> inactivar(int id) => dio.patch('/api/empleados/$id/inactivar');

  Future<void> activar(int id) => dio.patch('/api/empleados/$id/activar');
}
