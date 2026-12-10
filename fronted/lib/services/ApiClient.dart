import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Se puede cambiar sin tocar código: flutter run --dart-define=API_URL=http://192.168.1.10:8081
const _apiUrl = String.fromEnvironment('API_URL');

String get baseUrl {
  if (_apiUrl.isNotEmpty) return _apiUrl;
  // El backend corre en 8081 (el 8080 lo ocupa Evolution API).
  // Emulador Android: 10.0.2.2. Web, escritorio e iOS: localhost.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://localhost:8081';
  }
  return 'http://localhost:8081';
}

/// Interruptor "Modo simulado OTP" de la pantalla de entrada (lo actualiza SesionProvider).
/// Si está activo, el backend no envía el código por WhatsApp: lo devuelve para mostrarlo en pantalla.
bool otpSimulado = true;

final dio = Dio(BaseOptions(
  baseUrl: baseUrl,
  connectTimeout: const Duration(seconds: 5),
  receiveTimeout: const Duration(seconds: 10),
))
  ..interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
    o.headers['X-Otp-Simulado'] = otpSimulado.toString();
    h.next(o);
  }));

/// Convierte cualquier error en un mensaje en español para el usuario.
String mensajeError(Object e) {
  if (e is DioException) {
    dynamic data = e.response?.data;
    // Las respuestas pedidas como bytes (el PDF) traen el error también como bytes: se decodifica el JSON.
    if (data is List<int>) {
      try {
        data = jsonDecode(utf8.decode(data));
      } catch (_) {}
    }
    if (data is Map && data['mensaje'] != null) return data['mensaje'].toString();

    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'No se pudo conectar con el servidor. Verifique que el backend esté en ejecución.';
    }
  }
  return 'Ocurrió un error inesperado. Intente de nuevo.';
}
