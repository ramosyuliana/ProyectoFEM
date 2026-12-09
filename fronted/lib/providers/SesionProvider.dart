import '../models/Estados.dart';
import '../models/Usuario.dart';
import '../services/UsuarioService.dart';
import 'BaseProvider.dart';

enum RolApp { responsable, gerente }

/// No hay login (el taller no lo pide): el rol es solo un selector de presentación que decide
/// qué módulos se muestran. NO protege nada en el backend; la seguridad real de la firma es el OTP.
class SesionProvider extends BaseProvider {
  final _servicio = UsuarioService();

  RolApp rol = RolApp.responsable;
  List<Usuario> usuarios = [];

  bool get esGerente => rol == RolApp.gerente;
  bool get esResponsable => rol == RolApp.responsable;

  /// Texto del rol tal como lo guarda el backend.
  String get rolApi => esGerente ? Firmante.gerente : 'responsable';

  /// Primer usuario activo del rol elegido (el backend aplica el mismo criterio).
  Usuario? get usuarioActual {
    for (final u in usuarios) {
      if (u.rol == rolApi && u.activo) return u;
    }
    return null;
  }

  /// id que se envía como ?idUsuario= al proponer un cambio de datos (solo si es responsable).
  int? get idUsuarioResponsable => esResponsable ? usuarioActual?.id : null;

  void seleccionarRol(RolApp nuevo) {
    if (nuevo == rol) return;
    rol = nuevo;
    notifyListeners();
  }

  Future<void> cargarUsuarios() => consultar(() async {
        usuarios = await _servicio.listar();
      });
}
