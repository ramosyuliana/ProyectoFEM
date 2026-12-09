import '../models/afiliacion.dart';
import '../models/EstadoCuenta.dart';
import '../models/JsonUtil.dart';
import 'ApiClient.dart';

class AfiliacionService {

  Future<Afiliacion> afiliar(int idEmpleado, double aporteMensual, {DateTime? fecha}) async {
    final r = await dio.post('/api/afiliaciones', data: {
      'idEmpleado': idEmpleado,
      'aporteMensual': aporteMensual,
      if (fecha != null) 'fechaAfiliacion': soloFecha(fecha),
    });
    return Afiliacion.fromJson(r.data);
  }

  Future<List<Afiliacion>> listar() async {
    final r = await dio.get('/api/afiliaciones');
    return (r.data as List).map((j) => Afiliacion.fromJson(j)).toList();
  }

  Future<Afiliacion> obtenerPorEmpleado(int idEmpleado) async {
    final r = await dio.get('/api/afiliaciones/empleado/$idEmpleado');
    return Afiliacion.fromJson(r.data);
  }

  Future<Afiliacion> cambiarAporte(int idEmpleado, double aporteMensual) async {
    final r = await dio.put('/api/afiliaciones/empleado/$idEmpleado/aporte-mensual',
        data: {'aporteMensual': aporteMensual});
    return Afiliacion.fromJson(r.data);
  }


  Future<EstadoCuenta> estadoCuenta(int idEmpleado) async {
    final r = await dio.get('/api/afiliaciones/empleado/$idEmpleado/estado-cuenta');
    return EstadoCuenta.fromJson(r.data);
  }
}
