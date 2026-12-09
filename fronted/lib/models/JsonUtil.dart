/// Conversión segura de los valores que llegan del backend (BigDecimal -> número, fechas ISO).
double dec(dynamic v) => (v as num).toDouble();

double? decOpt(dynamic v) => v == null ? null : (v as num).toDouble();

DateTime? fechaOpt(dynamic v) => v == null ? null : DateTime.parse(v as String);

/// 'AAAA-MM-DD', como la espera LocalDate en el backend.
String soloFecha(DateTime d) => d.toIso8601String().substring(0, 10);
