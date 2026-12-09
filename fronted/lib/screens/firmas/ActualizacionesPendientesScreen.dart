import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Actualizacion.dart';
import '../../models/Empleado.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 12 · Actualizaciones pendientes (RF-13/15): comparativo antes / después y firma OTP.
/// Rol empleado: solo las suyas. Responsable: las de todos los empleados.
class ActualizacionesPendientesScreen extends StatefulWidget {
  const ActualizacionesPendientesScreen({super.key});

  @override
  State<ActualizacionesPendientesScreen> createState() => _ActualizacionesPendientesScreenState();
}

class _ActualizacionesPendientesScreenState extends State<ActualizacionesPendientesScreen> {
  static const _etiquetas = {
    'nombres': 'Nombres',
    'apellidos': 'Apellidos',
    'celular': 'Celular WhatsApp',
    'correo': 'Correo electrónico',
    'direccion': 'Dirección de residencia',
    'fechaNacimiento': 'Fecha de nacimiento',
    'cargoId': 'Cargo',
    'salario': 'Salario',
    'documento': 'Documento',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final sesion = context.read<SesionProvider>();
    final empleados = context.read<EmpleadoProvider>();
    final act = context.read<ActualizacionProvider>();
    context.read<CargoProvider>().cargar();
    await empleados.cargar(q: '');
    final ids = sesion.esEmpleado
        ? [sesion.empleadoActual!.id!]
        : empleados.empleados.where((e) => e.activo).map((e) => e.id!).toList();
    await act.cargarPendientes(ids);
  }

  /// Pares (campo, antes, después) solo de lo que cambia.
  List<(String, String, String)> _cambios(Actualizacion a, Empleado? e) {
    final cargos = context.read<CargoProvider>();
    String nombreCargo(String? id) => cargos.porId(int.tryParse(id ?? '') ?? -1)?.nombre ?? id ?? '—';

    final antes = <String, String>{
      if (e != null) ...{
        'documento': e.documento,
        'nombres': e.nombres,
        'apellidos': e.apellidos,
        'celular': e.celular,
        'correo': e.correo ?? '',
        'direccion': e.direccion ?? '',
        'fechaNacimiento': e.fechaNacimiento.toIso8601String().substring(0, 10),
        'cargoId': '${e.cargo.id}',
        'salario': '${e.salario}',
      },
    };
    final r = <(String, String, String)>[];
    a.datosNuevos.forEach((campo, nuevo) {
      final viejo = antes[campo];
      if (campo == 'salario') {
        final n = double.tryParse(nuevo), v = double.tryParse(viejo ?? '');
        if (n != null && n == v) return;
        r.add((_etiquetas[campo]!, v == null ? '—' : Formato.moneda(v), n == null ? nuevo : Formato.moneda(n)));
        return;
      }
      if (viejo != null && viejo.trim() == nuevo.trim()) return;
      if (campo == 'cargoId') {
        r.add((_etiquetas[campo]!, nombreCargo(viejo), nombreCargo(nuevo)));
        return;
      }
      if (campo == 'fechaNacimiento') {
        r.add((_etiquetas[campo]!, Formato.fecha(DateTime.tryParse(viejo ?? '')),
            Formato.fecha(DateTime.tryParse(nuevo))));
        return;
      }
      r.add((_etiquetas[campo] ?? campo, (viejo ?? '').isEmpty ? '—' : viejo!, nuevo.isEmpty ? '—' : nuevo));
    });
    return r;
  }

  Future<void> _firmar(Actualizacion a) async {
    final prov = context.read<ActualizacionProvider>();
    final empleados = context.read<EmpleadoProvider>();
    final ok = await pedirCodigoOtp(
      context,
      titulo: 'Firmar actualización',
      descripcion: 'Ingresa el código de 6 dígitos que llegó por WhatsApp para autorizar el cambio de datos.',
      codigoSimulado: a.codigoSimulado,
      onConfirmar: (c) async {
        await prov.firmarPendiente(a, c);
        await empleados.cargar(q: '');
      },
      onReenviar: () async {
        prov.iniciar(a);
        return (await prov.reenviar()).codigoSimulado;
      },
    );
    if (ok && mounted) {
      mostrarExito(context, 'Actualización firmada: los datos ya quedaron aplicados.');
      _cargar();
    }
  }

  Future<void> _cancelar(Actualizacion a, String nombre) async {
    final ok = await confirmar(context,
        titulo: 'Cancelar solicitud',
        mensaje: '¿Cancelar el cambio de datos pendiente de $nombre? Los datos actuales no se modifican.',
        accion: 'Cancelar solicitud',
        peligro: true);
    if (!ok || !mounted) return;
    final prov = context.read<ActualizacionProvider>();
    try {
      prov.iniciar(a);
      await prov.cancelar();
      if (mounted) _cargar();
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ActualizacionProvider>();
    final empleados = context.watch<EmpleadoProvider>().empleados;
    context.watch<CargoProvider>();
    final esEmpleado = context.select<SesionProvider, bool>((s) => s.esEmpleado);

    return FemScaffold(
      titulo: 'Firmas pendientes',
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: prov.pendientes.isEmpty,
        onReintentar: _cargar,
        iconoVacio: Icons.task_alt,
        mensajeVacio: 'No hay cambios de datos pendientes de firma.',
        child: Contenido(onRefresh: _cargar, children: [
          Text(
            esEmpleado
                ? 'Revisa los cambios solicitados sobre tus datos antes de autorizarlos con código OTP.'
                : 'Cambios de datos propuestos que esperan la firma OTP del empleado.',
            style: const TextStyle(fontSize: 13, color: AppColors.textoMedio),
          ),
          for (final a in prov.pendientes)
            Builder(builder: (_) {
              final e = empleados.where((x) => x.id == a.idEmpleado).firstOrNull;
              final nombre = e?.nombreCompleto ?? 'Empleado #${a.idEmpleado}';
              final cambios = _cambios(a, e);
              return FemCard(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(nombre, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                      Text('Solicitado ${Formato.fechaHora(a.fechaSolicitud)}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
                    ]),
                  ),
                  const EstadoChip('Firma pendiente', Tono.ambar),
                ]),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.fondo,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borde),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    if (cambios.isEmpty)
                      const Text('Sin diferencias con los datos actuales.',
                          style: TextStyle(fontSize: 13, color: AppColors.textoSuave)),
                    for (var i = 0; i < cambios.length; i++) ...[
                      if (i > 0) const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider()),
                      _Comparativo(cambios[i].$1, cambios[i].$2, cambios[i].$3),
                    ],
                  ]),
                ),
                FilledButton(
                  onPressed: () => _firmar(a),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(44), textStyle: const TextStyle(fontSize: 14)),
                  child: const Text('Firmar actualización con OTP'),
                ),
                if (!esEmpleado)
                  TextButton(
                    onPressed: () => _cancelar(a, nombre),
                    style: TextButton.styleFrom(foregroundColor: AppColors.rojoTexto),
                    child: const Text('Cancelar solicitud'),
                  ),
              ]);
            }),
        ]),
      ),
    );
  }
}

class _Comparativo extends StatelessWidget {
  final String campo, antes, despues;
  const _Comparativo(this.campo, this.antes, this.despues);

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(campo.toUpperCase(),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textoSuave)),
      const SizedBox(height: 4),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(antes,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textoSuave, decoration: TextDecoration.lineThrough)),
          const Text('→', style: TextStyle(color: AppColors.primarioOscuro, fontWeight: FontWeight.w700)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: AppColors.primario, borderRadius: BorderRadius.circular(6)),
            child: Text(despues,
                style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    ]);
  }
}
