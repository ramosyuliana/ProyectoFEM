import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Cargo.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

/// 04 · Catálogo de cargos (RF-02) con modal crear/editar.
class CargosScreen extends StatefulWidget {
  const CargosScreen({super.key});

  @override
  State<CargosScreen> createState() => _CargosScreenState();
}

class _CargosScreenState extends State<CargosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CargoProvider>().cargar();
      context.read<EmpleadoProvider>().cargar(q: '');
    });
  }

  Future<void> _abrirModal([Cargo? cargo]) async {
    await showDialog(context: context, builder: (_) => _ModalCargo(cargo: cargo));
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CargoProvider>();
    final empleados = context.watch<EmpleadoProvider>().empleados;
    int asignados(Cargo c) => empleados.where((e) => e.cargo.id == c.id && e.activo).length;

    return FemScaffold(
      titulo: 'Cargos',
      fab: FloatingActionButton(
        tooltip: 'Nuevo cargo',
        onPressed: () => _abrirModal(),
        child: const Icon(Icons.add, size: 28),
      ),
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: prov.cargos.isEmpty,
        onReintentar: prov.cargar,
        mensajeVacio: 'Aún no hay cargos. Crea el primero con el botón +.',
        child: Contenido(espacio: 10, onRefresh: prov.cargar, children: [
          const Text('Catálogo de cargos disponibles para vincular empleados al sistema.',
              style: TextStyle(fontSize: 13, color: AppColors.textoMedio)),
          for (final c in prov.cargos)
            FemCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.nombre, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(
                        '${asignados(c)} empleado(s) asignado(s) · Sugerido ${Formato.moneda(c.salario)}',
                        style: const TextStyle(fontSize: 12, color: AppColors.textoSuave),
                      ),
                    ]),
                  ),
                  EstadoChip('Editar', Tono.lavanda, onTap: () => _abrirModal(c)),
                ]),
              ],
            ),
        ]),
      ),
    );
  }
}

class _ModalCargo extends StatefulWidget {
  final Cargo? cargo;
  const _ModalCargo({this.cargo});

  @override
  State<_ModalCargo> createState() => _ModalCargoState();
}

class _ModalCargoState extends State<_ModalCargo> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.cargo?.nombre ?? '');
  late final _salario = TextEditingController(
      text: widget.cargo == null ? '' : Formato.miles(widget.cargo!.salario.round()));
  bool _ocupado = false;

  @override
  void dispose() {
    _nombre.dispose();
    _salario.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _ocupado = true);
    final prov = context.read<CargoProvider>();
    final salario = Formato.leerNumero(_salario.text) ?? 0;
    try {
      if (widget.cargo == null) {
        await prov.crear(_nombre.text.trim(), salario);
      } else {
        await prov.editar(widget.cargo!.id, _nombre.text.trim(), salario);
      }
      if (!mounted) return;
      mostrarExito(context, 'Cargo guardado.');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(
                  child: Text(widget.cargo == null ? 'Nuevo cargo' : 'Editar cargo',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                const EstadoChip('RF-02', Tono.lavanda),
              ]),
              const SizedBox(height: 14),
              Campo(
                'Nombre del cargo *',
                TextFormField(
                  controller: _nombre,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Campo obligatorio' : null,
                ),
              ),
              const SizedBox(height: 12),
              Campo(
                'Salario sugerido (COP) *',
                TextFormField(
                  controller: _salario,
                  keyboardType: TextInputType.number,
                  inputFormatters: [MilesInputFormatter()],
                  decoration: const InputDecoration(prefixText: r'$ '),
                  validator: (v) => (Formato.leerNumero(v ?? '') ?? 0) <= 0 ? 'Ingrese un valor' : null,
                ),
              ),
              const SizedBox(height: 18),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _ocupado ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _ocupado ? null : _guardar,
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    child: _ocupado
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Guardar'),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
