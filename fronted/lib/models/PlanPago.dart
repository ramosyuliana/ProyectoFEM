import 'JsonUtil.dart';

/// Solo lectura: lo genera el backend al solicitar el préstamo.
class PlanPago {
  final int id;
  final int numero;
  final DateTime fechaVencimiento;
  final double valorCuota, interes, abonoCapital, saldo;
  final String estado; // pendiente / pagada

  PlanPago({
    required this.id, required this.numero, required this.fechaVencimiento,
    required this.valorCuota, required this.interes,
    required this.abonoCapital, required this.saldo, required this.estado,
  });

  bool get pagada => estado == 'pagada';

  factory PlanPago.fromJson(Map<String, dynamic> j) => PlanPago(
        id: j['idPlan'],
        numero: j['numero'],
        fechaVencimiento: DateTime.parse(j['fechaVencimiento']),
        valorCuota: dec(j['valorCuota']),
        interes: dec(j['interes']),
        abonoCapital: dec(j['abonoCapital']),
        saldo: dec(j['saldo']),
        estado: j['estado'],
      );
}
