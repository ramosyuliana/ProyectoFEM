import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/Cargo.dart';
import '../../models/Empleado.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 02 · Formulario de empleado (RF-01/02/03). En edición NO cambia al empleado: crea una
/// solicitud pendiente de firma OTP (RN-07) que el empleado autoriza.
class EmpleadoFormScreen extends StatefulWidget {
  final Empleado? empleado;
  const EmpleadoFormScreen({super.key, this.empleado});

  @override
  State<EmpleadoFormScreen> createState() => _EmpleadoFormScreenState();
}

class _EmpleadoFormScreenState extends State<EmpleadoFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _documento = TextEditingController(text: widget.empleado?.documento ?? '');
  late final _nombres = TextEditingController(text: widget.empleado?.nombres ?? '');
  late final _apellidos = TextEditingController(text: widget.empleado?.apellidos ?? '');
  late final _celular = TextEditingController(text: widget.empleado?.celular ?? '');
  late final _correo = TextEditingController(text: widget.empleado?.correo ?? '');
  late final _direccion = TextEditingController(text: widget.empleado?.direccion ?? '');
  late final _salario = TextEditingController(
      text: widget.empleado == null ? '' : Formato.miles(widget.empleado!.salario.round()));
  late DateTime? _nacimiento = widget.empleado?.fechaNacimiento;
  late int? _idCargo = widget.empleado?.cargo.id;

  bool get _edicion => widget.empleado != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<CargoProvider>().cargar());
    for (final c in [_celular, _correo, _direccion, _nombres, _apellidos, _salario]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_documento, _nombres, _apellidos, _celular, _correo, _direccion, _salario]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Chip "Editado" cuando el valor difiere del original.
  Widget? _marca(String actual, String? original) {
    if (!_edicion || actual.trim() == (original ?? '').trim()) return null;
    return const Padding(padding: EdgeInsets.all(8), child: EstadoChip('Editado', Tono.lavanda));
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final f = await showDatePicker(
      context: context,
      initialDate: _nacimiento ?? DateTime(hoy.year - 25),
      firstDate: DateTime(1940),
      lastDate: DateTime(hoy.year - 16, hoy.month, hoy.day),
      helpText: 'Fecha de nacimiento',
    );
    if (f != null) setState(() => _nacimiento = f);
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    if (_nacimiento == null) {
      mostrarError(context, 'Seleccione la fecha de nacimiento.');
      return;
    }
    final cargos = context.read<CargoProvider>();
    final cargo = cargos.porId(_idCargo!);
    if (cargo == null) return;

    final e = Empleado(
      id: widget.empleado?.id,
      documento: _documento.text.trim(),
      nombres: _nombres.text.trim(),
      apellidos: _apellidos.text.trim(),
      celular: _celular.text.replaceAll(' ', '').trim(),
      correo: _correo.text.trim(),
      direccion: _direccion.text.trim(),
      fechaNacimiento: _nacimiento!,
      cargo: cargo,
      salario: Formato.leerNumero(_salario.text) ?? 0,
      activo: widget.empleado?.activo ?? true,
    );

    final empleados = context.read<EmpleadoProvider>();
    final sesion = context.read<SesionProvider>();
    final actualizaciones = context.read<ActualizacionProvider>();
    try {
      if (!_edicion) {
        await empleados.crear(e);
        if (!mounted) return;
        mostrarExito(context, 'Empleado registrado.');
        Navigator.pop(context, true);
        return;
      }
      final pendiente = await empleados.editar(e, idUsuario: sesion.idUsuarioResponsable);
      if (!mounted) return;
      if (pendiente == null) {
        mostrarExito(context, 'Datos actualizados.');
        Navigator.pop(context, true);
        return;
      }
      actualizaciones.iniciar(pendiente);
      final firmarAhora = await confirmar(
        context,
        titulo: 'Solicitud enviada',
        mensaje: 'Se envió un código por WhatsApp a ${widget.empleado!.nombreCompleto}. '
            'Los cambios se aplican cuando el empleado lo firma.'
            '${sesion.modoOtpSimulado && pendiente.codigoSimulado != null ? '\n\nCódigo simulado: ${pendiente.codigoSimulado}' : ''}',
        accion: 'Firmar ahora',
      );
      if (!mounted) return;
      if (firmarAhora) {
        final ok = await pedirCodigoOtp(
          context,
          titulo: 'Firmar actualización',
          descripcion: 'Ingresa el código de 6 dígitos que recibió el empleado por WhatsApp.',
          codigoSimulado: actualizaciones.codigoSimulado,
          onConfirmar: (c) async {
            await actualizaciones.firmar(c);
            await empleados.cargar();
          },
          onReenviar: () async => (await actualizaciones.reenviar()).codigoSimulado,
        );
        if (ok && mounted) mostrarExito(context, 'Actualización firmada y aplicada.');
      }
      if (mounted) Navigator.pop(context, true);
    } catch (err) {
      if (mounted) mostrarError(context, err);
    }
  }

  String? _requerido(String? v) => (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  @override
  Widget build(BuildContext context) {
    final cargos = context.watch<CargoProvider>().cargos;
    final original = widget.empleado;
    final cargoValido = cargos.any((c) => c.id == _idCargo) ? _idCargo : null;

    return FemScaffold(
      titulo: _edicion ? 'Editar empleado' : 'Nuevo empleado',
      footer: BotonAccion(_edicion ? 'Solicitar actualización con firma' : 'Registrar empleado',
          onPressed: _guardar),
      body: Form(
        key: _form,
        child: Contenido(children: [
          if (_edicion)
            const Aviso(
              child: Text.rich(TextSpan(children: [
                TextSpan(text: 'Modo edición: ', style: TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(
                    text: 'Los cambios no se aplican de inmediato; generarán una solicitud pendiente de '
                        'firma OTP por parte del empleado.'),
              ])),
            ),
          FemCard(children: [
            const SectionLabel('Datos personales'),
            Campo(
              'Documento de identidad *',
              TextFormField(
                controller: _documento,
                readOnly: _edicion,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: _requerido,
                style: _edicion ? const TextStyle(color: AppColors.textoSuave) : null,
                decoration: InputDecoration(
                  fillColor: _edicion ? AppColors.fondo : null,
                  suffixIcon: _edicion
                      ? const Padding(
                          padding: EdgeInsets.only(right: 12, top: 14),
                          child: Text('Solo lectura', style: TextStyle(fontSize: 11, color: AppColors.textoSuave)),
                        )
                      : null,
                ),
              ),
            ),
            Campo(
                'Nombres *',
                TextFormField(
                  controller: _nombres,
                  textCapitalization: TextCapitalization.words,
                  validator: _requerido,
                  decoration: InputDecoration(suffixIcon: _marca(_nombres.text, original?.nombres)),
                )),
            Campo(
                'Apellidos *',
                TextFormField(
                  controller: _apellidos,
                  textCapitalization: TextCapitalization.words,
                  validator: _requerido,
                  decoration: InputDecoration(suffixIcon: _marca(_apellidos.text, original?.apellidos)),
                )),
            Campo(
              'Fecha de nacimiento *',
              InkWell(
                onTap: _elegirFecha,
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today_outlined, size: 18)),
                  child: Text(_nacimiento == null ? 'dd / mm / aaaa' : Formato.fecha(_nacimiento),
                      style: TextStyle(color: _nacimiento == null ? AppColors.textoSuave : AppColors.texto)),
                ),
              ),
            ),
          ]),
          FemCard(children: [
            const SectionLabel('Contacto (RN-01 único)'),
            Campo(
                'Celular WhatsApp *',
                TextFormField(
                  controller: _celular,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
                  validator: (v) {
                    final d = (v ?? '').replaceAll(' ', '');
                    if (d.isEmpty) return 'Campo obligatorio';
                    // El backend también acepta el indicativo 57 y lo guarda en 10 dígitos.
                    if (!RegExp(r'^(57)?\d{10}$').hasMatch(d)) return 'El celular debe tener 10 dígitos';
                    return null;
                  },
                  decoration: InputDecoration(suffixIcon: _marca(_celular.text, original?.celular)),
                )),
            Campo(
                'Correo electrónico',
                TextFormField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (t.isEmpty) return null;
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t) ? null : 'Correo no válido';
                  },
                  decoration: InputDecoration(suffixIcon: _marca(_correo.text, original?.correo)),
                )),
            Campo(
                'Dirección de residencia',
                TextFormField(
                  controller: _direccion,
                  decoration: InputDecoration(suffixIcon: _marca(_direccion.text, original?.direccion)),
                )),
          ]),
          FemCard(children: [
            const SectionLabel('Vinculación laboral'),
            Campo(
              'Cargo *',
              DropdownButtonFormField<int>(
                initialValue: cargoValido,
                isExpanded: true,
                hint: const Text('Selecciona un cargo'),
                items: [
                  for (final Cargo c in cargos) DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                ],
                validator: (v) => v == null ? 'Seleccione un cargo' : null,
                onChanged: (v) {
                  setState(() => _idCargo = v);
                  // Al crear, propone el salario sugerido del cargo.
                  final c = v == null ? null : context.read<CargoProvider>().porId(v);
                  if (!_edicion && c != null && _salario.text.isEmpty) {
                    _salario.text = Formato.miles(c.salario.round());
                  }
                },
              ),
            ),
            Campo(
                'Salario mensual (COP) *',
                TextFormField(
                  controller: _salario,
                  keyboardType: TextInputType.number,
                  inputFormatters: [MilesInputFormatter()],
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  validator: (v) => (Formato.leerNumero(v ?? '') ?? 0) <= 0 ? 'Ingrese el salario' : null,
                  decoration: InputDecoration(
                    prefixText: r'$ ',
                    suffixIcon: _marca(_salario.text,
                        original == null ? null : Formato.miles(original.salario.round())),
                  ),
                )),
          ]),
        ]),
      ),
    );
  }
}
