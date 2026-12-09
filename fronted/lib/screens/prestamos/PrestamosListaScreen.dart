import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Estados.dart';
import '../../models/Prestamo.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';
import 'PrestamoDetalleScreen.dart';
import 'SolicitarPrestamoScreen.dart';

/// 09 · Lista de préstamos (RF-23): filtros por estado y tipo con chips de color.
/// Con [idEmpleado] muestra solo los de ese empleado ("Mis préstamos").
class PrestamosListaScreen extends StatefulWidget {
  final int? idEmpleado;
  const PrestamosListaScreen({super.key, this.idEmpleado});

  @override
  State<PrestamosListaScreen> createState() => _PrestamosListaScreenState();
}

class _PrestamosListaScreenState extends State<PrestamosListaScreen> {
  String? _estado;
  String? _tipo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  Future<void> _cargar() {
    final prov = context.read<PrestamoProvider>();
    // El filtro de estado se aplica en pantalla para poder mostrar los conteos de cada chip.
    prov.filtroEstado = null;
    return prov.filtrarPorEmpleado(widget.idEmpleado);
  }

  Future<void> _abrir(Prestamo p) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PrestamoDetalleScreen(idPrestamo: p.id!)));
    if (mounted) _cargar();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PrestamoProvider>();
    final sesion = context.watch<SesionProvider>();
    final todos = prov.prestamos;
    final porTipo = _tipo == null ? todos : todos.where((p) => p.tipo.nombre == _tipo).toList();
    final visibles = _estado == null ? porTipo : porTipo.where((p) => p.estado == _estado).toList();
    final tipos = {for (final p in todos) p.tipo.nombre}.toList()..sort();
    int cuenta(String e) => porTipo.where((p) => p.estado == e).length;

    Widget chip(String texto, String? estado) {
      final activo = _estado == estado;
      final tono = estado == null ? Tono.lavanda : tonoPrestamo(estado);
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Opacity(
          opacity: activo ? 1 : 0.55,
          child: EstadoChip(texto, tono, onTap: () => setState(() => _estado = estado)),
        ),
      );
    }

    return FemScaffold(
      titulo: widget.idEmpleado == null ? 'Préstamos' : 'Mis préstamos',
      fab: sesion.esGerente
          ? null
          : FloatingActionButton(
              tooltip: 'Solicitar préstamo',
              onPressed: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => SolicitarPrestamoScreen(idEmpleado: widget.idEmpleado)));
                if (mounted) _cargar();
              },
              child: const Icon(Icons.add, size: 28),
            ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                chip('Todos (${porTipo.length})', null),
                chip('Solicitado (${cuenta(EstadoPrestamo.solicitado)})', EstadoPrestamo.solicitado),
                chip('Aprobado (${cuenta(EstadoPrestamo.aprobado)})', EstadoPrestamo.aprobado),
                chip('En pago (${cuenta(EstadoPrestamo.enPago)})', EstadoPrestamo.enPago),
                chip('Pagado (${cuenta(EstadoPrestamo.pagado)})', EstadoPrestamo.pagado),
              ]),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              initialValue: _tipo,
              isExpanded: true,
              decoration: const InputDecoration(prefixText: 'Tipo: '),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Todos los tipos')),
                for (final t in tipos) DropdownMenuItem<String?>(value: t, child: Text(t)),
              ],
              onChanged: (v) => setState(() => _tipo = v),
            ),
          ]),
        ),
        Expanded(
          child: EstadoCarga(
            cargando: prov.cargando,
            error: prov.error,
            vacio: visibles.isEmpty,
            onReintentar: _cargar,
            mensajeVacio: todos.isEmpty ? 'Aún no hay préstamos registrados.' : 'Ningún préstamo con ese filtro.',
            child: Contenido(
              espacio: 10,
              onRefresh: _cargar,
              children: [for (final p in visibles) _TarjetaPrestamo(p, onTap: () => _abrir(p))],
            ),
          ),
        ),
      ]),
    );
  }
}

class _TarjetaPrestamo extends StatelessWidget {
  final Prestamo p;
  final VoidCallback onTap;
  const _TarjetaPrestamo(this.p, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: p.estado == EstadoPrestamo.pagado ? 0.85 : 1,
      child: FemCard(
        espacio: 8,
        onTap: onTap,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.empleado.nombreCompleto, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text('${p.tipo.nombre} · ${p.plazoMeses} meses',
                    style: const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
              ]),
            ),
            EstadoPrestamoChip(p.estado),
          ]),
          const Divider(),
          Row(children: [
            Expanded(child: _Dato('Monto: ', Formato.moneda(p.monto))),
            _Dato('Cuota: ', p.cuotaMensual == null ? '—' : Formato.moneda(p.cuotaMensual!)),
          ]),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  final String etiqueta, valor;
  const _Dato(this.etiqueta, this.valor);

  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(style: const TextStyle(fontSize: 13), children: [
        TextSpan(text: etiqueta),
        TextSpan(text: valor, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]));
}
