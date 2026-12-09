import 'JsonUtil.dart';

class PrestamoResumen {
  final int idPrestamo;
  final String tipo, estado;
  final double monto, cuotaMensual;
  final int cuotasPagadas, cuotasPendientes;

  PrestamoResumen({
    required this.idPrestamo, required this.tipo, required this.estado,
    required this.monto, required this.cuotaMensual,
    required this.cuotasPagadas, required this.cuotasPendientes,
  });

  factory PrestamoResumen.fromJson(Map<String, dynamic> j) => PrestamoResumen(
        idPrestamo: j['idPrestamo'],
        tipo: j['tipo'],
        estado: j['estado'],
        monto: dec(j['monto']),
        cuotaMensual: dec(j['cuotaMensual']),
        cuotasPagadas: j['cuotasPagadas'],
        cuotasPendientes: j['cuotasPendientes'],
      );
}

/// EstadoCuentaResponse: saldo de ahorro y préstamos vigentes.
class EstadoCuenta {
  final int idEmpleado;
  final String afiliado;
  final DateTime fechaAfiliacion;
  final double aporteMensual, saldoAhorro;
  final List<PrestamoResumen> prestamosVigentes;

  EstadoCuenta({
    required this.idEmpleado, required this.afiliado, required this.fechaAfiliacion,
    required this.aporteMensual, required this.saldoAhorro, required this.prestamosVigentes,
  });

  factory EstadoCuenta.fromJson(Map<String, dynamic> j) => EstadoCuenta(
        idEmpleado: j['idEmpleado'],
        afiliado: j['afiliado'],
        fechaAfiliacion: DateTime.parse(j['fechaAfiliacion']),
        aporteMensual: dec(j['aporteMensual']),
        saldoAhorro: dec(j['saldoAhorro']),
        prestamosVigentes:
            (j['prestamosVigentes'] as List).map((p) => PrestamoResumen.fromJson(p)).toList(),
      );
}
