import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/Providers.dart';
import '../../services/WhatsAppService.dart';
import '../../theme/AppTheme.dart';
import '../../widgets/Comunes.dart';

/// Vincula el número de WhatsApp del fondo (Evolution API) escaneando un QR, y permite
/// enviar un mensaje de prueba. Es el canal por donde salen los códigos OTP (RF-14, RF-17, RF-18).
class WhatsAppConexionScreen extends StatefulWidget {
  const WhatsAppConexionScreen({super.key});

  @override
  State<WhatsAppConexionScreen> createState() => _WhatsAppConexionScreenState();
}

class _WhatsAppConexionScreenState extends State<WhatsAppConexionScreen> {
  final _celular = TextEditingController();
  Timer? _sondeo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final p = context.read<WhatsAppProvider>();
      await p.cargar();
      if (mounted && p.estado?.estado == 'connecting') _vigilarConexion();
    });
  }

  @override
  void dispose() {
    _sondeo?.cancel();
    _celular.dispose();
    super.dispose();
  }

  /// Mientras se espera el escaneo, consulta el estado cada 3 s hasta que quede conectado.
  void _vigilarConexion() {
    _sondeo?.cancel();
    var vueltas = 0;
    _sondeo = Timer.periodic(const Duration(seconds: 3), (t) async {
      final p = context.read<WhatsAppProvider>();
      await p.refrescar();
      vueltas++;
      if (!mounted) return;
      if (p.estado?.conectado == true) {
        t.cancel();
        mostrarExito(context, 'WhatsApp conectado. Los códigos OTP ya se envían por este número.');
      } else if (p.estado?.estado != 'connecting' || vueltas >= 100) {
        // Evolution cierra la instancia tras varios QR sin escanear: el usuario genera otro.
        t.cancel();
      }
    });
  }

  Future<void> _conectar() async {
    try {
      await context.read<WhatsAppProvider>().conectar();
      _vigilarConexion();
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  Future<void> _desconectar() async {
    final ok = await confirmar(context,
        titulo: 'Desconectar WhatsApp',
        mensaje: 'Los códigos OTP no se podrán enviar hasta que vuelva a escanear un QR.',
        accion: 'Desconectar',
        peligro: true);
    if (!ok || !mounted) return;
    try {
      await context.read<WhatsAppProvider>().desconectar();
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  Future<void> _probar() async {
    final cel = _celular.text.replaceAll(' ', '');
    if (cel.length != 10) {
      mostrarError(context, 'Escriba un celular de 10 dígitos');
      return;
    }
    try {
      final msg = await context.read<WhatsAppProvider>().enviarPrueba(cel);
      if (mounted) mostrarExito(context, msg);
    } catch (e) {
      if (mounted) mostrarError(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<WhatsAppProvider>();
    final e = p.estado;
    return FemScaffold(
      titulo: 'Conexión WhatsApp',
      body: EstadoCarga(
        cargando: p.cargando,
        error: p.error,
        vacio: e == null,
        onReintentar: p.cargar,
        child: e == null
            ? const SizedBox()
            : Contenido(onRefresh: p.cargar, children: [
                _tarjetaEstado(e),
                if (e.simulado) _avisoSimulado(),
                if (e.estado == 'sin_servicio') _avisoSinServicio(e),
                if (!e.simulado && !e.conectado && e.estado != 'sin_servicio') _tarjetaVincular(e),
                _tarjetaPrueba(e),
              ]),
      ),
    );
  }

  Widget _tarjetaEstado(EstadoWhatsApp e) {
    final (texto, tono) = switch (e.estado) {
      'open' => ('Conectado', Tono.verde),
      'connecting' => ('Esperando escaneo', Tono.ambar),
      'simulado' => ('Modo simulado', Tono.lavanda),
      'sin_servicio' => ('Servicio apagado', Tono.rojo),
      _ => ('Desconectado', Tono.rojo),
    };
    return FemCard(children: [
      Row(children: [
        const Expanded(child: SectionLabel('Número del fondo')),
        EstadoChip(texto, tono),
      ]),
      KvRow('Proveedor', e.simulado ? 'Simulado (log del servidor)' : 'Evolution API'),
      if (e.instancia != null) KvRow('Instancia', e.instancia),
      if (e.numero != null) KvRow('Número', '+${e.numero}'),
      if (e.perfil != null) KvRow('Perfil', e.perfil),
      if (e.conectado)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _desconectar,
            style: TextButton.styleFrom(foregroundColor: AppColors.rojoTexto),
            icon: const Icon(Icons.link_off, size: 18),
            label: const Text('Desconectar'),
          ),
        ),
    ]);
  }

  Widget _avisoSimulado() => const Aviso(
        tono: Tono.lavanda,
        child: Text('El servidor está en modo simulado: los códigos se escriben en el log y se muestran '
            'en pantalla. Para enviarlos por WhatsApp ponga fem.whatsapp.modo=evolution en '
            'fem-local.properties y reinicie el backend.'),
      );

  Widget _avisoSinServicio(EstadoWhatsApp e) => Aviso(
        tono: Tono.rojo,
        child: Text('${e.detalle ?? 'Evolution API no responde.'}\n'
            'En la carpeta evolution-api ejecute: docker compose up -d'),
      );

  Widget _tarjetaVincular(EstadoWhatsApp e) {
    final qr = e.qr;
    return FemCard(children: [
      const SectionLabel('Vincular el número'),
      const Text(
        'En el celular del fondo abra WhatsApp › Configuración › Dispositivos vinculados › '
        'Vincular un dispositivo, y escanee el código.',
        style: TextStyle(color: AppColors.textoMedio, fontSize: 14),
      ),
      if (qr != null) ...[
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.bordeInput),
            ),
            child: Image.memory(base64Decode(qr.substring(qr.indexOf(',') + 1)),
                width: 240, height: 240, gaplessPlayback: true),
          ),
        ),
        if (e.codigoVinculacion != null)
          Center(
            child: SelectableText('Código: ${e.codigoVinculacion}',
                style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 2)),
          ),
        const Center(
          child: Text('El código se renueva solo cada ~20 segundos.',
              style: TextStyle(color: AppColors.textoSuave, fontSize: 12)),
        ),
      ],
      BotonAccion(qr == null ? 'Generar código QR' : 'Generar QR nuevo',
          icono: Icons.qr_code_2, onPressed: _conectar),
    ]);
  }

  Widget _tarjetaPrueba(EstadoWhatsApp e) => FemCard(children: [
        const SectionLabel('Mensaje de prueba'),
        Campo(
          'Celular destino',
          TextField(
            controller: _celular,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(counterText: '', hintText: 'Ej. 3001234567'),
          ),
        ),
        BotonAccion('Enviar mensaje de prueba',
            lavanda: true,
            icono: Icons.send_outlined,
            onPressed: (e.conectado || e.simulado) ? _probar : null),
      ]);
}
