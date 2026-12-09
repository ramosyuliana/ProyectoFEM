import 'dart:typed_data';
import '../models/Estados.dart';
import '../models/FirmaEstado.dart';
import '../services/FirmaService.dart';
import 'BaseProvider.dart';

/// Doble firma del préstamo con OTP y PDF
/// Orden: solicitarFirmas -> firmarEmpleado -> (se envía código a la gerente) -> firmarGerente -> APROBADO.
class FirmaProvider extends BaseProvider {
  final _servicio = FirmaService();

  FirmaEstado? estado;

  /// Código del ÚLTIMO envío. Solo viene en modo WhatsApp SIMULADO. Tras un firmarEmpleado exitoso
  /// es el de la GERENTE. Con CallMeBot siempre es null.
  String? codigoSimulado;
  String? mensaje;

  bool get empleadoFirmo => estado?.empleado.firmado ?? false;
  bool get gerenteFirmo => estado?.gerente.firmado ?? false;
  bool get aprobado => estado?.aprobado ?? false;

  /// El PDF solo se puede exportar con las dos firmas.
  bool get puedeDescargarPdf => aprobado;

  void limpiar() {
    estado = null;
    codigoSimulado = null;
    mensaje = null;
    notifyListeners();
  }

  void _aplicar(FirmaEstado e) {
    estado = e;
    codigoSimulado = e.codigoSimulado;
    mensaje = e.mensaje;
    notifyListeners();
  }

  /// Ante un error (código malo, vencido...) el servidor ya cambió algo: intentos, estado
  /// 'vencido' o un código nuevo. Se refresca el estado para que la pantalla no quede desfasada.
  Future<void> _refrescarSilencioso(int idPrestamo) async {
    try {
      estado = await _servicio.estado(idPrestamo);
      codigoSimulado = null; // si se reenvió un código nuevo, solo está en el log: usar Reenviar
    } catch (_) {}
    notifyListeners();
  }

  Future<void> cargarEstado(int idPrestamo) => consultar(() async {
        estado = await _servicio.estado(idPrestamo);
        codigoSimulado = null;
        mensaje = null;
      });

  ///  envía el código al empleado.
  Future<FirmaEstado> solicitarFirmas(int idPrestamo) async {
    final e = await _servicio.solicitarFirmas(idPrestamo);
    _aplicar(e);
    return e;
  }

  Future<FirmaEstado> firmarEmpleado(int idPrestamo, String codigo) async {
    try {
      final e = await _servicio.firmarEmpleado(idPrestamo, codigo);
      _aplicar(e); // codigoSimulado = el de la gerente
      return e;
    } catch (_) {
      await _refrescarSilencioso(idPrestamo);
      rethrow;
    }
  }

  ///  Al terminar, si estado.aprobado es true el préstamo quedó APROBADO.
  Future<FirmaEstado> firmarGerente(int idPrestamo, String codigo) async {
    try {
      final e = await _servicio.firmarGerente(idPrestamo, codigo);
      _aplicar(e);
      return e;
    } catch (_) {
      await _refrescarSilencioso(idPrestamo);
      rethrow;
    }
  }

  /// [firmante]: Firmante.empleado o Firmante.gerente (en minúsculas).
  Future<FirmaEstado> reenviarCodigo(int idPrestamo, String firmante) async {
    final e = await _servicio.reenviarCodigo(idPrestamo, firmante);
    _aplicar(e);
    return e;
  }

  Future<FirmaEstado> reenviarAlEmpleado(int idPrestamo) =>
      reenviarCodigo(idPrestamo, Firmante.empleado);

  Future<FirmaEstado> reenviarALaGerente(int idPrestamo) =>
      reenviarCodigo(idPrestamo, Firmante.gerente);

  /// Devuelve los bytes; la pantalla los abre/comparte (paquete `printing`).
  /// Lanza la excepción con el mensaje del backend si faltan firmas.
  Future<Uint8List> descargarPdf(int idPrestamo) => _servicio.pdf(idPrestamo);
}
