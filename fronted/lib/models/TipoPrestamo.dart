class TipoPrestamo {
  final int? id;
  final String nombre;
  final double montoMax;
  final int plazoMax;
  final double tasa; // % mensual

  TipoPrestamo({
    this.id, required this.nombre, required this.montoMax,
    required this.plazoMax, required this.tasa,
  });

  factory TipoPrestamo.fromJson(Map<String, dynamic> j) => TipoPrestamo(
        id: j['idTipo'],
        nombre: j['nombre'],
        montoMax: (j['montoMax'] as num).toDouble(),
        plazoMax: j['plazoMax'],
        tasa: (j['tasa'] as num).toDouble(),
      );

  Map<String, dynamic> toRequest() => {
        'nombre': nombre,
        'montoMax': montoMax,
        'plazoMax': plazoMax,
        'tasa': tasa,
      };
}
