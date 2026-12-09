import '../models/TipoPrestamo.dart';
import 'ApiClient.dart';

class TipoPrestamoService {
  Future<List<TipoPrestamo>> listar() async {
    final r = await dio.get('/api/tipos-prestamo');
    return (r.data as List).map((j) => TipoPrestamo.fromJson(j)).toList();
  }

  Future<void> crear(TipoPrestamo t) => dio.post('/api/tipos-prestamo', data: t.toRequest());

  Future<void> editar(int id, TipoPrestamo t) =>
      dio.put('/api/tipos-prestamo/$id', data: t.toRequest());
}
