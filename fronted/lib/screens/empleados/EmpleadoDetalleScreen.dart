import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Empleado.dart';
import '../../providers/Providers.dart';
import '../../services/EmpleadoService.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';
import '../fondo/EstadoCuentaScreen.dart';
import 'EmpleadoFormScreen.dart';

/// 03 · Detalle del empleado (RF-04/07): datos, resumen de ahorro, préstamos e inactivar.
class EmpleadoDetalleScreen extends StatefulWidget {
  final int idEmpleado;
  const EmpleadoDetalleScreen({super.key, required this.idEmpleado});

  @override
  State<EmpleadoDetalleScreen> createState() => _EmpleadoDetalleScreenState();
}

class _EmpleadoDetalleScreenState extends State<EmpleadoDetalleScreen> {
  Empleado? _empleado;
  String? _error;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    final afiliaciones = context.read<AfiliacionProvider>();
    try {
      final e = await EmpleadoService().obtener(widget.idEmpleado);
      await afiliaciones.cargar();
      if (afiliaciones.estaAfiliado(widget.idEmpleado)) {
        await afiliaciones.cargarEstadoCuenta(widget.idEmpleado);
      }
      if (mounted) setState(() => _empleado = e);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _editar() async {
    final cambio = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => EmpleadoFormScreen(empleado: _empleado)));
    if (cambio == true) _cargar();
  }

  Future<void> _inactivar() async {
    final e = _empleado!;
    final ok = await confirmar(
      context,
      titulo: 'Inactivar empleado',
      mensaje: '¿Inactivar a ${e.nombreCompleto}? Dejará de aparecer en afiliaciones y solicitudes nuevas. '
          'Su historial se conserva.',
      accion: 'Inactivar',
      peligro: true,
    );
    if (!ok || !mounted) return;
    try {
      await context.read<EmpleadoProvider>().inactivar(e.id!);
      if (!mounted) return;
      mostrarExito(context, '${e.nombreCompleto} quedó inactivo.');
      _cargar();
    } catch (err) {
      if (mounted) mostrarError(context, err);
    }
  }

  Future<void> _activar() async {
    final e = _empleado!;
    final ok = await confirmar(
      context,
      titulo: 'Reactivar empleado',
      mensaje: '¿Reactivar a ${e.nombreCompleto}? Podrá volver a afiliarse y solicitar préstamos.',
      accion: 'Reactivar',
    );
    if (!ok || !mounted) return;
    try {
      await context.read<EmpleadoProvider>().activar(e.id!);
      if (!mounted) return;
      mostrarExito(context, '${e.nombreCompleto} quedó activo de nuevo.');
      _cargar();
    } catch (err) {
      if (mounted) mostrarError(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = _empleado;
    final afiliaciones = context.watch<AfiliacionProvider>();
    final afiliacion = afiliaciones.deEmpleado(widget.idEmpleado);
    final cuenta = afiliaciones.estadoCuenta?.idEmpleado == widget.idEmpleado ? afiliaciones.estadoCuenta : null;
    final prestamos = cuenta?.prestamosVigentes ?? [];
    final esResponsable = context.select<SesionProvider, bool>((s) => s.esResponsable);

    return FemScaffold(
      titulo: 'Detalle empleado',
      footer: e == null || !esResponsable
          ? null
          : Row(children: [
              Expanded(child: OutlinedButton(onPressed: e.activo ? _editar : null, child: const Text('Editar datos'))),
              const SizedBox(width: 10),
              Expanded(
                  child: e.activo
                      ? BotonPeligro('Inactivar', onPressed: _inactivar)
                      : BotonLavanda('Reactivar', icono: Icons.person_add_alt, onPressed: _activar)),
            ]),
      body: EstadoCarga(
        cargando: _cargando,
        error: _error == null ? null : 'No se pudo cargar el empleado.',
        vacio: e == null,
        onReintentar: _cargar,
        child: e == null
            ? const SizedBox()
            : Contenido(onRefresh: _cargar, children: [
                FemCard(children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Avatar(e.nombreCompleto, activo: e.activo, tamano: 50),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(e.nombreCompleto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(e.cargo.nombre, style: const TextStyle(fontSize: 13, color: AppColors.textoSuave)),
                      ]),
                    ),
                    e.activo ? const EstadoChip('Activo', Tono.verde) : const EstadoChip('Inactivo', Tono.neutro),
                  ]),
                  const Divider(),
                  KvRow('Documento', 'CC ${Formato.documento(e.documento)}'),
                  KvRow('Celular', e.celular),
                  KvRow('Correo', (e.correo ?? '').isEmpty ? '—' : e.correo),
                  KvRow('Dirección', (e.direccion ?? '').isEmpty ? '—' : e.direccion),
                  KvRow('Nacimiento',
                      '${Formato.fecha(e.fechaNacimiento)} (${Formato.edad(e.fechaNacimiento)} años)'),
                  KvRow('Salario base', Formato.moneda(e.salario)),
                ]),
                FemCard(children: [
                  Row(children: [
                    const Expanded(child: SectionLabel('Afiliación al fondo')),
                    afiliacion == null
                        ? const EstadoChip('No afiliado', Tono.neutro)
                        : const EstadoChip('Afiliado', Tono.verde),
                  ]),
                  if (afiliacion == null)
                    const Text('Este empleado aún no está afiliado al fondo.',
                        style: TextStyle(color: AppColors.textoSuave, fontSize: 13))
                  else ...[
                    KvRow('Fecha afiliación', Formato.fecha(afiliacion.fechaAfiliacion)),
                    KvRow('Aporte mensual', Formato.moneda(afiliacion.aporteMensual)),
                    KvRow('Saldo acumulado', Formato.moneda(afiliacion.saldoAhorro),
                        valorWidget: Text(Formato.moneda(afiliacion.saldoAhorro),
                            style: const TextStyle(
                                color: AppColors.verdeTexto, fontSize: 16, fontWeight: FontWeight.w700))),
                    BotonLavanda(
                      'Ver estado de cuenta completo',
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => EstadoCuentaScreen(idEmpleado: widget.idEmpleado))),
                    ),
                  ],
                ]),
                if (afiliacion != null)
                  FemCard(children: [
                    Row(children: [
                      const Expanded(child: SectionLabel('Préstamos vigentes')),
                      if (prestamos.isNotEmpty) EstadoChip('${prestamos.length} vigente(s)', Tono.azul),
                    ]),
                    if (prestamos.isEmpty)
                      const Text('Sin préstamos vigentes.', style: TextStyle(color: AppColors.textoSuave, fontSize: 13)),
                    for (final p in prestamos) ...[
                      KvRow('Préstamo ${p.tipo}', Formato.moneda(p.monto)),
                      KvRow('Cuota mensual', Formato.moneda(p.cuotaMensual), negrita: false),
                    ],
                  ]),
              ]),
      ),
    );
  }
}
