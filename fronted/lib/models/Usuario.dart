import 'Estados.dart';

/// Responsable del fondo o gerente. Solo lectura: el backend no crea usuarios (GET /api/usuarios).
class Usuario {
  final int? id;
  final String nombre, celular, rol;
  final String? correo; // en la BD puede ser NULL
  final bool activo;

  Usuario({
    this.id, required this.nombre, required this.celular,
    this.correo, required this.rol, this.activo = true,
  });

  bool get esGerente => rol == Firmante.gerente;

  factory Usuario.fromJson(Map<String, dynamic> j) => Usuario(
        id: j['idUsuario'],
        nombre: j['nombre'],
        celular: j['celular'],
        correo: j['correo'],
        rol: j['rol'],
        activo: j['activo'] ?? true,
      );
}
