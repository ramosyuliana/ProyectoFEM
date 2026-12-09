import 'JsonUtil.dart';

class NominaResultado {
  final String periodo;
  final int empleadosProcesados, descuentosAporte, descuentosCuota;
  final double totalAportes, totalCuotas, totalDescontado;

  NominaResultado({
    required this.periodo, required this.empleadosProcesados,
    required this.descuentosAporte, required this.descuentosCuota,
    required this.totalAportes, required this.totalCuotas, required this.totalDescontado,
  });

  factory NominaResultado.fromJson(Map<String, dynamic> j) => NominaResultado(
        periodo: j['periodo'],
        empleadosProcesados: j['empleadosProcesados'],
        descuentosAporte: j['descuentosAporte'],
        descuentosCuota: j['descuentosCuota'],
        totalAportes: dec(j['totalAportes']),
        totalCuotas: dec(j['totalCuotas']),
        totalDescontado: dec(j['totalDescontado']),
      );
}
