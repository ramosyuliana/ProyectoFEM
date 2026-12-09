import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Estados.dart';
import '../../models/FirmaEstado.dart';
import '../../models/PlanPago.dart';
import '../../models/Prestamo.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';
import '../firmas/DocumentoPrestamoScreen.dart';

/// 11 · Detalle del préstamo (RF-11/12/20): firmas OTP, descuento por nómina y amortización.
class PrestamoDetalleScreen extends StatefulWidget {
  final int idPrestamo;
  const PrestamoDetalleScreen({super.key, required this.idPrestamo});

  @override
  State<PrestamoDetalleScreen> createState() => _PrestamoDetalleScreenState();
}

class _PrestamoDetalleScreenState extends State<PrestamoDetalleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FirmaProvider>().limpiar();
      _cargar();
    });
  }

  Future<void> _cargar() async {
    await Future.wait([
      context.read<PrestamoProvider>().seleccionar(widget.idPrestamo),
      context.read<FirmaProvider>().cargarEstado(widget.idPrestamo),
    ]);
  }

  // ---------------------------------------------------------------- acciones de firma

  Future<void> _enviarCodigoEmpleado(FirmaEstado f) async {
    final firmas = context.read<FirmaProvider>();
    try {
      if (f.empleado.sinSolicitar) {
        await firmas.solicitarFirmas(widget.idPrestamo);
      } else {
        await firmas.reenviarAlEmpleado(widget.idPrestamo);
      }
      if (!mounted) return;
      mostrarExito(context, 'Código enviado por WhatsApp al empleado.');
      await _firmarEmpleado();
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  Future<void> _firmarEmpleado() async {
    final firmas = context.read<FirmaProvider>();
    final ok = await pedirCodigoOtp(
      context,
      titulo: 'Firma del empleado',
      descripcion: 'Ingresa el código de 6 dígitos enviado por WhatsApp al empleado.',
      codigoSimulado: firmas.codigoSimulado,
      onConfirmar: (c) => firmas.firmarEmpleado(widget.idPrestamo, c),
      onReenviar: () async => (await firmas.reenviarAlEmpleado(widget.idPrestamo)).codigoSimulado,
    );
    if (!mounted) return;
    if (ok) {
      mostrarExito(context, 'Firma del empleado registrada. Se envió el código a la gerente.');
    } else {
      // Puede haber quedado firmada aunque fallara el envío a la gerente: se refresca el estado.
      await firmas.cargarEstado(widget.idPrestamo);
    }
  }

  Future<void> _firmarGerente() async {
    final firmas = context.read<FirmaProvider>();
    final ok = await pedirCodigoOtp(
      context,
      titulo: 'Firma de la gerencia',
      descripcion: 'Ingresa el código de 6 dígitos enviado por WhatsApp a la gerente.',
      codigoSimulado: firmas.codigoSimulado,
      onConfirmar: (c) => firmas.firmarGerente(widget.idPrestamo, c),
      onReenviar: () async => (await firmas.reenviarALaGerente(widget.idPrestamo)).codigoSimulado,
    );
    if (!ok || !mounted) return;
    await context.read<PrestamoProvider>().seleccionar(widget.idPrestamo);
    if (mounted && firmas.aprobado) mostrarExito(context, 'Préstamo APROBADO con las dos firmas.');
  }

  Future<void> _reenviarGerente() async {
    try {
      await context.read<FirmaProvider>().reenviarALaGerente(widget.idPrestamo);
      if (!mounted) return;
      await _firmarGerente();
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  Future<void> _cambiarNomina(Prestamo p, bool v) async {
    try {
      await context.read<PrestamoProvider>().cambiarDescuentoNomina(p.id!, v);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  // ---------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PrestamoProvider>();
    final firmas = context.watch<FirmaProvider>();
    final sesion = context.watch<SesionProvider>();
    final p = prov.seleccionado?.id == widget.idPrestamo ? prov.seleccionado : null;
    final f = firmas.estado?.idPrestamo == widget.idPrestamo ? firmas.estado : null;

    return FemScaffold(
      titulo: 'Detalle préstamo',
      footer: p == null
          ? null
          : firmas.puedeDescargarPdf
              ? BotonAccion('Ver documento y exportar PDF',
                  icono: Icons.picture_as_pdf_outlined,
                  onPressed: () async => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DocumentoPrestamoScreen(idPrestamo: widget.idPrestamo))))
              : const FilledButton(onPressed: null, child: Text('Exportar PDF (requiere 2 firmas)')),
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: p == null,
        onReintentar: _cargar,
        child: p == null
            ? const SizedBox()
            : Contenido(onRefresh: _cargar, children: [
                FemCard(children: [
                  Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SectionLabel('Préstamo ${p.tipo.nombre} #${p.id.toString().padLeft(3, '0')}'),
                        const SizedBox(height: 2),
                        Text(p.empleado.nombreCompleto,
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      ]),
                    ),
                    EstadoPrestamoChip(p.estado),
                  ]),
                  KvRow(p.tieneDosFirmas ? 'Monto aprobado' : 'Monto solicitado', Formato.moneda(p.monto)),
                  KvRow('Plazo y tasa',
                      '${p.plazoMeses} meses · ${p.tasa == null ? '—' : '${p.tasa!.toStringAsFixed(2)} % M.V.'}'),
                  KvRow('Cuota mensual', p.cuotaMensual == null ? '—' : Formato.moneda(p.cuotaMensual!)),
                  KvRow('Fecha solicitud', Formato.fecha(p.fechaSolicitud), negrita: false),
                  if (p.fechaAprobacion != null) KvRow('Fecha aprobación', Formato.fecha(p.fechaAprobacion)),
                  const Divider(),
                  Row(children: [
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Descuenta por nómina', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        Text('Incluir automáticamente en corte mensual',
                            style: TextStyle(fontSize: 12, color: AppColors.textoSuave)),
                      ]),
                    ),
                    Switch(
                      value: p.descuentaNomina,
                      onChanged: sesion.esResponsable && p.estado != EstadoPrestamo.pagado
                          ? (v) => _cambiarNomina(p, v)
                          : null,
                    ),
                  ]),
                ]),
                _SeccionFirmas(
                  f: f,
                  cargando: firmas.cargando,
                  sesion: sesion,
                  nombreEmpleado: p.empleado.nombreCompleto,
                  onEnviarEmpleado: f == null ? null : () => _enviarCodigoEmpleado(f),
                  onFirmarEmpleado: _firmarEmpleado,
                  onFirmarGerente: _firmarGerente,
                  onReenviarGerente: _reenviarGerente,
                ),
                _TablaPlan(prov.plan),
              ]),
      ),
    );
  }
}

class _SeccionFirmas extends StatelessWidget {
  final FirmaEstado? f;
  final bool cargando;
  final SesionProvider sesion;
  final String nombreEmpleado;
  final VoidCallback? onEnviarEmpleado;
  final VoidCallback onFirmarEmpleado, onFirmarGerente, onReenviarGerente;

  const _SeccionFirmas({
    required this.f, required this.cargando, required this.sesion, required this.nombreEmpleado,
    required this.onEnviarEmpleado, required this.onFirmarEmpleado, required this.onFirmarGerente,
    required this.onReenviarGerente,
  });

  String get _nombreGerente =>
      sesion.usuarios.where((u) => u.esGerente && u.activo).firstOrNull?.nombre ?? 'Gerencia';

  String _detalle(InfoFirma i, {required bool esperandoOtro}) {
    if (i.firmado) return 'Firmó ${Formato.fechaHora(i.firmadoEl)}';
    if (i.pendiente) return 'Código enviado ${Formato.fechaHora(i.enviadoEl)}';
    if (i.vencido) return 'El código venció: reenvíalo';
    return esperandoOtro ? 'Espera la firma del empleado' : 'Pendiente de enviar código';
  }

  Widget _fila(String titulo, InfoFirma i, Widget accion, {bool esperandoOtro = false}) => Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            Text(_detalle(i, esperandoOtro: esperandoOtro),
                style: TextStyle(fontSize: 12, color: i.firmado ? AppColors.verdeTexto : AppColors.textoSuave)),
          ]),
        ),
        const SizedBox(width: 8),
        accion,
      ]);

  @override
  Widget build(BuildContext context) {
    final f = this.f;
    if (f == null) {
      return FemCard(children: [
        const SectionLabel('Firmas electrónicas OTP (RF-16)'),
        cargando ? const LinearProgressIndicator() : const Text('No se pudo consultar el estado de las firmas.'),
      ]);
    }
    final e = f.empleado, g = f.gerente;
    final puedeEmpleado = !sesion.esGerente;
    final puedeGerente = !sesion.esEmpleado;

    final Widget accionEmpleado = e.firmado
        ? const EstadoChip('Firmado', Tono.verde)
        : !puedeEmpleado
            ? const EstadoChip('Pendiente', Tono.ambar)
            : e.pendiente
                ? EstadoChip('Ingresar código', Tono.lavanda, onTap: onFirmarEmpleado)
                : EstadoChip(e.vencido ? 'Reenviar código' : 'Enviar código', Tono.lavanda, onTap: onEnviarEmpleado);

    final Widget accionGerente = g.firmado
        ? const EstadoChip('Firmado', Tono.verde)
        : !e.firmado
            ? const EstadoChip('En espera', Tono.neutro)
            : !puedeGerente
                ? const EstadoChip('Pendiente', Tono.ambar)
                : g.vencido
                    ? EstadoChip('Reenviar código', Tono.lavanda, onTap: onReenviarGerente)
                    : EstadoChip('Ingresar código', Tono.lavanda, onTap: onFirmarGerente);

    return FemCard(children: [
      const SectionLabel('Firmas electrónicas OTP (RF-16)'),
      _fila('1. Empleado · ${Formato.nombreCorto(e.nombre ?? nombreEmpleado)}', e, accionEmpleado),
      const Divider(),
      _fila('2. Gerente · ${Formato.nombreCorto(g.nombre ?? _nombreGerente)}', g, accionGerente, esperandoOtro: !e.firmado),
      if (sesion.modoOtpSimulado && f.codigoSimulado != null && !f.aprobado)
        Aviso(
          child: Text.rich(TextSpan(children: [
            const TextSpan(text: 'Modo simulado · último código enviado: '),
            TextSpan(text: f.codigoSimulado, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2)),
          ])),
        ),
      if (f.aprobado)
        const Aviso(tono: Tono.verde, child: Text('RN-08: préstamo aprobado con la firma del empleado y de la gerente.')),
    ]);
  }
}

class _TablaPlan extends StatelessWidget {
  final List<PlanPago> plan;
  const _TablaPlan(this.plan);

  @override
  Widget build(BuildContext context) {
    const encabezado = TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12);
    const celda = TextStyle(fontSize: 12);
    Widget c(String t, {TextStyle estilo = celda, TextAlign al = TextAlign.right}) =>
        Padding(padding: const EdgeInsets.all(8), child: Text(t, style: estilo, textAlign: al));

    return FemCard(padding: const EdgeInsets.all(14), children: [
      Row(children: [
        const Expanded(child: SectionLabel('Plan de pagos (amortización)')),
        Text('${plan.where((x) => x.pagada).length}/${plan.length} pagadas',
            style: const TextStyle(fontSize: 11, color: AppColors.textoSuave)),
      ]),
      if (plan.isEmpty)
        const Text('Sin plan de pagos.', style: TextStyle(fontSize: 13, color: AppColors.textoSuave))
      else
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.borde),
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 420),
              child: Table(
                defaultColumnWidth: const IntrinsicColumnWidth(),
                children: [
                  TableRow(
                    decoration: const BoxDecoration(color: AppColors.primario),
                    children: [
                      c('N.º', estilo: encabezado, al: TextAlign.center),
                      c('Vence', estilo: encabezado),
                      c('Cuota', estilo: encabezado),
                      c('Interés', estilo: encabezado),
                      c('Abono', estilo: encabezado),
                      c('Saldo', estilo: encabezado),
                    ],
                  ),
                  for (var i = 0; i < plan.length; i++)
                    TableRow(
                      decoration: BoxDecoration(
                        color: plan[i].pagada
                            ? AppColors.verdeFondo
                            : (i.isOdd ? AppColors.fondo : AppColors.superficie),
                        border: const Border(top: BorderSide(color: AppColors.divisor)),
                      ),
                      children: [
                        c('${plan[i].numero}',
                            estilo: celda.copyWith(fontWeight: FontWeight.w600), al: TextAlign.center),
                        c(Formato.fecha(plan[i].fechaVencimiento)),
                        c(Formato.moneda(plan[i].valorCuota)),
                        c(Formato.moneda(plan[i].interes)),
                        c(Formato.moneda(plan[i].abonoCapital)),
                        c(Formato.moneda(plan[i].saldo), estilo: celda.copyWith(fontWeight: FontWeight.w600)),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
    ]);
  }
}
