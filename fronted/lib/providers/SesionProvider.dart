import '../models/Empleado.dart';
import '../models/Estados.dart';
import '../models/Usuario.dart';
import '../services/ApiClient.dart' as api;
import '../services/UsuarioService.dart';
import 'BaseProvider.dart';

enum RolApp { responsable, empleado, gerente }

/// No hay login (el taller no lo pide): el rol es solo un selector de presentación que decide
/// qué módulos se muestran. NO protege nada en el backend; la seguridad real de la firma es el OTP.
class SesionProvider extends BaseProvider {
  final _servicio = UsuarioService();

  RolApp rol = RolApp.responsable;
  List<Usuario> usuarios = [];

  /// Empleado identificado por documento en la pantalla de entrada (solo con rol empleado).
  Empleado? empleadoActual;

  /// "Modo simulado OTP": el backend no envía por WhatsApp y devuelve el código para mostrarlo.
  bool modoOtpSimulado = true;

  bool get esGerente => rol == RolApp.gerente;
  bool get esResponsable => rol == RolApp.responsable;
  bool get esEmpleado => rol == RolApp.empleado;

  /// Texto del rol tal como lo guarda el backend.
  String get rolApi => switch (rol) {
        RolApp.gerente => Firmante.gerente,
        RolApp.empleado => Firmante.empleado,
        RolApp.responsable => 'responsable',
      };

  /// Texto de la insignia del appbar.
  String get rolTexto => switch (rol) {
        RolApp.gerente => 'Gerente',
        RolApp.empleado => 'Empleado',
        RolApp.responsable => 'Responsable',
      };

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
    if (nuevo != RolApp.empleado) empleadoActual = null;
    notifyListeners();
  }

  void ingresarComoEmpleado(Empleado e) {
    rol = RolApp.empleado;
    empleadoActual = e;
    notifyListeners();
  }

  void alternarOtpSimulado(bool valor) {
    modoOtpSimulado = valor;
    api.otpSimulado = valor; // viaja al backend en la cabecera X-Otp-Simulado
    notifyListeners();
  }

  void salir() {
    empleadoActual = null;
    rol = RolApp.responsable;
    notifyListeners();
  }

  Future<void> cargarUsuarios() => consultar(() async {
        usuarios = await _servicio.listar();
      });
}
