import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Empleado.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 05 · Afiliar empleado (RF-05): empleado activo no afiliado + aporte mensual.
class AfiliarEmpleadoScreen extends StatefulWidget {
  const AfiliarEmpleadoScreen({super.key});

  @override
  State<AfiliarEmpleadoScreen> createState() => _AfiliarEmpleadoScreenState();
}

class _AfiliarEmpleadoScreenState extends State<AfiliarEmpleadoScreen> {
  final _form = GlobalKey<FormState>();
  final _aporte = TextEditingController();
  int? _idEmpleado;
  DateTime _fecha = DateTime.now();

  @override
  void initState() {
    super.initState();
    _aporte.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EmpleadoProvider>().cargar(q: '');
      context.read<AfiliacionProvider>().cargar();
    });
  }

  @override
  void dispose() {
    _aporte.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final f = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Fecha de afiliación',
    );
    if (f != null) setState(() => _fecha = f);
  }

  Future<void> _confirmar(Empleado e) async {
    if (!_form.currentState!.validate()) return;
    final valor = Formato.leerNumero(_aporte.text)!;
    try {
      await context.read<AfiliacionProvider>().afiliar(e.id!, valor, fecha: _fecha);
      if (!mounted) return;
      mostrarExito(context, '${e.nombreCompleto} quedó afiliado al fondo.');
      Navigator.pop(context, true);
    } catch (err) {
      if (mounted) mostrarError(context, err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final empleadosProv = context.watch<EmpleadoProvider>();
    final afiliaciones = context.watch<AfiliacionProvider>();
    final candidatos = empleadosProv.activos.where((e) => !afiliaciones.estaAfiliado(e.id!)).toList();
    final elegido = candidatos.where((e) => e.id == _idEmpleado).firstOrNull;
    final aporte = Formato.leerNumero(_aporte.text) ?? 0;
    final pct = elegido == null || elegido.salario == 0 ? 0.0 : aporte / elegido.salario * 100;

    return FemScaffold(
      titulo: 'Afiliar empleado',
      footer: BotonAccion('Confirmar afiliación', onPressed: elegido == null ? null : () => _confirmar(elegido)),
      body: EstadoCarga(
        cargando: empleadosProv.cargando || afiliaciones.cargando,
        error: empleadosProv.error ?? afiliaciones.error,
        vacio: empleadosProv.empleados.isEmpty,
        onReintentar: () {
          empleadosProv.cargar(q: '');
          afiliaciones.cargar();
        },
        child: Form(
          key: _form,
          child: Contenido(children: [
            FemCard(children: [
              const SectionLabel('1. Seleccionar empleado activo'),
              DropdownButtonFormField<int>(
                initialValue: elegido?.id,
                isExpanded: true,
                hint: Text(candidatos.isEmpty
                    ? 'Todos los empleados activos ya están afiliados'
                    : 'Busca un empleado sin afiliar'),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.person_search_outlined)),
                items: [
                  for (final e in candidatos)
                    DropdownMenuItem(
                      value: e.id,
                      child: Text('${e.nombreCompleto} · ${Formato.documento(e.documento)}',
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
                validator: (v) => v == null ? 'Seleccione un empleado' : null,
                onChanged: (v) {
                  setState(() => _idEmpleado = v);
                  final e = candidatos.where((x) => x.id == v).firstOrNull;
                  // Propone el 5 % del salario como aporte inicial.
                  if (e != null && _aporte.text.isEmpty) {
                    _aporte.text = Formato.miles((e.salario * 0.05).round());
                  }
                },
              ),
              if (elegido != null)
                Recuadro(children: [
                  KvRow('Cargo', elegido.cargo.nombre),
                  KvRow('Salario base', Formato.moneda(elegido.salario)),
                  const KvRow('Estado actual', null, valorWidget: EstadoChip('No afiliado', Tono.neutro)),
                ]),
            ]),
            FemCard(children: [
              const SectionLabel('2. Condiciones de ahorro'),
              Campo(
                'Fecha de afiliación *',
                InkWell(
                  onTap: _elegirFecha,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: const InputDecoration(suffixIcon: Icon(Icons.calendar_today_outlined, size: 18)),
                    child: Text(Formato.fecha(_fecha)),
                  ),
                ),
              ),
              Campo(
                'Aporte mensual pactado (COP) *',
                TextFormField(
                  controller: _aporte,
                  keyboardType: TextInputType.number,
                  inputFormatters: [MilesInputFormatter()],
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    prefixText: r'$ ',
                    suffixText: elegido == null ? null : '${pct.toStringAsFixed(1)} % salario',
                    suffixStyle: const TextStyle(fontSize: 12, color: AppColors.tinta, fontWeight: FontWeight.w600),
                  ),
                  validator: (v) {
                    final n = Formato.leerNumero(v ?? '') ?? 0;
                    if (n <= 0) return 'Ingrese el aporte mensual';
                    if (elegido != null && n > elegido.salario * 0.5) {
                      return 'El aporte no puede superar el 50 % del salario';
                    }
                    return null;
                  },
                ),
              ),
            ]),
            if (elegido != null && aporte > 0)
              FemCard(
                color: AppColors.lavandaSuave,
                borde: AppColors.bordeInput,
                children: [
                  const SectionLabel('Resumen de afiliación', color: AppColors.tinta),
                  KvRow('Afiliado', elegido.nombreCompleto),
                  KvRow('Descuento nómina', '${Formato.moneda(aporte)} / mes'),
                  KvRow('Proyección anual', Formato.moneda(aporte * 12)),
                ],
              ),
          ]),
        ),
      ),
    );
  }
}
