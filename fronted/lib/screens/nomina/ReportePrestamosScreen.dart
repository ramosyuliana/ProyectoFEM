import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Estados.dart';
import '../../models/Reportes.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

const _colorEstado = {
  EstadoPrestamo.solicitado: AppColors.ambarBarra,
  EstadoPrestamo.aprobado: AppColors.verde,
  EstadoPrestamo.enPago: AppColors.azulFondo,
  EstadoPrestamo.pagado: AppColors.bordeInput,
};

/// 16 · Cartera de préstamos (RF-23): barras agrupadas por tipo y estado + tabla por línea.
class ReportePrestamosScreen extends StatefulWidget {
  const ReportePrestamosScreen({super.key});

  @override
  State<ReportePrestamosScreen> createState() => _ReportePrestamosScreenState();
}

class _ReportePrestamosScreenState extends State<ReportePrestamosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() => context.read<ReporteProvider>().cargarPrestamosPorTipoEstado();

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ReporteProvider>();
    final datos = prov.prestamosPorTipoEstado;
    final total = datos.fold(0, (s, d) => s + d.cantidad);

    // Resumen por línea (tipo).
    final porTipo = <String, (int, double)>{};
    for (final d in datos) {
      final (c, m) = porTipo[d.tipo] ?? (0, 0.0);
      porTipo[d.tipo] = (c + d.cantidad, m + d.montoTotal);
    }
    final filas = porTipo.entries.toList()..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    final montoTotal = filas.fold(0.0, (s, f) => s + f.value.$2);

    return FemScaffold(
      titulo: 'Cartera préstamos',
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: datos.isEmpty,
        onReintentar: _cargar,
        iconoVacio: Icons.bar_chart_outlined,
        mensajeVacio: 'Aún no hay préstamos para graficar.',
        child: Contenido(onRefresh: _cargar, children: [
          FemCard(children: [
            Row(children: [
              const Expanded(child: SectionLabel('Préstamos por tipo y estado')),
              Text(total == 1 ? '1 crédito' : '$total créditos',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.tinta)),
            ]),
            Wrap(spacing: 10, runSpacing: 6, children: [
              for (final e in EstadoPrestamo.todos) _Leyenda(Formato.estadoPrestamo(e), _colorEstado[e]!),
            ]),
            SizedBox(height: 190, child: _GraficoBarras(datos)),
          ]),
          FemCard(padding: const EdgeInsets.all(14), children: [
            const SectionLabel('Resumen financiero por línea'),
            Table(
              columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(2)},
              children: [
                const TableRow(
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.borde))),
                  children: [
                    _Celda('Tipo', encabezado: true),
                    _Celda('Cant.', encabezado: true, alinear: TextAlign.center),
                    _Celda('Monto total', encabezado: true, alinear: TextAlign.right),
                  ],
                ),
                for (final f in filas)
                  TableRow(
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divisor))),
                    children: [
                      _Celda(f.key, negrita: true),
                      _Celda('${f.value.$1}', alinear: TextAlign.center),
                      _Celda(Formato.moneda(f.value.$2), negrita: true, alinear: TextAlign.right),
                    ],
                  ),
                TableRow(children: [
                  const _Celda('Total', negrita: true),
                  _Celda('$total', negrita: true, alinear: TextAlign.center),
                  _Celda(Formato.moneda(montoTotal), negrita: true, alinear: TextAlign.right, color: AppColors.tinta),
                ]),
              ],
            ),
          ]),
        ]),
      ),
    );
  }
}

class _Leyenda extends StatelessWidget {
  final String texto;
  final Color color;
  const _Leyenda(this.texto, this.color);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: color == AppColors.azulFondo ? Border.all(color: AppColors.azulBorde) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(fontSize: 11)),
      ]);
}

class _Celda extends StatelessWidget {
  final String texto;
  final bool encabezado, negrita;
  final TextAlign alinear;
  final Color? color;
  const _Celda(this.texto,
      {this.encabezado = false, this.negrita = false, this.alinear = TextAlign.left, this.color});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
        child: Text(texto,
            textAlign: alinear,
            style: TextStyle(
              fontSize: 13,
              color: color ?? (encabezado ? AppColors.textoSuave : AppColors.texto),
              fontWeight: encabezado || negrita ? FontWeight.w600 : FontWeight.w400,
            )),
      );
}

/// Barras agrupadas (una por estado) para cada tipo, sin dependencias externas.
class _GraficoBarras extends StatelessWidget {
  final List<ResumenPrestamos> datos;
  const _GraficoBarras(this.datos);

  @override
  Widget build(BuildContext context) {
    final tipos = {for (final d in datos) d.tipo}.toList()..sort();
    final maximo = math.max(1, datos.fold(0, (m, d) => math.max(m, d.cantidad)));
    int cantidad(String tipo, String estado) =>
        datos.where((d) => d.tipo == tipo && d.estado == estado).fold(0, (s, d) => s + d.cantidad);

    // Marcas del eje Y (máx. 4 líneas).
    final paso = math.max(1, (maximo / 3).ceil());
    final tope = paso * 3 >= maximo ? paso * 3 : maximo;
    const altoEtiqueta = 20.0;
    const margenSuperior = 8.0; // espacio para que la etiqueta del valor máximo no se corte

    return LayoutBuilder(builder: (context, c) {
      final altoBarras = c.maxHeight - altoEtiqueta - margenSuperior;
      return Stack(children: [
        // Cuadrícula
        for (var v = 0; v <= tope; v += paso)
          Positioned(
            left: 0,
            right: 0,
            top: margenSuperior + altoBarras - altoBarras * v / tope - 6,
            child: Row(children: [
              SizedBox(
                  width: 18,
                  child: Text('$v',
                      textAlign: TextAlign.right, style: const TextStyle(fontSize: 10, color: AppColors.textoSuave))),
              const SizedBox(width: 6),
              Expanded(child: Container(height: 1, color: v == 0 ? AppColors.bordeInput : AppColors.divisor)),
            ]),
          ),
        // Barras
        Padding(
          padding: const EdgeInsets.only(left: 28, top: margenSuperior),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (final t in tipos)
              Expanded(
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  SizedBox(
                    height: altoBarras,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final e in EstadoPrestamo.todos)
                          if (cantidad(t, e) > 0)
                            Tooltip(
                              message: '$t · ${Formato.estadoPrestamo(e)}: ${cantidad(t, e)}',
                              child: Container(
                                width: 10,
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                height: altoBarras * cantidad(t, e) / tope,
                                decoration: BoxDecoration(
                                  color: _colorEstado[e],
                                  borderRadius: BorderRadius.circular(3),
                                  border: e == EstadoPrestamo.enPago ? Border.all(color: AppColors.azulBorde) : null,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: altoEtiqueta,
                    child: Center(
                      child: Text(t.split(' ').first,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11, color: AppColors.textoMedio)),
                    ),
                  ),
                ]),
              ),
          ]),
        ),
      ]);
    });
  }
}
