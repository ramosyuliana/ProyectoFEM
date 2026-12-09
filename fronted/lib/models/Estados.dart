/// Valores de estado iguales a los del backend (Constantes.java). Evita escribir textos sueltos.
class EstadoPrestamo {
  static const solicitado = 'solicitado';
  static const aprobado = 'aprobado';
  static const enPago = 'en_pago';
  static const pagado = 'pagado';
  static const todos = [solicitado, aprobado, enPago, pagado];

  /// Un préstamo ya aprobado (tiene las dos firmas) aunque luego pase a en_pago o pagado.
  static bool tieneDosFirmas(String? e) => e == aprobado || e == enPago || e == pagado;
}


class Firmante {
  static const empleado = 'empleado';
  static const gerente = 'gerente';
}

class EstadoFirma {
  static const sinSolicitar = 'sin_solicitar';
  static const pendiente = 'pendiente';
  static const firmado = 'firmado';
  static const vencido = 'vencido';
}

class EstadoActualizacion {
  static const pendiente = 'pendiente';
  static const firmada = 'firmada';
  static const cancelada = 'cancelada';
}
