import '../models/Actualizacion.dart';
import 'ApiClient.dart';

/// Cambios de datos del empleado pendientes de firma OTP
/// Se crean con EmpleadoService.editar
class ActualizacionService {
  Future<Actualizacion> obtener(int id) async {
    final r = await dio.get('/api/actualizaciones/$id');
    return Actualizacion.fromJson(r.data);
  }

  Future<List<Actualizacion>> porEmpleado(int idEmpleado) async {
    final r = await dio.get('/api/empleados/$idEmpleado/actualizaciones');
    return (r.data as List).map((j) => Actualizacion.fromJson(j)).toList();
  }

  /// El empleado ingresa el código; solo entonces el cambio queda aplicado.
  Future<Actualizacion> firmar(int id, String codigo) async {
    final r = await dio.post('/api/actualizaciones/$id/firmar', data: {'codigo': codigo});
    return Actualizacion.fromJson(r.data);
  }

  Future<Actualizacion> reenviarCodigo(int id) async {
    final r = await dio.post('/api/actualizaciones/$id/reenviar-codigo');
    return Actualizacion.fromJson(r.data);
  }

  Future<Actualizacion> cancelar(int id) async {
    final r = await dio.patch('/api/actualizaciones/$id/cancelar');
    return Actualizacion.fromJson(r.data);
  }
}
