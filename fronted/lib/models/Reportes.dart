import 'JsonUtil.dart';

class LineaDescuento {
  final int idEmpleado;
  final String empleado;
  final double aporte, cuotas, total;

  LineaDescuento({
    required this.idEmpleado, required this.empleado,
    required this.aporte, required this.cuotas, required this.total,
  });

  factory LineaDescuento.fromJson(Map<String, dynamic> j) => LineaDescuento(
        idEmpleado: j['idEmpleado'],
        empleado: j['empleado'],
        aporte: dec(j['aporte']),
        cuotas: dec(j['cuotas']),
        total: dec(j['total']),
      );
}

/// RF-22: descuentos por empleado y total recaudado del período.
class ReporteDescuentos {
  final String periodo;
  final List<LineaDescuento> empleados;
  final double totalRecaudado;

  ReporteDescuentos({required this.periodo, required this.empleados, required this.totalRecaudado});

  factory ReporteDescuentos.fromJson(Map<String, dynamic> j) => ReporteDescuentos(
        periodo: j['periodo'],
        empleados: (j['empleados'] as List).map((l) => LineaDescuento.fromJson(l)).toList(),
        totalRecaudado: dec(j['totalRecaudado']),
      );
}

/// RF-23: préstamos por tipo y estado.
class ResumenPrestamos {
  final String tipo, estado;
  final int cantidad;
  final double montoTotal;

  ResumenPrestamos({
    required this.tipo, required this.estado, required this.cantidad, required this.montoTotal,
  });

  factory ResumenPrestamos.fromJson(Map<String, dynamic> j) => ResumenPrestamos(
        tipo: j['tipo'],
        estado: j['estado'],
        cantidad: j['cantidad'],
        montoTotal: dec(j['montoTotal']),
      );
}

class EndeudamientoEmpleado {
  final int idEmpleado;
  final String empleado;
  final double salario, totalCuotas, pctCuotasSalario, aporteMensual, pctEndeudamiento;

  EndeudamientoEmpleado({
    required this.idEmpleado, required this.empleado, required this.salario,
    required this.totalCuotas, required this.pctCuotasSalario,
    required this.aporteMensual, required this.pctEndeudamiento,
  });

  factory EndeudamientoEmpleado.fromJson(Map<String, dynamic> j) => EndeudamientoEmpleado(
        idEmpleado: j['idEmpleado'],
        empleado: j['empleado'],
        salario: dec(j['salario']),
        totalCuotas: dec(j['totalCuotas']),
        pctCuotasSalario: dec(j['pctCuotasSalario']),
        aporteMensual: dec(j['aporteMensual']),
        pctEndeudamiento: dec(j['pctEndeudamiento']),
      );
}

class RecaudadoTipo {
  final String tipoPrestamo;
  final int cuotasDescontadas;
  final double totalRecaudado;

  RecaudadoTipo({
    required this.tipoPrestamo, required this.cuotasDescontadas, required this.totalRecaudado,
  });

  factory RecaudadoTipo.fromJson(Map<String, dynamic> j) => RecaudadoTipo(
        tipoPrestamo: j['tipoPrestamo'],
        cuotasDescontadas: j['cuotasDescontadas'],
        totalRecaudado: dec(j['totalRecaudado']),
      );
}
