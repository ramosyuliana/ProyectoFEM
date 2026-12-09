import '../models/PlanPago.dart';
import '../models/Prestamo.dart';
import '../models/Simulacion.dart';
import '../models/SolicitudPrestamo.dart';
import 'ApiClient.dart';

class PrestamoService {
  /// Vista previa de cuota, plan y capacidad de endeudamiento, SIN guardar.
  Future<Simulacion> simular(SolicitudPrestamo s) async {
    final r = await dio.post('/api/prestamos/simular', data: s.toJson());
    return Simulacion.fromJson(r.data);
  }

  /// Queda en estado 'solicitado' con su plan de pagos.
  Future<Prestamo> solicitar(SolicitudPrestamo s) async {
    final r = await dio.post('/api/prestamos', data: s.toJson());
    return Prestamo.fromJson(r.data);
  }

  Future<List<Prestamo>> listar({String? estado, int? empleadoId}) async {
    final params = <String, dynamic>{
      if (estado != null && estado.isNotEmpty) 'estado': estado,
      if (empleadoId != null) 'empleadoId': empleadoId,
    };
    final r = await dio.get('/api/prestamos', queryParameters: params.isEmpty ? null : params);
    return (r.data as List).map((j) => Prestamo.fromJson(j)).toList();
  }

  Future<Prestamo> obtener(int id) async {
    final r = await dio.get('/api/prestamos/$id');
    return Prestamo.fromJson(r.data);
  }

  Future<List<PlanPago>> planPago(int id) async {
    final r = await dio.get('/api/prestamos/$id/plan-pago');
    return (r.data as List).map((j) => PlanPago.fromJson(j)).toList();
  }

  /// Marca o desmarca el descuento por nómina (una libranza siempre se descuenta).
  Future<Prestamo> cambiarDescuentoNomina(int id, bool descuentaNomina) async {
    final r = await dio.patch('/api/prestamos/$id/descuento-nomina',
        data: {'descuentaNomina': descuentaNomina});
    return Prestamo.fromJson(r.data);
  }
}
