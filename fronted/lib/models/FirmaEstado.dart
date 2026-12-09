import 'Estados.dart';
import 'JsonUtil.dart';

/// Estado de UNA firma (empleado o gerente) de un préstamo.
class InfoFirma {
  final String? nombre;
  final String estado; // sin_solicitar / pendiente / firmado / vencido
  final DateTime? enviadoEl, firmadoEl;

  InfoFirma({this.nombre, required this.estado, this.enviadoEl, this.firmadoEl});

  bool get firmado => estado == EstadoFirma.firmado;
  bool get pendiente => estado == EstadoFirma.pendiente;
  bool get vencido => estado == EstadoFirma.vencido;
  bool get sinSolicitar => estado == EstadoFirma.sinSolicitar;

  factory InfoFirma.fromJson(Map<String, dynamic> j) => InfoFirma(
        nombre: j['nombre'],
        estado: j['estado'],
        enviadoEl: fechaOpt(j['enviadoEl']),
        firmadoEl: fechaOpt(j['firmadoEl']),
      );
}

/// FirmaEstadoResponse del backend. Reemplaza al modelo Firma, que ningún endpoint devuelve.
class FirmaEstado {
  final int idPrestamo;
  final String estadoPrestamo;
  final InfoFirma empleado, gerente;
  final String? mensaje;
  final String? codigoSimulado; // solo en modo simulado

  FirmaEstado({
    required this.idPrestamo, required this.estadoPrestamo,
    required this.empleado, required this.gerente,
    this.mensaje, this.codigoSimulado,
  });

  /// RN-08: aprobado = tiene la firma del empleado Y la de la gerente.
  bool get aprobado => EstadoPrestamo.tieneDosFirmas(estadoPrestamo);

  factory FirmaEstado.fromJson(Map<String, dynamic> j) => FirmaEstado(
        idPrestamo: j['idPrestamo'],
        estadoPrestamo: j['estadoPrestamo'],
        empleado: InfoFirma.fromJson(j['empleado']),
        gerente: InfoFirma.fromJson(j['gerente']),
        mensaje: j['mensaje'],
        codigoSimulado: j['codigoSimulado'],
      );
}
