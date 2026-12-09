import 'Empleado.dart';
import 'Estados.dart';
import 'JsonUtil.dart';
import 'TipoPrestamo.dart';

/// Solo lectura. Para solicitar o simular se usa SolicitudPrestamo (solo ids, sin objetos completos).
class Prestamo {
  final int? id;
  final Empleado empleado;
  final TipoPrestamo tipo;
  final double monto;
  final int plazoMeses;
  final double? tasa, cuotaMensual;
  final bool descuentaNomina;
  final String? estado;
  final DateTime? fechaSolicitud, fechaAprobacion;

  Prestamo({
    this.id, required this.empleado, required this.tipo,
    required this.monto, required this.plazoMeses, this.tasa,
    this.cuotaMensual, this.descuentaNomina = true, this.estado,
    this.fechaSolicitud, this.fechaAprobacion,
  });

  bool get tieneDosFirmas => EstadoPrestamo.tieneDosFirmas(estado);
  bool get esSolicitado => estado == EstadoPrestamo.solicitado;

  factory Prestamo.fromJson(Map<String, dynamic> j) => Prestamo(
        id: j['idPrestamo'],
        empleado: Empleado.fromJson(j['empleado']),
        tipo: TipoPrestamo.fromJson(j['tipo']),
        monto: dec(j['monto']),
        plazoMeses: j['plazoMeses'],
        tasa: decOpt(j['tasa']),
        cuotaMensual: decOpt(j['cuotaMensual']),
        descuentaNomina: j['descuentaNomina'] ?? true,
        estado: j['estado'],
        fechaSolicitud: fechaOpt(j['fechaSolicitud']),
        fechaAprobacion: fechaOpt(j['fechaAprobacion']),
      );
}
