import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 15 · Reporte de descuentos (RF-22): total recaudado destacado y desglose por empleado.
class ReporteDescuentosScreen extends StatefulWidget {
  const ReporteDescuentosScreen({super.key});

  @override
  State<ReporteDescuentosScreen> createState() => _ReporteDescuentosScreenState();
}

class _ReporteDescuentosScreenState extends State<ReporteDescuentosScreen> {
  String? _periodo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargarPeriodos());
  }

  Future<void> _cargarPeriodos() async {
    final nomina = context.read<NominaProvider>();
    await nomina.cargarPeriodos();
    if (!mounted || nomina.periodos.isEmpty) return;
    final ordenados = [...nomina.periodos]..sort();
    _elegir(_periodo ?? ordenados.last);
  }

  void _elegir(String p) {
    setState(() => _periodo = p);
    context.read<ReporteProvider>().cargarDescuentos(p);
  }

  @override
  Widget build(BuildContext context) {
    final nomina = context.watch<NominaProvider>();
    final prov = context.watch<ReporteProvider>();
    final r = prov.descuentos?.periodo == _periodo ? prov.descuentos : null;
    final periodos = [...nomina.periodos]..sort((a, b) => b.compareTo(a));
    final lineas = [...?r?.empleados]..sort((a, b) => b.total.compareTo(a.total));
    final totalAportes = lineas.fold(0.0, (s, l) => s + l.aporte);
    final totalCuotas = lineas.fold(0.0, (s, l) => s + l.cuotas);

    return FemScaffold(
      titulo: 'Reporte descuentos',
      body: EstadoCarga(
        cargando: nomina.cargando,
        error: nomina.error,
        vacio: periodos.isEmpty,
        onReintentar: _cargarPeriodos,
        iconoVacio: Icons.receipt_long_outlined,
        mensajeVacio: 'Aún no se ha generado ninguna nómina.',
        child: Contenido(children: [
          DropdownButtonFormField<String>(
            initialValue: _periodo,
            isExpanded: true,
            decoration: const InputDecoration(prefixText: 'Período: '),
            items: [for (final p in periodos) DropdownMenuItem(value: p, child: Text(Formato.periodo(p)))],
            onChanged: (v) => v == null ? null : _elegir(v),
          ),
          if (r == null)
            prov.error != null
                ? Aviso(tono: Tono.rojo, child: Text(prov.error!))
                : const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
          else ...[
            HeroCard(
              etiqueta: 'Total recaudado · ${Formato.periodoCorto(r.periodo)}',
              valor: Formato.moneda(r.totalRecaudado),
              insignia: '${r.empleados.length} afiliados',
              pie: Row(children: [
                Expanded(child: _Mini('Total aportes', Formato.moneda(totalAportes))),
                const SizedBox(width: 10),
                Expanded(child: _Mini('Total cuotas', Formato.moneda(totalCuotas))),
              ]),
            ),
            const SectionLabel('Consolidado por empleado'),
            if (lineas.isEmpty)
              const Text('Sin descuentos en este período.', style: TextStyle(color: AppColors.textoSuave))
            else
              FemCard(padding: const EdgeInsets.all(14), espacio: 8, children: [
                for (var i = 0; i < lineas.length; i++) ...[
                  if (i > 0) const Divider(),
                  Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(lineas[i].empleado, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(
                          'Aporte ${Formato.moneda(lineas[i].aporte)} + '
                          '${lineas[i].cuotas > 0 ? 'Cuota ${Formato.moneda(lineas[i].cuotas)}' : 'Sin cuotas en el período'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textoSuave),
                        ),
                      ]),
                    ),
                    Text(Formato.moneda(lineas[i].total),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.verdeTexto)),
                  ]),
                ],
              ]),
          ],
        ]),
      ),
    );
  }
}

class _Mini extends StatelessWidget {
  final String etiqueta, valor;
  const _Mini(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(etiqueta, style: const TextStyle(fontSize: 11, color: AppColors.textoMedio)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(valor,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.texto)),
          ),
        ]),
      );
}
