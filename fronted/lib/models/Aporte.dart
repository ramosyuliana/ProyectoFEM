import 'JsonUtil.dart';

class Aporte {
  final int? id;
  final String periodo; // AAAA-MM
  final double valor;
  final DateTime? fechaRegistro;

  Aporte({this.id, required this.periodo, required this.valor, this.fechaRegistro});

  factory Aporte.fromJson(Map<String, dynamic> j) => Aporte(
        id: j['idAporte'],
        periodo: j['periodo'],
        valor: dec(j['valor']),
        fechaRegistro: fechaOpt(j['fechaRegistro']),
      );
}
