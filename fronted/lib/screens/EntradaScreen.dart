import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/Empleado.dart';
import '../providers/Providers.dart';
import '../services/EmpleadoService.dart';
import '../theme/AppTheme.dart';
import '../utils/Formato.dart';
import '../widgets/Comunes.dart';
import 'InicioScreen.dart';

/// 00 · Selector de rol: entrada sin login complejo + "Modo simulado OTP".
class EntradaScreen extends StatefulWidget {
  const EntradaScreen({super.key});

  @override
  State<EntradaScreen> createState() => _EntradaScreenState();
}

class _EntradaScreenState extends State<EntradaScreen> {
  RolApp _rol = RolApp.responsable;
  final _documento = TextEditingController();
  Empleado? _empleado;
  String? _errorDoc;
  bool _buscando = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<SesionProvider>().cargarUsuarios());
  }

  @override
  void dispose() {
    _documento.dispose();
    super.dispose();
  }

  Future<void> _buscarEmpleado() async {
    final doc = _documento.text.replaceAll('.', '').trim();
    if (doc.isEmpty) return;
    setState(() {
      _buscando = true;
      _errorDoc = null;
      _empleado = null;
    });
    try {
      final lista = await EmpleadoService().listar(q: doc);
      final e = lista.where((x) => x.documento == doc).firstOrNull;
      setState(() {
        _empleado = e;
        _errorDoc = e == null
            ? 'No hay un empleado con ese documento.'
            : (e.activo ? null : 'El empleado está inactivo.');
      });
    } catch (e) {
      setState(() => _errorDoc = 'No se pudo consultar: verifique el backend.');
    } finally {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _ingresar() async {
    final sesion = context.read<SesionProvider>();
    if (_rol == RolApp.empleado) {
      if (_empleado == null) await _buscarEmpleado();
      final e = _empleado;
      if (e == null || !e.activo) return;
      sesion.ingresarComoEmpleado(e);
    } else {
      sesion.seleccionarRol(_rol);
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const InicioScreen()));
  }

  String get _textoBoton => switch (_rol) {
        RolApp.responsable => 'Ingresar como Responsable',
        RolApp.empleado => 'Ingresar como Empleado',
        RolApp.gerente => 'Ingresar como Gerente',
      };

  @override
  Widget build(BuildContext context) {
    final sesion = context.watch<SesionProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 34, 20, 24),
              children: [
                Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.primario, borderRadius: BorderRadius.circular(20)),
                    child: const Text('FEM',
                        style: TextStyle(
                            color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Fondo de Empleados',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                const Text(
                  'Selecciona el perfil con el que deseas ingresar para gestionar operaciones o firmar documentos.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.4, color: AppColors.textoMedio),
                ),
                const SizedBox(height: 22),
                _OpcionRol(
                  icono: Icons.assignment_outlined,
                  titulo: 'Responsable del fondo',
                  descripcion: 'Afiliaciones, aportes, solicitudes y nómina',
                  seleccionado: _rol == RolApp.responsable,
                  onTap: () => setState(() => _rol = RolApp.responsable),
                ),
                const SizedBox(height: 12),
                _OpcionRol(
                  icono: Icons.person_outline,
                  titulo: 'Empleado',
                  descripcion: 'Consulta estado de cuenta y firma OTP',
                  seleccionado: _rol == RolApp.empleado,
                  onTap: () => setState(() => _rol = RolApp.empleado),
                  extra: Campo(
                    'Documento de identidad',
                    TextField(
                      controller: _documento,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onSubmitted: (_) => _buscarEmpleado(),
                      onChanged: (_) => setState(() {
                        _empleado = null;
                        _errorDoc = null;
                      }),
                      decoration: InputDecoration(
                        hintText: 'Ej. 1057614892',
                        errorText: _errorDoc,
                        suffixIcon: _buscando
                            ? const Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                              )
                            : _empleado != null
                                ? Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: EstadoChip(Formato.nombreCorto(_empleado!.nombreCompleto), Tono.lavanda),
                                  )
                                : IconButton(icon: const Icon(Icons.search), onPressed: _buscarEmpleado),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _OpcionRol(
                  icono: Icons.verified_user_outlined,
                  titulo: 'Gerente',
                  descripcion: 'Aprobación y segunda firma de préstamos',
                  seleccionado: _rol == RolApp.gerente,
                  onTap: () => setState(() => _rol = RolApp.gerente),
                ),
                const SizedBox(height: 18),
                Aviso(
                  child: Row(children: [
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Modo simulado OTP', style: TextStyle(fontWeight: FontWeight.w600)),
                        Text('Muestra el código en pantalla sin WhatsApp',
                            style: TextStyle(fontSize: 12, color: Color(0xFF7A5A00))),
                      ]),
                    ),
                    Switch(value: sesion.modoOtpSimulado, onChanged: sesion.alternarOtpSimulado),
                  ]),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: FooterBar(child: BotonAccion(_textoBoton, onPressed: _ingresar)),
    );
  }
}

class _OpcionRol extends StatelessWidget {
  final IconData icono;
  final String titulo, descripcion;
  final bool seleccionado;
  final VoidCallback onTap;
  final Widget? extra;

  const _OpcionRol({
    required this.icono, required this.titulo, required this.descripcion,
    required this.seleccionado, required this.onTap, this.extra,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: seleccionado ? AppColors.lavandaSuave : AppColors.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: seleccionado ? AppColors.primarioOscuro : AppColors.borde,
          width: seleccionado ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(children: [
            Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: seleccionado ? AppColors.primario : AppColors.neutroFondo,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icono, color: seleccionado ? Colors.white : AppColors.textoMedio),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(titulo,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w600,
                        color: seleccionado ? AppColors.tinta : AppColors.texto,
                      )),
                  const SizedBox(height: 2),
                  Text(descripcion,
                      style: TextStyle(
                          fontSize: 13, color: seleccionado ? AppColors.textoMedio : AppColors.textoSuave)),
                ]),
              ),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: seleccionado ? AppColors.primarioOscuro : AppColors.bordeInput,
                    width: seleccionado ? 6 : 2,
                  ),
                ),
              ),
            ]),
            if (seleccionado && extra != null) ...[const SizedBox(height: 12), extra!],
          ]),
        ),
      ),
    );
  }
}
