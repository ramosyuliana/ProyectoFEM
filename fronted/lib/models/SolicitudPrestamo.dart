/// Lo que envía el formulario: PrestamoRequest del backend (idEmpleado, idTipo, monto, plazoMeses, descuentaNomina).
class SolicitudPrestamo {
  final int idEmpleado, idTipo, plazoMeses;
  final double monto;
  final bool descuentaNomina;

  SolicitudPrestamo({
    required this.idEmpleado, required this.idTipo, required this.monto,
    required this.plazoMeses, this.descuentaNomina = true,
  });

  Map<String, dynamic> toJson() => {
        'idEmpleado': idEmpleado,
        'idTipo': idTipo,
        'monto': monto,
        'plazoMeses': plazoMeses,
        'descuentaNomina': descuentaNomina,
      };
}
