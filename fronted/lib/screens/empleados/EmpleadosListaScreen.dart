import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/Empleado.dart';
import '../../providers/Providers.dart';
import '../../theme/AppTheme.dart';
import '../../utils/Formato.dart';
import '../../widgets/Comunes.dart';
import 'EmpleadoDetalleScreen.dart';
import 'EmpleadoFormScreen.dart';

enum _Filtro { todos, activos, inactivos }

/// 01 · Lista de empleados (RF-03): buscador, filtros y estado activo/inactivo.
class EmpleadosListaScreen extends StatefulWidget {
  const EmpleadosListaScreen({super.key});

  @override
  State<EmpleadosListaScreen> createState() => _EmpleadosListaScreenState();
}

class _EmpleadosListaScreenState extends State<EmpleadosListaScreen> {
  final _buscar = TextEditingController();
  Timer? _pausa;
  _Filtro _filtro = _Filtro.todos;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<EmpleadoProvider>().cargar(q: ''));
  }

  @override
  void dispose() {
    _pausa?.cancel();
    _buscar.dispose();
    super.dispose();
  }

  void _onBuscar(String q) {
    _pausa?.cancel();
    _pausa = Timer(const Duration(milliseconds: 350), () => context.read<EmpleadoProvider>().cargar(q: q.trim()));
  }

  Future<void> _abrirFormulario() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EmpleadoFormScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<EmpleadoProvider>();
    final todos = prov.empleados;
    final activos = todos.where((e) => e.activo).length;
    final visibles = switch (_filtro) {
      _Filtro.todos => todos,
      _Filtro.activos => todos.where((e) => e.activo).toList(),
      _Filtro.inactivos => todos.where((e) => !e.activo).toList(),
    };

    Widget chip(String t, _Filtro f) => EstadoChip(t, _filtro == f ? Tono.lavanda : Tono.neutro,
        contorno: _filtro != f, onTap: () => setState(() => _filtro = f));

    return FemScaffold(
      titulo: 'Empleados',
      fab: FloatingActionButton(
        tooltip: 'Nuevo empleado',
        onPressed: _abrirFormulario,
        child: const Icon(Icons.add, size: 28),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(children: [
            TextField(
              controller: _buscar,
              onChanged: _onBuscar,
              decoration: InputDecoration(
                hintText: 'Buscar por documento o apellido...',
                prefixIcon: const Icon(Icons.search, color: AppColors.textoSuave),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.bordeInput)),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                chip('Todos (${todos.length})', _Filtro.todos),
                const SizedBox(width: 8),
                chip('Activos ($activos)', _Filtro.activos),
                const SizedBox(width: 8),
                chip('Inactivos (${todos.length - activos})', _Filtro.inactivos),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: EstadoCarga(
            cargando: prov.cargando,
            error: prov.error,
            vacio: visibles.isEmpty,
            onReintentar: () => prov.cargar(),
            mensajeVacio: prov.busqueda.isEmpty ? 'Aún no hay empleados registrados.' : 'Sin resultados.',
            iconoVacio: Icons.person_search_outlined,
            child: Contenido(
              espacio: 10,
              onRefresh: () => prov.cargar(),
              children: [for (final e in visibles) _TarjetaEmpleado(e)],
            ),
          ),
        ),
      ]),
    );
  }
}

class _TarjetaEmpleado extends StatelessWidget {
  final Empleado e;
  const _TarjetaEmpleado(this.e);

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: e.activo ? 1 : 0.82,
      child: FemCard(
        padding: const EdgeInsets.all(14),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => EmpleadoDetalleScreen(idEmpleado: e.id!))),
        children: [
          Row(children: [
            Avatar(e.nombreCompleto, activo: e.activo),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.nombreCompleto,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('CC ${Formato.documento(e.documento)} · ${e.cargo.nombre}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
              ]),
            ),
            const SizedBox(width: 8),
            e.activo ? const EstadoChip('Activo', Tono.verde) : const EstadoChip('Inactivo', Tono.neutro),
          ]),
        ],
      ),
    );
  }
}
