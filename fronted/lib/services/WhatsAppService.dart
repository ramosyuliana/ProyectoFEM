import 'ApiClient.dart';

/// Estado de la conexión del número de WhatsApp del fondo (Evolution API).
class EstadoWhatsApp {
  /// "simulado" o "evolution".
  final String modo;

  /// open | connecting | close | no_existe | sin_servicio
  final String estado;
  final String? instancia;
  final String? numero;
  final String? perfil;
  final String? detalle;

  /// QR como data URL ("data:image/png;base64,...") cuando se está vinculando.
  final String? qr;
  final String? codigoVinculacion;

  const EstadoWhatsApp({
    required this.modo, required this.estado, this.instancia, this.numero,
    this.perfil, this.detalle, this.qr, this.codigoVinculacion,
  });

  bool get simulado => modo == 'simulado';
  bool get conectado => estado == 'open';

  factory EstadoWhatsApp.fromJson(Map<String, dynamic> j) => EstadoWhatsApp(
        modo: j['modo'] ?? 'simulado',
        estado: j['estado'] ?? (j['modo'] == 'simulado' ? 'simulado' : 'close'),
        instancia: j['instancia'],
        numero: j['numero'],
        perfil: j['perfil'],
        detalle: j['detalle'],
        qr: j['qr'],
        codigoVinculacion: j['codigoVinculacion'],
      );
}

class WhatsAppService {
  Future<EstadoWhatsApp> estado() async =>
      EstadoWhatsApp.fromJson((await dio.get('/api/whatsapp/estado')).data);

  Future<EstadoWhatsApp> conectar() async =>
      EstadoWhatsApp.fromJson((await dio.post('/api/whatsapp/conectar')).data);

  Future<EstadoWhatsApp> desconectar() async =>
      EstadoWhatsApp.fromJson((await dio.post('/api/whatsapp/desconectar')).data);

  Future<String> enviarPrueba(String celular) async {
    final r = await dio.post('/api/whatsapp/prueba', data: {'celular': celular});
    return r.data['mensaje'] as String;
  }
}
