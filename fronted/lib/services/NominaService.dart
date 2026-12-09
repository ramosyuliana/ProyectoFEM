import '../models/NominaResultado.dart';
import 'ApiClient.dart';

class NominaService {

  Future<NominaResultado> generar(String periodo) async {
    final r = await dio.post('/api/nomina/$periodo');
    return NominaResultado.fromJson(r.data);
  }

  Future<List<String>> periodos() async {
    final r = await dio.get('/api/nomina/periodos');
    return (r.data as List).cast<String>();
  }
}
