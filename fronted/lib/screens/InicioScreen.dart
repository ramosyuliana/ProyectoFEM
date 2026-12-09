import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/Providers.dart';
import '../theme/AppTheme.dart';
import '../widgets/Comunes.dart';
import 'EntradaScreen.dart';
import 'empleados/CargosScreen.dart';
import 'empleados/EmpleadosListaScreen.dart';
import 'firmas/ActualizacionesPendientesScreen.dart';
import 'fondo/AfiliarEmpleadoScreen.dart';
import 'fondo/EstadoCuentaScreen.dart';
import 'fondo/RegistrarAporteScreen.dart';
import 'nomina/GenerarDescuentosScreen.dart';
import 'nomina/ReporteDescuentosScreen.dart';
import 'nomina/ReportePrestamosScreen.dart';
import 'prestamos/PrestamosListaScreen.dart';
import 'prestamos/SolicitarPrestamoScreen.dart';
import 'prestamos/TiposPrestamoScreen.dart';
import 'whatsapp/WhatsAppConexionScreen.dart';

class _Opcion {
  final String titulo, descripcion;
  final IconData icono;
  final Widget Function() pantalla;
  const _Opcion(this.titulo, this.descripcion, this.icono, this.pantalla);
}

class _Grupo {
  final String titulo;
  final List<_Opcion> opciones;
  const _Grupo(this.titulo, this.opciones);
}

/// Menú principal: agrupa las pantallas por módulo según el rol elegido en la entrada.
class InicioScreen extends StatelessWidget {
  const InicioScreen({super.key});

  List<_Grupo> _grupos(SesionProvider s) {
    if (s.esEmpleado) {
      final id = s.empleadoActual!.id!;
      return [
        _Grupo('Mi cuenta', [
          _Opcion('Estado de cuenta', 'Saldo de ahorro, aportes y créditos', Icons.account_balance_wallet_outlined,
              () => EstadoCuentaScreen(idEmpleado: id)),
          _Opcion('Mis préstamos', 'Solicitudes, plan de pagos y firma OTP', Icons.request_quote_outlined,
              () => PrestamosListaScreen(idEmpleado: id)),
          _Opcion('Firmas pendientes', 'Autoriza cambios de tus datos con OTP', Icons.draw_outlined,
              () => const ActualizacionesPendientesScreen()),
        ]),
      ];
    }
    if (s.esGerente) {
      return [
        _Grupo('Préstamos', [
          _Opcion('Préstamos', 'Revisión y segunda firma OTP', Icons.request_quote_outlined,
              () => const PrestamosListaScreen()),
          _Opcion('Tipos de préstamo', 'Montos, plazos y tasas vigentes', Icons.category_outlined,
              () => const TiposPrestamoScreen()),
        ]),
        _Grupo('Reportes', [
          _Opcion('Reporte de descuentos', 'Total recaudado por período', Icons.receipt_long_outlined,
              () => const ReporteDescuentosScreen()),
          _Opcion('Cartera de préstamos', 'Préstamos por tipo y estado', Icons.bar_chart_outlined,
              () => const ReportePrestamosScreen()),
        ]),
      ];
    }
    return [
      _Grupo('Módulo 1 · Empleados', [
        _Opcion('Empleados', 'Buscador, filtros y estado activo/inactivo', Icons.groups_outlined,
            () => const EmpleadosListaScreen()),
        _Opcion('Cargos', 'Catálogo de cargos', Icons.work_outline, () => const CargosScreen()),
      ]),
      _Grupo('Módulo 2 · Fondo', [
        _Opcion('Afiliar empleado', 'Empleado activo y aporte mensual', Icons.person_add_alt_outlined,
            () => const AfiliarEmpleadoScreen()),
        _Opcion('Registrar aporte', 'Recaudo mensual y saldo actualizado', Icons.savings_outlined,
            () => const RegistrarAporteScreen()),
      ]),
      _Grupo('Módulo 3 · Préstamos', [
        _Opcion('Tipos de préstamo', 'Vehículo, Libre, Educativo y Libranza', Icons.category_outlined,
            () => const TiposPrestamoScreen()),
        _Opcion('Préstamos', 'Filtros por estado y tipo', Icons.request_quote_outlined,
            () => const PrestamosListaScreen()),
        _Opcion('Solicitar préstamo', 'Simulador en vivo y regla 50 % salario', Icons.add_card_outlined,
            () => const SolicitarPrestamoScreen()),
      ]),
      _Grupo('Módulo 4 · Firma OTP', [
        _Opcion('Actualizaciones pendientes', 'Comparativo antes / después', Icons.draw_outlined,
            () => const ActualizacionesPendientesScreen()),
        _Opcion('Conexión WhatsApp', 'Vincular el número que envía los códigos', Icons.qr_code_2,
            () => const WhatsAppConexionScreen()),
      ]),
      _Grupo('Módulo 5 · Nómina y reportes', [
        _Opcion('Generar descuentos', 'Liquidación mensual por empleado', Icons.calculate_outlined,
            () => const GenerarDescuentosScreen()),
        _Opcion('Reporte de descuentos', 'Total recaudado y desglose', Icons.receipt_long_outlined,
            () => const ReporteDescuentosScreen()),
        _Opcion('Cartera de préstamos', 'Gráfico por tipo y estado', Icons.bar_chart_outlined,
            () => const ReportePrestamosScreen()),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SesionProvider>();
    final saludo = s.esEmpleado
        ? 'Hola, ${s.empleadoActual!.nombres.split(' ').first}'
        : (s.usuarioActual?.nombre != null ? 'Hola, ${s.usuarioActual!.nombre}' : 'Fondo de Empleados');

    return FemScaffold(
      titulo: 'FEM',
      acciones: [
        IconButton(
          tooltip: 'Cambiar de rol',
          icon: const Icon(Icons.logout),
          onPressed: () {
            s.salir();
            Navigator.of(context)
                .pushReplacement(MaterialPageRoute(builder: (_) => const EntradaScreen()));
          },
        ),
      ],
      body: Contenido(
        espacio: 8,
        children: [
          Text(saludo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
          const Text('¿Qué deseas hacer hoy?', style: TextStyle(color: AppColors.textoMedio)),
          for (final g in _grupos(s)) ...[
            const SizedBox(height: 6),
            SectionLabel(g.titulo),
            for (final o in g.opciones)
              FemCard(
                padding: const EdgeInsets.all(14),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => o.pantalla())),
                children: [
                  Row(children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                          color: AppColors.lavandaSuave, borderRadius: BorderRadius.circular(12)),
                      child: Icon(o.icono, color: AppColors.primario),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(o.titulo, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(o.descripcion, style: const TextStyle(fontSize: 12, color: AppColors.textoSuave)),
                      ]),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.textoSuave),
                  ]),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
