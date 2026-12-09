import '../services/WhatsAppService.dart';
import 'BaseProvider.dart';

/// Conexión del WhatsApp del fondo. Consultas con [consultar]; acciones lanzan la excepción.
class WhatsAppProvider extends BaseProvider {
  final _service = WhatsAppService();

  EstadoWhatsApp? estado;

  Future<void> cargar() => consultar(() async => estado = await _service.estado());

  /// Refresco silencioso (sin spinner) para seguir el escaneo del QR.
  Future<void> refrescar() async {
    try {
      // Mientras se vincula, el estado trae el QR vigente (Evolution lo renueva cada ~20 s).
      estado = await _service.estado();
      error = null;
    } catch (_) {
      // Un fallo puntual del sondeo no borra lo que se ve en pantalla.
    }
    notifyListeners();
  }

  Future<void> conectar() async {
    estado = await _service.conectar();
    notifyListeners();
  }

  Future<void> desconectar() async {
    estado = await _service.desconectar();
    notifyListeners();
  }

  Future<String> enviarPrueba(String celular) => _service.enviarPrueba(celular);
}
