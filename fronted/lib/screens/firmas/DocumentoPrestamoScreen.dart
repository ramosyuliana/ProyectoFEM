import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../../models/FirmaEstado.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 13 · Documento del préstamo (RF-17/24): vista previa oficial, constancia de firmas OTP y PDF.
class DocumentoPrestamoScreen extends StatefulWidget {
  final int idPrestamo;
  const DocumentoPrestamoScreen({super.key, required this.idPrestamo});

  @override
  State<DocumentoPrestamoScreen> createState() => _DocumentoPrestamoScreenState();
}

class _DocumentoPrestamoScreenState extends State<DocumentoPrestamoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() async {
    final prestamos = context.read<PrestamoProvider>();
    final firmas = context.read<FirmaProvider>();
    await Future.wait([
      if (prestamos.seleccionado?.id != widget.idPrestamo) prestamos.seleccionar(widget.idPrestamo),
      if (firmas.estado?.idPrestamo != widget.idPrestamo) firmas.cargarEstado(widget.idPrestamo),
    ]);
  }

  Future<void> _exportar() async {
    try {
      final bytes = await context.read<FirmaProvider>().descargarPdf(widget.idPrestamo);
      await Printing.sharePdf(bytes: bytes, filename: 'prestamo_${widget.idPrestamo}.pdf');
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PrestamoProvider>();
    final firmas = context.watch<FirmaProvider>();
    final p = prov.seleccionado?.id == widget.idPrestamo ? prov.seleccionado : null;
    final f = firmas.estado?.idPrestamo == widget.idPrestamo ? firmas.estado : null;
    final anio = (p?.fechaAprobacion ?? p?.fechaSolicitud ?? DateTime.now()).year;

    return FemScaffold(
      titulo: 'Documento oficial',
      footer: BotonAccion('Exportar / Compartir PDF',
          icono: Icons.ios_share, onPressed: firmas.puedeDescargarPdf ? _exportar : null),
      body: EstadoCarga(
        cargando: prov.cargando || firmas.cargando,
        error: prov.error ?? firmas.error,
        vacio: p == null || f == null,
        onReintentar: _cargar,
        child: p == null || f == null
            ? const SizedBox()
            : Contenido(children: [
                FemCard(
                  padding: const EdgeInsets.all(18),
                  espacio: 14,
                  borde: AppColors.bordeInput,
                  children: [
                    Container(
                      padding: const EdgeInsets.only(bottom: 10),
                      decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.primario, width: 2))),
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Text('FONDO DE EMPLEADOS FEM',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.tinta)),
                            Text('Pagaré y ${p.tipo.nombre} N.º ${p.id.toString().padLeft(3, '0')}-$anio',
                                style: const TextStyle(fontSize: 11, color: AppColors.textoSuave)),
                          ]),
                        ),
                        f.aprobado
                            ? const EstadoChip('APROBADO', Tono.verde)
                            : const EstadoChip('SIN FIRMAS COMPLETAS', Tono.ambar),
                      ]),
                    ),
                    Text.rich(
                      TextSpan(style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.textoMedio), children: [
                        const TextSpan(text: 'Conste por el presente documento que '),
                        TextSpan(text: p.empleado.nombreCompleto, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const TextSpan(text: ', identificado(a) con CC '),
                        TextSpan(
                            text: Formato.documento(p.empleado.documento),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const TextSpan(text: ', acepta las condiciones del crédito otorgado por el Fondo de Empleados:'),
                      ]),
                    ),
                    Recuadro(children: [
                      KvRow('Línea de crédito', p.tipo.nombre, tamano: 13),
                      KvRow('Capital aprobado', '${Formato.moneda(p.monto)} COP', tamano: 13),
                      KvRow('Plazo / Tasa M.V.',
                          '${p.plazoMeses} meses · ${p.tasa?.toStringAsFixed(2) ?? '—'} %', tamano: 13),
                      KvRow('Cuota fija mensual',
                          p.cuotaMensual == null ? '—' : '${Formato.moneda(p.cuotaMensual!)} COP', tamano: 13),
                      KvRow('Descuento por nómina', p.descuentaNomina ? 'Sí' : 'No', tamano: 13),
                    ]),
                    const SectionLabel('Constancia de firmas electrónicas'),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: _Constancia('Firma empleado', f.empleado, p.empleado.nombreCompleto)),
                      const SizedBox(width: 10),
                      Expanded(child: _Constancia('Firma gerencia', f.gerente, 'Gerencia')),
                    ]),
                  ],
                ),
                if (!f.aprobado)
                  const Aviso(child: Text('El PDF solo se puede exportar cuando el préstamo tiene las dos firmas.')),
              ]),
      ),
    );
  }
}

class _Constancia extends StatelessWidget {
  final String titulo, nombrePorDefecto;
  final InfoFirma firma;
  const _Constancia(this.titulo, this.firma, this.nombrePorDefecto);

  @override
  Widget build(BuildContext context) {
    final ok = firma.firmado;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ok ? AppColors.verdeFondo : AppColors.neutroFondo,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(fontSize: 11, height: 1.45, color: ok ? AppColors.verdeTexto : AppColors.textoMedio),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(firma.nombre ?? nombrePorDefecto),
          Text(ok ? Formato.fechaHora(firma.firmadoEl) : 'Sin firmar'),
          const SizedBox(height: 4),
          Text(ok ? 'OTP verificado ✓' : 'OTP pendiente', style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}
