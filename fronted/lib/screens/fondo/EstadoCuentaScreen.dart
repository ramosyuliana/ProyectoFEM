import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';
import '../prestamos/PrestamoDetalleScreen.dart';

/// 07 · Estado de cuenta (RF-07): saldo total, préstamos vigentes e historial de aportes.
class EstadoCuentaScreen extends StatefulWidget {
  final int idEmpleado;
  const EstadoCuentaScreen({super.key, required this.idEmpleado});

  @override
  State<EstadoCuentaScreen> createState() => _EstadoCuentaScreenState();
}

class _EstadoCuentaScreenState extends State<EstadoCuentaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    await Future.wait([
      context.read<AfiliacionProvider>().cargarEstadoCuenta(widget.idEmpleado),
      context.read<AporteProvider>().cargar(widget.idEmpleado),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AfiliacionProvider>();
    final aportes = context.watch<AporteProvider>();
    final c = prov.estadoCuenta;
    final historial = [...aportes.historial]..sort((a, b) => b.periodo.compareTo(a.periodo));

    return FemScaffold(
      titulo: 'Estado de cuenta',
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: c == null,
        onReintentar: _cargar,
        mensajeVacio: 'El empleado no está afiliado al fondo.',
        child: c == null
            ? const SizedBox()
            : Contenido(onRefresh: _cargar, children: [
                HeroCard(
                  etiqueta: 'Saldo total de ahorro',
                  valor: Formato.moneda(c.saldoAhorro),
                  insignia: 'Afiliado activo',
                  pie: Row(children: [
                    Expanded(
                      child: Text.rich(TextSpan(style: const TextStyle(fontSize: 13), children: [
                        const TextSpan(text: 'Aporte: '),
                        TextSpan(
                            text: '${Formato.moneda(c.aporteMensual)}/mes',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ])),
                    ),
                    Text.rich(TextSpan(style: const TextStyle(fontSize: 13), children: [
                      const TextSpan(text: 'Desde: '),
                      TextSpan(
                          text: Formato.fecha(c.fechaAfiliacion), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ])),
                  ]),
                ),
                Text(c.afiliado, style: const TextStyle(fontSize: 13, color: AppColors.textoMedio)),
                FemCard(children: [
                  SectionLabel('Préstamos vigentes (${c.prestamosVigentes.length})'),
                  if (c.prestamosVigentes.isEmpty)
                    const Text('No tienes préstamos vigentes.',
                        style: TextStyle(fontSize: 13, color: AppColors.textoSuave)),
                  for (final p in c.prestamosVigentes)
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => PrestamoDetalleScreen(idPrestamo: p.idPrestamo))),
                      child: Recuadro(children: [
                        Row(children: [
                          Expanded(
                            child: Text('Préstamo ${p.tipo}',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          ),
                          EstadoPrestamoChip(p.estado),
                        ]),
                        KvRow('Cuota mensual', Formato.moneda(p.cuotaMensual), tamano: 13),
                        KvRow('Monto aprobado', Formato.moneda(p.monto), tamano: 13, negrita: false),
                        KvRow('Cuotas pagadas', '${p.cuotasPagadas} de ${p.cuotasPagadas + p.cuotasPendientes}',
                            tamano: 13),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                            value: (p.cuotasPagadas + p.cuotasPendientes) == 0
                                ? 0
                                : p.cuotasPagadas / (p.cuotasPagadas + p.cuotasPendientes),
                            backgroundColor: AppColors.neutroFondo,
                            color: AppColors.verde,
                          ),
                        ),
                      ]),
                    ),
                ]),
                FemCard(children: [
                  const SectionLabel('Historial de aportes recientes'),
                  if (aportes.cargando && historial.isEmpty) const LinearProgressIndicator(),
                  if (!aportes.cargando && historial.isEmpty)
                    const Text('Aún no hay aportes registrados.',
                        style: TextStyle(fontSize: 13, color: AppColors.textoSuave)),
                  for (var i = 0; i < historial.length; i++) ...[
                    if (i > 0) const Divider(),
                    Row(children: [
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(Formato.periodo(historial[i].periodo),
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text('${Formato.fecha(historial[i].fechaRegistro)} · Nómina',
                              style: const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
                        ]),
                      ),
                      Text('+ ${Formato.moneda(historial[i].valor)}',
                          style: const TextStyle(color: AppColors.verdeTexto, fontWeight: FontWeight.w700)),
                    ]),
                  ],
                  if (historial.isNotEmpty) ...[
                    const Divider(),
                    KvRow('Total aportado', Formato.moneda(aportes.totalAportado), colorValor: AppColors.tinta),
                  ],
                ]),
              ]),
      ),
    );
  }
}
