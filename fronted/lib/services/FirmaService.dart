import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../models/FirmaEstado.dart';
import 'ApiClient.dart';

/// Doble firma (empleado + gerente) del préstamo y PDF final.
class FirmaService {
  String _base(int idPrestamo) => '/api/prestamos/$idPrestamo';

  /// envía el código al empleado.
  Future<FirmaEstado> solicitarFirmas(int idPrestamo) async {
    final r = await dio.post('${_base(idPrestamo)}/solicitar-firmas');
    return FirmaEstado.fromJson(r.data);
  }

  /// Al firmar el empleado, el backend envía el código a la gerente.
  Future<FirmaEstado> firmarEmpleado(int idPrestamo, String codigo) async {
    final r = await dio.post('${_base(idPrestamo)}/firmar-empleado', data: {'codigo': codigo});
    return FirmaEstado.fromJson(r.data);
  }

  /// con las dos firmas el préstamo queda APROBADO.
  Future<FirmaEstado> firmarGerente(int idPrestamo, String codigo) async {
    final r = await dio.post('${_base(idPrestamo)}/firmar-gerente', data: {'codigo': codigo});
    return FirmaEstado.fromJson(r.data);
  }

  /// [firmante] DEBE ir en minúsculas: usar las constantes de Firmante (empleado / gerente).
  Future<FirmaEstado> reenviarCodigo(int idPrestamo, String firmante) async {
    final r = await dio.post('${_base(idPrestamo)}/reenviar-codigo/$firmante');
    return FirmaEstado.fromJson(r.data);
  }

  Future<FirmaEstado> estado(int idPrestamo) async {
    final r = await dio.get('${_base(idPrestamo)}/firmas');
    return FirmaEstado.fromJson(r.data);
  }

  /// PDF del préstamo firmado por los dos (bytes). Si faltan firmas el backend responde 400 y
  /// mensajeError() decodifica el texto del error.
  Future<Uint8List> pdf(int idPrestamo) async {
    final r = await dio.get<List<int>>('${_base(idPrestamo)}/pdf',
        options: Options(responseType: ResponseType.bytes));
    return Uint8List.fromList(r.data!);
  }
}
