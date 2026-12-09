import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/Estados.dart';
import '../providers/Providers.dart';
import '../services/ApiClient.dart';
import '../theme/AppTheme.dart';
import '../utils/Formato.dart';

// ============================================================================ estructura

/// Scaffold con el appbar morado y la insignia del rol actual (como en los prototipos).
class FemScaffold extends StatelessWidget {
  final String titulo;
  final Widget body;
  final Widget? footer;
  final Widget? fab;
  final List<Widget>? acciones;

  const FemScaffold({
    super.key, required this.titulo, required this.body,
    this.footer, this.fab, this.acciones,
  });

  @override
  Widget build(BuildContext context) {
    final rol = context.select<SesionProvider, String>((s) => s.rolTexto);
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        actions: [
          ...?acciones,
          Padding(padding: const EdgeInsets.only(right: 16, left: 4), child: RolBadge(rol)),
        ],
      ),
      body: SafeArea(top: false, bottom: footer == null, child: body),
      bottomNavigationBar: footer == null ? null : FooterBar(child: footer!),
      floatingActionButton: fab,
    );
  }
}

class RolBadge extends StatelessWidget {
  final String texto;
  const RolBadge(this.texto, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(texto,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.tinta)),
      );
}

/// Contenido desplazable con el padding y el espacio entre tarjetas de los prototipos.
class Contenido extends StatelessWidget {
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final double espacio;

  const Contenido({super.key, required this.children, this.onRefresh, this.espacio = 14});

  @override
  Widget build(BuildContext context) {
    final lista = ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 96),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: espacio),
      itemBuilder: (_, i) => children[i],
    );
    final ancho = Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: lista),
    );
    return onRefresh == null ? ancho : RefreshIndicator(onRefresh: onRefresh!, child: ancho);
  }
}

class FooterBar extends StatelessWidget {
  final Widget child;
  const FooterBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(
          color: AppColors.fondo,
          border: Border(top: BorderSide(color: AppColors.divisor)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 600), child: child),
            ),
          ),
        ),
      );
}

// ============================================================================ tarjetas y textos

class FemCard extends StatelessWidget {
  final List<Widget> children;
  final Color color;
  final Color borde;
  final double anchoBorde;
  final EdgeInsets padding;
  final double espacio;
  final VoidCallback? onTap;

  const FemCard({
    super.key, required this.children, this.color = AppColors.superficie,
    this.borde = AppColors.borde, this.anchoBorde = 1,
    this.padding = const EdgeInsets.all(16), this.espacio = 10, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final contenido = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: espacio),
            children[i],
          ],
        ],
      ),
    );
    return Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borde, width: anchoBorde),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? contenido : InkWell(onTap: onTap, child: contenido),
    );
  }
}

/// Tarjeta destacada morada (saldo total, total recaudado).
class HeroCard extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final String? insignia;
  final Widget? pie;

  const HeroCard({super.key, required this.etiqueta, required this.valor, this.insignia, this.pie});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: AppColors.primario, borderRadius: BorderRadius.circular(18)),
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.white),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(
                  child: Text(etiqueta.toUpperCase(),
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
                ),
                if (insignia != null) RolBadge(insignia!),
              ]),
              const SizedBox(height: 10),
              FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(valor,
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: Colors.white)),
              ),
              if (pie != null) ...[
                const SizedBox(height: 10),
                Container(height: 1, color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(height: 10),
                pie!,
              ],
            ],
          ),
        ),
      );
}

class SectionLabel extends StatelessWidget {
  final String texto;
  final Color color;
  const SectionLabel(this.texto, {super.key, this.color = AppColors.textoSuave});

  @override
  Widget build(BuildContext context) => Text(texto.toUpperCase(),
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color, letterSpacing: 0.55));
}

/// Fila etiqueta / valor.
class KvRow extends StatelessWidget {
  final String etiqueta;
  final String? valor;
  final Widget? valorWidget;
  final Color? colorValor;
  final double tamano;
  final bool negrita;

  const KvRow(this.etiqueta, this.valor,
      {super.key, this.valorWidget, this.colorValor, this.tamano = 14, this.negrita = true});

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(etiqueta, style: TextStyle(color: AppColors.textoSuave, fontSize: tamano)),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: valorWidget ??
                  Text(valor ?? '—',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: tamano,
                        fontWeight: negrita ? FontWeight.w600 : FontWeight.w400,
                        color: colorValor ?? AppColors.texto,
                      )),
            ),
          ),
        ],
      );
}

/// Recuadro gris claro interno de las tarjetas.
class Recuadro extends StatelessWidget {
  final List<Widget> children;
  final double espacio;
  const Recuadro({super.key, required this.children, this.espacio = 6});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.fondo, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(height: espacio),
              children[i],
            ],
          ],
        ),
      );
}

// ============================================================================ chips y avatar

enum Tono { verde, ambar, azul, neutro, rojo, lavanda }

class EstadoChip extends StatelessWidget {
  final String texto;
  final Tono tono;
  final VoidCallback? onTap;
  final bool contorno;

  const EstadoChip(this.texto, this.tono, {super.key, this.onTap, this.contorno = false});

  static (Color, Color) colores(Tono t) => switch (t) {
        Tono.verde => (AppColors.verdeFondo, AppColors.verdeTexto),
        Tono.ambar => (AppColors.ambarFondo, AppColors.ambarTexto),
        Tono.azul => (AppColors.azulFondo, AppColors.azulTexto),
        Tono.neutro => (AppColors.neutroFondo, AppColors.textoMedio),
        Tono.rojo => (AppColors.rojoFondo, AppColors.rojoTexto),
        Tono.lavanda => (AppColors.primario, Colors.white),
      };

  @override
  Widget build(BuildContext context) {
    final (fondo, colorTexto) = colores(tono);
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: contorno ? AppColors.superficie : fondo,
        borderRadius: BorderRadius.circular(12),
        border: contorno ? Border.all(color: AppColors.borde) : null,
      ),
      child: Text(texto,
          maxLines: 1,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w600, color: contorno ? AppColors.textoMedio : colorTexto)),
    );
    if (onTap == null) return chip;
    return InkWell(borderRadius: BorderRadius.circular(12), onTap: onTap, child: chip);
  }
}

Tono tonoPrestamo(String? estado) => switch (estado) {
      EstadoPrestamo.solicitado => Tono.ambar,
      EstadoPrestamo.aprobado => Tono.verde,
      EstadoPrestamo.enPago => Tono.azul,
      _ => Tono.neutro,
    };

class EstadoPrestamoChip extends StatelessWidget {
  final String? estado;
  const EstadoPrestamoChip(this.estado, {super.key});

  @override
  Widget build(BuildContext context) => EstadoChip(Formato.estadoPrestamo(estado), tonoPrestamo(estado));
}

class Avatar extends StatelessWidget {
  final String nombre;
  final bool activo;
  final double tamano;
  const Avatar(this.nombre, {super.key, this.activo = true, this.tamano = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: tamano,
        height: tamano,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: activo ? AppColors.primario : AppColors.neutroFondo,
          shape: BoxShape.circle,
        ),
        child: Text(Formato.iniciales(nombre),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: tamano * 0.34,
              color: activo ? Colors.white : AppColors.textoMedio,
            )),
      );
}

// ============================================================================ banners

class Aviso extends StatelessWidget {
  final Widget child;
  final Tono tono;
  const Aviso({super.key, required this.child, this.tono = Tono.ambar});

  @override
  Widget build(BuildContext context) {
    final (fondo, borde, texto) = switch (tono) {
      Tono.verde => (AppColors.verdeFondo, AppColors.verde, AppColors.verdeTexto),
      Tono.rojo => (AppColors.rojoFondo, AppColors.rojoBorde, AppColors.rojoTexto),
      Tono.azul => (AppColors.azulFondo, AppColors.azulBorde, AppColors.azulTexto),
      _ => (AppColors.ambarBanner, AppColors.ambarBorde, AppColors.ambarBannerTexto),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borde),
      ),
      child: DefaultTextStyle.merge(style: TextStyle(color: texto, fontSize: 13, height: 1.4), child: child),
    );
  }
}

// ============================================================================ formularios

/// Etiqueta arriba + campo, como en los prototipos.
class Campo extends StatelessWidget {
  final String etiqueta;
  final Widget child;
  const Campo(this.etiqueta, this.child, {super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(etiqueta,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textoMedio)),
          const SizedBox(height: 6),
          child,
        ],
      );
}

/// Botón morado (btn-lavender).
class BotonLavanda extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  final double alto;
  final IconData? icono;
  const BotonLavanda(this.texto, {super.key, this.onPressed, this.alto = 44, this.icono});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        icon: icono == null ? null : Icon(icono, size: 18),
        label: Text(texto),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primario,
          foregroundColor: Colors.white,
          minimumSize: Size.fromHeight(alto),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      );
}

/// Botón rojo suave (btn-danger).
class BotonPeligro extends StatelessWidget {
  final String texto;
  final VoidCallback? onPressed;
  const BotonPeligro(this.texto, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.rojoFondo,
          foregroundColor: AppColors.rojoTexto,
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        child: Text(texto),
      );
}

/// Botón principal que muestra un spinner mientras corre la acción.
class BotonAccion extends StatefulWidget {
  final String texto;
  final Future<void> Function()? onPressed;
  final bool lavanda;
  final IconData? icono;
  const BotonAccion(this.texto, {super.key, this.onPressed, this.lavanda = false, this.icono});

  @override
  State<BotonAccion> createState() => _BotonAccionState();
}

class _BotonAccionState extends State<BotonAccion> {
  bool _ocupado = false;

  Future<void> _ejecutar() async {
    setState(() => _ocupado = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final habilitado = widget.onPressed != null && !_ocupado;
    final hijo = _ocupado
        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
        : Row(mainAxisSize: MainAxisSize.min, children: [
            if (widget.icono != null) ...[Icon(widget.icono, size: 20), const SizedBox(width: 8)],
            Flexible(child: Text(widget.texto, overflow: TextOverflow.ellipsis)),
          ]);
    return FilledButton(
      onPressed: habilitado ? _ejecutar : null,
      style: widget.lavanda
          ? FilledButton.styleFrom(backgroundColor: AppColors.primario, foregroundColor: Colors.white)
          : null,
      child: hijo,
    );
  }
}

// ============================================================================ estados de carga

/// Pinta spinner, error con "Reintentar" o el contenido (regla de BaseProvider).
class EstadoCarga extends StatelessWidget {
  final bool cargando;
  final String? error;
  final bool vacio;
  final VoidCallback onReintentar;
  final Widget child;
  final String mensajeVacio;
  final IconData iconoVacio;
  final Widget? accionVacio;

  const EstadoCarga({
    super.key, required this.cargando, required this.error, required this.onReintentar,
    required this.child, this.vacio = false, this.mensajeVacio = 'No hay registros todavía.',
    this.iconoVacio = Icons.inbox_outlined, this.accionVacio,
  });

  @override
  Widget build(BuildContext context) {
    if (cargando && vacio) return const Center(child: CircularProgressIndicator());
    if (error != null && vacio) {
      return _Centrado(
        icono: Icons.cloud_off_outlined,
        mensaje: error!,
        accion: OutlinedButton.icon(
          onPressed: onReintentar,
          icon: const Icon(Icons.refresh),
          label: const Text('Reintentar'),
        ),
      );
    }
    if (vacio) return _Centrado(icono: iconoVacio, mensaje: mensajeVacio, accion: accionVacio);
    return child;
  }
}

class _Centrado extends StatelessWidget {
  final IconData icono;
  final String mensaje;
  final Widget? accion;
  const _Centrado({required this.icono, required this.mensaje, this.accion});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icono, size: 44, color: AppColors.textoSuave),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textoMedio)),
            if (accion != null) ...[const SizedBox(height: 16), SizedBox(width: 220, child: accion)],
          ]),
        ),
      );
}

// ============================================================================ mensajes y diálogos

void mostrarError(BuildContext context, Object e) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: AppColors.rojoTexto,
      content: Text(e is String ? e : mensajeError(e)),
    ));
}

void mostrarExito(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: AppColors.verdeTexto,
      content: Text(mensaje),
    ));
}

Future<bool> confirmar(BuildContext context,
    {required String titulo, required String mensaje, required String accion, bool peligro = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      content: Text(mensaje),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: peligro
              ? FilledButton.styleFrom(
                  backgroundColor: AppColors.rojoFondo,
                  foregroundColor: AppColors.rojoTexto,
                  minimumSize: const Size(0, 44))
              : FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          child: Text(accion),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Diálogo para ingresar el código OTP de 6 dígitos.
/// [onConfirmar] lanza la excepción del backend; el diálogo la muestra y sigue abierto.
/// [onReenviar] devuelve el nuevo código simulado (o null).
/// Devuelve true si se firmó.
Future<bool> pedirCodigoOtp(
  BuildContext context, {
  required String titulo,
  required String descripcion,
  required Future<void> Function(String codigo) onConfirmar,
  Future<String?> Function()? onReenviar,
  String? codigoSimulado,
}) async {
  final r = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _DialogoOtp(
      titulo: titulo,
      descripcion: descripcion,
      onConfirmar: onConfirmar,
      onReenviar: onReenviar,
      codigoSimulado: codigoSimulado,
    ),
  );
  return r ?? false;
}

class _DialogoOtp extends StatefulWidget {
  final String titulo, descripcion;
  final Future<void> Function(String) onConfirmar;
  final Future<String?> Function()? onReenviar;
  final String? codigoSimulado;

  const _DialogoOtp({
    required this.titulo, required this.descripcion, required this.onConfirmar,
    this.onReenviar, this.codigoSimulado,
  });

  @override
  State<_DialogoOtp> createState() => _DialogoOtpState();
}

class _DialogoOtpState extends State<_DialogoOtp> {
  final _ctrl = TextEditingController();
  final _foco = FocusNode();
  String? _error;
  String? _codigoSimulado;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    _codigoSimulado = widget.codigoSimulado;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _foco.dispose();
    super.dispose();
  }

  /// Tras un error, deja el código seleccionado y el cursor listo para reescribirlo.
  void _mostrarError(Object e) {
    if (!mounted) return;
    setState(() => _error = mensajeError(e));
    _ctrl.selection = TextSelection(baseOffset: 0, extentOffset: _ctrl.text.length);
    _foco.requestFocus();
  }

  Future<void> _firmar() async {
    if (_ocupado) return;
    final codigo = _ctrl.text.trim();
    if (codigo.length != 6) {
      setState(() => _error = 'El código tiene 6 dígitos.');
      return;
    }
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      await widget.onConfirmar(codigo);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => _ocupado = false);
      _mostrarError(e);
    } finally {
      if (mounted && _ocupado) setState(() => _ocupado = false);
    }
  }

  Future<void> _reenviar() async {
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      final nuevo = await widget.onReenviar!();
      if (!mounted) return;
      _ctrl.clear();
      setState(() => _codigoSimulado = nuevo);
      mostrarExito(context, 'Código reenviado por WhatsApp.');
      _foco.requestFocus();
    } catch (e) {
      if (mounted) setState(() => _ocupado = false);
      _mostrarError(e);
    } finally {
      if (mounted && _ocupado) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final verSimulado = context.select<SesionProvider, bool>((s) => s.modoOtpSimulado);
    return AlertDialog(
      title: Text(widget.titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      content: SizedBox(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.descripcion, style: const TextStyle(color: AppColors.textoMedio, fontSize: 14)),
          if (verSimulado && _codigoSimulado != null) ...[
            const SizedBox(height: 12),
            Aviso(
              child: Text.rich(TextSpan(children: [
                const TextSpan(text: 'Modo simulado · código: '),
                TextSpan(
                    text: _codigoSimulado,
                    style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 15)),
              ])),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _ctrl,
            focusNode: _foco,
            autofocus: true,
            // Sin enabled/readOnly ligados a _ocupado: en web cualquiera de los dos deja el
            // input sin foco o bloqueado tras un error. _firmar ignora envíos en curso.
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: 10),
            decoration: InputDecoration(counterText: '', hintText: '······', errorText: _error, errorMaxLines: 3),
            onSubmitted: (_) => _firmar(),
          ),
          if (widget.onReenviar != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _ocupado ? null : _reenviar, child: const Text('Reenviar código')),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: _ocupado ? null : () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(
          onPressed: _ocupado ? null : _firmar,
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          child: _ocupado
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Firmar'),
        ),
      ],
    );
  }
}

/// Selector de mes + año (períodos AAAA-MM).
class SelectorPeriodo extends StatelessWidget {
  final int mes, anio;
  final void Function(int mes, int anio) onChanged;
  const SelectorPeriodo({super.key, required this.mes, required this.anio, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final actual = DateTime.now().year;
    final anios = [for (var a = actual - 3; a <= actual + 1; a++) a];
    return Row(children: [
      Expanded(
        child: Campo(
          'Mes *',
          DropdownButtonFormField<int>(
            initialValue: mes,
            isExpanded: true,
            items: [
              for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(Formato.meses[i - 1])),
            ],
            onChanged: (v) => onChanged(v ?? mes, anio),
          ),
        ),
      ),
      const SizedBox(width: 10),
      SizedBox(
        width: 115,
        child: Campo(
          'Año *',
          DropdownButtonFormField<int>(
            initialValue: anios.contains(anio) ? anio : actual,
            isExpanded: true,
            items: [for (final a in anios) DropdownMenuItem(value: a, child: Text('$a'))],
            onChanged: (v) => onChanged(mes, v ?? anio),
          ),
        ),
      ),
    ]);
  }
}

/// Formatea mientras se escribe: 3200000 -> 3.200.000
class MilesInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digitos = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitos.isEmpty) return const TextEditingValue(text: '');
    final texto = Formato.miles(int.parse(digitos));
    return TextEditingValue(text: texto, selection: TextSelection.collapsed(offset: texto.length));
  }
}
