import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 06 · Registrar aporte (RF-06): recaudo mensual y saldo actualizado.
class RegistrarAporteScreen extends StatefulWidget {
  const RegistrarAporteScreen({super.key});

  @override
  State<RegistrarAporteScreen> createState() => _RegistrarAporteScreenState();
}

class _ResultadoAporte {
  final String periodo;
  final double valor, saldoAnterior, saldoNuevo;
  _ResultadoAporte(this.periodo, this.valor, this.saldoAnterior, this.saldoNuevo);
}

class _RegistrarAporteScreenState extends State<RegistrarAporteScreen> {
  final _form = GlobalKey<FormState>();
  final _valor = TextEditingController();
  int? _idEmpleado;
  int _mes = DateTime.now().month;
  int _anio = DateTime.now().year;
  _ResultadoAporte? _resultado;

  @override
  void initState() {
    super.initState();
    _valor.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AfiliacionProvider>().cargar());
  }

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  String get _periodo => NominaProvider.formatoPeriodo(DateTime(_anio, _mes));

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    final afiliaciones = context.read<AfiliacionProvider>();
    final antes = afiliaciones.deEmpleado(_idEmpleado!);
    final saldoAnterior = antes?.saldoAhorro ?? 0;
    try {
      final aporte = await context
          .read<AporteProvider>()
          .registrar(_idEmpleado!, _periodo, valor: Formato.leerNumero(_valor.text));
      await afiliaciones.cargar();
      if (!mounted) return;
      final despues = afiliaciones.deEmpleado(_idEmpleado!);
      setState(() => _resultado = _ResultadoAporte(
          aporte.periodo, aporte.valor, saldoAnterior, despues?.saldoAhorro ?? saldoAnterior + aporte.valor));
    } catch (e) {
      if (!mounted) return;
      setState(() => _resultado = null); // el aviso verde era del guardado anterior
      mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AfiliacionProvider>();
    final afiliados = prov.afiliaciones.where((a) => a.empleado.activo).toList()
      ..sort((a, b) => a.empleado.nombreCompleto.compareTo(b.empleado.nombreCompleto));
    final elegido = afiliados.where((a) => a.empleado.id == _idEmpleado).firstOrNull;
    final valor = Formato.leerNumero(_valor.text) ?? 0;
    final r = _resultado;

    return FemScaffold(
      titulo: 'Registrar aporte',
      footer: BotonAccion('Guardar aporte', onPressed: elegido == null ? null : _guardar),
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: prov.afiliaciones.isEmpty,
        onReintentar: prov.cargar,
        mensajeVacio: 'No hay empleados afiliados al fondo.',
        child: Form(
          key: _form,
          child: Contenido(children: [
            if (r != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.verdeFondo,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.verde),
                ),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: AppColors.verdeTexto),
                  child: Column(children: [
                    Row(children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: const BoxDecoration(color: AppColors.verde, shape: BoxShape.circle),
                        child: const Icon(Icons.check, size: 18, color: AppColors.verdeTexto),
                      ),
                      const SizedBox(width: 10),
                      const Text('Aporte registrado exitosamente',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 8),
                    Container(height: 1, color: AppColors.verdeTexto.withValues(alpha: 0.15)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Expanded(child: Text('Nuevo saldo de ahorro:', style: TextStyle(fontSize: 13))),
                      Text(Formato.moneda(r.saldoNuevo),
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    ]),
                  ]),
                ),
              ),
            FemCard(children: [
              const SectionLabel('Datos del recaudo'),
              Campo(
                'Empleado afiliado *',
                DropdownButtonFormField<int>(
                  initialValue: elegido?.empleado.id,
                  isExpanded: true,
                  hint: const Text('Selecciona un afiliado'),
                  items: [
                    for (final a in afiliados)
                      DropdownMenuItem(
                        value: a.empleado.id,
                        child: Text('${a.empleado.nombreCompleto} · ${Formato.documento(a.empleado.documento)}',
                            overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  validator: (v) => v == null ? 'Seleccione un afiliado' : null,
                  onChanged: (v) {
                    final a = afiliados.where((x) => x.empleado.id == v).firstOrNull;
                    setState(() {
                      _idEmpleado = v;
                      _resultado = null;
                      if (a != null) _valor.text = Formato.miles(a.aporteMensual.round());
                    });
                  },
                ),
              ),
              SelectorPeriodo(
                mes: _mes,
                anio: _anio,
                onChanged: (m, a) => setState(() {
                  _mes = m;
                  _anio = a;
                  _resultado = null;
                }),
              ),
              Campo(
                'Valor del aporte (COP) *',
                TextFormField(
                  controller: _valor,
                  keyboardType: TextInputType.number,
                  inputFormatters: [MilesInputFormatter()],
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    prefixText: r'$ ',
                    suffixText: elegido != null && valor == elegido.aporteMensual ? 'Cuota base' : null,
                    suffixStyle: const TextStyle(fontSize: 12, color: AppColors.textoSuave),
                  ),
                  validator: (v) => (Formato.leerNumero(v ?? '') ?? 0) <= 0 ? 'Ingrese el valor' : null,
                ),
              ),
            ]),
            if (elegido != null)
              FemCard(children: [
                const SectionLabel('Movimiento en cuenta'),
                if (r != null) ...[
                  KvRow('Saldo anterior', Formato.moneda(r.saldoAnterior)),
                  KvRow('Aporte ${Formato.periodo(r.periodo)}', '+ ${Formato.moneda(r.valor)}',
                      colorValor: AppColors.verdeTexto),
                  const Divider(),
                  KvRow('Saldo actualizado', null,
                      valorWidget: Text(Formato.moneda(r.saldoNuevo),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.tinta))),
                ] else ...[
                  KvRow('Saldo actual', Formato.moneda(elegido.saldoAhorro)),
                  KvRow('Aporte ${Formato.periodo(_periodo)}', '+ ${Formato.moneda(valor)}',
                      colorValor: AppColors.verdeTexto),
                  const Divider(),
                  KvRow('Saldo proyectado', null,
                      valorWidget: Text(Formato.moneda(elegido.saldoAhorro + valor),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.tinta))),
                ],
              ]),
          ]),
        ),
      ),
    );
  }
}
