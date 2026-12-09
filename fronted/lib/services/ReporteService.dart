import '../models/Reportes.dart';
import 'ApiClient.dart';

class ReporteService {

  Future<ReporteDescuentos> descuentos(String periodo) async {
    final r = await dio.get('/api/reportes/descuentos', queryParameters: {'periodo': periodo});
    return ReporteDescuentos.fromJson(r.data);
  }

  Future<List<ResumenPrestamos>> prestamosPorTipoEstado() async {
    final r = await dio.get('/api/reportes/prestamos-por-tipo-estado');
    return (r.data as List).map((j) => ResumenPrestamos.fromJson(j)).toList();
  }

  Future<List<EndeudamientoEmpleado>> endeudamiento() async {
    final r = await dio.get('/api/reportes/endeudamiento');
    return (r.data as List).map((j) => EndeudamientoEmpleado.fromJson(j)).toList();
  }

  Future<List<RecaudadoTipo>> recaudadoPorTipo() async {
    final r = await dio.get('/api/reportes/recaudado-por-tipo');
    return (r.data as List).map((j) => RecaudadoTipo.fromJson(j)).toList();
  }
}
