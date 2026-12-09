import 'Empleado.dart';
import 'JsonUtil.dart';

/// Solo lectura. Para afiliar se envían los datos sueltos
class Afiliacion {
  final int? id;
  final Empleado empleado;
  final DateTime fechaAfiliacion;
  final double aporteMensual;
  final double saldoAhorro;

  Afiliacion({
    this.id, required this.empleado, required this.fechaAfiliacion,
    required this.aporteMensual, this.saldoAhorro = 0,
  });

  factory Afiliacion.fromJson(Map<String, dynamic> j) => Afiliacion(
        id: j['idAfiliacion'],
        empleado: Empleado.fromJson(j['empleado']),
        fechaAfiliacion: DateTime.parse(j['fechaAfiliacion']),
        aporteMensual: dec(j['aporteMensual']),
        saldoAhorro: decOpt(j['saldoAhorro']) ?? 0,
      );
}
