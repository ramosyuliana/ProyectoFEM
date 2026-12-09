import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Reportes.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 14 · Generar descuentos de nómina (RF-21): liquidación mensual por empleado.
class GenerarDescuentosScreen extends StatefulWidget {
  const GenerarDescuentosScreen({super.key});

  @override
  State<GenerarDescuentosScreen> createState() => _GenerarDescuentosScreenState();
}

class _GenerarDescuentosScreenState extends State<GenerarDescuentosScreen> {
  int _mes = DateTime.now().month;
  int _anio = DateTime.now().year;

  String get _periodo => NominaProvider.formatoPeriodo(DateTime(_anio, _mes));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<NominaProvider>().cargarPeriodos();
      _verDetalleSiExiste();
    });
  }

  void _verDetalleSiExiste() {
    if (!mounted) return;
    final nomina = context.read<NominaProvider>();
    if (nomina.existe(_periodo)) context.read<ReporteProvider>().cargarDescuentos(_periodo);
  }

  Future<void> _generar() async {
    final ok = await confirmar(
      context,
      titulo: 'Generar descuentos',
      mensaje: 'Se liquidarán los aportes y las cuotas de ${Formato.periodo(_periodo)} para todos los afiliados. '
          'Un período solo se puede generar una vez.',
      accion: 'Generar',
    );
    if (!ok || !mounted) return;
    final nomina = context.read<NominaProvider>();
    final reportes = context.read<ReporteProvider>();
    try {
      final r = await nomina.generar(_periodo);
      await reportes.cargarDescuentos(_periodo);
      if (mounted) {
        mostrarExito(context, '${r.empleadosProcesados} empleados procesados · ${Formato.moneda(r.totalDescontado)}');
      }
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nomina = context.watch<NominaProvider>();
    final reportes = context.watch<ReporteProvider>();
    final yaGenerado = nomina.existe(_periodo);
    final ReporteDescuentos? detalle = reportes.descuentos?.periodo == _periodo ? reportes.descuentos : null;
    final resultado = nomina.ultimoResultado?.periodo == _periodo ? nomina.ultimoResultado : null;

    return FemScaffold(
      titulo: 'Descuentos nómina',
      body: Contenido(children: [
        FemCard(children: [
          const SectionLabel('Período de liquidación'),
          SelectorPeriodo(
            mes: _mes,
            anio: _anio,
            onChanged: (m, a) {
              setState(() {
                _mes = m;
                _anio = a;
              });
              _verDetalleSiExiste();
            },
          ),
          if (yaGenerado)
            const Aviso(tono: Tono.verde, child: Text('Este período ya fue generado. Abajo está su detalle.'))
          else
            BotonLavanda('Generar descuentos del período', onPressed: _generar, icono: Icons.play_arrow_rounded),
          if (nomina.periodos.isNotEmpty)
            Text('Períodos generados: ${nomina.periodos.map(Formato.periodoCorto).join(', ')}',
                style: const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
        ]),
        if (resultado != null)
          FemCard(color: AppColors.lavandaSuave, borde: AppColors.bordeInput, children: [
            const SectionLabel('Resultado de la liquidación', color: AppColors.tinta),
            KvRow('Empleados procesados', '${resultado.empleadosProcesados}'),
            KvRow('Descuentos de aporte', '${resultado.descuentosAporte} · ${Formato.moneda(resultado.totalAportes)}'),
            KvRow('Descuentos de cuota', '${resultado.descuentosCuota} · ${Formato.moneda(resultado.totalCuotas)}'),
            KvRow('Total descontado', Formato.moneda(resultado.totalDescontado), colorValor: AppColors.tinta),
          ]),
        if (yaGenerado && reportes.cargando && detalle == null) const Center(child: CircularProgressIndicator()),
        if (yaGenerado && reportes.error != null && detalle == null)
          Aviso(tono: Tono.rojo, child: Text(reportes.error!)),
        if (detalle != null) ...[
          Row(children: [
            Expanded(child: SectionLabel('Detalle por empleado (${detalle.empleados.length})')),
            EstadoChip('Corte ${Formato.periodoCorto(_periodo)}', Tono.verde),
          ]),
          for (final LineaDescuento l in detalle.empleados)
            FemCard(espacio: 6, children: [
              Row(children: [
                Expanded(child: Text(l.empleado, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
                Text(Formato.moneda(l.total),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.tinta)),
              ]),
              KvRow('Aporte ahorro mensual', Formato.moneda(l.aporte), tamano: 12, negrita: false),
              KvRow('Cuotas de préstamos', Formato.moneda(l.cuotas), tamano: 12, negrita: false),
            ]),
        ],
      ]),
    );
  }
}
