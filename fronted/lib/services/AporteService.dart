import '../models/Aporte.dart';
import 'ApiClient.dart';

class AporteService {
  ///  El backend espera AporteRequest(idEmpleado, periodo AAAA-MM, valor?).
  /// Si [valor] es null se usa el aporte mensual del afiliado.
  Future<Aporte> registrar(int idEmpleado, String periodo, {double? valor}) async {
    final r = await dio.post('/api/aportes', data: {
      'idEmpleado': idEmpleado,
      'periodo': periodo,
      if (valor != null) 'valor': valor,
    });
    return Aporte.fromJson(r.data);
  }

  Future<List<Aporte>> historial(int idEmpleado) async {
    final r = await dio.get('/api/aportes/empleado/$idEmpleado');
    return (r.data as List).map((j) => Aporte.fromJson(j)).toList();
  }
}
