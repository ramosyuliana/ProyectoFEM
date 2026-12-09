import 'package:intl/intl.dart';
import '../models/Estados.dart';

/// Formatos de presentación (COP, fechas, períodos) usados por todas las pantallas.
class Formato {
  static final _miles = NumberFormat.decimalPattern('es_CO');

  static const meses = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  /// $3.200.000
  /// (es_CO pone el símbolo al final; los prototipos lo muestran al inicio).
  static String moneda(num v) => '${v < 0 ? '-' : ''}\$${_miles.format(v.abs().round())}';

  /// 1.057.614.892
  static String miles(num v) => _miles.format(v);

  /// Documento con puntos si es numérico.
  static String documento(String d) {
    final n = int.tryParse(d);
    return n == null ? d : miles(n);
  }

  static String fecha(DateTime? d) => d == null ? '—' : DateFormat('dd/MM/yyyy').format(d);

  static String fechaHora(DateTime? d) => d == null ? '—' : DateFormat('dd/MM/yyyy · HH:mm').format(d);

  static String porcentaje(num v, {int decimales = 2}) => '${v.toStringAsFixed(decimales)} %';

  /// 'AAAA-MM' -> 'Diciembre 2026'
  static String periodo(String p) {
    final partes = p.split('-');
    if (partes.length != 2) return p;
    final m = int.tryParse(partes[1]);
    if (m == null || m < 1 || m > 12) return p;
    return '${meses[m - 1]} ${partes[0]}';
  }

  /// 'AAAA-MM' -> 'Dic 2026'
  static String periodoCorto(String p) {
    final largo = periodo(p);
    final i = largo.indexOf(' ');
    return i <= 3 ? largo : '${largo.substring(0, 3)}${largo.substring(i)}';
  }

  static String iniciales(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return '?';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    // Primer nombre + primer apellido (si hay 4 palabras, el apellido es la tercera).
    final apellido = partes.length >= 4 ? partes[2] : partes.last;
    return (partes.first[0] + apellido[0]).toUpperCase();
  }

  /// 'María Fernanda Rojas' -> 'M. F. Rojas'
  static String nombreCorto(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+'));
    if (partes.length < 2) return nombre;
    final apellido = partes.length >= 4 ? partes[2] : partes.last;
    final nombres = partes.take(partes.length >= 4 ? 2 : partes.length - 1);
    return '${nombres.map((n) => '${n[0]}.').join(' ')} $apellido';
  }

  static int edad(DateTime nacimiento) {
    final hoy = DateTime.now();
    var e = hoy.year - nacimiento.year;
    if (hoy.month < nacimiento.month || (hoy.month == nacimiento.month && hoy.day < nacimiento.day)) e--;
    return e;
  }

  static String estadoPrestamo(String? e) => switch (e) {
        EstadoPrestamo.solicitado => 'Solicitado',
        EstadoPrestamo.aprobado => 'Aprobado',
        EstadoPrestamo.enPago => 'En pago',
        EstadoPrestamo.pagado => 'Pagado',
        _ => e ?? '—',
      };

  /// Convierte "3.200.000" o "$3.200.000" en 3200000.
  static double? leerNumero(String texto) {
    final limpio = texto.replaceAll(RegExp(r'[^0-9,]'), '').replaceAll(',', '.');
    return double.tryParse(limpio);
  }
}
