import 'Estados.dart';
import 'JsonUtil.dart';

/// ActualizacionResponse del backend: cambio de datos pendiente de firma
class Actualizacion {
  final int id, idEmpleado;
  final String estado;
  final Map<String, String> datosNuevos;
  final DateTime? fechaSolicitud, fechaAplicacion;
  final String? mensaje;

  /// Solo viene lleno si el backend está en modo WhatsApp SIMULADO
  final String? codigoSimulado;

  Actualizacion({
    required this.id, required this.idEmpleado, required this.estado,
    required this.datosNuevos, this.fechaSolicitud, this.fechaAplicacion,
    this.mensaje, this.codigoSimulado,
  });

  bool get pendiente => estado == EstadoActualizacion.pendiente;
  bool get firmada => estado == EstadoActualizacion.firmada;

  factory Actualizacion.fromJson(Map<String, dynamic> j) => Actualizacion(
        id: j['idActualizacion'],
        idEmpleado: j['idEmpleado'],
        estado: j['estado'],
        datosNuevos: Map<String, String>.from((j['datosNuevos'] ?? {}) as Map),
        fechaSolicitud: fechaOpt(j['fechaSolicitud']),
        fechaAplicacion: fechaOpt(j['fechaAplicacion']),
        mensaje: j['mensaje'],
        codigoSimulado: j['codigoSimulado'],
      );
}
