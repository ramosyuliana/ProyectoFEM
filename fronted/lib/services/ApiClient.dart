import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

String get baseUrl {
  // Emulador Android: 10.0.2.2. Web, escritorio e iOS: localhost.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8080';
  }
  return 'http://localhost:8080';
}

final dio = Dio(BaseOptions(
  baseUrl: baseUrl,
  connectTimeout: const Duration(seconds: 5),
  receiveTimeout: const Duration(seconds: 10),
));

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
