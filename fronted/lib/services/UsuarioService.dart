import '../models/Usuario.dart';
import 'ApiClient.dart';

class UsuarioService {
  Future<List<Usuario>> listar({String? rol}) async {
    final r = await dio.get('/api/usuarios',
        queryParameters: (rol == null || rol.isEmpty) ? null : {'rol': rol});
    return (r.data as List).map((j) => Usuario.fromJson(j)).toList();
  }
}
