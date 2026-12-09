import 'Cargo.dart';
import 'JsonUtil.dart';

class Empleado {
  final int? id;
  final String documento, nombres, apellidos, celular;
  final String? correo, direccion;
  final DateTime fechaNacimiento;
  final Cargo cargo;
  final double salario;
  final bool activo;

  Empleado({
    this.id, required this.documento, required this.nombres,
    required this.apellidos, required this.celular, this.correo,
    this.direccion, required this.fechaNacimiento, required this.cargo,
    required this.salario, this.activo = true,
  });

  String get nombreCompleto => '$nombres $apellidos';

  factory Empleado.fromJson(Map<String, dynamic> j) => Empleado(
        id: j['idEmpleado'],
        documento: j['documento'],
        nombres: j['nombres'],
        apellidos: j['apellidos'],
        celular: j['celular'],
        correo: j['correo'],
        direccion: j['direccion'],
        fechaNacimiento: DateTime.parse(j['fechaNacimiento']),
        cargo: Cargo.fromJson(j['cargo']),
        salario: dec(j['salario']),
        activo: j['activo'] ?? true,
      );

  /// JSON que espera EmpleadoRequest en el backend.
  Map<String, dynamic> toRequest() => {
        'documento': documento,
        'nombres': nombres,
        'apellidos': apellidos,
        'celular': celular,
        'correo': (correo == null || correo!.isEmpty) ? null : correo,
        'direccion': (direccion == null || direccion!.isEmpty) ? null : direccion,
        'fechaNacimiento': soloFecha(fechaNacimiento),
        'cargoId': cargo.id,
        'salario': salario,
      };
}
