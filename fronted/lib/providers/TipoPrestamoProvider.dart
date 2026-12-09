import '../models/TipoPrestamo.dart';
import '../services/TipoPrestamoService.dart';
import 'BaseProvider.dart';


class TipoPrestamoProvider extends BaseProvider {
  final _servicio = TipoPrestamoService();
  List<TipoPrestamo> tipos = [];

  TipoPrestamo? porId(int id) {
    for (final t in tipos) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> cargar() => consultar(() async {
        tipos = await _servicio.listar();
      });

  Future<void> crear(TipoPrestamo t) async {
    await _servicio.crear(t);
    await cargar();
  }

  /// Cambiar los parámetros NO afecta a los préstamos ya otorgados (cada uno guarda su tasa).
  Future<void> editar(int id, TipoPrestamo t) async {
    await _servicio.editar(id, t);
    await cargar();
  }
}
