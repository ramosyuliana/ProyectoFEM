import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/TipoPrestamo.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';

IconData iconoTipo(String nombre) {
  final n = nombre.toLowerCase();
  if (n.contains('veh')) return Icons.directions_car_outlined;
  if (n.contains('educ')) return Icons.school_outlined;
  if (n.contains('libranza')) return Icons.description_outlined;
  return Icons.credit_card_outlined;
}

/// 08 · Tipos de préstamo (RF-08): monto máximo, plazo máximo y tasa mensual.
class TiposPrestamoScreen extends StatefulWidget {
  const TiposPrestamoScreen({super.key});

  @override
  State<TiposPrestamoScreen> createState() => _TiposPrestamoScreenState();
}

class _TiposPrestamoScreenState extends State<TiposPrestamoScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<TipoPrestamoProvider>().cargar());
  }

  Future<void> _abrir([TipoPrestamo? t]) => showDialog(context: context, builder: (_) => _ModalTipo(tipo: t));

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TipoPrestamoProvider>();
    final puedeEditar = context.select<SesionProvider, bool>((s) => s.esResponsable);

    return FemScaffold(
      titulo: 'Tipos de préstamo',
      fab: puedeEditar
          ? FloatingActionButton(tooltip: 'Nuevo tipo', onPressed: _abrir, child: const Icon(Icons.add, size: 28))
          : null,
      body: EstadoCarga(
        cargando: prov.cargando,
        error: prov.error,
        vacio: prov.tipos.isEmpty,
        onReintentar: prov.cargar,
        child: Contenido(onRefresh: prov.cargar, children: [
          const Text('Parámetros vigentes de monto máximo, plazo máximo y tasa de interés mensual.',
              style: TextStyle(fontSize: 13, color: AppColors.textoMedio)),
          for (final t in prov.tipos)
            FemCard(children: [
              Row(children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(color: AppColors.primario, borderRadius: BorderRadius.circular(12)),
                  child: Icon(iconoTipo(t.nombre), color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(t.nombre, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
                if (puedeEditar) EstadoChip('Editar', Tono.lavanda, onTap: () => _abrir(t)),
              ]),
              KvRow('Monto máximo', Formato.moneda(t.montoMax)),
              KvRow('Plazo máximo', '${t.plazoMax} meses'),
              KvRow('Tasa mensual', '${t.tasa.toStringAsFixed(2)} % M.V.'),
            ]),
        ]),
      ),
    );
  }
}

class _ModalTipo extends StatefulWidget {
  final TipoPrestamo? tipo;
  const _ModalTipo({this.tipo});

  @override
  State<_ModalTipo> createState() => _ModalTipoState();
}

class _ModalTipoState extends State<_ModalTipo> {
  final _form = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.tipo?.nombre ?? '');
  late final _monto =
      TextEditingController(text: widget.tipo == null ? '' : Formato.miles(widget.tipo!.montoMax.round()));
  late final _plazo = TextEditingController(text: widget.tipo?.plazoMax.toString() ?? '');
  late final _tasa = TextEditingController(text: widget.tipo?.tasa.toString() ?? '');
  bool _ocupado = false;

  @override
  void dispose() {
    for (final c in [_nombre, _monto, _plazo, _tasa]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _ocupado = true);
    final prov = context.read<TipoPrestamoProvider>();
    final t = TipoPrestamo(
      nombre: _nombre.text.trim(),
      montoMax: Formato.leerNumero(_monto.text) ?? 0,
      plazoMax: int.parse(_plazo.text),
      tasa: double.parse(_tasa.text.replaceAll(',', '.')),
    );
    try {
      if (widget.tipo == null) {
        await prov.crear(t);
      } else {
        await prov.editar(widget.tipo!.id!, t);
      }
      if (!mounted) return;
      mostrarExito(context, 'Tipo de préstamo guardado.');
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(widget.tipo == null ? 'Nuevo tipo de préstamo' : 'Editar ${widget.tipo!.nombre}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              if (widget.tipo != null) ...[
                const SizedBox(height: 10),
                const Aviso(child: Text('Los cambios no afectan a los préstamos ya otorgados.')),
              ],
              const SizedBox(height: 14),
              Campo('Nombre *', TextFormField(
                controller: _nombre,
                validator: (v) => (v ?? '').trim().isEmpty ? 'Campo obligatorio' : null,
              )),
              const SizedBox(height: 12),
              Campo('Monto máximo (COP) *', TextFormField(
                controller: _monto,
                keyboardType: TextInputType.number,
                inputFormatters: [MilesInputFormatter()],
                decoration: const InputDecoration(prefixText: r'$ '),
                validator: (v) => (Formato.leerNumero(v ?? '') ?? 0) <= 0 ? 'Ingrese un valor' : null,
              )),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: Campo('Plazo máx. (meses) *', TextFormField(
                    controller: _plazo,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Inválido' : null,
                  )),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Campo('Tasa % M.V. *', TextFormField(
                    controller: _tasa,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                    decoration: const InputDecoration(suffixText: '%'),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                      return n == null || n <= 0 ? 'Inválida' : null;
                    },
                  )),
                ),
              ]),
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
                    child: const Text('Guardar'),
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
