import '../models/Reportes.dart';
import '../services/ReporteService.dart';
import 'BaseProvider.dart';

/// RF-22, RF-23 y las consultas de la sección 6.2.
class ReporteProvider extends BaseProvider {
  final _servicio = ReporteService();

  ReporteDescuentos? descuentos;
  List<ResumenPrestamos> prestamosPorTipoEstado = [];
  List<EndeudamientoEmpleado> endeudamiento = [];
  List<RecaudadoTipo> recaudadoPorTipo = [];

  /// RF-22. [periodo] con formato AAAA-MM.
  Future<void> cargarDescuentos(String periodo) => consultar(() async {
        descuentos = await _servicio.descuentos(periodo);
      });

  /// RF-23 (deseable)
  Future<void> cargarPrestamosPorTipoEstado() => consultar(() async {
        prestamosPorTipoEstado = await _servicio.prestamosPorTipoEstado();
      });

  Future<void> cargarEndeudamiento() => consultar(() async {
        endeudamiento = await _servicio.endeudamiento();
      });

  Future<void> cargarRecaudadoPorTipo() => consultar(() async {
        recaudadoPorTipo = await _servicio.recaudadoPorTipo();
      });
}
