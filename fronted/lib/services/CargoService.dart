import '../models/Cargo.dart';
import 'ApiClient.dart';

class CargoService {
  Future<List<Cargo>> listar() async {
    final r = await dio.get('/api/cargos');
    return (r.data as List).map((j) => Cargo.fromJson(j)).toList();
  }

  Future<void> crear(String nombre, double salario) =>
      dio.post('/api/cargos', data: {'nombre': nombre, 'salario': salario});

  Future<void> editar(int id, String nombre, double salario) =>
      dio.put('/api/cargos/$id', data: {'nombre': nombre, 'salario': salario});
}
