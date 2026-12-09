import 'JsonUtil.dart';

class CuotaCalculada {
  final int numero;
  final DateTime fechaVencimiento;
  final double valorCuota, interes, abonoCapital, saldo;

  CuotaCalculada({
    required this.numero, required this.fechaVencimiento, required this.valorCuota,
    required this.interes, required this.abonoCapital, required this.saldo,
  });

  factory CuotaCalculada.fromJson(Map<String, dynamic> j) => CuotaCalculada(
        numero: j['numero'],
        fechaVencimiento: DateTime.parse(j['fechaVencimiento']),
        valorCuota: dec(j['valorCuota']),
        interes: dec(j['interes']),
        abonoCapital: dec(j['abonoCapital']),
        saldo: dec(j['saldo']),
      );
}

/// RN-05: aporte mensual + cuotas de todos los préstamos vigentes <= 50 % del salario.
class CapacidadEndeudamiento {
  final double salario, limite, aporteMensual, cuotasVigentes, cuotaNueva, totalComprometido;
  final bool cumple;

  CapacidadEndeudamiento({
    required this.salario, required this.limite, required this.aporteMensual,
    required this.cuotasVigentes, required this.cuotaNueva,
    required this.totalComprometido, required this.cumple,
  });

  factory CapacidadEndeudamiento.fromJson(Map<String, dynamic> j) => CapacidadEndeudamiento(
        salario: dec(j['salario']),
        limite: dec(j['limite']),
        aporteMensual: dec(j['aporteMensual']),
        cuotasVigentes: dec(j['cuotasVigentes']),
        cuotaNueva: dec(j['cuotaNueva']),
        totalComprometido: dec(j['totalComprometido']),
        cumple: j['cumple'],
      );
}

/// SimulacionResponse: vista previa de la solicitud, sin guardar nada.
class Simulacion {
  final double cuotaMensual, totalAPagar, totalIntereses, tasaMensual;
  final CapacidadEndeudamiento capacidad;
  final List<CuotaCalculada> plan;

  Simulacion({
    required this.cuotaMensual, required this.totalAPagar, required this.totalIntereses,
    required this.tasaMensual, required this.capacidad, required this.plan,
  });

  factory Simulacion.fromJson(Map<String, dynamic> j) => Simulacion(
        cuotaMensual: dec(j['cuotaMensual']),
        totalAPagar: dec(j['totalAPagar']),
        totalIntereses: dec(j['totalIntereses']),
        tasaMensual: dec(j['tasaMensual']),
        capacidad: CapacidadEndeudamiento.fromJson(j['capacidad']),
        plan: (j['plan'] as List).map((c) => CuotaCalculada.fromJson(c)).toList(),
      );
}
