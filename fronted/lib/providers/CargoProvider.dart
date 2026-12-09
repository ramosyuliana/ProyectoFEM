import '../models/Cargo.dart';
import '../services/CargoService.dart';
import 'BaseProvider.dart';

class CargoProvider extends BaseProvider {
  final _servicio = CargoService();
  List<Cargo> cargos = [];

  Cargo? porId(int id) {
    for (final c in cargos) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> cargar() => consultar(() async {
        cargos = await _servicio.listar();
      });

  Future<void> crear(String nombre, double salario) async {
    await _servicio.crear(nombre, salario);
    await cargar();
  }

  Future<void> editar(int id, String nombre, double salario) async {
    await _servicio.editar(id, nombre, salario);
    await cargar();
  }
}
