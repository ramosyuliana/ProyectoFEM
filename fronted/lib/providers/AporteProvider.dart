import '../models/Aporte.dart';
import '../services/AporteService.dart';
import 'BaseProvider.dart';

/// Tras registrar un aporte el saldo de la afiliación cambia: la pantalla debe llamar
/// AfiliacionProvider.cargar() / cargarEstadoCuenta() para verlo.
class AporteProvider extends BaseProvider {
  final _servicio = AporteService();

  List<Aporte> historial = [];
  int? _idEmpleado;

  double get totalAportado => historial.fold(0.0, (suma, a) => suma + a.valor);

  Future<void> cargar(int idEmpleado) {
    _idEmpleado = idEmpleado;
    return consultar(() async {
      historial = await _servicio.historial(idEmpleado);
    });
  }

  /// [periodo] con formato AAAA-MM. Si [valor] es null se usa el aporte mensual del afiliado.
  /// El backend rechaza un período ya registrado.
  Future<Aporte> registrar(int idEmpleado, String periodo, {double? valor}) async {
    final a = await _servicio.registrar(idEmpleado, periodo, valor: valor);
    if (_idEmpleado == idEmpleado) await cargar(idEmpleado);
    return a;
  }
}
