import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/Simulacion.dart';
import '../../models/SolicitudPrestamo.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';
import 'PrestamoDetalleScreen.dart';

/// 10 · Solicitar préstamo (RF-09/10): simulador en vivo y regla del 50 % del salario.
/// La cuota y la capacidad SIEMPRE las calcula el backend (PrestamoProvider.simularConPausa).
class SolicitarPrestamoScreen extends StatefulWidget {
  /// Si viene, el empleado queda fijo (rol empleado).
  final int? idEmpleado;
  const SolicitarPrestamoScreen({super.key, this.idEmpleado});

  @override
  State<SolicitarPrestamoScreen> createState() => _SolicitarPrestamoScreenState();
}

class _SolicitarPrestamoScreenState extends State<SolicitarPrestamoScreen> {
  final _form = GlobalKey<FormState>();
  final _monto = TextEditingController();
  final _plazo = TextEditingController();
  late int? _idEmpleado = widget.idEmpleado;
  int? _idTipo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AfiliacionProvider>().cargar();
      context.read<TipoPrestamoProvider>().cargar();
      context.read<PrestamoProvider>().simularConPausa(null);
    });
  }

  @override
  void dispose() {
    _monto.dispose();
    _plazo.dispose();
    super.dispose();
  }

  SolicitudPrestamo? _solicitud() {
    final monto = Formato.leerNumero(_monto.text) ?? 0;
    final plazo = int.tryParse(_plazo.text) ?? 0;
    if (_idEmpleado == null || _idTipo == null || monto <= 0 || plazo <= 0) return null;
    return SolicitudPrestamo(idEmpleado: _idEmpleado!, idTipo: _idTipo!, monto: monto, plazoMeses: plazo);
  }

  void _simular() {
    setState(() {});
    context.read<PrestamoProvider>().simularConPausa(_solicitud());
  }

  Future<void> _solicitar() async {
    if (!_form.currentState!.validate()) return;
    final s = _solicitud();
    if (s == null) return;
    try {
      final p = await context.read<PrestamoProvider>().solicitar(s);
      if (!mounted) return;
      mostrarExito(context, 'Préstamo solicitado. Ahora debe firmarse con OTP.');
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => PrestamoDetalleScreen(idPrestamo: p.id!)));
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final afiliaciones = context.watch<AfiliacionProvider>();
    final tipos = context.watch<TipoPrestamoProvider>().tipos;
    final prestamos = context.watch<PrestamoProvider>();
    final candidatos = afiliaciones.afiliaciones.where((a) => a.empleado.activo).toList()
      ..sort((a, b) => a.empleado.nombreCompleto.compareTo(b.empleado.nombreCompleto));
    final tipo = tipos.where((t) => t.id == _idTipo).firstOrNull;
    final empleadoFijo = widget.idEmpleado != null;

    return FemScaffold(
      titulo: 'Solicitar préstamo',
      footer: BotonAccion('Solicitar préstamo', onPressed: prestamos.puedeSolicitar ? _solicitar : null),
      body: EstadoCarga(
        cargando: afiliaciones.cargando,
        error: afiliaciones.error,
        vacio: afiliaciones.afiliaciones.isEmpty,
        onReintentar: afiliaciones.cargar,
        mensajeVacio: 'Solo los empleados afiliados al fondo pueden solicitar préstamos.',
        child: Form(
          key: _form,
          child: Contenido(children: [
            FemCard(children: [
              const SectionLabel('Datos de la solicitud'),
              Campo(
                'Empleado activo y afiliado *',
                DropdownButtonFormField<int>(
                  initialValue: candidatos.any((a) => a.empleado.id == _idEmpleado) ? _idEmpleado : null,
                  isExpanded: true,
                  hint: const Text('Selecciona un empleado'),
                  items: [
                    for (final a in candidatos)
                      DropdownMenuItem(
                        value: a.empleado.id,
                        child: Text(
                          '${a.empleado.nombreCompleto} · Salario ${Formato.moneda(a.empleado.salario)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  validator: (v) => v == null ? 'Seleccione un empleado' : null,
                  onChanged: empleadoFijo
                      ? null
                      : (v) {
                          _idEmpleado = v;
                          _simular();
                        },
                ),
              ),
              Campo(
                'Tipo de préstamo *',
                DropdownButtonFormField<int>(
                  initialValue: _idTipo,
                  isExpanded: true,
                  hint: const Text('Selecciona el tipo'),
                  items: [
                    for (final t in tipos)
                      DropdownMenuItem(
                        value: t.id,
                        child: Text(
                          '${t.nombre} (Máx. ${Formato.moneda(t.montoMax)} · ${t.plazoMax} meses · ${t.tasa.toStringAsFixed(2)} %)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  validator: (v) => v == null ? 'Seleccione el tipo' : null,
                  onChanged: (v) {
                    _idTipo = v;
                    _simular();
                  },
                ),
              ),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Campo(
                    'Monto solicitado *',
                    TextFormField(
                      controller: _monto,
                      keyboardType: TextInputType.number,
                      inputFormatters: [MilesInputFormatter()],
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      decoration: const InputDecoration(prefixText: r'$ '),
                      onChanged: (_) => _simular(),
                      validator: (v) {
                        final n = Formato.leerNumero(v ?? '') ?? 0;
                        if (n <= 0) return 'Ingrese el monto';
                        if (tipo != null && n > tipo.montoMax) return 'Máximo ${Formato.moneda(tipo.montoMax)}';
                        return null;
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 120,
                  child: Campo(
                    'Plazo (meses) *',
                    TextFormField(
                      controller: _plazo,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      style: const TextStyle(fontWeight: FontWeight.w700),
                      onChanged: (_) => _simular(),
                      validator: (v) {
                        final n = int.tryParse(v ?? '') ?? 0;
                        if (n <= 0) return 'Inválido';
                        if (tipo != null && n > tipo.plazoMax) return 'Máx. ${tipo.plazoMax}';
                        return null;
                      },
                    ),
                  ),
                ),
              ]),
            ]),
            _PanelSimulacion(prov: prestamos, hayDatos: _solicitud() != null),
          ]),
        ),
      ),
    );
  }
}

class _PanelSimulacion extends StatelessWidget {
  final PrestamoProvider prov;
  final bool hayDatos;
  const _PanelSimulacion({required this.prov, required this.hayDatos});

  @override
  Widget build(BuildContext context) {
    final Simulacion? s = prov.simulacion;
    final cap = s?.capacidad;
    final Widget estado;
    if (prov.simulando) {
      estado = const EstadoChip('Calculando…', Tono.neutro);
    } else if (cap == null) {
      estado = const EstadoChip('Sin datos', Tono.neutro);
    } else if (cap.cumple) {
      estado = const EstadoChip('Capacidad viable', Tono.verde);
    } else {
      estado = const EstadoChip('Supera el 50 %', Tono.rojo);
    }

    return FemCard(
      borde: AppColors.primarioOscuro,
      anchoBorde: 1.5,
      children: [
        Row(children: [
          const Expanded(child: SectionLabel('Simulación en vivo', color: AppColors.tinta)),
          estado,
        ]),
        if (prov.simulando) const LinearProgressIndicator(minHeight: 2),
        if (!hayDatos && s == null)
          const Text('Completa empleado, tipo, monto y plazo para ver la cuota estimada.',
              style: TextStyle(fontSize: 13, color: AppColors.textoSuave)),
        if (prov.errorSimulacion != null) Aviso(tono: Tono.rojo, child: Text(prov.errorSimulacion!)),
        if (s != null && cap != null) ...[
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Cuota mensual estimada', style: TextStyle(fontSize: 12, color: AppColors.textoSuave)),
                Text(Formato.moneda(s.cuotaMensual),
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('Tasa aplicada', style: TextStyle(fontSize: 12, color: AppColors.textoSuave)),
              Text('${s.tasaMensual.toStringAsFixed(2)} % M.V.',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.tinta)),
            ]),
          ]),
          KvRow('Total a pagar', Formato.moneda(s.totalAPagar), tamano: 13),
          KvRow('Total intereses', Formato.moneda(s.totalIntereses), tamano: 13, negrita: false),
          const Divider(),
          _BarraEndeudamiento(cap),
        ],
      ],
    );
  }
}

/// RN-05: aporte + cuotas vigentes + cuota nueva <= 50 % del salario.
class _BarraEndeudamiento extends StatelessWidget {
  final CapacidadEndeudamiento cap;
  const _BarraEndeudamiento(this.cap);

  @override
  Widget build(BuildContext context) {
    final pct = cap.salario == 0 ? 0.0 : cap.totalComprometido / cap.salario * 100;
    final fraccion = cap.limite == 0 ? 0.0 : (cap.totalComprometido / cap.limite).clamp(0.0, 1.0);
    final disponible = cap.limite - cap.totalComprometido;
    final color = cap.cumple ? AppColors.verdeTexto : AppColors.rojoTexto;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Expanded(
          child: Text('Endeudamiento (cuotas + aporte)', style: TextStyle(fontSize: 13, color: AppColors.textoMedio)),
        ),
        Text('${pct.toStringAsFixed(1)} % / 50 % máx.',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ]),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: LinearProgressIndicator(
          minHeight: 10,
          value: fraccion,
          backgroundColor: AppColors.neutroFondo,
          color: cap.cumple ? AppColors.verde : AppColors.rojoError,
        ),
      ),
      const SizedBox(height: 6),
      Text.rich(TextSpan(style: const TextStyle(fontSize: 12, color: AppColors.textoSuave), children: [
        TextSpan(text: disponible >= 0 ? 'Cupo salarial disponible: ' : 'Excede el cupo en: '),
        TextSpan(
            text: Formato.moneda(disponible.abs()),
            style: TextStyle(fontWeight: FontWeight.w700, color: disponible >= 0 ? AppColors.texto : color)),
        const TextSpan(text: ' al mes.'),
      ])),
      const SizedBox(height: 6),
      KvRow('Aporte mensual', Formato.moneda(cap.aporteMensual), tamano: 12, negrita: false),
      KvRow('Cuotas vigentes', Formato.moneda(cap.cuotasVigentes), tamano: 12, negrita: false),
      KvRow('Cuota nueva', Formato.moneda(cap.cuotaNueva), tamano: 12, negrita: false),
    ]);
  }
}
