import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fronted/theme/AppTheme.dart';
import 'package:fronted/utils/Formato.dart';
import 'package:fronted/widgets/Comunes.dart';

void main() {
  group('Formato', () {
    test('moneda COP sin decimales', () {
      expect(Formato.moneda(3200000), r'$3.200.000');
    });

    test('periodo AAAA-MM', () {
      expect(Formato.periodo('2026-12'), 'Diciembre 2026');
      expect(Formato.periodoCorto('2026-12'), 'Dic 2026');
    });

    test('iniciales y nombre corto', () {
      expect(Formato.iniciales('María Fernanda Rojas Castellanos'), 'MR');
      expect(Formato.nombreCorto('María Fernanda Rojas Castellanos'), 'M. F. Rojas');
    });

    test('leerNumero ignora separadores', () {
      expect(Formato.leerNumero(r'$ 3.200.000'), 3200000);
    });
  });

  testWidgets('FemCard con KvRow y chip de estado', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.claro,
      home: const Scaffold(
        body: FemCard(children: [
          KvRow('Saldo', r'$3.840.000'),
          EstadoChip('Activo', Tono.verde),
        ]),
      ),
    ));
    expect(find.text('Saldo'), findsOneWidget);
    expect(find.text(r'$3.840.000'), findsOneWidget);
    expect(find.text('Activo'), findsOneWidget);
  });
}
