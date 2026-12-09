import '../models/NominaResultado.dart';
import '../services/NominaService.dart';
import 'BaseProvider.dart';


class NominaProvider extends BaseProvider {
  final _servicio = NominaService();

  List<String> periodos = [];
  NominaResultado? ultimoResultado;

  /// 'AAAA-MM' a partir de un mes elegido en pantalla.
  static String formatoPeriodo(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  bool existe(String periodo) => periodos.contains(periodo);

  Future<void> cargarPeriodos() => consultar(() async {
        periodos = await _servicio.periodos();
      });

  /// El backend rechaza un período ya generado ("La nómina del período X ya fue generada").
  Future<NominaResultado> generar(String periodo) async {
    final r = await _servicio.generar(periodo);
    ultimoResultado = r;
    await cargarPeriodos();
    return r;
  }
}
