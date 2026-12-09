class Cargo {
  final int id;
  final String nombre;
  final double salario; // salario SUGERIDO; el real está en Empleado.salario

  Cargo({required this.id, required this.nombre, required this.salario});

  factory Cargo.fromJson(Map<String, dynamic> j) => Cargo(
        id: j['idCargo'],
        nombre: j['nombre'],
        salario: (j['salario'] as num).toDouble(),
      );
}
